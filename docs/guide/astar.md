**The shortest way around walls**

```
i64[] way = Astar::path(blocked, w, h, startx, starty, goalx, goaly);   // places y * w + x; empty when there is no way
```
`blocked` has `w * h` numbers (0 free, anything else a wall). The walk is 4 directions. For a villager that walks to the well.
