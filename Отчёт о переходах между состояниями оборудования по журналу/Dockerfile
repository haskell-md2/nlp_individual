FROM julia:1.10

WORKDIR /app
COPY src/main.jl /app/main.jl
COPY input.log      /app/input.log

# По умолчанию обрабатываем /app/input.log и сохраняем /app/report.txt
CMD ["julia", "/app/main.jl", "/app/input.log", "/app/report.txt"]