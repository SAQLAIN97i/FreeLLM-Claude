FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
WORKDIR /app
RUN mkdir -p /data && chown 10001:10001 /data
COPY bridge.py /app/bridge.py
USER 10001:10001
EXPOSE 8787
CMD ["python","/app/bridge.py"]
