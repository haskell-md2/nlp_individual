FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        gnat \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY src/ ./src/
COPY input.txt ./input.txt

RUN gnatmake -gnat2022 -O2 \
    -o polygon_calculator \
    src/main.adb


CMD ["./polygon_calculator", "input.txt"]
