FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY vulnerable_xss_flask.py .
EXPOSE 5000
CMD ["python", "vulnerable_xss_flask.py"]