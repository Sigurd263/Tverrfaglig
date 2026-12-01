# ---------- Steg 1: builder ----------
FROM python:3.12-slim AS builder

WORKDIR /app

# Virtuelt miljø som vi kopierer videre til app-steget
RUN python -m venv /venv
ENV PATH="/venv/bin:$PATH"

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Samle statiske filer til /app/staticfiles (STATIC_ROOT i settings)
RUN --mount=type=secret,id=dotenv \
    set -a && . /run/secrets/dotenv && set +a && \
    python manage.py collectstatic --noinput


# ---------- Steg 2: app (Django + Gunicorn) ----------
FROM python:3.12-slim AS app

ENV PYTHONUNBUFFERED=1 \
    PATH="/venv/bin:$PATH"

WORKDIR /app

COPY --from=builder /venv /venv
COPY . .

# Kjør som vanlig bruker, og lag media-mappe brukeren kan skrive til
RUN useradd --create-home appuser \
 && mkdir -p /app/media \
 && chown appuser /app/media
USER appuser

EXPOSE 8000
CMD ["gunicorn", "eCommerce.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]


# ---------- Steg 3: nginx ----------
# "unprivileged" = kjører ikke som root, lytter på 8080
FROM nginxinc/nginx-unprivileged:1.27-alpine AS nginx

COPY nginx.conf /etc/nginx/conf.d/default.conf
# Kun de statiske filene, ikke hele koden
COPY --from=builder /app/staticfiles /usr/share/nginx/html/static

EXPOSE 8080