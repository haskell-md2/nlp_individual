docker build -t prolog-task .
docker run -it --rm prolog-task swipl -l main.pl -g demo_read