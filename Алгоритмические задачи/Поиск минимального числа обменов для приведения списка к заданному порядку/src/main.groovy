def parseList(String s) {
    s.split(',')
     .collect { it.trim() }
     .findAll { it }
     .collect { it as Integer }
}

def minimalSwaps(List<Integer> source, List<Integer> target) {
    if (source.size() != target.size()) {
        throw new IllegalArgumentException("Списки должны быть одинаковой длины")
    }

    if (source.toSet().size() != source.size()) {
        throw new IllegalArgumentException("Элементы исходного списка должны быть уникальными")
    }

    if (target.toSet().size() != target.size()) {
        throw new IllegalArgumentException("Элементы целевого списка должны быть уникальными")
    }

    if (source.toSet() != target.toSet()) {
        throw new IllegalArgumentException("Списки должны содержать одинаковый набор элементов")
    }

    def targetPos = [:]
    target.eachWithIndex { value, index ->
        targetPos[value] = index
    }

    def p = source.collect { value -> targetPos[value] }

    def visited = new boolean[p.size()]
    def arr = new ArrayList<>(source)
    def swaps = []
    int swapCount = 0

    for (int start = 0; start < p.size(); start++) {
        if (visited[start]) continue

        def cycle = []
        int cur = start

        while (!visited[cur]) {
            visited[cur] = true
            cycle << cur
            cur = p[cur]
        }

        if (cycle.size() > 1) {
            int last = cycle[-1]

            // Для цикла (c0, c1, ..., c_{k-1}) делаем:
            // swap(c0, last), swap(c1, last), ..., swap(c_{k-2}, last)
            for (int j = 0; j < cycle.size() - 1; j++) {
                int a = cycle[j]
                int b = last

                def va = arr[a]
                def vb = arr[b]

                swaps << [a, b, va, vb]
                arr[a] = vb
                arr[b] = va
                swapCount++
            }
        }
    }

    assert arr == target : "Внутренняя ошибка: результат не совпадает с целевым списком"

    return [swapCount, swaps, arr]
}

def run(String[] args) {
    if (args.length < 1) {
        println "Использование:"
        println "  groovy MinimalSwaps.groovy \"2,3,1\" \"1,2,3\""
        println "или без целевого списка — тогда цель будет отсортирована по возрастанию:"
        println "  groovy MinimalSwaps.groovy \"2,3,1\""
        System.exit(1)
    }

    def source = parseList(args[0])
    def target = args.length > 1 ? parseList(args[1]) : source.sort(false)

    def result = minimalSwaps(source, target)
    int count = result[0]
    def swaps = result[1]
    def finalList = result[2]

    println "Исходный список: ${source}"
    println "Целевой порядок: ${target}"
    println "Минимальное число обменов: ${count}"
    println "Последовательность обменов (0-based индексы):"

    swaps.eachWithIndex { sw, idx ->
        int a = sw[0]
        int b = sw[1]
        def va = sw[2]
        def vb = sw[3]
        println "${idx + 1}. swap(${a}, ${b}): ${va} <-> ${vb}"
    }

    println "Результат: ${finalList}"
}

run(args)