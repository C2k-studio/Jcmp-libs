// datetime 0.1.1 -- ISO 8601 dates with fixed UTC offsets.   #import <datetime>   (license: MPL-2.0)
//   using Datetime;   // the short form: then write the calls without Datetime::   (the full form Datetime::name(...) always works)
//   needs: jexcmp 1.2.48.0 or newer.  The calls that make a DateTime are in the struct Dt (a struct cannot give a Result of itself).
//   DateTime d = Dt::parse("1970-01-02T07:00:00+07:00").unwrap();  d.to_unix().unwrap(); // 86400
//   d.format_iso()          // 1970-01-02T07:00:00+07:00
//   d.format("%Y-%m-%d").unwrap()   // 1970-01-02
//   Dt::from_unix(seconds, offset_minutes).unwrap(); Dt::add_days(d, 1).unwrap(); Dt::add_seconds(d, 60).unwrap();
//   DateTime uses the standard Date for Gregorian calendar arithmetic; no time-zone database or DST.
#import <stdlib>

struct DateTime {
    Date date;
    i64 offset_minutes;

    static Result<i64, Error> bad_number(String why) {
        return Result<i64, Error>::Err(Error::make(ErrorKind::Invalid, "datetime: " + why));
    }
    static Result<String, Error> bad_format(String why) {
        return Result<String, Error>::Err(Error::make(ErrorKind::Invalid, "datetime: " + why));
    }
    static i64 digits(String s, i64 at, i64 count) {
        if at < 0 || at + count > s.len { return 0 - 1; }
        i64 n = 0;
        for i = at < at + count; i++ {
            if s[i] < '0' || s[i] > '9' { return 0 - 1; }
            n = n * 10 + s[i] - '0';
        }
        return n;
    }
    static bool valid(Date d) {
        if d.year < 1 || d.year > 9999 || d.month < 1 || d.month > 12 { return false; }
        if d.day < 1 || d.day > Date::days_in_month(d.year, d.month) { return false; }
        if d.hour < 0 || d.hour > 23 || d.minute < 0 || d.minute > 59 || d.second < 0 || d.second > 59 { return false; }
        return true;
    }
    static bool valid_offset(i64 m) { return m >= 0 - 1439 && m <= 1439; }
    static String two(i64 n) {
        String s = stg(n);
        if s.len < 2 { return "0" + s; }
        return s;
    }
    static String four(i64 n) {
        String s = stg(n);
        while s.len < 4 { s = "0" + s; }
        return s;
    }
    static String offset_text(i64 m, bool colon) {
        String sign = "+";
        if m < 0 { sign = "-"; m = 0 - m; }
        String gap = "";
        if colon { gap = ":"; }
        return sign + DateTime::two(m / 60) + gap + DateTime::two(m % 60);
    }
    static String day_name(i64 w) {
        if w == 0 { return "Sun"; }
        if w == 1 { return "Mon"; }
        if w == 2 { return "Tue"; }
        if w == 3 { return "Wed"; }
        if w == 4 { return "Thu"; }
        if w == 5 { return "Fri"; }
        return "Sat";
    }

    Result<i64, Error> to_unix(self) {
        if !DateTime::valid(self.date) || !DateTime::valid_offset(self.offset_minutes) {
            return DateTime::bad_number("invalid date or offset");
        }
        return Result<i64, Error>::Ok(self.date.unix() - self.offset_minutes * 60);
    }
    String format_iso(self) {
        String zone = "Z";
        if self.offset_minutes != 0 { zone = DateTime::offset_text(self.offset_minutes, true); }
        return DateTime::four(self.date.year) + "-" + DateTime::two(self.date.month) + "-" + DateTime::two(self.date.day)
            + "T" + DateTime::two(self.date.hour) + ":" + DateTime::two(self.date.minute) + ":" + DateTime::two(self.date.second) + zone;
    }
    Result<String, Error> format(self, String pattern) {
        if !DateTime::valid(self.date) || !DateTime::valid_offset(self.offset_minutes) {
            return DateTime::bad_format("invalid date or offset");
        }
        String out = "";
        i64 i = 0;
        while i < pattern.len {
            if pattern[i] != '%' { out.push(pattern[i]); i += 1; continue; }
            i += 1;
            if i >= pattern.len { return DateTime::bad_format("unfinished format code"); }
            char code = pattern[i];
            if code == '%' { out.push('%'); }
            else if code == 'Y' { out += DateTime::four(self.date.year); }
            else if code == 'm' { out += DateTime::two(self.date.month); }
            else if code == 'd' { out += DateTime::two(self.date.day); }
            else if code == 'H' { out += DateTime::two(self.date.hour); }
            else if code == 'M' { out += DateTime::two(self.date.minute); }
            else if code == 'S' { out += DateTime::two(self.date.second); }
            else if code == 'z' { out += DateTime::offset_text(self.offset_minutes, false); }
            else if code == 'a' { out += DateTime::day_name(self.date.weekday()); }
            else { return DateTime::bad_format("unsupported format code"); }
            i += 1;
        }
        return Result<String, Error>::Ok(out);
    }
    i64 weekday(self) { return self.date.weekday(); }
    static bool is_leap(i64 year) { return Date::is_leap(year); }
}

