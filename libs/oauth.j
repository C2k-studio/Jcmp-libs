// oauth 0.1.0 -- OAuth 2.0 for programs that have no browser of their own: the device code flow (RFC 8628), the refresh of a token, the code flow with PKCE (RFC 7636), and the XOAUTH2 string that SMTP and IMAP take instead of a password.   #import <oauth>   (license: MPL-2.0)
//   using Oauth;   // the short form: then write the calls without Oauth::   (the full form Oauth::name(...) always works)
//   OauthDevice d = Oauth::device_start("https://idp.example.org/device", "my-client-id", "mail");
//   if d.ok { jout << "open " << d.verification_uri << " and type " << d.user_code << "\n"; }              // the person does that on any device
//   OauthTokens t = Oauth::device_poll("https://idp.example.org/token", "my-client-id", "", d, 300, 0);       // waits (the interval the server gave) until the person has said yes, no, or the time is over; the secret "" if there is none; the last number: a shorter interval in ms, for tests (0: the server's)
//   if t.ok { t.access_token  t.refresh_token  t.expires_in }   else { t.error  t.code ("access_denied", "expired_token", "invalid_grant" ...) }
//   OauthTokens r = Oauth::refresh("https://idp.example.org/token", "my-client-id", "", t.refresh_token);      // a new access token from the refresh token (a new refresh token too when the server gives one)
//   String blob = Oauth::xoauth2("ann@example.org", t.access_token);        // base64 of user=...^Aauth=Bearer ...^A^A, what AUTHENTICATE XOAUTH2 takes
//   String v = Oauth::pkce_verifier();   String ch = Oauth::pkce_challenge(v);   String url = Oauth::auth_url("https://idp.example.org/auth", "my-client-id", "http://127.0.0.1:8765/cb", "mail", "state123", ch);
//   OauthTokens c = Oauth::exchange_code("https://idp.example.org/token", "my-client-id", "", code, "http://127.0.0.1:8765/cb", v);
// The calls go through <web> (https with a checked certificate; http only for a server of your own on this machine). A token never goes into an error text and is never written to a log. Keeping the refresh token is the job of the tool
// (in a credential store, not in plain text). Not here: the browser, a local listener for the redirect of the code flow, token revocation and introspection, JWT checks.
#import <stdlib>
#import <web>
#import <mime>

struct OauthTokens {
    bool ok;
    String error;
    String code;               // the "error" field of the server ("authorization_pending", "access_denied", ...) or ""
    String access_token;
    String refresh_token;
    String token_type;
    String scope;
    i64 expires_in;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.error.free(); self.code.free(); self.access_token.free(); self.refresh_token.free(); self.token_type.free(); self.scope.free(); }
}

struct OauthDevice {
    bool ok;
    String error;
    String device_code;
    String user_code;
    String verification_uri;
    String verification_uri_complete;
    i64 expires_in;
    i64 interval;
    bool made;
    void free(self) { if !self.made { return; } self.made = false; self.error.free(); self.device_code.free(); self.user_code.free(); self.verification_uri.free(); self.verification_uri_complete.free(); }
}

