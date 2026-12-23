# `<oauth>` — OAuth 2.0 without a browser: the device code flow, refresh, the code flow with PKCE, and the XOAUTH2 string for mail

Version 0.1.0 · source: [`libs/oauth.j`](../libs/oauth.j) · license MPL-2.0

## Install and use

```
jex install oauth        # fetch it (once)
jex list           # every library; a * marks the ones installed
jex remove oauth         # take it away
```

In your program:

```
#import <oauth>
```

Build: `jexcmp program.jex -o program`

## What it is

What a command-line mail client needs to sign in without keeping a password: the device code flow (RFC 8628: show a code, the person approves on any device, the program polls), the refresh of an access token, the authorization code flow with PKCE (RFC 7636) and the XOAUTH2 string that `AUTHENTICATE XOAUTH2` takes in `<imap>` and `<smtp>`. The calls go through `<web>`; tokens never enter an error text.

## The first minute

```
#import <oauth>
OauthDevice d = Oauth::device_start(device_url, client_id, "mail");
jout << "open " << d.verification_uri << " and type " << d.user_code << "\n";
OauthTokens t = Oauth::device_poll(token_url, client_id, "", @d, 300, 0);
if t.ok { String blob = Oauth::xoauth2(user, t.access_token); }
```

## The calls you need

| call | what it does |
|---|---|
| `Oauth::device_start(url, client_id, scope)` | `OauthDevice`: `user_code`, `verification_uri`, `device_code`, `interval` |
| `Oauth::device_poll(token_url, client_id, secret, @d, max_wait_s, min_interval_ms)` | waits for the person; `OauthTokens` |
| `Oauth::refresh(token_url, client_id, secret, refresh_token)` | a new access token |
| `Oauth::auth_url(...)` `pkce_verifier()` `pkce_challenge(v)` `exchange_code(...)` | the code flow with PKCE |
| `Oauth::xoauth2(user, token)` | the base64 string for AUTH XOAUTH2 |
| `t.ok` `t.access_token` `t.refresh_token` `t.expires_in` `t.error` `t.code` | the result; `code` is the `error` of the server or `timeout` |

## Mistakes that people make

* Keep the refresh token in a credential store, not in plain text and not in a log: this library never writes it anywhere.
* `slow_down` makes the poll slower by 5 seconds, as RFC 8628 says; do not poll faster than the server asked.
* A secret of "" is for public clients (no secret).
* Use https URLs; http is for a server of your own on this machine.
* Free the `OauthTokens` and `OauthDevice`.

## Memory

A few Strings.

## Cost

One HTTPS request for each poll.

## See also

`<imap>`, `<smtp>`, `<web>`, `<mime>`.

## About (the header of the library)

```
oauth 0.1.0 -- OAuth 2.0 for programs that have no browser of their own: the device code flow (RFC 8628), the refresh of a token, the code flow with PKCE (RFC 7636), and the XOAUTH2 string that SMTP and IMAP take instead of a password.   #import <oauth>   (license: MPL-2.0)
  using Oauth;   // the short form: then write the calls without Oauth::   (the full form Oauth::name(...) always works)
  OauthDevice d = Oauth::device_start("https://idp.example.org/device", "my-client-id", "mail");
  if d.ok { jout << "open " << d.verification_uri << " and type " << d.user_code << "\n"; }              // the person does that on any device
  OauthTokens t = Oauth::device_poll("https://idp.example.org/token", "my-client-id", "", d, 300, 0);       // waits (the interval the server gave) until the person has said yes, no, or the time is over; the secret "" if there is none; the last number: a shorter interval in ms, for tests (0: the server's)
  if t.ok { t.access_token  t.refresh_token  t.expires_in }   else { t.error  t.code ("access_denied", "expired_token", "invalid_grant" ...) }
  OauthTokens r = Oauth::refresh("https://idp.example.org/token", "my-client-id", "", t.refresh_token);      // a new access token from the refresh token (a new refresh token too when the server gives one)
  String blob = Oauth::xoauth2("ann@example.org", t.access_token);        // base64 of user=...^Aauth=Bearer ...^A^A, what AUTHENTICATE XOAUTH2 takes
  String v = Oauth::pkce_verifier();   String ch = Oauth::pkce_challenge(v);   String url = Oauth::auth_url("https://idp.example.org/auth", "my-client-id", "http://127.0.0.1:8765/cb", "mail", "state123", ch);
  OauthTokens c = Oauth::exchange_code("https://idp.example.org/token", "my-client-id", "", code, "http://127.0.0.1:8765/cb", v);
The calls go through <web> (https with a checked certificate; http only for a server of your own on this machine). A token never goes into an error text and is never written to a log. Keeping the refresh token is the job of the tool
(in a credential store, not in plain text). Not here: the browser, a local listener for the redirect of the code flow, token revocation and introspection, JWT checks.
```

## Example

File `examples/oauth.jex`; build and run it:

```
jexcmp examples/oauth.jex -o oauth && ./oauth
```

```jex
// the pieces of OAuth that need no server: the PKCE pair, the address to open, the XOAUTH2 string for IMAP / SMTP
#import <stdlib>
#import <oauth>

fnv main() {
    String verifier = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk";
    String challenge = Oauth::pkce_challenge(verifier);
    jout << "challenge: " << challenge << "\n";
    jout << "open: " << Oauth::auth_url("https://idp.example.org/auth", "my-client", "http://127.0.0.1:8765/cb", "mail", "xyz", challenge) << "\n";
    jout << "xoauth2: " << Oauth::xoauth2("ann@example.org", "ACCESS-TOKEN") << "\n";
}
```

Output:

```
challenge: E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
open: https://idp.example.org/auth?response_type=code&client_id=my-client&redirect_uri=http%3A%2F%2F127.0.0.1%3A8765%2Fcb&scope=mail&state=xyz&code_challenge=E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM&code_challenge_method=S256
xoauth2: dXNlcj1hbm5AZXhhbXBsZS5vcmcBYXV0aD1CZWFyZXIgQUNDRVNTLVRPS0VOAQE=
```
