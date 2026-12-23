# Lesson: sign in to mail without a password

1. `OauthDevice d = Oauth::device_start(...)` and show `d.user_code` and `d.verification_uri`.
2. `OauthTokens t = Oauth::device_poll(...)` until `t.ok`.
3. Keep `t.refresh_token` safely; use `t.access_token` with `c.login_xoauth2(user, token)` (IMAP) or `s.auth_xoauth2(user, token)` (SMTP).
4. Later: `Oauth::refresh(...)` for a new access token.
