FROM ubuntu:22.04

# 환경 변수 설정
ENV DEBIAN_FRONTEND=noninteractive
ENV FLUTTER_HOME=/usr/local/flutter
ENV PATH=$PATH:$FLUTTER_HOME/bin

# 시스템 패키지 업데이트 및 설치
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# 사용자 생성
RUN groupadd -g 1000 vscode || true \
    && useradd -ms /bin/bash -u 1000 -g 1000 vscode || true

# Python 의존성 설치
RUN pip3 install --no-cache-dir fastapi uvicorn qdrant-client openai tqdm python-dotenv numpy

# Flutter SDK 디렉토리 생성 (마운트 포인트)
RUN mkdir -p /usr/local/flutter && chown -R vscode:vscode /usr/local/flutter

# 권한 변경
RUN chown -R vscode:vscode /workspace

USER vscode
CMD ["bash"]
