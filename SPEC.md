# batget — specification

Status: draft 0.2. Everything here is open to change until the first tagged release of `batget`.

batget is the package manager of banix, a Unix-like userland for Windows written in batch.
This repository, `batget-batchfile-repos`, is its package index.

Words used below:

| term | meaning |
|---|---|
| banix root | the folder that holds `.babin`, `.balib`, `.ini`, `.var` |
| package | one repository, one name, one version line |
| bin | a command a user runs, such as `ifconfig` |
| lib | a file of blocks that other code calls, such as `argp` |
| block | a label and the lines under it up to the next top-level label |
| shim | a one-line `.bat` that forwards to the real `.cmd` |
| singlefile | one `.bat` with every library block it needs built in |

---

## 1. Layout of a banix root

```
banix/
├─ .babin/
│  ├─ <bin>.bat              shim, written by batget
│  └─ <pkg>/<bin>.cmd        real code of a bin
├─ .balib/
│  ├─ <lib>.bat              shim, written by batget
│  └─ <pkg>/<lib>.cmd        real code of a lib
├─ .ini/                     configuration, like /etc
│  ├─ batget.ini
│  └─ batget.d/<source>.list
└─ .var/                     state, like /var/lib
   └─ batget/
      ├─ lists/<source>/INDEX.md
      ├─ status.db
      └─ info/<pkg>.files
```

Rules:

- `.babin` is the only folder that goes on `PATH`.
- Only batget writes shims, `.var/batget/` and `.babin/<pkg>/`, `.balib/<pkg>/`. Users edit `.ini/` only.
- The folder of a package under `.babin` or `.balib` has the package name. A package may have both.
- State that tools keep at run time (for example interface names from `ifname`) belongs in `.var/<tool>/`, not in `.ini/`.

## 2. Shims

Shim of a bin, `.babin/ifconfig.bat`:

```bat
@"%~dp0net-tools\ifconfig.cmd" %*
```

Shim of a lib, `.balib/argp.bat`:

```bat
@"%~dp0core\argp.cmd" %*
```

- A shim never uses `call`. `call` expands `%` a second time and doubles `^` in the arguments. Without `call`, control passes to the `.cmd` and does not come back, so `ERRORLEVEL` reaches the caller unchanged.
- A shim has exactly one line. batget compares it with what it would write and refuses to overwrite a file that differs, unless `--force` is given.
- The owner of every shim is recorded in `status.db` (section 9).

## 3. Packages

### 3.1 Kinds

| kind | installs to | provides |
|---|---|---|
| `cli` | `.babin/<pkg>/` | bins, and optionally private libs |
| `lib` | `.balib/<pkg>/` | libs |
| `meta` | nothing | only `depends` |

### 3.2 Names

- Package name: lowercase `a-z`, `0-9`, `-`; starts with a letter; at most 32 characters.
- Bins and libs share one name space with packages: no lib may be called like a package of a different owner.
- Repository: `<pkg>-<kind>-in-batchfile-for-pm_batget` under any owner listed in `.ini/batget.ini`.
  A meta package has no repository; it lives only in the index.
- The index may map a package to a repository with any name (section 7.4). This is how packages such as `dlexe` join without being renamed.

### 3.3 Versions

- A release is a git tag `v<major>.<minor>.<patch>` on the package repository.
- batget does not compare versions. It installs the `ref` the index names, or the one a lock file names (section 6.4).
- `version` in `PACKAGE.md` must equal the tag without `v`. CI rejects a tag that does not match.

### 3.4 Repository of a package

```
<repo>/
├─ PACKAGE.md          manifest, section 4
├─ README.md           free text for people
├─ bin/<bin>.cmd       one file per bin
├─ lib/<lib>.cmd       one file per lib
├─ test/               optional, section 10.3
└─ .github/workflows/release.yml
```

Inside a working copy the code calls libraries by the same relative paths it will have after install
(section 5.2). A developer runs code from a banix root where the package is installed in place
(`batget link`, section 8).

## 4. Markdown tables

`PACKAGE.md`, every page of the index, `INDEX.md` and `LOCK.md` share one format: Markdown that GitHub
renders for people and batget reads line by line. There is no second, machine-only format.

### 4.1 A record

A record starts at a level-one heading and ends before the next level-one heading or at the end of the file.

