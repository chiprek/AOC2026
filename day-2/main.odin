package main
import "core:fmt"
import "core:os"
import "core:strings"
import "core:unicode/utf8"

PathColor :: enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,
}

main :: proc() {
	total_moves : int
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read input.txt")
		return
	}
	defer delete(data)

	cleanned := strings.trim_space(string(data))

	operationRunes := utf8.string_to_runes(cleanned)
	defer delete(operationRunes)
	n := len(PathColor)
	current := PathColor.Red
	for r in operationRunes {
		target, ok := rune_to_color(r)
		if ok {
			moves := (int(target) - int(current) + n) % n
			if moves == 0 {
				moves = n
			}
			total_moves += moves
			current = target
		}

	}
	fmt.printfln("Total moves original: %d", total_moves)

	counts: [PathColor]int
	for r in operationRunes {
		if c, ok := rune_to_color(r); ok {
			counts[c] += 1
		}
	}

	fmt.printfln("counts: %d",counts)

	order := [?]PathColor{.Red, .Violet, .Blue, .Green, .Yellow, .Orange}

	current = PathColor.Red
	total_optimized_moves: int
	n = len(PathColor)

	for target in order {
		count := counts[target]
		if count == 0 do continue

		first_move := (int(target) - int(current) + n) % n
		if first_move == 0 do first_move = n

		total_optimized_moves += first_move + (count - 1) * n

		current = target
	}

	fmt.printfln("Optimized Moves: %d", total_optimized_moves)
}

rune_to_color :: proc(r: rune) -> (c: PathColor, ok: bool) {
	switch r{
	case 'r': return .Red, true
	case 'o': return .Orange, true
	case 'y': return .Yellow, true
	case 'g': return .Green, true
	case 'b': return .Blue, true
	case 'v': return .Violet, true
	}
	return .Red, false
}
