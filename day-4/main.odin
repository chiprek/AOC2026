package main

import "core:strings"
import "core:fmt"
import "core:os"

Instruction_Colors ::enum {
	Red,
	Orange,
	Yellow,
	Green,
	Blue,
	Violet,

}

main :: proc() {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintfln("Failed to read file: %v", err)
	}
	defer delete(data)

}
