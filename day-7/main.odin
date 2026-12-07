package main

import "core:os"
import "core:fmt"
import "core:strings"

main :: proc(){
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintfln("Failed to read file: %v", err)
		return
	}
	defer delete(data)

	fields := strings.fields(string(data))
	defer delete(fields)

	for field in fields {
		fmt.println(field)
	}
}
