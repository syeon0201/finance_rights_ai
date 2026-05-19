import openai
import json
import os
import time
from typing import List, Dict, Any
from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams, PointStruct
from app.config import OPENAI_API_KEY, QDRANT_HOST, QDRANT_PORT
from tqdm import tqdm

openai.api_key = OPENAI_API_KEY

COLLECTION_NAME = "finance_documents"
BATCH_SIZE = 10  
RETRY_ATTEMPTS = 3  

def create_embedding_with_retry(text: str, max_retries: int = 3) -> List[float]:
    """재시도 로직이 포함된 임베딩 생성"""
    for attempt in range(max_retries):
        try:
            response = openai.embeddings.create(
                model="text-embedding-ada-002",
                input=text
            )
            return response.data[0].embedding
        except Exception as e:
            if attempt == max_retries - 1:
                raise e
            print(f"임베딩 생성 실패 (시도 {attempt + 1}/{max_retries}): {e}")
            time.sleep(2 ** attempt)  

def process_batch(batch: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    """배치 단위로 임베딩 처리"""
    embeddings = []
    
    for item in batch:
        question = item.get("question", "")
        answer = item.get("answer", "")
        combined_text = f"{question}\n\n{answer}"
        
        try:
            vector = create_embedding_with_retry(combined_text)
            embeddings.append({
                "id": item.get("id", len(embeddings)),
                "question": question,
                "answer": answer,
                "metadata": item.get("metadata", {}),
                "embedding": vector
            })
        except Exception as e:
            print(f"❌ 임베딩 실패: {e}")
            continue
    
    return embeddings

def save_embeddings(embeddings: List[Dict[str, Any]], filename: str):
    """임베딩을 JSON 파일로 저장"""
    try:
        with open(filename, 'w', encoding='utf-8') as f:
            json.dump(embeddings, f, ensure_ascii=False, indent=2)
        print(f"✅ 임베딩이 {filename}에 저장되었습니다.")
    except Exception as e:
        print(f"❌ 임베딩 저장 실패: {e}")

def upload_to_qdrant(embeddings: List[Dict[str, Any]], client: QdrantClient):
    """Qdrant에 임베딩 업로드"""
    try:
    
        choice = 'n'  
        collection_exists = False
        
        try:
            existing_collection = client.get_collection(COLLECTION_NAME)
            print(f"기존 컬렉션 '{COLLECTION_NAME}' 발견 (포인트 수: {existing_collection.points_count})")
            collection_exists = True
            
            choice = input("기존 데이터를 삭제하고 새로 생성하시겠습니까? (y/n): ").lower().strip()
            
            if choice == 'y':
                print(f"기존 컬렉션 '{COLLECTION_NAME}' 삭제 중...")
                client.delete_collection(COLLECTION_NAME)
                print(f"새 컬렉션 '{COLLECTION_NAME}' 생성 중...")
                client.create_collection(
                    collection_name=COLLECTION_NAME,
                    vectors_config=VectorParams(size=1536, distance=Distance.COSINE),
                )
            else:
                print("기존 컬렉션을 유지하고 데이터를 업데이트합니다.")
                
        except Exception:

            print(f"컬렉션 '{COLLECTION_NAME}'이 존재하지 않습니다. 새로 생성합니다.")
            client.create_collection(
                collection_name=COLLECTION_NAME,
                vectors_config=VectorParams(size=1536, distance=Distance.COSINE),
            )
        
        points = []
        for item in embeddings:
            points.append(PointStruct(
                id=item["id"],
                vector=item["embedding"],
                payload={
                    "question": item["question"],
                    "answer": item["answer"],
                    "metadata": item["metadata"]
                }
            ))
        
        for i in range(0, len(points), BATCH_SIZE):
            batch = points[i:i + BATCH_SIZE]
            client.upsert(
                collection_name=COLLECTION_NAME,
                points=batch
            )
        
        if choice == 'y' or not collection_exists:
            print(f"✅ 총 {len(points)}개 문서가 Qdrant에 업로드되었습니다.")
        else:
            print(f"✅ 총 {len(points)}개 문서가 기존 데이터와 병합되었습니다.")
        
    except Exception as e:
        print(f"❌ Qdrant 업로드 실패: {e}")
        import traceback
        print(f"상세 오류: {traceback.format_exc()}")

def main():
    print("🚀 개선된 임베딩 스크립트 시작")
    
    print("📁 JSON 파일 로딩 중...")
    try:
        with open("app/consumer_rights_augmented.json", encoding="utf-8") as f:
            data = json.load(f)
        print(f"✅ {len(data)}개의 데이터 로드 완료")
    except Exception as e:
        print(f"❌ JSON 파일 로드 실패: {e}")
        return

    print("🔄 임베딩 생성 중...")
    all_embeddings = []
    
    for i in tqdm(range(0, len(data), BATCH_SIZE), desc="임베딩 생성"):
        batch = data[i:i + BATCH_SIZE]
        batch_embeddings = process_batch(batch)
        all_embeddings.extend(batch_embeddings)
        
        time.sleep(0.1)

    print(f"✅ 임베딩 생성 완료! {len(all_embeddings)}개 항목 생성됨")
    
    save_embeddings(all_embeddings, "app/embeddings.json")
    
    print("\n🔗 Qdrant 연결 시도 중...")
    try:
        client = QdrantClient(host=QDRANT_HOST, port=QDRANT_PORT)
        client.get_collections()
        print("✅ Qdrant 서버에 연결되었습니다.")
        upload_to_qdrant(all_embeddings, client)
    except Exception as e:
        print(f"⚠️  Qdrant 연결 실패: {e}")
        print("임베딩은 생성되었지만 Qdrant에 저장되지 않았습니다.")
        print("embeddings.json 파일에서 임베딩 결과를 확인할 수 있습니다.")

if __name__ == "__main__":
    main() 