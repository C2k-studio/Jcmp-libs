// csvx 0.1.2 -- read and write comma-separated text.   #import <csvx>   (license: MPL-2.0)
//   using Csvx;   // the short form: then write the calls without Csvx::   (the full form Csvx::name(...) always works)
//   needs: a jexcmp of 2026-12-08 or newer (older ones were not tried)
//   String[] f = csv_parse_line("a,\"b,c\"");     // a | b,c
//   String line = csv_write_line(f);              // a,"b,c"
//   String[][] rows = csv_parse("a,b\r\nc,d\n");  // 2 rows; an empty last line is not a row
//   An empty text given to parse_line is one empty field. A quote that is never closed takes the rest of the text.
//   The names begin with csv_ because the standard library already has a struct Csv.
#import <stdlib>

String[][] csv_parse(String text) {
    String[][] rows = arr(4);
    String[] row = arr(4);
    String field = "";
    bool quoted = false;
    bool started = false;      // the current row has something in it
    i64 i = 0;
    while i < text.len {
        char c = text[i];
        if quoted {
            if c == '"' {
                if i + 1 < text.len && text[i + 1] == '"' { field.push('"'); i += 1; }
                else { quoted = false; }
            } else { field.push(c); }
        } else if c == '"' && field.len == 0 {
            quoted = true;
            started = true;
        } else if c == ',' {
            row.push(field + "");
            field.clear();
            started = true;
        } else if c == '\n' || (c == '\r' && i + 1 < text.len && text[i + 1] == '\n') {
            if c == '\r' { i += 1; }
            row.push(field + "");
            field.clear();
            rows.push(move(row));
            row = arr(4);
            started = false;
        } else {
            field.push(c);
            started = true;
        }
        i += 1;
    }
    if started {
        row.push(field + "");
        rows.push(move(row));
    }
    return rows;
}
String[] csv_parse_line(String line) {
    String[][] rows = csv_parse(line);
    String[] out = arr(4);
    if rows.len == 0 { out.push(""); return out; }
    for i = 0 < rows[0].len; i++ { out.push(rows[0][i] + ""); }
    return out;
}
String csv_write_line(String[] fields) {
    if fields.len == 1 && fields[0].len == 0 { return "\"\""; }   // a lone empty field is quoted: an empty line would be read as no row (csv of Python does the same)
    String out = "";
    for i = 0 < fields.len; i++ {
        if i > 0 { out.push(','); }
        String f = fields[i] + "";
        bool need = false;
        for j = 0 < f.len; j++ {
            if f[j] == ',' || f[j] == '"' || f[j] == '\n' || f[j] == '\r' { need = true; }
        }
        if need {
            out.push('"');
            for j = 0 < f.len; j++ {
                if f[j] == '"' { out.push('"'); }
                out.push(f[j]);
            }
            out.push('"');
        } else { out += f; }
    }
    return out;
}

// the calls in the style of the other libraries (Csvx::parse_line ...); the csv_ names above stay
struct Csvx {
    static String[] parse_line(String line) { return csv_parse_line(line); }
    static String write_line(String[] fields) { return csv_write_line(fields); }
    static String[][] parse(String text) { return csv_parse(text); }
}
