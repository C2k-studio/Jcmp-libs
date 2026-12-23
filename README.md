<div align="center">

# Jexcmp-libs

**145 small libraries for the [Jex language](https://github.com/C2k-studio/Jexcmp): each one is one file written in Jex.**

[About](#about) · [Install](#install) · [Usage](#usage) · [What it can do](#what-it-can-do) · [Project structure](#project-structure) · [Roadmap](#roadmap) · [Contributing](#contributing) · [License](#license)

</div>

---

## About

Every library is **one file** (`libs/NAME.j`) with a test that prints what it computed and a page that says how to call it. There is nothing to build and nothing to link: the compiler reads the file when your program says `#import <name>`.

* **Plain source:** a library is a text file you can read in five minutes; copy it into your project if you like.
* **Checked:** every library has hand-computed tests; the index (`index.txt`) holds the SHA-256 of each file, so what you install is what was tested.
* **Small:** most libraries are a few hundred lines, with no hidden dependencies (a library that needs another names it in its first lines).

## Install

The compiler `jexcmp` comes first. Then the libraries come from this index with the tool `jex` ([cnf-pkg](https://github.com/C2k-studio/cnf-pkg)):

```sh
jex install semver
jex installed            # shows semver
```

To try a library straight from a clone of this repository, no install is needed:

```sh
git clone https://github.com/C2k-studio/Jexcmp-libs
J2K_PATH=Jexcmp-libs/libs jexcmp program.jex -o program
```

## Usage

The rule is always the same: **`#import <name>`**, then call `Name::function(...)` (or write `using Name;` to leave out the `Name::`).

### One library

```jex
#import <stdlib>
#import <semver>

void main() {
    Semver v = Semver::parse("v1.2.3-beta.1");
    jout << Semver::text(v) << " " << Semver::compare(Semver::parse("1.2.3"), Semver::parse("1.10.0")) << "\n";
    jout << Semver::satisfies(Semver::parse("1.4.0"), "^1.2.3") << "\n";
}
```

```
1.2.3-beta.1 -1
true
```

### Several libraries together

```jex
#import <stdlib>
#import <url>
#import <glob>
#import <uuid>
#import <bigint>

fnv main() {
    Url u = Url::parse("https://example.org:8080/a/b?x=1&y=two#top");
    jout << u.scheme << " " << u.host << " " << u.port << " " << u.path << "\n";
    jout << Url::encode("a b&c") << " " << Url::decode("a%20b%26c") << "\n";
    jout << Glob::matches("*.jex", "main.jex") << " " << Glob::path_matches("src/**/*.jex", "src/a/b/x.jex") << "\n";
    jout << Uuid::valid("123e4567-e89b-42d3-a456-426614174000") << " " << Uuid::valid("not-an-id") << "\n";
    BigInt f = BigInt::from(1);
    for i in 1..26 { BigInt n = BigInt::from(i); f = f.mul(@n); }
    jout << "25! = " << f.text() << "\n";
}
```

```
https example.org 8080 /a/b
a%20b%26c a b&c
true true
true false
25! = 15511210043330985984000000
```

(`examples/readme_tour.jex` is this program and `examples/readme_tour.out` its output: run it to check.)

### Find the page of a library

Every library has a page `docs/NAME.md` (the list is [docs/README.md](docs/README.md)) and starts with a header comment that shows its main calls: `head -12 libs/semver.j`.

### Get a library for a different machine

The same source builds for the other targets: `jexcmp -target x64 program.jex -o program` (Intel / AMD Linux).

## Learn

[docs/learn](docs/learn/README.md): a course of fifty-seven lessons (English and Thai), each with **Teach** (do it), **Read** (understand it) and **Show** (see it run): the language, the libraries, a kernel from a frame allocator to an ELF reader. Every program in them is run by a test.

## What it can do

* **Formats and data:** mime, cbor, msgpack, xml, multipart, cookie, url, uuid, semver, glob, difflib, zipcore, png / jpeg / wav, sqlite (reading), deflate.
* **Network and mail:** smtp, imap, pop3, oauth, mail (TLS 1.3 only: older servers cannot be reached), cgate, httpserver, websocket, udp.
* **Programs and tools:** shlex, textwrap, cli (and jexcli, in progress), jexask (questions like `gh auth login`), logger, config, process, host, app, metrics.
* **Screens and games:** ui and jexui (widgets, layout, events), termcanvas, softcanvas, golden (picture tests), spritebatch, collide, camera.
* **Numbers and machine learning:** mathx, stats, bigint, kmeans, dataset, bpe, fuzzy, graph.
* **For the author of a kernel:** bitmap (frames of memory), slab (objects of one size), elf (read an image), sysinfo, atomicx and syncx (shared counters and locks), fdt (device tree).

**Not done yet:** writing SQLite files; yaml; a real window for jexui; some libraries have no test yet and about 120 pages miss a heading (`tools/docscheck.py` lists them).

## Project structure

```
Jexcmp-libs/
├── libs/            one file for each library (libs/NAME.j)
├── tests/           the test of each library (tests/NAME_test.jex) and the checks of the lessons
├── docs/
│   ├── learn/       the lessons (Parts 1-9: Teach / Read / Show, English and Thai)
│   ├── use/         how to call a library; the page of each library is docs/NAME.md
│   └── install/     install pages
├── examples/        programs that the documents quote (checked by a test)
├── tools/           check.sh (the index and the style), add.sh (put a library in the index), docscheck.py, stylecheck.py
├── index.txt        NAME VERSION URL SHA-256 of every library
└── README.md
```

## Roadmap

- [x] 145 libraries with tests and pages; the index with checksums
- [x] mail (mime, smtp, imap, pop3, oauth), sqlite (reading), jexui widgets, kernel helpers
- [x] a course for the language and the libraries: lessons with Teach / Read / Show
- [ ] `jexcli` (a framework for command line tools by the standard of `CLI-STANDARD.md`), after a compiler fix
- [ ] sqlite: writing files (stage 2 needs `Sys::fsync`, now in the compiler)
- [ ] yaml, a real window for jexui, more leak-free `release()` calls

## Contributing

Questions and ideas: open an issue. To add or fix a library read [CONTRIBUTING.md](CONTRIBUTING.md) (one file `libs/NAME.j`, a test that prints what it computed, a page, a line in `index.txt` made by `tools/add.sh`).

## License

The libraries are under the Mozilla Public License 2.0; the first line of each file says so.
