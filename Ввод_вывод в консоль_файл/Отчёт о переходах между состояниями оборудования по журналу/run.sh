docker run --name jt julia-transitions
docker cp jt:/app/report.txt ./report.txt
docker rm jt

docker run --rm julia-transitions sh -c 'julia /app/main.jl /app/input.log /app/report.txt && echo "