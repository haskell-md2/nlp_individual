package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

INPUT_PATH  :: "/app/input.dimacs"
OUTPUT_PATH :: "/app/output.csv"

main :: proc() {
	data, ok := os.read_entire_file(INPUT_PATH)
	if !ok {
		fmt.eprintfln("Cannot read: %s", INPUT_PATH)
		os.exit(1)
	}
	defer delete(data)

	declared_n, declared_m, edge_count := 0, 0, 0

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "source,target\n")

	lines := strings.split_lines(string(data))
	defer delete(lines)

	for line in lines {
		t := strings.trim_space(line)
		if len(t) == 0 { continue }

		switch t[0] {
		case 'c':
		case 'p':
			f := strings.fields(t); defer delete(f)
			if len(f) >= 4 && f[1] == "edge" {
				n, okn := strconv.parse_int(f[2])
				m, okm := strconv.parse_int(f[3])
				if okn && okm { declared_n, declared_m = n, m }
			}
		case 'e':
			f := strings.fields(t); defer delete(f)
			if len(f) >= 3 {
				u, oku := strconv.parse_int(f[1])
				v, okv := strconv.parse_int(f[2])
				if oku && okv {
					fmt.sbprintf(&sb, "%d,%d\n", u, v)
					edge_count += 1
				}
			}
		}
	}

	if declared_m > 0 && edge_count != declared_m {
		fmt.eprintfln("WARNING: header declares M=%d, actual edges=%d",
			declared_m, edge_count)
		os.exit(2)
	}

	fmt.printfln("Graph: V=%d, E=%d (matches header M=%d)",
		declared_n, edge_count, declared_m)

	out := transmute([]u8)strings.to_string(sb)
	if !os.write_entire_file(OUTPUT_PATH, out) {
		fmt.eprintfln("Cannot write: %s", OUTPUT_PATH)
		os.exit(1)
	}
	fmt.printfln("Wrote %s", OUTPUT_PATH)

	fmt.println(strings.to_string(sb))
}