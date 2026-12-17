FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ocaml-nox \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY src/main.ml /app/main.ml

RUN ocamlopt -o /app/main /app/main.ml

ENTRYPOINT ["/app/main"]