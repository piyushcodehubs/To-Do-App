FROM python:3.14-slim AS builder

WORKDIR /app

RUN python -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"

COPY requirements.txt .

RUN python -m pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

COPY . .

FROM python:3.14-slim 

WORKDIR /app


RUN addgroup --system appgroup && \
    adduser --system --ingroup appgroup appuser

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl=<actual-version> && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY --chown=appuser:appgroup . .

USER appuser

EXPOSE 8000

CMD [ "python","manage.py","runserver","0.0.0.0:8000" ]