```md
# net-tools

Classic network configuration tools: ifconfig, route, netstat.

| field   | value |
|---------|-------|
| kind    | cli |
| version | 0.3.0 |
| bin     | `ifconfig` `route` `netstat` |
| depends | [core][] [bdb][] [net][] |

...any further text...

[core]: core.md
[bdb]: bdb.md
[net]: net.md
```

- The heading text is the package name.
- The first paragraph after the heading is the summary. It must fit on one line.
- The first table whose header row is `| field | value |` holds the fields. Other tables are ignored.
- Every field row is `| <field> | <value> |`. batget splits on `|`, trims spaces, and removes backticks.
- A list value is separated by spaces. A list item is either `` `name` `` or `[name][]`.
- Links use the reference form `[name][]` with the target at the bottom of the file: `[name]: name.md`.
  The inline form `[name](name.md)` is not allowed in the table, because `(` and `)` break `for ... in (...)`.
- A value must not contain `| ( ) % ! ^ & < > "`. CI rejects the file otherwise.
- Field names not listed in 4.2 are ignored, so new fields can be added without breaking older batget.

### 4.2 Fields

| field | where | meaning |
|---|---|---|
| `kind` | all | `cli`, `lib` or `meta` |
| `version` | all | `<major>.<minor>.<patch>` |
| `category` | all | one word for the catalog, such as `net`, `users`, `system`, `dev`, `compat` |
| `bin` | cli | bins; each has `bin/<bin>.cmd` |
| `lib` | cli, lib | libs; each has `lib/<lib>.cmd` |
| `depends` | all | packages that must be installed first |
| `replaces` | all | packages whose files this one may take over |
| `repo` | index | `[owner/repository][repo]`, target at the bottom |
| `ref` | index | the tag to install |
| `used by` | index | packages that depend on this one, filled by CI |
| `files` | index | see 4.3 |

### 4.3 File table

An index page lists every installable file with its hash in a second table, under the heading `## Files`:

```md
## Files

| file | sha256 |
|---|---|
| bin/ifconfig.cmd | 3f1c… |
| bin/route.cmd | 9a07… |
```

batget downloads each file from
`https://raw.githubusercontent.com/<owner>/<repository>/<ref>/<file>` and checks it with
`certutil -hashfile <file> SHA256` before it moves anything into place. No archive, so nothing to unpack,
and `curl` or `bitsadmin` is enough.

## 5. Code: calling convention

### 5.1 Variables

- No `setlocal` in any bin or lib. Results travel in the environment.
- A lib keeps its state in variables named `.<lib>.<name>` and removes them in `:.<lib>.clean`.
- A bin uses `.<short>.<name>`, where `<short>` is declared in the first comment of the file.
- `argc`, `argv[n]`, `argk[n]` are the only variables without a dot prefix. They belong to `argp`.
- A function returns its status in `ERRORLEVEL` and its values in variables named in its header comment.

### 5.2 Calling a lib

```bat
@call "%~dp0..\..\.balib\bdb\bdb.cmd" :.bdb.get "%.ifc.db%" "%.ifc.key%"
```

- The path goes straight to the `.cmd` of the owning package, not through the shim. `bac` relies on that
  path to find the block (section 10.1).
- The first argument is the label to run.
- Every lib file starts with a dispatcher, before its first label:

```bat
@rem public: .bdb.get .bdb.set .bdb.del .bdb.list
@for %%L in (:.bdb.get :.bdb.set :.bdb.del :.bdb.list) do @if "%~1" == "%%L" (@shift /1&@goto %%L)
@echo [bdb] library, not a command>&2&@exit /b 2
```

- The dispatcher shifts the label away, so a public block sees its own arguments as `%1`, `%2`, …
- A lib that is also a command (such as `argp file args...`) jumps to its command block instead of failing.
- Only blocks listed in the dispatcher are public. The rest are private to the lib.
- A public block ends with `@goto :eof`. It never jumps to a label outside its own file.
- Lines before the first label are not a block, so `bac` never copies the dispatcher into a singlefile.
- No user data travels as an argument of such a call: `call` would expand `%` again and double `^`.
  Values go through the environment.
