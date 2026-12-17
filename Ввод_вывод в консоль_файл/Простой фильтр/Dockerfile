FROM alpine:3.20

RUN apk add --no-cache lua5.4 \
    && ln -s /usr/bin/lua5.4 /usr/local/bin/lua

WORKDIR /app

COPY src/main.lua /app/main.lua

ENTRYPOINT ["lua", "/app/main.lua"]