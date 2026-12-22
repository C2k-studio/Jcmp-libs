# Lesson: ask the graphics chip its name

1. `#import <vulkan>`; build with `jexcmp -dyn`.
2. `Vk vk = Vk::open(); if !vk.ok { jout << vk.log; return; }`.
3. `jout << vk.device_name << " " << vk.api_text();`
4. `vk.close();`