- Code files use the `.cmd` extension. In a `.cmd` file every successful `set` resets `ERRORLEVEL` to `0`,
  so an exit code is kept in the variable `ERRORLEVEL` and turned into the real one only by `:.std.err.out`
  at the very end.
- Files are written with CRLF line ends. With LF only, `goto` and `call :label` miss labels.

### 5.3 Local blocks

Some blocks must run in the frame of the bin itself and are therefore copied into every bin that needs them,
instead of being called:

| block | why it must be local |
|---|---|
| `:.std.err.out` | sets the final exit code of the bin |
| `:.argp.parse` | reads `%1`, `%2`, … of the bin; through `call` the arguments would already be changed; then calls the `:arg[...]` handlers, which are labels of the bin |
| `:.argp.next`, `:.argp.stop`, `:.argp.take`, `:.argp.peek`, `:.argp.need`, `:.argp.fail` | the labels a handler jumps to; they return to the parse loop of the bin |

A lib names its local blocks in its header comment (`@rem local: .argp.parse .argp.next ...`) and carries
them itself, after its public blocks. `bac sync` copies the current version of each local block into the
source `.cmd` of a bin; CI fails if a bin carries an old copy. In a singlefile the copy from the lib replaces
the one in the bin, so they must be the same text.

### 5.4 Arguments (argp, second version)

The first version of `argp` jumps from the bin into the parser and from the parser back into handlers with
`goto`. That only works when everything is one file. The second version splits the work, and the handlers of
existing bins stay as they are:

1. The bin starts with `@goto .argp.parse`, as before.
2. The local `:.argp.parse` calls `argp.cmd :.argp.begin` (reset, temporary file, read the `:arg[...]`
   declarations of the bin), then captures each raw argument in the frame of the bin
   (`rem # %1 #` with echo on) and hands it to `argp.cmd :.argp.cap.post`, which stores it as
   `.argp.rw[n]` (word, quotes as `{q}`) and `.argp.rk[n]` (kind `p`, `q`, `e` or `j`).
3. The loop then calls `argp.cmd :.argp.step`. It matches words against the declarations, stores positional
   words in `argv[]`/`argk[]`, handles bundles (`-ab`), `--` and Windows options (`/O:value`), and comes back
   with `.argp.hit` (a handler label), `.argp.done` or `.argp.err`.
4. On a hit the bin runs `call :<handler>`. The handler leaves, as before, through:
   - `.argp.next`: return to the loop;
   - `.argp.take` / `.argp.peek` with `.argp.ret`: take or look at the next word, then `goto` back into the handler;
   - `.argp.stop`: end the program (help, version);
   - `.argp.need` / `.argp.fail`: print the error and end with `.argp.code`.
   The last two set `.argp.halt`; the loop sees it and ends the bin through `:.std.err.out`.
5. On `.argp.done` the loop cleans up and does `goto main`.

A handler must not end the bin by itself (`goto .std.err.out`): it runs inside `call`, so that would only
return to the loop. Declarations keep their current form, `:arg[-r][--remove]`.

The prototype (`whoami`, `bac`, two test bins) gives the same output, exit codes and environment as the first
version: in modular form, and as a `bac` singlefile.

## 6. Dependencies

### 6.1 Declaring

`depends` in `PACKAGE.md` lists packages, nothing else. No version ranges.

### 6.2 Checking

CI scans every `.cmd` of the package for `\.balib\<pkg>\` and fails when:

- a package is used in the code but missing from `depends`;
- a package is in `depends` but never used, unless the package is `meta`;
- a path names a file that the named package does not provide.

### 6.3 Resolving

`batget install a b c`:

1. Depth-first walk over `depends`, starting from each requested package.
2. `.bg.path.<pkg>=1` marks the current path; meeting it again is a cycle and stops with an error that prints the path.
3. `.bg.seen.<pkg>=1` marks finished packages; they are not walked twice.
4. A package leaves the walk after all its dependencies did. That order is the install order.
5. Before anything is written, every file of every package in the plan is checked against `status.db`.
   A file owned by another package stops the run, unless the new package lists that owner in `replaces`.

`batget remove a` refuses while an installed package depends on `a`, unless `--cascade` is given.
`batget autoremove` removes packages that were installed only as dependencies and are no longer needed.

### 6.4 Lock file

`LOCK.md` pins an exact set of packages:

```md
# lock

