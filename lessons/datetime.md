# A timestamp that keeps its offset

## Why you want it

A log may say `1970-01-02T07:00:00+07:00`. The same instant is 00:00 UTC. `DateTime` keeps the fixed offset for display and converts to Unix seconds for comparison.

## The smallest program

```jex
#import <stdlib>
#import <datetime>

fnv main() {
    DateTime d = Dt::parse("1970-01-02T07:00:00+07:00").unwrap();
    jout << d.to_unix().unwrap() << " " << d.format_iso() << "\n";
}
```

It prints `86400 1970-01-02T07:00:00+07:00`. The parser checks the day, time, and offset. `to_unix` subtracts seven hours from the local clock.

## Change one thing and watch

Change `+07:00` to `Z` while keeping `07:00:00`. The Unix time moves forward by 25,200 seconds. Change the hour to `24`; the parser returns an error.

## A small project

Read two ISO 8601 timestamps from a log, parse each, compare their `to_unix()` values, and print which event came first. The displayed offsets may differ, but Unix seconds have one order.
