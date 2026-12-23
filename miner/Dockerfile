FROM python:3.13-slim
WORKDIR /app
COPY requirements.lock .
RUN pip install --no-cache-dir --only-binary=:all: -r requirements.lock
COPY alif_miner.py puzzle.py LICENSE ./
RUN useradd --uid 10001 --create-home miner && install -d -o miner -g miner -m 700 /data
USER miner
ENV ALIF_HOME=/data PYTHONUNBUFFERED=1
VOLUME /data
ENTRYPOINT ["python", "alif_miner.py"]
