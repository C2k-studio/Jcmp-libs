# Lesson: look inside a model file

1. `#import <gguf>`; `switch Gguf::open("model.gguf") { Result::Ok(f): {...} Result::Err(e): { jout << e.message; } }`.
2. What it is: `f.meta("general.architecture")`, `f.meta_int("llama.block_count", 0)`.
3. The tensors: `for i in 0..f.tensor_count() { jout << f.name(i) << " " << f.shape_text(i) << " " << f.type_name(i) << "\n"; }`.
4. Read one: `bool ok; Tensor32 w = f.load("token_embd.weight", @ok);` (a type that is not read gives `ok = false`).
5. For a big quantised matrix keep it as int8: `QMat m = f.load_mat(name, @ok);` (a quarter of the memory).
