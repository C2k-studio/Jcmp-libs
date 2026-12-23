# Jexcmp-libs

**The libraries of the [Jex language](https://github.com/C2k-studio/Jexcmp): 147 small libraries, each one file written in Jex, for programs, tools, games and the first steps of an operating system.**

## Install

The compiler `jexcmp` comes first (see its page). Then the libraries come from this index with the tool `jex` ([cnf-pkg](https://github.com/C2k-studio/cnf-pkg)):

```
jex install semver
jex installed            # shows semver
```

To try a library straight from a clone of this repository, no install is needed: `J2K_PATH=<clone>/libs jexcmp program.jex -o program`.

## A first example

```jex
#import <stdlib>
#import <semver>

void main() {
    Semver v = Semver::parse("v1.2.3-beta.1");
    jout << Semver::text(v) << " " << Semver::compare(Semver::parse("1.2.3"), Semver::parse("1.10.0")) << "\n";
    jout << Semver::satisfies(Semver::parse("1.4.0"), "^1.2.3") << "\n";
}
```

It prints `1.2.3-beta.1 -1` and `true` (this program is a test: `tests/learn_test.py`).

## What it can do

* **Formats and data:** mime, cbor, msgpack, xml, multipart, cookie, url, uuid, semver, glob, difflib, zipcore, png / jpeg / wav, sqlite (reads files; writing is not done yet).
* **Network and mail:** smtp, imap, pop3, oauth, mail (TLS 1.3 only: older servers cannot be reached), cgate, httpserver, websocket, udp.
* **Programs and tools:** shlex, textwrap, cli (and jexcli, in progress), logger, config, process, host, app, metrics.
* **Screens and games:** ui and jexui (widgets, layout, events), termcanvas, softcanvas, golden (picture tests), spritebatch, collide, camera, vision.
* **Numbers and machine learning:** mathx, stats, bigint, kmeans, dataset, bpe, fuzzy, graph.
* **For the author of a kernel:** bitmap (frames of memory), slab (objects of one size), elf (read an image), sysinfo, atomicx and syncx (shared data between threads), threadpool.

**Not done yet:** writing SQLite files; yaml; a real window for jexui; some libraries have no test yet and about 120 pages miss a heading (`python3 -I tools/docscheck.py` lists them). Nothing here was tried against a real mail server or the real sites: the tests use servers written for them.

## Where to go

* **Learn:** [docs/learn](docs/learn/README.md): twenty-seven lessons, each with Teach (do it), Read (understand it) and Show (see it run): the language (errors, generics, interfaces, tasks), libraries, a kernel, data formats, mail, a window, cookies and uploads. Every program in them runs.
* **Use:** [docs/use](docs/use/README.md): how to call a library (one rule) and [the page of each library](docs/README.md).
* **Install:** [docs/install](docs/install/README.md).

## Help and contributing

Questions and ideas: open an issue. To add or fix a library read [CONTRIBUTING.md](CONTRIBUTING.md) (one file `libs/NAME.j`, a test that prints `PASS n/n`, an example, a page, a line in the changelog). Checks: `python3 tools/stylecheck.py --check`, `python3 -I tools/docscheck.py --check`, `sh tools/check.sh`.

## License

The libraries are under the Mozilla Public License 2.0; the first line of each file says so.
