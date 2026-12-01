FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/opt/huggingface \
    HF_HUB_DISABLE_TELEMETRY=1

ARG CROPWISE_DISEASE_MODEL=kimcomehome/plantvillage-vit-leaf-disease
ENV CROPWISE_DISEASE_MODEL=${CROPWISE_DISEASE_MODEL}

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends gcc && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY . .

RUN python -c "from transformers import pipeline; pipeline('image-classification', model='${CROPWISE_DISEASE_MODEL}')"

EXPOSE 7860

CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT:-7860}"]
