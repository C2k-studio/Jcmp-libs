# Lesson: logs you can search

1. `Logger log = Logger::make("myapp");`
2. `log.field("version", "1.2");` then `log.info("started");`
3. To a file that does not grow for ever: `log.to_file("app.log", 1000000, 3);`
4. For a machine to read: `log.json(true);`
5. `log.free();`