| package | ref | sha256 |
|---|---|---|
| core | v1.2.0 | 77ab… |
| bdb | v0.4.1 | c013… |
```

- The `sha256` column is the hash of the package's index page at that ref, so it covers every file hash.
- CI writes `LOCK.md` next to every singlefile release.
- `batget install --locked LOCK.md` installs exactly these refs or nothing.

## 7. The index (this repository)

### 7.1 Layout

```
batget-batchfile-repos/
├─ SPEC.md               this file
├─ README.md             catalog for people
├─ INDEX.md              every package record in one file
├─ packages/<pkg>.md     one page per package
├─ sources.md            repositories this index takes packages from
└─ .github/workflows/
```

Only CI writes `README.md`, `INDEX.md` and `packages/`. People edit `sources.md`, `SPEC.md` and the workflows.

### 7.2 A package page

A page is the package's `PACKAGE.md` with the index fields added by CI:

- `repo`, `ref`, `used by`, and the `## Files` table;
- `## Install`, with the `batget install` line;
- `## Commands`, with the output of `<bin> --help` for each bin;
- `## Singlefile`, with links to the release assets.

### 7.3 Catalog

`README.md` holds one table per `category`, sorted by name:

```md
## net

| package | version | summary |
|---|---|---|
| [iproute2][] | 0.2.0 | ip: devices, addresses, routes |
| [net-tools][] | 0.3.0 | ifconfig, route, netstat |
```

### 7.4 Sources

`sources.md` has one record:

```md
# sources

| field | value |
|---|---|
| owners | `slnknrr-dev` |
```

and one table of extra repositories that do not follow the naming rule:

```md
| package | repo |
|---|---|
| dlexe | slnknrr-dev/dlexe-cli-in-batchfile-for-sysadmin |
| nodeold | slnknrr-dev/nodeold-cli-in-batchfile-for-legacy |
```

An entry here overrides a repository with the same package name found by the naming rule.
Meta packages are records in `sources.md` with `kind` `meta` and `depends`.

### 7.5 Updating

The index workflow runs:

- on `repository_dispatch` of type `package-released`, sent by a package release (section 10.2);
- on a schedule, once a day, to pick up repositories found by the naming rule;
- by hand.

Each run rebuilds every page from the latest tag of each package, recomputes `used by`, `README.md` and
`INDEX.md`, checks every record against section 4, and commits only if something changed.
A package whose latest tag fails the checks keeps its previous page; the run log names the error.

## 8. batget

### 8.1 Commands

| command | does |
|---|---|
| `batget update` | download `INDEX.md` of every source into `.var/batget/lists/` |
| `batget search <word>` | match names and summaries |
| `batget show <pkg>` | print the package page as plain text |
| `batget install <pkg>...` | resolve, download, check, place files, write shims |
| `batget install --locked <file>` | install exactly the refs of a lock file |
| `batget remove <pkg>...` | remove files and shims of the packages |
| `batget autoremove` | remove packages no longer needed |
| `batget upgrade [<pkg>...]` | install newer refs from the lists |
| `batget list [--installed]` | list packages |
| `batget files <pkg>` | list files of an installed package |
| `batget owner <file>` | name the package that owns a file |
| `batget link <path>` | install a working copy in place, for development |
| `batget install --deps-only <path>` | install only what `<path>/PACKAGE.md` depends on |

Exit codes: `0` done, `1` nothing to do or not found, `2` usage error, `3` network or hash error,
`4` conflict or dependency error.

### 8.2 Configuration

`.ini/batget.ini`, keys in `bdb` form:

```ini
root=..
fetch=curl
proxy=
token.env=GITHUB_TOKEN
```

| key | meaning |
|---|---|
| `root` | banix root, relative to `.ini/` |
| `fetch` | `curl` or `bits` |
| `proxy` | passed to the fetcher |
| `token.env` | name of a variable that holds a GitHub token; used only for the API, never written anywhere |

`.ini/batget.d/<source>.list`, one source per file:

```ini
url=https://raw.githubusercontent.com/slnknrr-dev/batget-batchfile-repos/main/INDEX.md
priority=100
```

When two sources have a package with the same name, the higher `priority` wins.

### 8.3 State

