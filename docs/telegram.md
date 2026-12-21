# `<telegram>` — a bot of Telegram in Jex

Version 0.1.3 · source: [`libs/telegram.j`](../libs/telegram.j) · license MPL-2.0

## Install and use

```
jex install telegram web        # fetch it (once)
jex list                  # every library; a * marks the ones installed
jex remove telegram         # take it away
```

In your program:

```
#import <web>
#import <telegram>
```

Build: `jexcmp program.jex -o program`

It uses: [`<web>`](web.md) (installed with the same command above).

## Guide

A bot of Telegram. `#import <telegram>` (needs `web`; `jex install web`). Make a bot with @BotFather and keep its token secret.

```jk
Telegram bot = Telegram::bot(token);
bot.send(chat, "hello");                       // Result<int, Error>
TgUpdates up = ...bot.poll(next, 25)...;        // Result<TgUpdates, Error>: waits up to 25 s for news
up.count(), up.get(i) -> TgMessage { update_id, chat, from, text }, up.next
bot.me()                                       // Result<String, Error>: the user name of the bot
Telegram::bot_at("http://127.0.0.1:8081", token)   // another server (a test server)
```
Text messages only in this version (other updates are skipped but counted in `up.next`). A wrong token or a refusal of Telegram is an `Error` with the words of Telegram ("Telegram: Unauthorized"). Example: `examples/telegram_echo.jex`.

## About (the header of the library)

```
telegram 0.1.3 -- a bot of Telegram in Jex.   #import <telegram>   (needs <web>, <json>; license: MPL-2.0)
using Telegram;   // the short form: then write the calls without Telegram::   (the full form Telegram::name(...) always works)
Telegram bot = Telegram::bot("123456:ABC-token-from-BotFather");
bot.send(chat, "hello")?;                                     // a message to a chat (the number of the chat)
int next = 0;
while true {
TgUpdates up = bot.poll(next, 25)?;                       // waits up to 25 seconds for news (long polling)
for i in 0..up.count() {
TgMessage m = up.get(i);                              // m.chat  m.from  m.text  m.update_id
bot.send(m.chat, "you said: " + m.text)?;
next = m.update_id + 1;
}
}
bot.me() asks who the bot is; Telegram::bot_at(base, token) uses another server (a test server: "http://127.0.0.1:8081").
The messages are text only in this first version (other updates are skipped, but their numbers are counted: up.next says where to go on).
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `TgMessage`

| field | type | what it is |
|---|---|---|
| `update_id` | `i64` |  |
| `chat` | `i64` | the number of the chat to answer to |
| `from` | `String` | the first name (or the username) of who wrote |
| `text` | `String` |  |

### struct `TgUpdates`

| field | type | what it is |
|---|---|---|
| `list` | `TgMessage[]` |  |
| `next` | `i64` | the offset for the next poll (the biggest update_id + 1; the one you gave when there was nothing) |

| call | gives | what it does |
|---|---|---|
| `x.count()` | `i64` |  |
| `x.get(i64 i)` | `TgMessage` |  |

### struct `Telegram`

| field | type | what it is |
|---|---|---|
| `base` | `String` |  |
| `token` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `Telegram::bot(String token)` | `Telegram` |  |
| `Telegram::bot_at(String base, String token)` | `Telegram` |  |
| `x.url(String method)` | `String` |  |
| `x.call(String method, String json)` | `Result<String, Error>` | one call of the API: the answer must be {"ok":true,"result":...}; the text of the answer, or the reason |
| `x.me()` | `Result<String, Error>` | who the bot is: the user name |
| `x.send(i64 chat, String text)` | `Result<i64, Error>` | a message of text to a chat |
| `x.poll(i64 offset, i64 seconds)` | `Result<TgUpdates, Error>` | the news since the offset; seconds is how long the server may wait for a message (0: answer at once) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
