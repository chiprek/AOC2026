package main

import "core:fmt"
import "core:os"
import "core:strings"

Vec2i :: [2]int

main :: proc() {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read input.txt")
		return
	}
	defer delete(data)

	points := make([dynamic]Vec2i)
	defer delete(points)

	grid := make([dynamic]string)
	defer delete(grid)

	it := string(data)
	y := 0
	for line in strings.split_lines_iterator(&it) {
		if len(line) == 0 do continue
		append(&grid, line)

		for ch, x in line {
			if ch == '#' {
				append(&points, Vec2i{x, y})
			}
		}
		y += 1
	}

	height := len(grid)
	width := len(grid[0])

	has_hash :: proc(grid: []string, width, height: int, p: Vec2i) -> bool {

		if p.x < 0 || p.x >= width || p.y < 0 || p.y >= height {

			return false
		}
		return grid[p.y][p.x] == '#'
	}

	matches := 0
	for p1, i in points {
		for p2, j in points {
			if i == j do continue
			d := p2 - p1
			if d.x != 0 && d.y != 0 do continue // skip diagonal 
			perp := Vec2i{-d.y, d.x}

			p3 := p2 + perp
			p4 := p1 + perp

			if has_hash(grid[:], width, height, p3) && has_hash(grid[:], width, height, p4) {
				matches += 1
			}
		}
	}

	total_squares := matches / 4
	fmt.printfln("Total Squares: %d", total_squares)

}
