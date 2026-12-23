# 6.15 Pictures: PNG and JPEG

For: someone new to the language. Subject: Data formats. Assumes: lesson 55.
Next: the page of each library (`docs/NAME.md`), the headers of the libraries, and `docs/LIBRARY-STYLE.md`

## Teach

1. Look at the two files `tiny.png` (4 by 2 dots, made by Python's Pillow) and `tiny.jpg` (16 by 8, one red colour).
2. Save the program as `images.jex` and run it with both names: `./prog tiny.png tiny.jpg`.
3. A decoded picture has `w`, `h` and `px`: four bytes for each dot in the order red, green, blue, alpha, row by row.
4. Say why the PNG pixels come back exactly and the JPEG colour only nearly.

**Exercise:** Make your own 3 by 3 PNG with Pillow and print its middle dot.

## Read

A picture is a grid of dots, and a file keeps it in some format. PNG keeps every dot exactly (lossless: the compression, DEFLATE, can be undone completely), so the pixels that come back are the pixels that were written. JPEG keeps a picture that looks the same to the eye but is not the same: it throws small differences away to make the file smaller (lossy), so a red of (200, 30, 30) may come back as (199, 31, 30): compare with a margin, never with `==`. `<png>` and `<jpeg>` read the files (both need `<deflate>` for the same compression) and give the same `Image`; the alpha byte is how much the dot hides what is behind it (255 is solid, 128 is half see-through). A bad file gives `ok` false, never a crash. The decoder of JPEG keeps its state in globals: decode one picture at a time. These libraries read pictures only; writing them is not done.

## Show

```jex
#import <stdlib>
#import <deflate>
#import <png>
#import <jpeg>

void main() {
    String[] a = Env::args();
    bool ok = false;
    Image p = Png::decode(Fs::read_bytes(a[1]).unwrap(), @ok);
    jout << ok << " " << p.w << "x" << p.h << "\n";
    for y in 0..p.h {
        String line = "";
        for x in 0..p.w {
            i64 at = (y * p.w + x) * 4;
            line = line + stg(p.px[at] & 255) + "," + stg(p.px[at + 1] & 255) + "," + stg(p.px[at + 2] & 255) + "," + stg(p.px[at + 3] & 255) + " ";
        }
        jout << line << "\n";
    }
    Image j = Jpeg::decode(Fs::read_bytes(a[2]).unwrap(), @ok);
    i64 r = j.px[0] & 255;
    i64 g = j.px[1] & 255;
    i64 b = j.px[2] & 255;
    bool red = r > 190 && r < 210 && g > 20 && g < 40 && b > 20 && b < 40;
    jout << ok << " " << j.w << "x" << j.h << " " << red << "\n";
}
```

Run it: `jexcmp 56-images.jex -o prog && ./prog tiny.png tiny.jpg`. The output is:

```text
true 4x2
255,0,0,255 0,255,0,255 0,0,255,255 255,255,255,128 
0,0,0,255 10,20,30,255 200,100,50,255 1,2,3,4 
true 16x8 true
```

The PNG is 4 by 2: the first row is red, green, blue and a white dot that is half see-through (alpha 128); the second row has black, (10, 20, 30), (200, 100, 50) and a dot (1, 2, 3, 4): these are the numbers that Pillow wrote, and they come back exactly. The JPEG is 16 by 8 and its first dot is near (200, 30, 30): `true`.
