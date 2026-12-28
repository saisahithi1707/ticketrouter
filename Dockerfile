FROM python:3.11-slim

WORKDIR /app

ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

COPY requirements-serve.txt .
RUN pip install --no-cache-dir -r requirements-serve.txt

RUN pip install --no-cache-dir torch --index-url https://download.pytorch.org/whl/cpu

COPY app/ ./app/
COPY src/ ./src/
RUN apt-get update && apt-get install -y --no-install-recommends curl unzip \
    && curl -fL https://github.com/saisahithi1707/ticketrouter/releases/download/model-v1.0.0/ticketrouter-model-v1.zip -o /tmp/model.zip \
    && mkdir -p models \
    && unzip -q /tmp/model.zip -d models \
    && rm /tmp/model.zip \
    && apt-get purge -y --auto-remove curl unzip \
    && rm -rf /var/lib/apt/lists/*
CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
