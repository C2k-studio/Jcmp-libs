// astar 0.1.0 -- the shortest way on a grid of tiles (A*): for characters that walk around walls.   #import <astar>   (license: MPL-2.0)
//   i64[] blocked = ...;                        // w * h numbers: 0 = free, anything else = a wall (the tile at x,y is at y * w + x)
//   i64[] way = Astar::path(blocked, w, h, sx, sy, gx, gy);   // the places y * w + x from start to goal; empty when there is no way
//   i64 steps = way.len - 1;                    // the walk is 4 directions (no diagonals); the start and the goal are in the way
#import <stdlib>

struct Astar {
    static i64 iabs(i64 a) { if a < 0 { return 0 - a; } return a; }

    static i64[] path(i64[] blocked, i64 w, i64 h, i64 sx, i64 sy, i64 gx, i64 gy) {
        i64[] result = arr(16);
        if sx < 0 || sy < 0 || sx >= w || sy >= h || gx < 0 || gy < 0 || gx >= w || gy >= h { return result; }
        i64 n = w * h;
        if blocked[gy * w + gx] != 0 || blocked[sy * w + sx] != 0 { return result; }
        i64[] cost = arr(n);                // the steps from the start (-1: not reached yet)
        i64[] from = arr(n);
        i64[] state = arr(n);               // 0 unseen, 1 waiting in the open list, 2 done
        for i in 0..n { cost.push(0 - 1); from.push(0 - 1); state.push(0); }
        i64[] open = arr(64);               // the places that wait; the one with the smallest cost + guess is taken (a plain scan: fine for maps up to a few hundred tiles across)
        i64 start = sy * w + sx;
        i64 goal = gy * w + gx;
        cost[start] = 0;
        state[start] = 1;
        open.push(start);
        i64[] dx = arr(4); dx.push(1); dx.push(0 - 1); dx.push(0); dx.push(0);
        i64[] dy = arr(4); dy.push(0); dy.push(0); dy.push(1); dy.push(0 - 1);
        bool found = false;
        while open.len > 0 {
            i64 bi = 0;
            i64 bf = 1 << 40;
            for i in 0..open.len {
                i64 p = open[i];
                i64 f = cost[p] + Astar::iabs(p % w - gx) + Astar::iabs(p / w - gy);
                if f < bf { bf = f; bi = i; }
            }
            i64 cur = open[bi];
            open[bi] = open[open.len - 1];
            open.pop();
            state[cur] = 2;
            if cur == goal { found = true; break; }
            for d in 0..4 {
                i64 nx = cur % w + dx[d];
                i64 ny = cur / w + dy[d];
                if nx < 0 || ny < 0 || nx >= w || ny >= h { continue; }
                i64 np = ny * w + nx;
                if blocked[np] != 0 || state[np] == 2 { continue; }
                i64 c = cost[cur] + 1;
                if state[np] == 0 || c < cost[np] {
                    cost[np] = c;
                    from[np] = cur;
                    if state[np] == 0 { state[np] = 1; open.push(np); }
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
