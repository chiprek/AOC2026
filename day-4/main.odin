package main

import "core:unicode/utf8"
import "core:strconv"
import "core:strings"
import "core:fmt"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintfln("Failed to read file: %v", err)
		return
	}
	defer delete(data)

	instructions := 0
	barcodes := strings.fields(string(data))
	defer delete(barcodes)

	for barcode in barcodes {
		for l in 1..=len(barcode) {
			if can_create_word(barcode[:l], barcode, context.temp_allocator) {
				instructions = l
				break
			}
		}
		free_all(context.temp_allocator)
	}

	fmt.printfln("total instructions: %d", instructions)

	instructions = 0
	fullbarcode := strings.join(barcodes,"")
	defer delete(fullbarcode)
	for l in 1..=len(fullbarcode) {
		defer free_all(context.temp_allocator)
		if can_create_word_fast(fullbarcode, l){
			instructions = l
			break
		}
	}
	fmt.printfln("Full barcode instructions: %d", instructions)
}

can_create_word :: proc(substr, word: string, allocator := context.allocator) -> bool {
	sub_length := len(substr)
	if sub_length == 0 {
		return len(word) == 0
	}

	sub := make([]u8, sub_length, allocator)
	copy(sub, substr)

	for i in 0..<len(word) {
		idx := i % sub_length
		if sub[idx] != word[i] && sub[idx] == '?' {
			sub[idx] = word[i]
		} else if sub[idx] != word[i] && word[i] != '?' {
			return false
		}
	}

	return true
}

can_create_word_fast :: proc(word: string, l: int) -> bool {
	for offset in 0..<l {
		expected: u8 = '?'
		for i := offset; i < len(word); i += l {
			c := word[i]
			if c == '?' {
				continue
			}
			if expected == '?' {
				expected = c
			} else if expected != c {
				return false
			}
		}
	}
	return true
}
