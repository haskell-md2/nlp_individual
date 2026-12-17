FROM swipl:latest

WORKDIR /app

COPY src/main.pl .

CMD ["swipl", "-l", "main.pl", "-g", "main", "-t", "halt"]