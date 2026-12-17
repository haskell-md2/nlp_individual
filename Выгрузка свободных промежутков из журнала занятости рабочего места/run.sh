docker build -t free-intervals .

docker run --rm -v "$(pwd)/data:/app/data" free-intervals