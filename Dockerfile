FROM python:3.11-slim

# Whisper model can be changed at build time: docker build --build-arg WHISPER_MODEL=medium ...
ARG WHISPER_MODEL=small

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    WHISPER_MODEL=${WHISPER_MODEL} \
    OLLAMA_SERVER_URL=http://host.docker.internal:11434

WORKDIR /app

# Install system dependencies required for ffmpeg, whisper.cpp, and Python packages
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ffmpeg \
        git \
        build-essential \
        cmake \
        ca-certificates \
        wget && \
    rm -rf /var/lib/apt/lists/*

# Install Python dependencies first to leverage Docker layer caching
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application source
COPY . .

# Clone and build whisper.cpp plus download the desired Whisper model
RUN git clone https://github.com/ggerganov/whisper.cpp.git && \
    cd whisper.cpp && \
    make && \
    ./models/download-ggml-model.sh ${WHISPER_MODEL}

EXPOSE 7860

CMD ["python", "main.py"]
