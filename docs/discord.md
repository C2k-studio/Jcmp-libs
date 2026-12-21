# `<discord>` — a bot of Discord in Jex: REST (send, read messages by asking) and the live Gateway (events as they happen)

Version 0.2.5 · source: [`libs/discord.j`](../libs/discord.j) · license MPL-2.0

## Install and use

```
jex install discord web websocket        # fetch it (once)
jex list                           # every library; a * marks the ones installed
jex remove discord         # take it away
```

In your program:

```
#import <web>
#import <websocket>
#import <discord>
```

Build: `jexcmp program.jex -o program`

It uses: [`<web>`](web.md), [`<websocket>`](websocket.md) (installed with the same command above).

## Guide

A bot of Discord (the REST part). `#import <discord>` (needs `web`). Make the bot in the developer portal (discord.com/developers), turn on "Message Content Intent" to read text, invite it to your server, and keep the token secret.

```jk
Discord bot = Discord::bot(token);
bot.send("CHANNEL-NUMBER", "hello");                        // Result<int, Error>; numbers are text (Discord numbers are big)
Result<DcMessages, Error> r = bot.messages(channel, last, 20);   // after the message `last` ("" = the newest), oldest first
ms.count(), ms.get(i) -> DcMessage { id, author, by_bot, text }, ms.last
Discord::bot_at("http://127.0.0.1:8082", token)             // another server (a test server)
```
A refusal of Discord is an `Error` with its words ("Discord: 401: Unauthorized (HTTP 401)"; HTTP 429 means you asked too fast). Do not answer to messages with `by_bot` (yours too). 

### The Gateway (events as they happen) -- needs `websocket`
```jk
switch Gw::connect(token, Gw::intents()) {            // intents: servers, server messages, direct messages, message text
    Result::Ok(gw): {
        while true {
            DcEvent e = gw.next(1000);                 // waits at most 1000 ms; sends the heartbeat itself, so call it often
            if e.kind == "MESSAGE_CREATE" && !e.by_bot { bot.send(e.channel, "you said: " + e.text); }
            if e.kind == "CLOSED" || e.kind == "RECONNECT" || e.kind == "INVALID_SESSION" { break; }
        }
    }
    Result::Err(e): { cout << e.message << "\n"; }
}
```
`e.kind` is "" when nothing came. Events: READY, MESSAGE_CREATE (`id`, `channel`, `author`, `by_bot`, `text`), any other event by its name (`e.raw` = its JSON). No resume yet: after CLOSED connect again. Turn on "Message Content Intent" in the developer portal or `text` stays empty.

## About (the header of the library)

```
discord 0.2.5 -- a bot of Discord in Jex: REST (send, read messages by asking) and the live Gateway (events as they happen).   #import <discord>   (needs <web>, <websocket>; license: MPL-2.0)
using Discord;   // the short form: then write the calls without Discord::   (the full form Discord::name(...) always works)
Discord bot = Discord::bot("TOKEN-of-the-bot");
bot.send(channel, "hello")?;                              // channel: the number of the channel (as text: Discord numbers are big)
DcMessages ms = bot.messages(channel, last_id, 20)?;       // the messages after last_id ("" = the newest ones), oldest first
for i in 0..ms.count() { DcMessage m = ms.get(i); jout << m.author << ": " << m.text << "\n"; }
last_id = ms.last;                                         // the number of the newest one seen (give it next time)
The bot must be invited to the server and, to read the text of messages, "Message Content Intent" must be on in the developer portal.

The Gateway (a WebSocket): the bot hears messages the moment they are written, with no asking.
DiscordGateway gw = Gw::connect("TOKEN", Gw::intents())?;           // INTENTS = servers, server messages, direct messages, message text
while true {
DcEvent e = gw.next(1000);                                    // waits at most 1000 ms; the heartbeat is sent by next() itself
if e.kind == "MESSAGE_CREATE" && !e.by_bot { bot.send(e.channel, "you said: " + e.text); }
if e.kind == "CLOSED" || e.kind == "RECONNECT" || e.kind == "INVALID_SESSION" { break; }     // connect again
}
e.kind is "" when nothing came, "READY", "MESSAGE_CREATE" (e.id, e.channel, e.author, e.by_bot, e.text) or the name of any other event (e.raw has its JSON).
Call next() often (the heartbeat goes out only inside it). No resume yet: after "CLOSED" connect again.
Discord::bot_at(base, token) uses another server (a test server). Rate limits: Discord answers 429 when you ask too fast; the error says so.
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `DcMessage`

| field | type | what it is |
|---|---|---|
| `id` | `String` | the number of the message (text) |
| `author` | `String` | the user name of who wrote |
| `by_bot` | `bool` | true when a bot wrote it (answer only to people: do not answer to yourself) |
| `text` | `String` |  |

### struct `DcMessages`

| field | type | what it is |
|---|---|---|
| `list` | `DcMessage[]` |  |
| `last` | `String` | the id of the newest message in the list ("" when it is empty) |

| call | gives | what it does |
|---|---|---|
| `x.count()` | `i64` |  |
| `x.get(i64 i)` | `DcMessage` |  |

### struct `Discord`

| field | type | what it is |
|---|---|---|
| `base` | `String` |  |
| `token` | `String` |  |

| call | gives | what it does |
|---|---|---|
| `Discord::bot(String token)` | `Discord` |  |
| `Discord::bot_at(String base, String token)` | `Discord` |  |
| `x.auth()` | `String` |  |
| `x.call(String method, String path, String json)` | `Result<String, Error>` | the text of the answer of a call, or the reason (with the "message" that Discord gives) |
| `x.send(String channel, String text)` | `Result<i64, Error>` | a message of text to a channel |
| `x.messages(String channel, String after, i64 limit)` | `Result<DcMessages, Error>` | the messages of a channel after the message `after` (text; "" for the newest ones), at most `limit` (1 to 100), the oldest first |

### struct `DcEvent`

| field | type | what it is |
|---|---|---|
| `kind` | `String` | "" nothing, "READY", "MESSAGE_CREATE", "CLOSED", "RECONNECT", "INVALID_SESSION", or another event name |
| `id` | `String` | MESSAGE_CREATE: the number of the message |
| `channel` | `String` | the number of the channel |
| `author` | `String` |  |
| `by_bot` | `bool` |  |
| `text` | `String` |  |
| `raw` | `String` | the JSON of "d" for any event |

### struct `DiscordGateway`

| field | type | what it is |
|---|---|---|
| `ws` | `WebSocket` |  |
| `token` | `String` |  |
| `intents` | `i64` |  |
| `interval` | `i64` | ms between heartbeats (0 until Discord says hello) |
| `next_beat` | `i64` | the time (ms) of the next heartbeat |
| `seq` | `i64` | the last sequence number seen (-1: none) |
| `identified` | `bool` |  |

| call | gives | what it does |
|---|---|---|
| `DiscordGateway::event(String kind)` | `DcEvent` |  |
| `x.beat()` | `void` |  |
| `x.next(i64 wait_ms)` | `DcEvent` | the next event, waiting at most wait_ms (the heartbeat is sent when it is due) |
| `x.close()` | `void` |  |

### struct `Gw`

| call | gives | what it does |
|---|---|---|
| `Gw::intents()` | `i64` | servers (1), server messages (512), direct messages (4096) and the text of messages (32768) |
| `Gw::connect_at(String url, String token, i64 intents)` | `Result<DiscordGateway, Error>` |  |
| `Gw::connect(String token, i64 intents)` | `Result<DiscordGateway, Error>` |  |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/C2k-studio/Jexcmp)
