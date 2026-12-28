# Stage 1: Build Python dependencies
FROM python:3.12-slim AS builder

WORKDIR /build

COPY requirements.txt .

RUN pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt


# Stage 2: Production application
FROM python:3.12-slim

WORKDIR /app

# Install dependencies from builder
COPY --from=builder /wheels /wheels

RUN pip install --no-cache-dir /wheels/* \
    && rm -rf /wheels \
    && useradd --create-home appuser

# Copy application files
COPY app.py .
COPY templates/ templates/
COPY static/ static/

# Run as non-root user
USER appuser

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "app:app"]