// A struct cannot give a Result of itself from its own functions (the compiler expands Result<DateTime, Error> before DateTime is complete),
// so the functions that make a DateTime are in this second struct, as Ws is for WebSocket.
struct Dt {
    static Result<DateTime, Error> bad(String why) {
        return Result<DateTime, Error>::Err(Error::make(ErrorKind::Parse, "datetime: " + why));
    }
    static Result<DateTime, Error> parse(String s) {
        if s.len != 20 && s.len != 25 { return Dt::bad("expected ISO 8601 date and time"); }
        if s[4] != '-' || s[7] != '-' || s[10] != 'T' || s[13] != ':' || s[16] != ':' {
            return Dt::bad("expected ISO 8601 separators");
        }
        DateTime v;
        v.date.year = DateTime::digits(s, 0, 4);
        v.date.month = DateTime::digits(s, 5, 2);
        v.date.day = DateTime::digits(s, 8, 2);
        v.date.hour = DateTime::digits(s, 11, 2);
        v.date.minute = DateTime::digits(s, 14, 2);
        v.date.second = DateTime::digits(s, 17, 2);
        v.offset_minutes = 0;
        if !DateTime::valid(v.date) { return Dt::bad("invalid calendar date or time"); }
        if s.len == 20 {
            if s[19] != 'Z' { return Dt::bad("expected Z or fixed offset"); }
        } else {
            if (s[19] != '+' && s[19] != '-') || s[22] != ':' { return Dt::bad("invalid UTC offset"); }
            i64 h = DateTime::digits(s, 20, 2);
            i64 m = DateTime::digits(s, 23, 2);
            if h < 0 || h > 23 || m < 0 || m > 59 { return Dt::bad("invalid UTC offset"); }
            v.offset_minutes = h * 60 + m;
            if s[19] == '-' { v.offset_minutes = 0 - v.offset_minutes; }
        }
        return Result<DateTime, Error>::Ok(v);
    }
    static Result<DateTime, Error> from_unix(i64 seconds, i64 offset_minutes) {
        if !DateTime::valid_offset(offset_minutes) { return Dt::bad("invalid UTC offset"); }
        // Restrict before adding the offset so arithmetic cannot overflow.
        if seconds < 0 - 1000000000000 || seconds > 1000000000000 { return Dt::bad("Unix time out of range"); }
        DateTime v;
        v.offset_minutes = offset_minutes;
        v.date.set_unix(seconds + offset_minutes * 60);
        if !DateTime::valid(v.date) { return Dt::bad("year outside 0001..9999"); }
        return Result<DateTime, Error>::Ok(v);
    }
    static Result<DateTime, Error> add_days(DateTime d, i64 days) {
        if days < 0 - 4000000 || days > 4000000 { return Dt::bad("day count out of range"); }
        switch d.to_unix() {
            Result::Ok(n): { return Dt::from_unix(n + days * 86400, d.offset_minutes); }
            Result::Err(e): { return Dt::bad("invalid date or offset"); }
        }
        return Dt::bad("invalid date or offset");
    }
    static Result<DateTime, Error> add_seconds(DateTime d, i64 seconds) {
        if seconds < 0 - 1000000000000 || seconds > 1000000000000 { return Dt::bad("second count out of range"); }
        switch d.to_unix() {
            Result::Ok(n): { return Dt::from_unix(n + seconds, d.offset_minutes); }
            Result::Err(e): { return Dt::bad("invalid date or offset"); }
        }
        return Dt::bad("invalid date or offset");
    }
}
