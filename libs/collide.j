// collide 0.1.0 -- do two shapes touch: boxes, circles, points, segments and rays, for games.   #import <collide>   (license: MPL-2.0)
//   using Collide;   // the short form: then write the calls without Collide::   (the full form Collide::name(...) always works)
//   Collide::rect_rect(ax, ay, aw, ah, bx, by, bw, bh)         // boxes (x, y = the top left corner, w, h > 0): true when they share an area; boxes that only touch do not
//   Collide::circle_circle(ax, ay, ar, bx, by, br)             // circles (the middle and the radius): true when they share an area
//   Collide::circle_rect(cx, cy, r, rx, ry, rw, rh)            // a circle and a box
//   Collide::point_rect(px, py, rx, ry, rw, rh)   Collide::point_circle(px, py, cx, cy, r)         // a point is inside when it is on the left / top edge or inside; not on the right / bottom edge
//   Collide::segment_rect(x0, y0, x1, y1, rx, ry, rw, rh)      // a line from (x0, y0) to (x1, y1) touches the box (also when it only crosses a corner, or lies inside)
//   Collide::segments(ax0, ay0, ax1, ay1, bx0, by0, bx1, by1)  // two segments cross or touch
//   double t = Collide::ray_rect(ox, oy, dx, dy, rx, ry, rw, rh);   // a ray from (ox, oy) in the direction (dx, dy): the distance t (in lengths of (dx, dy)) where it enters the box, or -1.0 when it misses
// All numbers are double. The y axis may point up or down: nothing here depends on it. A box with w or h of 0 or less is empty: it touches nothing. Cost: a few multiplications each.
#import <stdlib>

struct Collide {
    static bool rect_rect(double ax, double ay, double aw, double ah, double bx, double by, double bw, double bh) {
        if aw <= 0.0 || ah <= 0.0 || bw <= 0.0 || bh <= 0.0 { return false; }
        return ax < bx + bw && bx < ax + aw && ay < by + bh && by < ay + ah;
    }

    static bool circle_circle(double ax, double ay, double ar, double bx, double by, double br) {
        if ar <= 0.0 || br <= 0.0 { return false; }
        double dx = ax - bx;
        double dy = ay - by;
        double s = ar + br;
        return dx * dx + dy * dy < s * s;
    }

    static bool circle_rect(double cx, double cy, double r, double rx, double ry, double rw, double rh) {
        if r <= 0.0 || rw <= 0.0 || rh <= 0.0 { return false; }
        double nx = cx;
        if nx < rx { nx = rx; }
        if nx > rx + rw { nx = rx + rw; }
        double ny = cy;
        if ny < ry { ny = ry; }
        if ny > ry + rh { ny = ry + rh; }
        double dx = cx - nx;
        double dy = cy - ny;
        return dx * dx + dy * dy < r * r;
    }

    static bool point_rect(double px, double py, double rx, double ry, double rw, double rh) {
        return px >= rx && px < rx + rw && py >= ry && py < ry + rh;
    }

    static bool point_circle(double px, double py, double cx, double cy, double r) {
        double dx = px - cx;
        double dy = py - cy;
        return dx * dx + dy * dy < r * r;
    }

    // which side of the line (ax, ay) -> (bx, by) the point (px, py) is on: positive left, negative right, 0 on it
    static double side(double ax, double ay, double bx, double by, double px, double py) {
        return (bx - ax) * (py - ay) - (by - ay) * (px - ax);
    }

    static bool on_segment(double ax, double ay, double bx, double by, double px, double py) {
        double lo = ax;
        double hi = bx;
        if lo > hi { lo = bx; hi = ax; }
        double lo2 = ay;
        double hi2 = by;
        if lo2 > hi2 { lo2 = by; hi2 = ay; }
        return px >= lo && px <= hi && py >= lo2 && py <= hi2;
    }

    static bool segments(double ax0, double ay0, double ax1, double ay1, double bx0, double by0, double bx1, double by1) {
        double d1 = Collide::side(bx0, by0, bx1, by1, ax0, ay0);
        double d2 = Collide::side(bx0, by0, bx1, by1, ax1, ay1);
        double d3 = Collide::side(ax0, ay0, ax1, ay1, bx0, by0);
        double d4 = Collide::side(ax0, ay0, ax1, ay1, bx1, by1);
        if ((d1 > 0.0 && d2 < 0.0) || (d1 < 0.0 && d2 > 0.0)) && ((d3 > 0.0 && d4 < 0.0) || (d3 < 0.0 && d4 > 0.0)) { return true; }
        if d1 == 0.0 && Collide::on_segment(bx0, by0, bx1, by1, ax0, ay0) { return true; }
        if d2 == 0.0 && Collide::on_segment(bx0, by0, bx1, by1, ax1, ay1) { return true; }
        if d3 == 0.0 && Collide::on_segment(ax0, ay0, ax1, ay1, bx0, by0) { return true; }
        if d4 == 0.0 && Collide::on_segment(ax0, ay0, ax1, ay1, bx1, by1) { return true; }
        return false;
    }

    // the box is closed here: a segment that only touches its border counts
    static bool segment_rect(double x0, double y0, double x1, double y1, double rx, double ry, double rw, double rh) {
        if rw <= 0.0 || rh <= 0.0 { return false; }
        if x0 >= rx && x0 <= rx + rw && y0 >= ry && y0 <= ry + rh { return true; }
        if x1 >= rx && x1 <= rx + rw && y1 >= ry && y1 <= ry + rh { return true; }
        if Collide::segments(x0, y0, x1, y1, rx, ry, rx + rw, ry) { return true; }
        if Collide::segments(x0, y0, x1, y1, rx + rw, ry, rx + rw, ry + rh) { return true; }
        if Collide::segments(x0, y0, x1, y1, rx + rw, ry + rh, rx, ry + rh) { return true; }
        return Collide::segments(x0, y0, x1, y1, rx, ry + rh, rx, ry);
    }

    // the slab method: the ray enters the box at t (0 when it starts inside); -1.0 when it misses or the box is behind it
    static double ray_rect(double ox, double oy, double dx, double dy, double rx, double ry, double rw, double rh) {
        if rw <= 0.0 || rh <= 0.0 { return 0.0 - 1.0; }
        if dx == 0.0 && dy == 0.0 { return 0.0 - 1.0; }
        double tmin = 0.0;
        double tmax = 1.0e300;
        if dx == 0.0 {
            if ox < rx || ox > rx + rw { return 0.0 - 1.0; }
        } else {
            double t1 = (rx - ox) / dx;
            double t2 = (rx + rw - ox) / dx;
            if t1 > t2 { double t = t1; t1 = t2; t2 = t; }
            if t1 > tmin { tmin = t1; }
            if t2 < tmax { tmax = t2; }
        }
        if dy == 0.0 {
            if oy < ry || oy > ry + rh { return 0.0 - 1.0; }
        } else {
            double t1 = (ry - oy) / dy;
            double t2 = (ry + rh - oy) / dy;
            if t1 > t2 { double t = t1; t1 = t2; t2 = t; }
            if t1 > tmin { tmin = t1; }
            if t2 < tmax { tmax = t2; }
        }
        if tmin > tmax { return 0.0 - 1.0; }
        return tmin;
    }
}
