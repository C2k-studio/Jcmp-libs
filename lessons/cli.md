# Lesson: windows in a terminal

1. `#import <cli>`; one box: `jout << Cli::window("Status", "all good", 30, "round");`.
2. Two boxes side by side: `Cli::beside(a, b, 2)`.
3. Overlapping windows with colour: `CliScreen sc = CliScreen::make(60, 12); sc.look("round", "36"); sc.window(0, 0, 30, 8, "Files", "a.txt");` then `jout << sc.render();` and `sc.free();`.