| file | holds |
|---|---|
| `.var/batget/lists/<source>/INDEX.md` | last downloaded index |
| `.var/batget/status.db` | `pkg.<name>.ref`, `pkg.<name>.auto`, `own.<path>=<pkg>` |
| `.var/batget/info/<pkg>.files` | every path the package wrote, one per line |

`status.db` uses the `bdb` format, because it is read on every run and must be fast.

### 8.4 Without the index

If no list is present, `batget` can find a package by the naming rule through the GitHub API.
That costs one request per lookup and is limited to 60 requests an hour without a token, so it is a fallback only.

## 9. Ownership and removal

- Every file batget writes, including shims, is recorded as `own.<path>=<pkg>` and in `info/<pkg>.files`.
- `remove` deletes exactly the files in `info/<pkg>.files` and then the package folders if they are empty.
- Files a user created inside `.babin/<pkg>/` are left in place and reported.

## 10. Build and release

### 10.1 bac

`bac` (formerly `bapp`) builds a singlefile from a bin: `bac [-o out.bat] source.cmd`.

1. Rewrite the source into the output: every `"%~dp0..\..\.balib\<pkg>\<lib>.cmd" :<label>` becomes
   `:<label>`, and `<pkg>\<lib>` joins the queue unless it was seen before.
2. Take the next library from the queue, rewrite it the same way (its own calls join the queue), and embed it:
   every block of the library replaces a block of the same name in the output, or is inserted before the
   first `:.std.*` block; `:.std.*` blocks are added at the end if the output has none.
3. Repeat until the queue is empty.

Whole blocks are copied, not only the reached ones: simple, and the same rule `bapp` had.
The dispatcher is never copied (it is not a block). `bac` can build itself; the singlefile `bac.bat`
produces byte-identical output to the modular `bac.cmd`.

Other commands:

- `bac sync <file>` refreshes local blocks in a source file (section 5.3);
- `bac check <file>` fails if a block is missing, a local block is old, or a line is longer than 4000 characters.

### 10.2 Release workflow of a package

A reusable workflow lives in `slnknrr-dev/.github`; each package repository calls it from
`.github/workflows/release.yml` on tags `v*`.

1. Runner: `windows-latest`.
2. Download `batget.cmd` from raw GitHub at a fixed tag of the `batget` package. Never from `main`.
3. Create a banix root in the workspace and run `batget install --deps-only .` and `batget install bac`.
4. Run `batget link .`.
5. Check: `PACKAGE.md` format (section 4), `version` equals the tag, dependency scan (section 6.2),
   `bac check` on every bin, and `<bin> --help` exits with `0`.
6. Run `test/` if present.
7. Build every bin with `bac`.
8. Publish a GitHub release with `<bin>.bat` for each bin, `SHA256SUMS` and `LOCK.md`.
9. Send `repository_dispatch` `package-released` to `batget-batchfile-repos` with the package name and tag.

### 10.3 Tests

A package may have `test/<name>.cmd`. Each test runs from the banix root of the CI workspace and exits with `0`
on success. Tests must not need administrator rights or network access unless their name starts with `admin-`
or `net-`; CI skips those.

## 11. Bootstrap

A user with nothing installed runs, in the folder that will be the banix root:

```bat
curl -fsSLo batget.cmd https://raw.githubusercontent.com/<owner>/batget-cli-in-batchfile-for-pm_batget/<tag>/bin/batget.cmd
batget.cmd install batget
```

batget then installs itself as an ordinary package, writes `.ini/batget.ini` and a default source, and deletes the
downloaded copy.

## 12. Open questions

| question | options |
|---|---|
| Where batget lives | own repository `batget-cli-in-batchfile-for-pm_batget`, or inside `banix-system-in-batchfile-for-sysadmin` |
| Split of libs | `core` (`std`, `argp`), `bdb`, `wmi` (`cim`), `acct` (`acct`, `sidi`, `dom`), `net` (`ifname`), `sys` (`dt`, `ps`, `feat`) |
| `vendor` | own package, part of `screenfetch`, or a future `hwinfo` |
| `wireless-tools` | own package or part of `net-tools` |
| `shadow` or `passwd` | name of the package with `useradd` and `passwd` |
| Oldest Windows | `certutil -hashfile` needs Windows 7; XP would need another hash tool |
| Singlefile install | whether `batget install --single <pkg>` should place release `.bat` files instead of the modular layout |
