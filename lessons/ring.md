# Lesson: keep the last N things

1. `Ring<String> log = Ring<String>::make(100);`
2. `log.push(line)` each time.
3. Walk from `log.at(0)` (the oldest) to `log.newest()`.
