import json
import numpy as np
from openai import OpenAI
from qdrant_client import QdrantClient
from .config import OPENAI_API_KEY
from .models import UserProfile, MyDataConnection
from typing import Dict, List, Optional, Any
from datetime import datetime
import uuid

client = OpenAI(api_key=OPENAI_API_KEY)

# 임시 사용자 데이터 저장소 (실제로는 데이터베이스 사용)
user_profiles: Dict[str, UserProfile] = {}
mydata_connections: Dict[str, List[MyDataConnection]] = {}

def ask_gpt(prompt: str) -> str:
    response = client.chat.completions.create(
        model="gpt-3.5-turbo",
        messages=[{"role": "user", "content": prompt}],
        temperature=0.3
    )
    return response.choices[0].message.content.strip()

def embed_text(text: str) -> list:
    response = client.embeddings.create(
        model="text-embedding-ada-002",
        input=text
    )
    return response.data[0].embedding

def load_embeddings():
    """임베딩 파일을 로드합니다."""
    try:
        with open("app/embeddings.json", "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception as e:
        print(f"임베딩 파일 로드 실패: {e}")
        return []

def cosine_similarity(vec1, vec2):
    """두 벡터 간의 코사인 유사도를 계산합니다."""
    vec1 = np.array(vec1)
    vec2 = np.array(vec2)
    return np.dot(vec1, vec2) / (np.linalg.norm(vec1) * np.linalg.norm(vec2))

def search_similar_documents(client: QdrantClient, collection_name: str, query_vector: list, limit: int = 3):
    return client.search(
        collection_name=collection_name,
        query_vector=query_vector,
        limit=limit
    )

def create_user_profile(user_id: str) -> UserProfile:
    """새로운 사용자 프로필을 생성합니다."""
    profile = UserProfile(
        user_id=user_id,
        created_at=datetime.now(),
        updated_at=datetime.now()
    )
    user_profiles[user_id] = profile
    return profile

def get_user_profile(user_id: str) -> Optional[UserProfile]:
    """사용자 프로필을 조회합니다."""
    return user_profiles.get(user_id)

def update_user_profile(user_id: str, **kwargs) -> Optional[UserProfile]:
    """사용자 프로필을 업데이트합니다."""
    profile = get_user_profile(user_id)
    if not profile:
        profile = create_user_profile(user_id)
    
    for key, value in kwargs.items():
        if hasattr(profile, key):
            setattr(profile, key, value)
    
    profile.updated_at = datetime.now()
    user_profiles[user_id] = profile
    return profile

def connect_mydata(user_id: str, bank_name: str, account_type: str) -> MyDataConnection:
    """마이데이터 연결을 생성합니다."""
    connection = MyDataConnection(
        id=str(uuid.uuid4()),
        user_id=user_id,
        bank_name=bank_name,
        account_type=account_type,
        connected_at=datetime.now()
    )
    
    if user_id not in mydata_connections:
        mydata_connections[user_id] = []
    
    mydata_connections[user_id].append(connection)
    return connection

def get_user_mydata(user_id: str) -> List[MyDataConnection]:
    """사용자의 마이데이터 연결 정보를 조회합니다."""
    return mydata_connections.get(user_id, [])

def generate_personalized_response(query: str, user_id: str) -> str:
    """개인화된 응답을 생성합니다."""
    profile = get_user_profile(user_id)
    mydata = get_user_mydata(user_id)
    
    # 기본 컨텍스트 구성
    context = f"사용자 질문: {query}\n"
    
    if profile:
        context += f"사용자 정보:\n"
        if profile.age:
            context += f"- 나이: {profile.age}세\n"
        if profile.income_level:
            context += f"- 소득 수준: {profile.income_level}\n"
        if profile.risk_tolerance:
            context += f"- 위험 성향: {profile.risk_tolerance}\n"
        if profile.financial_goals:
            context += f"- 재무 목표: {', '.join(profile.financial_goals)}\n"
    
    if mydata:
        context += f"\n마이데이터 정보:\n"
        total_balance = 0
        for connection in mydata:
            context += f"- {connection.bank_name} {connection.account_type}\n"
            if connection.balance:
                total_balance += connection.balance
                context += f"  잔액: {connection.balance:,.0f}원\n"
        
        if total_balance > 0:
            context += f"\n총 자산: {total_balance:,.0f}원\n"
    
    # 개인화된 프롬프트 생성
    personalized_prompt = f"""
{context}

위 정보를 바탕으로 사용자에게 개인화된 금융 상담을 제공해주세요.
답변은 친근하고 이해하기 쉽게 작성하고, 구체적인 조언을 포함해주세요.
"""

    return ask_gpt(personalized_prompt)

def analyze_financial_health(user_id: str) -> Dict[str, Any]:
    """사용자의 재무 건전성을 분석합니다."""
    mydata = get_user_mydata(user_id)
    profile = get_user_profile(user_id)
    
    analysis = {
        "total_assets": 0,
        "account_count": len(mydata),
        "banks": [],
        "recommendations": []
    }
    
    for connection in mydata:
        analysis["banks"].append(connection.bank_name)
        if connection.balance:
            analysis["total_assets"] += connection.balance
    
    # 간단한 재무 건전성 분석
    if analysis["total_assets"] > 0:
        if analysis["total_assets"] < 10000000:  # 1000만원 미만
            analysis["recommendations"].append("비상금 마련을 위한 저축 계획을 세워보세요.")
        elif analysis["total_assets"] < 50000000:  # 5000만원 미만
            analysis["recommendations"].append("투자 상품을 통해 자산을 늘려보세요.")
        else:
            analysis["recommendations"].append("다양한 투자 포트폴리오를 구성해보세요.")
    
    return analysis