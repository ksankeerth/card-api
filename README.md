# card-api

A Ballerina integration exposing a card verification endpoint. The validation
logic is **not** in this repo — it comes from `core-framework-module`, mounted
as a git submodule at `modules/core`.

## Endpoints

| Method | Path            | Body                        | Returns                                              |
|--------|-----------------|-----------------------------|------------------------------------------------------|
| POST   | `/cards/verify` | `{"cardNumber": "..."}`     | `{valid, brand, maskedNumber, reason}`               |
| GET    | `/cards/health` | –                           | `"OK"`                                                |

```bash
curl -s localhost:8080/cards/verify \
  -H 'Content-Type: application/json' \
  -d '{"cardNumber":"4539 1488 0343 6467"}'
# {"valid":true, "brand":"VISA", "maskedNumber":"************6467", "reason":null}

curl -s localhost:8080/cards/verify \
  -H 'Content-Type: application/json' \
  -d '{"cardNumber":"4539148803436468"}'
# {"valid":false, "brand":"VISA", "maskedNumber":"************6468",
#  "reason":"card number failed the Luhn checksum"}
```

The full card number is never returned or logged — only the masked form.

## Layout

```
card-api/
  Ballerina.toml
  service.bal
  tests/
  modules/
    core/          <-- git submodule -> core-framework-module, pinned to a tag
  .gitmodules
```

## First-time clone

`modules/core` is **empty** after a plain clone:

```bash
git clone --recurse-submodules <this-repo-url>
# or, after a plain clone:
git submodule update --init --recursive
```

## Upgrading the framework

```bash
cd modules/core
git fetch --tags
git checkout v1.1.0
cd ../..
git commit -am "Bump core-framework-module to v1.1.0"
```

The diff is one line: the old SHA replaced by the new one.

## Checking what is pinned

```bash
git submodule status
cd modules/core && git describe --tags
```

See `SETUP.md` for wiring the two repositories together from scratch.
