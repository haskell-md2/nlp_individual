docker build -t dimacs-runner .

docker run --name dimacs-tmp dimacs-runner

docker cp dimacs-tmp:/app/output.csv ./output.csv

docker rm dimacs-tmp