FROM nimlang/nim:2.0.0

WORKDIR /app

COPY server.nim client.nim ./

RUN nim c -d:release --outdir:/usr/local/bin server.nim && \
    nim c -d:release --outdir:/usr/local/bin client.nim

EXPOSE 5000

CMD ["server"]