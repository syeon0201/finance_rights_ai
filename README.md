# 금융권리보호 AI 챗봇 시스템

마이데이터 연결을 통한 개인화된 금융 상담 서비스를 제공하는 AI 챗봇 시스템입니다.

## 🚀 주요 기능

### 백엔드 (FastAPI)
- **AI 챗봇 API**: 금융권리보호 관련 질문에 대한 답변
- **마이데이터 관리**: 사용자 은행 계좌 연결 및 동기화
- **개인화된 상담**: 사용자 프로필과 마이데이터 기반 맞춤형 답변
- **재무 건전성 분석**: 자산 현황 기반 투자 조언

### 프론트엔드 (Flutter)
- **챗봇 인터페이스**: 직관적인 대화형 UI
- **마이데이터 연결**: 은행 계좌 연결 및 관리
- **개인화된 상담**: 마이데이터 기반 맞춤형 상담
- **재무 분석**: 자산 현황 및 투자 조언

## 🛠️ 기술 스택

### 백엔드
- **FastAPI**: 고성능 Python 웹 프레임워크
- **OpenAI GPT**: 자연어 처리 및 답변 생성
- **Qdrant**: 벡터 데이터베이스 (임베딩 검색)
- **Pydantic**: 데이터 검증 및 직렬화

### 프론트엔드
- **Flutter**: 크로스 플랫폼 모바일 앱
- **HTTP**: API 통신
- **Provider**: 상태 관리
- **Shared Preferences**: 로컬 데이터 저장

## 📁 프로젝트 구조

```
finance_rights_ai/
├── backend/                 # FastAPI 백엔드
│   ├── app/
│   │   ├── main.py         # FastAPI 앱 설정
│   │   ├── api.py          # API 엔드포인트
│   │   ├── models.py       # 데이터 모델
│   │   ├── services.py     # 비즈니스 로직
│   │   └── config.py       # 설정 파일
│   └── requirements.txt    # Python 의존성
├── finance_rights_app/     # Flutter 앱
│   ├── lib/
│   │   ├── main.dart       # 앱 진입점
│   │   ├── models/         # 데이터 모델
│   │   ├── services/       # API 서비스
│   │   ├── screens/        # 화면 UI
│   │   └── widgets/        # 재사용 컴포넌트
│   └── pubspec.yaml        # Flutter 의존성
└── README.md
```

## 🚀 설치 및 실행

### 1. 백엔드 실행

```bash
# 백엔드 디렉토리로 이동
cd backend

# 의존성 설치
pip install -r requirements.txt

# 환경 변수 설정
export OPENAI_API_KEY="your_openai_api_key"

# FastAPI 서버 실행
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### 2. Flutter 앱 실행

```bash
# Flutter 앱 디렉토리로 이동
cd finance_rights_app

# 의존성 설치
flutter pub get

# 앱 실행 (Android)
flutter run

# 앱 실행 (iOS)
flutter run -d ios
```

## 📱 사용법

### 1. 앱 시작
- 앱을 실행하면 메인 화면이 나타납니다
- 마이데이터 연결 상태를 확인할 수 있습니다

### 2. 마이데이터 연결
- "마이데이터" 카드를 탭하여 연결 화면으로 이동
- 은행과 계좌 유형을 선택
- "마이데이터 연결하기" 버튼을 탭하여 연결

### 3. AI 상담
- "AI 상담" 카드를 탭하여 챗봇 화면으로 이동
- 금융 관련 질문을 입력
- 마이데이터가 연결된 경우 개인화된 답변을 받을 수 있습니다

## 🔧 API 엔드포인트

### 챗봇 API
- `POST /api/v1/query`: 챗봇 질문
- `GET /api/v1/health`: API 상태 확인

### 사용자 관리
- `POST /api/v1/users/{user_id}/profile`: 프로필 생성/업데이트
- `GET /api/v1/users/{user_id}/profile`: 프로필 조회

### 마이데이터
- `POST /api/v1/users/{user_id}/mydata/connect`: 마이데이터 연결
- `POST /api/v1/users/{user_id}/mydata/sync`: 마이데이터 동기화
- `GET /api/v1/users/{user_id}/mydata`: 연결된 마이데이터 조회
- `GET /api/v1/mydata/benefits`: 마이데이터 혜택 정보

### 재무 분석
- `GET /api/v1/users/{user_id}/analysis`: 재무 건전성 분석

## 🔒 보안

- 모든 개인정보는 암호화되어 저장됩니다
- 마이데이터 연결은 본인 인증을 통해 안전하게 처리됩니다
- API 통신은 HTTPS를 통해 보안을 보장합니다

## 🎯 개인화 기능

### 마이데이터 기반 상담
- 연결된 은행 계좌 정보 활용
- 실시간 잔액 및 거래 내역 분석
- 개인 자산 현황 기반 투자 조언

### 사용자 프로필 기반 상담
- 나이, 소득 수준, 위험 성향 반영
- 재무 목표에 맞는 맞춤형 조언
- 개인 상황에 적합한 상품 추천

## 📊 재무 분석 기능

- 총 자산 현황 분석
- 은행별 계좌 분포
- 자산 규모별 투자 조언
- 위험도에 따른 포트폴리오 추천

## 🔄 향후 개발 계획

- [ ] 실시간 은행 API 연동
- [ ] 더 정교한 재무 분석 알고리즘
- [ ] 투자 상품 추천 시스템
- [ ] 푸시 알림 기능
- [ ] 다국어 지원

## 📞 지원

문제가 발생하거나 문의사항이 있으시면 이슈를 등록해주세요.

---

**주의**: 이 시스템은 교육 및 개발 목적으로 제작되었습니다. 실제 금융 서비스에 적용하기 전에 보안 및 규정 준수를 확인해주세요.