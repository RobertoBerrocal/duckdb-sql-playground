FROM python:3.11-slim

WORKDIR /app

# System deps (kept minimal)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
  && rm -rf /var/lib/apt/lists/*

# Install Python deps
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy project (code + sql + notebooks, but data/db will be mounted)
COPY . .

EXPOSE 8888

# Build DB then start a notebook server
CMD ["bash", "-lc", "python -m src.setup_db && jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser --allow-root --IdentityProvider.token=${JUPYTER_TOKEN:-duckdb} --ServerApp.password=''"]
