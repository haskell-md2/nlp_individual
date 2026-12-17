# syntax=docker/dockerfile:1

FROM ubuntu:24.04 AS build

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        software-properties-common \
        ca-certificates && \
    add-apt-repository -y universe && \
    apt-get update && \
    apt-get install -y --no-install-recommends mlton && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY server.sml client.sml ./

RUN mkdir -p /out && \
    mlton -output /out/server server.sml && \
    mlton -output /out/client client.sml

FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends libgmp10 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /out/server /usr/local/bin/server
COPY --from=build /out/client /usr/local/bin/client

EXPOSE 8080

CMD ["/usr/local/bin/server"]