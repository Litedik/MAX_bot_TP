# 1. Базовый образ
FROM python:3.10-slim

# 2. Рабочая папка внутри контейнера
WORKDIR /app

# 3. Системные утилиты + обновление пакетов безопасности
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

# 4. Зависимости Python (отдельным слоем — кэшируется при пересборках)
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

# 5. ⭐ СЕРТИФИКАТЫ МИНЦИФРЫ РФ (корневой + промежуточный)
RUN curl -fsSL -o /usr/local/share/ca-certificates/russian_trusted_root_ca.crt \
        https://gu-st.ru/content/lending/russian_trusted_root_ca_pem.crt \
    && curl -fsSL -o /usr/local/share/ca-certificates/russian_trusted_sub_ca.crt \
        https://gu-st.ru/content/lending/russian_trusted_sub_ca_pem.crt \
    && update-ca-certificates

# 6. Заставляем requests доверять системному хранилищу
ENV REQUESTS_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt

# 7. Папка для базы и логов
RUN mkdir -p /app/data

# 8. Код бота
COPY . .

# 9. Команда запуска
CMD ["python3", "max_bot.py"]
