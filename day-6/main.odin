package main

import "core:strconv"
import "core:fmt"
import "core:strings"
import "core:os"

MAX :: 2026

main :: proc() {

	adj := make([][dynamic]int, MAX + 1)
	defer {
		for i in 0..<len(adj) {delete(adj[i])}
		delete(adj)
	}

	parent := make([]int, MAX + 1)
	defer delete(parent)

	dist := make([]int, MAX + 1)
	defer delete(dist)

	data, err := os.read_entire_file("./input.txt", context.allocator)
	if err != nil {
		fmt.eprintfln("Failed to read file: %v", err)
		return
	}
	defer delete(data)

	fields := strings.fields(string(data))
	defer delete(fields)

	for field in fields{
		parts := strings.split(field, "-")
		if len(parts) != 2 {
			delete(parts)
			continue
		}

		left, ok := strconv.parse_int(parts[0])
		if !ok {
		delete(parts)
		 continue
		}

		neighbors := strings.split(parts[1], ",")
		for neighbor in neighbors {
			r, ok := strconv.parse_int(neighbor)
			if !ok {
				continue
			}
			append(&adj[left], r)
			append(&adj[r], left)
		}
		delete(neighbors)
		delete(parts)
	}

	best_id := -1
	best_ecc := 1 << 30

	for s in 1..=MAX {
		if len(adj[s]) == 0 {continue}
		bfs(adj, s, parent, dist)
		ecc := 0
		for v in 1..=MAX {
			if dist[v] > ecc { ecc = dist[v] }
		}
		if ecc < best_ecc {
			best_ecc = ecc
			best_id = s
		}
	}

	fmt.printfln("Middle light: %d", best_id)

	corners: [dynamic]int
	defer delete(corners)
	node_count := 0
	for id in 1..=MAX {
		if len(adj[id]) == 0 { continue }
		node_count += 1
		if len(adj[id]) == 2 { append(&corners, id) }
	}
	fmt.println("nodes:", node_count, "corners:", corners)

	dA := make([]int, MAX + 1); defer delete(dA)
	dC := make([]int, MAX + 1); defer delete(dC)

	A := corners[0]
	bfs(adj, A, parent, dA)

	B := -1; best := -1
	for id in 1..=MAX { if dA[id] > best { best = dA[id]; B = id } }
	Nm1 := best / 2
	N := Nm1 + 1
	fmt.println("A:", A, "B(opposite):", B, "N:", N, "(nodes should be", N*N, ")")

	C := -1
	for c in corners { if c != A && c != B { C = c; break } }
	bfs(adj, C, parent, dC)
	fmt.println("C(adjacent corner):", C)

	px := make([]int, MAX + 1); defer delete(px)
	py := make([]int, MAX + 1); defer delete(py)
	for id in 1..=MAX {
		if len(adj[id]) == 0 { continue }
		p := (dA[id] - dC[id] + Nm1) / 2
		px[id] = p
		py[id] = dA[id] - p
	}

	tmp := make([]int, MAX + 1); defer delete(tmp)
	bfs(adj, 1, parent, tmp)
	fmt.println("d(1,2)=", tmp[2], "(expect 47)  d(1,3)=", tmp[3], "(expect 14)")
	bfs(adj, 2, parent, tmp)
	fmt.println("d(2,3)=", tmp[3], "(expect 51)")

	targets := [3][2]int{{47, 30}, {29, 59}, {56, 35}}
	ids := [3]int{1, 2, 3}

	for mode in 0..<8 {
		v1x, v1y := transform(mode, px[1], py[1])
		tx := targets[0][0] - v1x
		ty := targets[0][1] - v1y

		ok := true
		for k in 1..<3 {
			vx, vy := transform(mode, px[ids[k]], py[ids[k]])
			if vx + tx != targets[k][0] || vy + ty != targets[k][1] { ok = false; break }
		}
		if ok {
			ax, ay := transform(mode, px[2026], py[2026])
			fmt.println("MATCH mode", mode, "-> light 2026 at (", ax + tx, ",", ay + ty, ")")
		}
	}
}

bfs :: proc(adj: [][dynamic]int, start: int, parent, dist: []int){
	for i in 0..<len(dist) {
		dist[i] = -1
		parent[i] = -1
	}
	q: [dynamic]int
	defer delete(q)
	append(&q, start)
	dist[start] = 0
	head := 0
	for head < len(q) {
		v := q[head]
		head += 1
		for u in adj[v] {
			if dist[u] == -1 {
				dist[u] = dist[v] +1
				parent[u] = v
				append(&q, u)
			}
		}
	}
}

transform :: proc(mode: int, p, q: int) -> (int, int) {
	switch mode {
	case 0: return  p,  q
	case 1: return  p, -q
	case 2: return -p,  q
	case 3: return -p, -q
	case 4: return  q,  p
	case 5: return  q, -p
	case 6: return -q,  p
	case 7: return -q, -p
	}
	return p, q
}
