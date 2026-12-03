package main
import "core:fmt"
import "core:slice"
import "core:os"
import "core:strconv"
import "core:strings"

Entry :: struct {
	key: int,
	count: int,
}

main :: proc() {
	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read input.txt")
		return
	}
	defer delete(data)

	nums: [dynamic]int
	defer delete(nums)

	tokens := strings.fields(string(data))
	defer delete(tokens)

	for token in tokens {
		val, parse_ok := strconv.parse_int(token)
		if !parse_ok {
			fmt.eprintf("Skipping invalid number: %d\n", token)
            continue
		}
		append(&nums, val)
	}

	if len(nums) == 0 {
		fmt.println("No valid numbers found.")
        return
	}

	counts := make(map[int]int)
	defer delete(counts)


	for n in nums {
		counts[n] += 1
	}

	entries := make([dynamic]Entry, 0, len(counts))
	defer delete(entries)

	for key, count in counts {
		append(&entries, Entry{key = key, count = count})
	}

	slice.sort_by(entries[:], proc(a, b: Entry) -> bool {
		if a.count != b.count {
			return a.count > b.count
		}
		return a.key <  b.key
	})

	for e in entries {
		fmt.printfln("%d: %d", e.key, e.count)
	}

	fmt.println(entries[0].key, entries[1].key, entries[2].count)
	fmt.println("Sum = ",entries[0].key * entries[1].key * entries[2].key)
}
