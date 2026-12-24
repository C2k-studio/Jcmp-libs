// camera 0.1.0 -- the camera of the phone for a program: ask for the permission, take a picture as dots, and give it to <vision>.   #import <camera>   (needs <exapi>, <vision>; license: MPL-2.0)
//   using Camera;   // the short form: then write the calls without Camera::   (the full form Camera::name(...) always works)
//   if !Camera::allowed() { if !Camera::ask() { jout << "the camera is not allowed\n"; return 1; } }      // the app shows its question once
//   Frame f = Camera::grab("back", 320, 240)?;          // "back" or "front"; the size in dots (at most 1920 x 1080): a picture of f.w x f.h dots, 4 bytes a dot (red green blue alpha)
//   Gray g = f.grey();                                  // for <vision>:  Rects faces = cascade.detect(@g, 1.2, 3, 24);
//   String where = Camera::list();                      // "back 640x480" and "front 640x480", one a line
// WHAT THE APP MUST DO. A program cannot reach the camera by itself (Android gives it only to an app with the permission), so this library asks the app cmf, in the way of <exapi>:
//   camera permission                 answers 0 granted (the person said yes before) or 1 denied
//   camera request                    shows the question of Android to the person and answers 0 granted or 1 denied
//   camera list                       answers 0 and the lines  back WxH  and  front WxH
//   camera frame FACING W H           takes a picture (FACING back or front; the app makes it W x H, as near as the camera can), writes its dots to a file as W * H * 4 bytes
//                                     (red green blue alpha, row by row from the top, a front camera NOT mirrored) in the cache folder of the app, and answers 0 and the text  PATH W H
//   (an answer that starts with 1 is a refusal; its text says why). A file is kept until the next frame is asked for: read it at once.
// This library, the protocol and the fake app of the tests are in place; the app cmf must still learn the word `camera` (it does not know it yet). Outside cmf every call says so.
#import <stdlib>
#import <exapi>
#import <vision>

struct Frame {
    i64 w;
    i64 h;
    String px;                       // w * h * 4 bytes

    void free(self) { self.px.free(); }
    // the picture as grey dots for <vision>
    Gray grey(self) { return Gray::from_rgba(self.px, self.w, self.h); }
    // the dot (x, y): red, green, blue, alpha packed as 0xAARRGGBB; 0 outside the picture
    i64 dot(self, i64 x, i64 y) {
        if x < 0 || y < 0 || x >= self.w || y >= self.h { return 0; }
        i64 o = (y * self.w + x) * 4;
        return ((self.px[o + 3] & 255) << 24) | ((self.px[o] & 255) << 16) | ((self.px[o + 1] & 255) << 8) | (self.px[o + 2] & 255);
    }
    // the left and the right swapped (a front camera is seen as in a mirror)
    Frame mirror(self) {
        Frame r;
        r.w = self.w;
        r.h = self.h;
        r.px = "";
        for y = 0 < self.h; y++ {
            for x = 0 < self.w; x++ {
                i64 o = (y * self.w + (self.w - 1 - x)) * 4;
                r.px.push(self.px[o]); r.px.push(self.px[o + 1]); r.px.push(self.px[o + 2]); r.px.push(self.px[o + 3]);
            }
        }
        return r;
    }
}

struct Camera {
    // is the camera allowed now (the person said yes before)?
    static bool allowed() {
        ExResult r = Ex::ask2("camera", "permission");
        return r.ok;
    }

    // asks the person (the app shows the question of Android); true when the answer is yes
    static bool ask() {
        ExResult r = Ex::ask2("camera", "request");
        return r.ok;
    }

    // the cameras: one line each, "back 640x480"; "" when the app does not say
    static String list() {
        ExResult r = Ex::ask2("camera", "list");
        if !r.ok { return ""; }
        return r.text + "";
    }

    // the answer of `camera frame`: the path, the width and the height; ok is false and why says it when the text is not "PATH W H" or the numbers are not from 1 to 1920 x 1080
    static String parse_answer(String text, i64^ w, i64^ h, bool^ ok) {
        ok[0] = false;
        w[0] = 0;
        h[0] = 0;
        String t = text.trim();
        i64 b = t.len;
        i64 sp2 = 0 - 1;
        i64 sp1 = 0 - 1;
        i64 k = t.len - 1;
        while k >= 0 {
            if t[k] == ' ' { if sp2 < 0 { sp2 = k; } else { sp1 = k; break; } }
            k -= 1;
        }
        if sp1 < 1 { return "the answer of the app is not  PATH W H : " + t; }
        String path = t.slice(0, sp1);
        String ws = t.slice(sp1 + 1, sp2);
        String hs = t.slice(sp2 + 1, b);
        for i = 0 < ws.len; i++ { if ws[i] < '0' || ws[i] > '9' { return "the width is not a number: " + ws; } }
        for i = 0 < hs.len; i++ { if hs[i] < '0' || hs[i] > '9' { return "the height is not a number: " + hs; } }
        if ws.len == 0 || hs.len == 0 || ws.len > 5 || hs.len > 5 { return "the size is not a number: " + ws + " " + hs; }
        i64 nw = ws.to_int();
        i64 nh = hs.to_int();
        if nw < 1 || nh < 1 || nw > 1920 || nh > 1080 { return "the size " + ws + " x " + hs + " is outside 1 x 1 .. 1920 x 1080"; }
        w[0] = nw;
        h[0] = nh;
        ok[0] = true;
        return path;
    }

    // takes a picture: facing "back" or "front"; w and h from 1 to 1920 x 1080. The Result has the Frame, or the reason in the Error.
    static Result<Frame, Error> grab(String facing, i64 w, i64 h) {
        if facing != "back" && facing != "front" { return Result<Frame, Error>::Err(Error::make(ErrorKind::Invalid, "the camera is \"back\" or \"front\", not " + facing)); }
        if w < 1 || h < 1 || w > 1920 || h > 1080 { return Result<Frame, Error>::Err(Error::make(ErrorKind::Invalid, "the size is from 1 x 1 to 1920 x 1080 dots")); }
        String[] words = arr(6);
        words.push("camera"); words.push("frame"); words.push(facing + ""); words.push(stg(w)); words.push(stg(h));
        ExResult r = Ex::request(words);
        if !r.ok { return Result<Frame, Error>::Err(Error::make(ErrorKind::Io, "the camera: " + r.text)); }
        i64 fw = 0;
        i64 fh = 0;
        bool ok = false;
        String path = Camera::parse_answer(r.text, @fw, @fh, @ok);
        if !ok { return Result<Frame, Error>::Err(Error::make(ErrorKind::Parse, path)); }
        Result<String, Error> rb = Fs::read_bytes(path);
        if rb.is_err() { return Result<Frame, Error>::Err(Error::make(ErrorKind::Io, "cannot read the picture " + path)); }
        Frame f;
        f.w = fw;
        f.h = fh;
        f.px = rb.take();
        if f.px.len != fw * fh * 4 {
            String why = "the picture file has " + stg(f.px.len) + " bytes, " + stg(fw) + " x " + stg(fh) + " x 4 = ";
            why = why + stg(fw * fh * 4) + " are needed";
            return Result<Frame, Error>::Err(Error::make(ErrorKind::Parse, why));
        }
        return Result<Frame, Error>::Ok(f);
    }
}
