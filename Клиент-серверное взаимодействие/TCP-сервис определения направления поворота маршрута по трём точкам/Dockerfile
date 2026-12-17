FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        libgnustep-base-dev \
        gnustep-devel \
        gnustep-make \
        gobjc \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY server.m client.m ./

RUN set -eux; \
    OBJC_FLAGS="$(gnustep-config --objc-flags) -I/usr/include/GNUstep -fconstant-string-class=NSConstantString"; \
    BASE_LIBS="$(gnustep-config --base-libs)"; \
    gcc server.m -o /usr/local/bin/server \
        $OBJC_FLAGS \
        -Wl,--no-as-needed \
        $BASE_LIBS \
        -lobjc -lgnustep-base; \
    gcc client.m -o /usr/local/bin/client \
        $OBJC_FLAGS \
        -Wl,--no-as-needed \
        $BASE_LIBS \
        -lobjc -lgnustep-base

CMD ["server"]