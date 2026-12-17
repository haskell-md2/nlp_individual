FROM erlang:27-alpine

WORKDIR /app

COPY src/main.erl /app/main.erl

RUN erlc main.erl

CMD ["erl", "-noshell", "-pa", "/app", "-eval", "main:main(), halt()."]