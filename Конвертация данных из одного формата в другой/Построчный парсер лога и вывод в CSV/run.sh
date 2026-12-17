docker build -t log-parser .

docker run --rm -v "$(pwd)":/app log-parser