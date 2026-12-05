# FreightQuote AI - Milestone 4: one image for FULL, LITE and OFF mode.
# The CUDA libraries come inside the PyTorch wheel, so the same image runs on a CPU-only laptop and on an NVIDIA GPU (add docker-compose.gpu.yml).
FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1 \
    TZ=Asia/Kolkata MPLCONFIGDIR=/tmp/mpl HF_HOME=/hf_cache HF_HUB_ENABLE_HF_TRANSFER=1 \
    IN_DOCKER=1 APP_KIND=Freight APP_DATA_DIR=/data KB_DRIVE_DIR=/kb

# tzdata: the app shows IST. libgomp1: needed by llama.cpp and scikit-learn. curl: the health check.
# build-essential and cmake are only a fallback in case no ready-made llama-cpp wheel exists; they are removed again after the install.
RUN apt-get update && apt-get install -y --no-install-recommends tzdata curl libgomp1 build-essential cmake \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
# requirements first, so Docker re-uses this slow layer when only the code changes
COPY requirements.txt /app/requirements.txt
RUN pip install -r requirements.txt \
 && apt-get purge -y build-essential cmake && apt-get autoremove -y && rm -rf /var/lib/apt/lists/*

COPY app/ /app/
COPY entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh   # safe even if the file was saved with Windows line endings

# run as a normal user, never as root; /data (database) and /hf_cache (models) are volumes
RUN useradd -m -u 1000 appuser && mkdir -p /data /hf_cache /kb /tmp/mpl \
 && chown -R appuser:appuser /app /data /hf_cache /kb /tmp/mpl && chmod +x /entrypoint.sh
USER appuser

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=5 CMD curl -fs http://localhost:8000/api/health || exit 1
ENTRYPOINT ["/entrypoint.sh"]
CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000"]
