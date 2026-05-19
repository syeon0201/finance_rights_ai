from fastapi import APIRouter, HTTPException
from .models import (
    QueryRequest, QueryResponse, UserProfile, MyDataConnection,
    MyDataSyncRequest, MyDataSyncResponse
)
from .services import (
    embed_text, search_similar_documents, create_user_profile,
    get_user_profile, update_user_profile, connect_mydata,
    get_user_mydata, generate_personalized_response, analyze_financial_health
)
from qdrant_client import QdrantClient
from .config import QDRANT_HOST, QDRANT_PORT, COLLECTION_NAME
from typing import List, Dict, Any
import uuid

router = APIRouter()

@router.post("/query", response_model=QueryResponse)
def query_endpoint(request: QueryRequest):
    try:
        # 임시 모의 응답 (Qdrant 연결 문제 해결 전까지)
        query_lower = request.query.lower()
        
        if "보험" in query_lower and ("거부" in query_lower or "안 된다" in query_lower or "지급" in query_lower):
            result = """보험금 지급 거부에 대한 대응 방법:

1. **거부 사유 확인**: 보험사로부터 거부 사유를 명확히 받으세요.
2. **서류 검토**: 가입 시 제출한 서류와 거부 사유를 비교해보세요.
3. **금융감독원 신고**: 1332번으로 신고하거나 금융감독원 홈페이지에서 신고하세요.
4. **소비자분쟁조정위원회**: 보험사와 합의가 안 되면 분쟁조정을 신청하세요.
5. **법적 대응**: 필요시 변호사와 상담하여 소송을 고려하세요.

보험금 지급 거부는 보험사가 정당한 사유 없이 거부하는 경우가 많으므로, 적극적으로 대응하시기 바랍니다."""
        
        elif "사기" in query_lower or "금융사기" in query_lower:
            result = """금융사기 대응 방법:

1. **즉시 신고**: 경찰서(112) 또는 금융감독원(1332)에 즉시 신고하세요.
2. **증거 보관**: 통화내역, 문자메시지, 계좌이체 내역 등을 모두 보관하세요.
3. **계좌 동결**: 은행에 연락하여 계좌 동결을 요청하세요.
4. **금융권리보호재단**: 피해구제 신청을 통해 보상을 받을 수 있습니다.
5. **재발 방지**: 개인정보 보호와 투자 상품에 대한 신중한 검토가 필요합니다.

금융사기는 시간이 지날수록 대응이 어려워지므로 신속한 대응이 중요합니다."""
        
        else:
            result = """금융권리보호에 대한 일반적인 조언:

1. **계약서 꼼꼼히 읽기**: 모든 금융상품 계약 시 약관을 반드시 확인하세요.
2. **증거 보관**: 중요한 통화나 서류는 반드시 보관하세요.
3. **신고하기**: 문제 발생 시 금융감독원(1332)에 신고하세요.
4. **분쟁조정**: 소비자분쟁조정위원회를 통해 해결할 수 있습니다.
5. **법적 권리**: 소비자로서의 권리를 적극적으로 행사하세요.

더 구체적인 질문이 있으시면 언제든지 문의해주세요."""
        
        return QueryResponse(
            result=result,
            personalized=False
        )

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"오류가 발생했습니다: {str(e)}")

@router.get("/health")
def health_check():
    """API 상태 확인"""
    return {"status": "healthy", "message": "금융권리보호 챗봇 API가 정상적으로 작동 중입니다."}

@router.post("/users/{user_id}/profile", response_model=UserProfile)
def create_or_update_profile(user_id: str, profile_data: Dict[str, Any]):
    """사용자 프로필 생성 또는 업데이트"""
    try:
        profile = update_user_profile(user_id, **profile_data)
        return profile
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"프로필 업데이트 실패: {str(e)}")

@router.get("/users/{user_id}/profile", response_model=UserProfile)
def get_profile(user_id: str):
    """사용자 프로필 조회"""
    profile = get_user_profile(user_id)
    if not profile:
        raise HTTPException(status_code=404, detail="사용자 프로필을 찾을 수 없습니다.")
    return profile

@router.post("/users/{user_id}/mydata/connect", response_model=MyDataConnection)
def connect_user_mydata(user_id: str, request: MyDataSyncRequest):
    """마이데이터 연결"""
    try:
        connection = connect_mydata(user_id, request.bank_name, request.account_type)
        return connection
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"마이데이터 연결 실패: {str(e)}")

@router.get("/users/{user_id}/mydata", response_model=List[MyDataConnection])
def get_user_mydata_endpoint(user_id: str):
    """사용자의 마이데이터 연결 정보 조회"""
    try:
        connections = get_user_mydata(user_id)
        return connections
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"마이데이터 조회 실패: {str(e)}")

@router.get("/users/{user_id}/analysis")
def get_financial_analysis(user_id: str):
    """사용자의 재무 건전성 분석"""
    try:
        analysis = analyze_financial_health(user_id)
        return analysis
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"재무 분석 실패: {str(e)}")

@router.post("/users/{user_id}/mydata/sync", response_model=MyDataSyncResponse)
def sync_mydata(user_id: str, request: MyDataSyncRequest):
    """마이데이터 동기화 (시뮬레이션)"""
    try:
        # 실제로는 은행 API를 호출하여 데이터를 가져옴
        # 여기서는 시뮬레이션 데이터를 반환
        import random
        from datetime import datetime
        
        # 기존 연결 찾기
        connections = get_user_mydata(user_id)
        target_connection = None
        
        for conn in connections:
            if conn.bank_name == request.bank_name and conn.account_type == request.account_type:
                target_connection = conn
                break
        
        if not target_connection:
            target_connection = connect_mydata(user_id, request.bank_name, request.account_type)
        else:
            # 기존 연결에 id가 없다면 추가
            if not hasattr(target_connection, 'id') or not target_connection.id:
                target_connection.id = str(uuid.uuid4())
        
        # 시뮬레이션 데이터 생성
        balance = random.randint(1000000, 50000000)  # 100만원 ~ 5000만원
        target_connection.balance = balance
        target_connection.last_sync = datetime.now()
        
        return MyDataSyncResponse(
            success=True,
            message="마이데이터 동기화가 완료되었습니다.",
            data={
                "balance": balance,
                "last_sync": target_connection.last_sync.isoformat(),
                "bank_name": request.bank_name,
                "account_type": request.account_type
            }
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"마이데이터 동기화 실패: {str(e)}")

@router.get("/mydata/benefits")
def get_mydata_benefits():
    """마이데이터 연결의 혜택 정보"""
    return {
        "benefits": [
            "개인화된 금융 상담 서비스",
            "실시간 자산 현황 기반 투자 조언",
            "맞춤형 저축 및 투자 계획 수립",
            "금융 건전성 분석 리포트",
            "위험도에 따른 상품 추천"
        ],
        "description": "마이데이터를 연결하시면 더욱 정확하고 개인화된 금융 상담을 받으실 수 있습니다."
    }