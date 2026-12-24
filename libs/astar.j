// astar 0.2.1 -- the shortest way on a grid of tiles (A*): for characters that walk around walls.   #import <astar>   (license: MPL-2.0)
//   using Astar;   // the short form: then write the calls without Astar::   (the full form Astar::name(...) always works)
//   i64[] blocked = ...;                        // w * h numbers: 0 = free, anything else = a wall (the tile at x,y is at y * w + x)
//   i64[] way = Astar::path(blocked, w, h, sx, sy, gx, gy);   // the places y * w + x from start to goal; empty when there is no way
//   i64 steps = way.len - 1;                    // the walk is 4 directions (no diagonals); the start and the goal are in the way
#import <stdlib>

struct Astar {
    static i64 iabs(i64 a) { if a < 0 { return 0 - a; } return a; }

    static void put(i64[] heap, i64 key) {
        heap.push(key);
        i64 i = heap.len - 1;
        while i > 0 {
            i64 up = (i - 1) / 2;
            if heap[up] <= key { break; }
            heap[i] = heap[up];
            i = up;
        }
        heap[i] = key;
    }
    static i64 take(i64[] heap) {
        i64 top = heap[0];
        i64 last = heap[heap.len - 1];
        heap.pop();
        i64 len = heap.len;
        if len == 0 { return top; }
        i64 i = 0;
        while true {
            i64 k = i * 2 + 1;
            if k >= len { break; }
            if k + 1 < len && heap[k + 1] < heap[k] { k += 1; }
            if heap[k] >= last { break; }
            heap[i] = heap[k];
            i = k;
        }
        heap[i] = last;
        return top;
    }

    static i64[] path(i64[] blocked, i64 w, i64 h, i64 sx, i64 sy, i64 gx, i64 gy) {
        i64[] result = arr(16);
        if sx < 0 || sy < 0 || sx >= w || sy >= h || gx < 0 || gy < 0 || gx >= w || gy >= h { return result; }
        i64 n = w * h;
        if blocked[gy * w + gx] != 0 || blocked[sy * w + sx] != 0 { return result; }
        i64[] cost = arr(n);                // the steps from the start (-1: not reached yet)
        i64[] from = arr(n);
        i64[] state = arr(n);               // 2: done
        for i = 0 < n; i++ { cost.push(0 - 1); from.push(0 - 1); state.push(0); }
        // the places that wait are in a binary heap: key = (cost + guess) * n + place, so the smallest key is the best place; a place may be
        // in the heap more than once (an old, worse entry is passed over when it comes out)
        i64[] heap = arr(64);
        i64 start = sy * w + sx;
        i64 goal = gy * w + gx;
        cost[start] = 0;
        Astar::put(heap, (Astar::iabs(sx - gx) + Astar::iabs(sy - gy)) * n + start);
        bool found = false;
        while heap.len > 0 {
            i64 cur = Astar::take(heap) % n;
            if state[cur] == 2 { continue; }
            state[cur] = 2;
            if cur == goal { found = true; break; }
            i64 cx = cur % w;
            i64 cy = cur / w;
            for d = 0 < 4; d++ {
                i64 nx = cx;
                i64 ny = cy;
                if d == 0 { nx += 1; }
                else if d == 1 { nx -= 1; }
                else if d == 2 { ny += 1; }
                else { ny -= 1; }
                if nx < 0 || ny < 0 || nx >= w || ny >= h { continue; }
                i64 np = ny * w + nx;
                if blocked[np] != 0 || state[np] == 2 { continue; }
                i64 c = cost[cur] + 1;
                if cost[np] < 0 || c < cost[np] {
                    cost[np] = c;
                    from[np] = cur;
                    Astar::put(heap, (c + Astar::iabs(nx - gx) + Astar::iabs(ny - gy)) * n + np);
                }
            }
        }
        if !found { return result; }
        i64[] back = arr(16);
        i64 at = goal;
        while at >= 0 { back.push(at); at = from[at]; }
        i64 k = back.len - 1;
        while k >= 0 { result.push(back[k]); k -= 1; }
        return result;
    }
}
