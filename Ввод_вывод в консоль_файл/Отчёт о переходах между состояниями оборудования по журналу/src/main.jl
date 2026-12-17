#!/usr/bin/env julia

function parse_log(path::AbstractString)
    counts = Dict{Tuple{String,String}, Int}()
    malformed = 0

    open(path, "r") do io
        for (lineno, line) in enumerate(eachline(io))
            s = strip(line)
            isempty(s) && continue
            parts = split(s)
            if length(parts) < 4
                malformed += 1
                println(stderr, "Warning: malformed line $lineno: $line")
                continue
            end
            key = (parts[3], parts[4])
            counts[key] = get(counts, key, 0) + 1
        end
    end

    malformed > 0 && println(stderr, "Skipped $malformed malformed line(s).")
    return counts
end

function format_table(counts::Dict{Tuple{String,String},Int})
    if isempty(counts)
        return "No transitions found."
    end

    entries = collect(counts)

    sort!(entries, by = e -> (-e[2], e[1][1], e[1][2]))

    w1 = max(length("OLD_STATE"), maximum(length(e[1][1]) for e in entries))
    w2 = max(length("NEW_STATE"), maximum(length(e[1][2]) for e in entries))
    w3 = max(length("COUNT"),     maximum(length(string(e[2])) for e in entries))

    sep    = "-"^(w1 + 3 + w2 + 3 + w3)
    header = rpad("OLD_STATE", w1) * " | " * rpad("NEW_STATE", w2) * " | " * lpad("COUNT", w3)

    lines = String[header, sep]
    for ((old_s, new_s), cnt) in entries
        push!(lines, rpad(old_s, w1) * " | " * rpad(new_s, w2) * " | " * lpad(string(cnt), w3))
    end
    return join(lines, "\n")
end

function main()
    input  = length(ARGS) >= 1 ? ARGS[1] : "input.log"
    output = length(ARGS) >= 2 ? ARGS[2] : "report.txt"

    if !isfile(input)
        println(stderr, "Error: input file '$input' not found.")
        exit(1)
    end

    counts = parse_log(input)
    table  = format_table(counts)

    println("=== Transition Report ===")
    println("Input            : $input")
    println("Total transitions: $(sum(values(counts); init=0))")
    println("Unique pairs     : $(length(counts))")
    println()
    println(table)

    open(output, "w") do io
        println(io, table)
    end
    println()
    println("Report saved to: $output")
end

main()