struct Oauth {
    static OauthTokens blank_tokens() {
        OauthTokens t;
        t.ok = false; t.error = ""; t.code = ""; t.access_token = ""; t.refresh_token = ""; t.token_type = ""; t.scope = ""; t.expires_in = 0; t.made = true;
        return t;
    }
    static OauthDevice blank_device() {
        OauthDevice d;
        d.ok = false; d.error = ""; d.device_code = ""; d.user_code = ""; d.verification_uri = ""; d.verification_uri_complete = ""; d.expires_in = 0; d.interval = 5; d.made = true;
        return d;
    }
    static String xoauth2(String user, String token) {
        String blob = "user=" + user;
        blob.push((char)1);
        blob = blob + "auth=Bearer " + token;
        blob.push((char)1);
        blob.push((char)1);
        return Mime::base64_encode(blob, false);
    }
    // base64 with - and _ and no padding (RFC 4648 section 5)
    static String base64url(String raw) {
        String b = Mime::base64_encode(raw, false);
        String o = "";
        for i = 0 < b.len; i++ { char c = b[i]; if c == '=' { continue; } if c == '+' { o.push('-'); } else if c == '/' { o.push('_'); } else { o.push(c); } }
        return o;
    }
    // 64 random letters and digits (43 to 128 are allowed)
    static String pkce_verifier() {
        char rnd[64];
        Sys::random((void^)@rnd, 64);
        String abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~";
        String o = "";
        for i = 0 < 64; i++ { o.push(abc[(rnd[i] & 255) % 66]); }
        return o;
    }
    // S256: base64url of the SHA-256 of the verifier
    static String pkce_challenge(String verifier) {
        char out[32];
        Crypto::sha256(verifier.c(), verifier.len, (char^)@out);
        String raw = "";
        for i = 0 < 32; i++ { raw.push(out[i]); }
        return Oauth::base64url(raw);
    }
    static String enc(String s) { return Web::url_encode(s); }
    // the address that the person opens for the code flow
    static String auth_url(String endpoint, String client_id, String redirect, String scope, String state, String challenge) {
        String sep = "?";
        if endpoint.find("?") >= 0 { sep = "&"; }
        return endpoint + sep + "response_type=code&client_id=" + Oauth::enc(client_id) + "&redirect_uri=" + Oauth::enc(redirect) + "&scope=" + Oauth::enc(scope) + "&state=" + Oauth::enc(state) + "&code_challenge=" + Oauth::enc(challenge) + "&code_challenge_method=S256";
    }
    // a form post: the answer body and the HTTP status in status[0]; on a failure status[0] is -1 and the text is the reason
    static String post(String url, String form, i64^ status) {
        status[0] = 0;
        Result<HttpResponse, Error> r = Web::post_form(url, "Accept: application/json", form);
        switch r {
            Result::Ok(h): { status[0] = h.status; return h.body + ""; }
            Result::Err(e): { status[0] = 0 - 1; return e.message + ""; }
        }
        return "";
    }
    static String field(JsonDoc^ d, String name) {
        i64 root = d^.root();
        if !d^.has(root, name) { return ""; }
        i64 n = d^.get(root, name);
        if d^.kind_of(n) == 4 { return d^.text(n) + ""; }
        return "";
    }
    static i64 number_field(JsonDoc^ d, String name) {
        i64 root = d^.root();
        if !d^.has(root, name) { return 0; }
        i64 n = d^.get(root, name);
        i64 k = d^.kind_of(n);
        if k == 3 { return d^.integer(n); }
        if k == 4 { return d^.text(n).to_int(); }
        return 0;
    }
    static OauthTokens parse_tokens(String body, i64 status, String why) {
        OauthTokens t = Oauth::blank_tokens();
        if why.len > 0 { t.error = "the token server could not be reached: " + why; return t; }
        Result<JsonDoc, Error> jr = Json::parse(body);
        if jr.is_err() { t.error = "the token server answered with something that is not JSON (HTTP " + stg(status) + ")"; return t; }
        JsonDoc doc = jr.take();
        t.code = Oauth::field(@doc, "error") + "";
        if t.code.len > 0 {
            String desc = Oauth::field(@doc, "error_description");
            t.error = "the server refused: " + t.code;
            if desc.len > 0 { t.error = t.error + " (" + desc + ")"; }
            doc.free();
            return t;
        }
        t.access_token = Oauth::field(@doc, "access_token") + "";
        t.refresh_token = Oauth::field(@doc, "refresh_token") + "";
        t.token_type = Oauth::field(@doc, "token_type") + "";
        t.scope = Oauth::field(@doc, "scope") + "";
        t.expires_in = Oauth::number_field(@doc, "expires_in");
        doc.free();
        if t.access_token.len == 0 { t.error = "the answer has no access_token (HTTP " + stg(status) + ")"; return t; }
        t.ok = true;
        return t;
    }
    static OauthTokens token_request(String url, String form) {
        i64 status = 0;
        String body = Oauth::post(url, form, @status);
        String why = "";
        if status < 0 { why = body + ""; body = ""; }
        return Oauth::parse_tokens(body, status, why);
    }
    static String client_form(String client_id, String client_secret) {
        String f = "client_id=" + Oauth::enc(client_id);
        if client_secret.len > 0 { f = f + "&client_secret=" + Oauth::enc(client_secret); }
        return f;
    }
    static OauthDevice device_start(String device_url, String client_id, String scope) {
        OauthDevice d = Oauth::blank_device();
        i64 status = 0;
        String body = Oauth::post(device_url, "client_id=" + Oauth::enc(client_id) + "&scope=" + Oauth::enc(scope), @status);
        String why = "";
        if status < 0 { why = body + ""; body = ""; }
        if why.len > 0 { d.error = "the device endpoint could not be reached: " + why; return d; }
        Result<JsonDoc, Error> jr = Json::parse(body);
        if jr.is_err() { d.error = "the device endpoint answered with something that is not JSON (HTTP " + stg(status) + ")"; return d; }
        JsonDoc doc = jr.take();
        String err = Oauth::field(@doc, "error");
        if err.len > 0 { d.error = "the server refused: " + err; doc.free(); return d; }
        d.device_code = Oauth::field(@doc, "device_code") + "";
        d.user_code = Oauth::field(@doc, "user_code") + "";
        d.verification_uri = Oauth::field(@doc, "verification_uri") + "";
        if d.verification_uri.len == 0 { d.verification_uri = Oauth::field(@doc, "verification_url") + ""; }
        d.verification_uri_complete = Oauth::field(@doc, "verification_uri_complete") + "";
        d.expires_in = Oauth::number_field(@doc, "expires_in");
        i64 iv = Oauth::number_field(@doc, "interval");
        if iv > 0 { d.interval = iv; }
        doc.free();
        if d.device_code.len == 0 || d.user_code.len == 0 { d.error = "the answer has no device_code or user_code"; return d; }
        d.ok = true;
        return d;
    }
    // asks for the token again and again, every `interval` seconds (min_interval_ms > 0 replaces that: for tests), until the person has answered, the code has expired or max_wait_s has passed
    static OauthTokens device_poll(String token_url, String client_id, String client_secret, OauthDevice^ dev, i64 max_wait_s, i64 min_interval_ms) {
        String form = Oauth::client_form(client_id, client_secret) + "&grant_type=" + Oauth::enc("urn:ietf:params:oauth:grant-type:device_code") + "&device_code=" + Oauth::enc(dev^.device_code);
        i64 wait_ms = dev^.interval * 1000;
        if min_interval_ms > 0 { wait_ms = min_interval_ms; }
        i64 start = Time::now_ms();
        while true {
            OauthTokens t = Oauth::token_request(token_url, form);
            if t.ok { return t; }
            if t.code == "authorization_pending" { }
            else if t.code == "slow_down" { if min_interval_ms > 0 { wait_ms += min_interval_ms; } else { wait_ms += 5000; } }
            else { return t; }
            t.free();
            if Time::now_ms() - start + wait_ms > max_wait_s * 1000 {
                OauthTokens late = Oauth::blank_tokens();
                late.code = "timeout";
                late.error = "the person did not answer in " + stg(max_wait_s) + " s";
                return late;
            }
            Time::sleep_ms(wait_ms);
        }
        return Oauth::blank_tokens();
    }
    static OauthTokens refresh(String token_url, String client_id, String client_secret, String refresh_token) {
        return Oauth::token_request(token_url, Oauth::client_form(client_id, client_secret) + "&grant_type=refresh_token&refresh_token=" + Oauth::enc(refresh_token));
    }
    static OauthTokens exchange_code(String token_url, String client_id, String client_secret, String code, String redirect, String verifier) {
        String f = Oauth::client_form(client_id, client_secret) + "&grant_type=authorization_code&code=" + Oauth::enc(code) + "&redirect_uri=" + Oauth::enc(redirect);
        if verifier.len > 0 { f = f + "&code_verifier=" + Oauth::enc(verifier); }
        return Oauth::token_request(token_url, f);
    }
}
