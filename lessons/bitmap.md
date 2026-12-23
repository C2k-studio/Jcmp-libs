# Lesson: hand out page frames

1. `Bitmap frames = Bitmap::make(total_frames);`
2. Mark what is in use: `frames.set_range(0, kernel_frames);`
3. `i64 f = frames.alloc(1, 1);` for one frame; `alloc(4, 4)` for an aligned DMA buffer.
4. `frames.free_run(f, n);` to give back.
