# Finance Rights AI Backend

금융권리 AI 백엔드 서비스입니다. FastAPI를 기반으로 구축되었으며, Qdrant 벡터 데이터베이스와 OpenAI를 활용한 질의응답 시스템을 제공합니다.

## 프로젝트 구조

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py          # FastAPI 애플리케이션 진입점
│   ├── api.py           # API 라우터 및 엔드포인트
│   ├── models.py        # Pydantic 모델
│   ├── services.py      # 비즈니스 로직
│   ├── config.py        # 설정 관리
│   └── embedding_script.py  # 임베딩 생성 스크립트
├── requirements.txt      # Python 의존성
└── README.md           # 이 파일
```

## 설치 방법

1. Python 3.8+ 버전이 설치되어 있는지 확인하세요.

2. 가상환경을 생성하고 활성화하세요:
```bash
python -m venv venv
source venv/bin/activate  # Linux/Mac
# 또는
venv\Scripts\activate     # Windows
```

3. 의존성을 설치하세요:
```bash
pip install -r requirements.txt
```

## 환경 설정

`.env` 파일을 생성하고 다음 환경변수를 설정하세요:

```env
OPENAI_API_KEY=your_openai_api_key_here
QDRANT_HOST=localhost
QDRANT_PORT=6333
COLLECTION_NAME=finance_rights
```

## 실행 방법

개발 모드로 서버를 실행하려면:

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload
```

프로덕션 모드로 실행하려면:

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8001
```

서버가 실행되면 다음 URL에서 접근할 수 있습니다:
- API 문서: http://localhost:8001/docs
- 대안 API 문서: http://localhost:8001/redoc

### 포트 충돌 문제 해결

만약 "Address already in use" 오류가 발생한다면:

1. 현재 실행 중인 프로세스를 확인하세요:
```bash
ps aux | grep uvicorn
```

2. 해당 프로세스를 종료하세요:
```bash
kill [프로세스_ID]
```

3. 또는 다른 포트를 사용하세요:
```bash
uvicorn app.main:app --host 0.0.0.0 --port 8002 --reload
```

## API 엔드포인트

### POST /query

금융권리 관련 질문에 대한 답변을 제공합니다.

**요청 본문:**
```json
{
  "query": "질문 내용"
}
```

**응답:**
```json
{
  "result": "검색 결과"
}
```

## 의존성

- **FastAPI**: 웹 프레임워크
- **Uvicorn**: ASGI 서버
- **Qdrant Client**: 벡터 데이터베이스 클라이언트
- **OpenAI**: AI 모델 API
- **tqdm**: 진행률 표시
- **python-dotenv**: 환경변수 관리

## 개발

새로운 기능을 추가하거나 버그를 수정할 때는 다음 사항을 확인하세요:

1. 코드 스타일을 일관되게 유지하세요
2. 새로운 API 엔드포인트를 추가할 때는 `app/api.py`에 추가하세요
3. 새로운 모델을 추가할 때는 `app/models.py`에 추가하세요
4. 비즈니스 로직은 `app/services.py`에 추가하세요