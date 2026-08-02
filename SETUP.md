# Wiring the two repositories together

Both repos are already `git init`-ed and committed locally. Two paths below:
test locally first, or go straight to GitHub.

---

## Option A — test locally before pushing (recommended)

A submodule source can be a local path, so you can prove the whole thing works
before either repo exists on GitHub.

```bash
cd card-api

# Git blocks the file:// transport for submodules by default (CVE-2022-39253),
# so allow it explicitly for this command.
git -c protocol.file.allow=always \
    submodule add ../core-framework-module modules/core

git commit -m "Add core-framework-module as a submodule at modules/core"

bal test     # compiles service.bal + modules/core, runs both test suites
bal run
```

In another terminal:

```bash
curl -s localhost:8080/cards/verify \
  -H 'Content-Type: application/json' \
  -d '{"cardNumber":"4539 1488 0343 6467"}'
```

When that works, push both repos and repoint the submodule at GitHub:

```bash
# push the framework first — the pointer must resolve
cd ../core-framework-module
git tag -a v1.0.0 -m "Card validation 1.0.0"
git remote add origin git@github.com:<you>/core-framework-module.git
git push -u origin main --tags

cd ../card-api
git submodule set-url modules/core git@github.com:<you>/core-framework-module.git
git submodule sync --recursive

# pin to the tag rather than a floating branch
cd modules/core && git fetch --tags && git checkout v1.0.0 && cd ../..

git add .gitmodules modules/core
git commit -m "Point submodule at GitHub, pin v1.0.0"
git remote add origin git@github.com:<you>/card-api.git
git push -u origin main
```

---

## Option B — push both first, then wire

```bash
cd core-framework-module
git tag -a v1.0.0 -m "Card validation 1.0.0"
git remote add origin git@github.com:<you>/core-framework-module.git
git push -u origin main --tags

cd ../card-api
git submodule add git@github.com:<you>/core-framework-module.git modules/core
cd modules/core && git checkout v1.0.0 && cd ../..
git add .gitmodules modules/core
git commit -m "Add core-framework-module pinned at v1.0.0"
git remote add origin git@github.com:<you>/card-api.git
git push -u origin main
```

---

## Verify the pin is real

```bash
git submodule status
#  a1b2c3d... modules/core (v1.0.0)
```

No leading `+` or `-` means the working tree matches the committed pointer.
`-` means uninitialised, `+` means it has drifted.

Confirm the pointer is stored as a gitlink, not as copied files:

```bash
git ls-tree HEAD modules/core
# 160000 commit a1b2c3d...    modules/core
```

Mode `160000` is the submodule marker. If you see `040000 tree`, the files got
committed into this repo and the submodule is not set up correctly.

---

## On Devant

- Add the component from the `card-api` repo.
- Grant the WSO2 GitHub app read access to `core-framework-module`, otherwise
  the submodule clone fails with a permissions error.
- **Leave "Pull Latest Submodules" OFF** to keep the pinned SHA. Its name
  implies `git submodule update --remote`, which takes the branch tip and
  overrides the pin.
- Run one build with the toggle off and confirm `modules/core` was populated.
  If the build fails because the module is missing, Devant only initialises
  submodules when the toggle is on — in which case you must pin by pointing the
  submodule at a branch that only ever holds released commits (e.g. a `release`
  branch you fast-forward on each tag), because `--remote` follows the branch.

---

## Proving the version pin works

The point of this PoC. After the first push:

```bash
# in core-framework-module: make a visible change and release it
cd core-framework-module
# ...edit card.bal...
git commit -am "Add JCB brand detection"
git tag -a v1.1.0 -m "1.1.0"
git push origin main --tags

# card-api still builds against v1.0.0 — nothing changed for it
cd ../card-api
bal test        # unchanged behaviour

# opt in when ready
cd modules/core && git fetch --tags && git checkout v1.1.0 && cd ../..
git commit -am "Bump core-framework-module to v1.1.0"
bal test        # new behaviour
```
