docker build -t prolog-task .
docker run -it --rm prolog-task swipl -l main.pl -g read_facts_and_write