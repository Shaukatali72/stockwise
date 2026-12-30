FROM python:3.13-slim
WORKDIR /app
COPY backend/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && useradd --system --uid 10001 appuser
COPY backend /app/backend
USER appuser
ENV PORT=8000
CMD ["sh", "-c", "uvicorn backend.app:production_app --factory --host 0.0.0.0 --port $PORT"]
