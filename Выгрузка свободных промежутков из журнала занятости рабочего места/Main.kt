import java.io.File

data class Interval(val start: Int, val end: Int)

fun main(args: Array<String>) {
    val inputPath  = args.getOrNull(0) ?: "/app/data/busy.txt"
    val outputPath = args.getOrNull(1) ?: "/app/data/free.txt"
    val workStart  = args.getOrNull(2)?.toIntOrNull() ?: (9 * 60)   // 09:00
    val workEnd    = args.getOrNull(3)?.toIntOrNull() ?: (18 * 60)  // 18:00

    println("Рабочий диапазон: ${formatTime(workStart)} - ${formatTime(workEnd)}")

    val busy = readIntervals(inputPath)
    println("Загружено занятых интервалов: ${busy.size}")

    val free = findFreeIntervals(busy, workStart, workEnd)

    val lines = if (free.isEmpty()) {
        listOf("(свободных промежутков нет)")
    } else {
        free.map { "${formatTime(it.start)} - ${formatTime(it.end)}" }
    }

    println("Свободные промежутки:")
    lines.forEach { println("  $it") }

    val outFile = File(outputPath)
    outFile.parentFile?.mkdirs()
    outFile.writeText(lines.joinToString("\n") + "\n")
    println("Результат сохранён в $outputPath")
}

fun readIntervals(path: String): List<Interval> {
    val file = File(path)
    if (!file.exists()) {
        System.err.println("Файл не найден: $path")
        return emptyList()
    }
    return file.readLines()
        .map { it.trim() }
        .filter { it.isNotEmpty() && !it.startsWith("#") }
        .mapNotNull { line ->
            val parts = line.split(Regex("\\s+"))
            if (parts.size < 2) {
                System.err.println("Пропущена строка (нужно 2 числа): '$line'")
                return@mapNotNull null
            }
            val s = parts[0].toIntOrNull()
            val e = parts[1].toIntOrNull()
            if (s == null || e == null || e <= s) {
                System.err.println("Некорректный интервал: '$line'")
                null
            } else Interval(s, e)
        }
}

fun findFreeIntervals(busy: List<Interval>, workStart: Int, workEnd: Int): List<Interval> {
    require(workEnd > workStart) { "Некорректный рабочий диапазон" }

    val clipped = busy
        .asSequence()
        .filter { it.end > workStart && it.start < workEnd }
        .map { Interval(maxOf(it.start, workStart), minOf(it.end, workEnd)) }
        .sortedBy { it.start }
        .toList()

    val merged = mutableListOf<Interval>()
    for (iv in clipped) {
        if (merged.isEmpty() || merged.last().end < iv.start) {
            merged.add(iv)
        } else {
            val last = merged.removeAt(merged.size - 1)
            merged.add(Interval(last.start, maxOf(last.end, iv.end)))
        }
    }

    val free = mutableListOf<Interval>()
    var cursor = workStart
    for (iv in merged) {
        if (iv.start > cursor) free.add(Interval(cursor, iv.start))
        if (iv.end > cursor) cursor = iv.end
    }
    if (cursor < workEnd) free.add(Interval(cursor, workEnd))

    return free
}

fun formatTime(minutes: Int): String =
    "%02d:%02d".format(minutes / 60, minutes % 60)