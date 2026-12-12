# Araç Talep Sistemi — web uygulaması imajı (veritabanı ayrı 'db' konteynerinde)
FROM python:3.14-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONIOENCODING=utf-8 \
    TZ=Europe/Istanbul

WORKDIR /uygulama
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Root olmayan kullanıcıyla çalış
RUN useradd --create-home --uid 1000 uygulama && chown -R uygulama /uygulama
USER uygulama

EXPOSE 5000
CMD ["python", "docker/baslat.py"]
