FROM ubuntu:22.04

RUN apt-get update && apt-get install -y \
    curl \
    ca-certificates \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:${PATH}"

RUN uv pip install --system --break-system-packages mojo \
    --index https://whl.modular.com/nightly/simple/ \
    --prerelease allow

COPY client.mojo server.mojo /app/
WORKDIR /app

CMD ["mojo", "run", "server.mojo"]