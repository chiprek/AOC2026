package main

import "core:strings"
import "core:strconv"
import "core:fmt"
import "core:os"

Op_kind :: enum {Append, Mul, Div, Replace, Oct, Bksp}

Op :: struct {
	kind: Op_kind,
	a: int,
	b: int,
}


main :: proc() {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.printfln("Error reading file: %v", err)
		return
	}
	defer delete(data)

	fields := strings.fields(string(data))
	defer delete(fields)

	ops := make([dynamic]Op, 0 , len(fields))
	defer delete(ops)

	for field in fields {
		op := strings.trim(field, "[]")

		switch {
			case op == "oct" :
				append(&ops, Op{kind = .Oct})
			case op == "bksp":
				append(&ops, Op{kind = .Bksp})
			case strings.contains(op, "*"):
				n, _ := strconv.parse_int(op[1:])
				append(&ops, Op{kind = .Mul, a = n})
			case strings.contains(op, "/"):
				n, _ := strconv.parse_int(op[1:])
				append(&ops, Op{kind = .Div, a = n})
			case strings.contains(op, "->"):
				parts := strings.split(op,"->")
				a, _ := strconv.parse_int(parts[0])
				b, _ := strconv.parse_int(parts[1])
				append(&ops, Op{kind = .Replace, a = a, b = b})
			case:
				append(&ops, Op{kind = .Append, a = int(op[0] - '0')})
		}

	}

	answer := make(map[int]struct{})
	defer delete(answer)

	frontier := make(map[int]struct{})
	frontier[0] = {}

	for _ in 0..<3 {
		next := make(map[int]struct{})
		for v in frontier {
			for op in ops {
			nv := apply(op, v)
			answer[nv] = {}
			next[nv] = {}
			}
		}
		delete(frontier)
		frontier = next
		free_all(context.temp_allocator)
	}
	total: int
	for v in answer {
		total += v
	}
	fmt.printfln("Sum: %d", total)

	CAP :: 9999

	seen := make(map[int]struct{})
	defer delete(seen)
	seen[0] = {}

	queue := make([dynamic]int)
	defer delete(queue)
	append(&queue, 0)

	for i := 0; i < len(queue); i += 1 {
		v := queue[i]
		for op in ops {
			nv := apply(op, v)
			if nv > CAP do continue
			if _, ok := seen[nv]; ok do continue
			seen[nv] = {}
			append(&queue, nv)
		}
	}

	total = 0
	for v in seen {
		total += v
	}
	fmt.printfln("Sum: %d", total)
}

apply :: proc(op: Op, v: int) -> int {
	switch op.kind {
		case .Append:
			return v * 10 + op.a
		case .Mul:
			return v * op.a
		case .Div:
			if op.a == 0 do return v
			return v / op.a
		case .Bksp:
			return v / 10
		case .Oct:
			s := fmt.tprintf("%o", v)
			n, _ := strconv.parse_int(s)
			return n
		case .Replace:
			s := fmt.tprintf("%d", v)
			old := fmt.tprintf("%d", op.a)
			new := fmt.tprintf("%d", op.b)
			output, _ := strings.replace_all(s, old, new, context.temp_allocator)
			val, _:= strconv.parse_int(output)
			return val
	}
	unreachable()
}
