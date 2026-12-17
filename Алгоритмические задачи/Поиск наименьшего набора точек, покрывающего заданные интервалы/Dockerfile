FROM haskell:9.4-slim
WORKDIR /app
COPY src/main.hs .
RUN ghc -O2 -o minpoints main.hs
CMD ["./minpoints"]