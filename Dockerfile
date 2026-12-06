FROM python:3.12-slim

# Не создавать .pyc файлы и не буферизовать stdout/stderr для корректных логов в Docker
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Создаем непривилегированного пользователя
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app

# Сначала копируем зависимости для кэширования слоев Docker
COPY --chown=appuser:appuser requirements.txt .
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Копируем остальной код проекта
COPY --chown=appuser:appuser . .

# Переключаемся на обычного пользователя
USER appuser

EXPOSE 8000

# Проверка здоровья через локальный FastAPI эндпоинт
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/api/search?q=BTC')" || exit 1

CMD ["python", "main.py"]
