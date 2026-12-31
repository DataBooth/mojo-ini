# mojo-ini 🔥

**INI file parser and writer for Mojo** - Python `configparser` compatible

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-yellow.svg)](https://www.apache.org/licenses/LICENSE-2.0)
[![Mojo](https://img.shields.io/badge/Mojo-🔥-orange)](https://www.modular.com/mojo)
[![CodeQL](https://github.com/DataBooth/mojo-ini/workflows/CodeQL/badge.svg)](https://github.com/DataBooth/mojo-ini/actions/workflows/codeql.yml)

Parse and write INI configuration files in native Mojo with zero Python dependencies. Compatible with Python's `configparser` module for drop-in replacement in Mojo projects.

## Features

- ✅ **Python `configparser` Compatible** - Drop-in replacement for Python's standard library
- ✅ **Parser & Writer** - Both read and write INI files  
- ✅ **Classic INI Support** - Standard `key = value` syntax with `[sections]`
- ✅ **Extended Features** - Multiline values, inline comments, value interpolation
- ✅ **Multiple Dialects** - configparser (default) and classic INI modes
- ✅ **Comprehensive Tests** - Full test coverage
- ✅ **Zero Dependencies** - Pure Mojo implementation

**Status**: ✅ **Feature line v0.2.x** · **Forge package `0.10.0`** (Mojo 1.3) — production-ready parser/writer; see Roadmap for configparser parity

## Quick Start

**Parsing INI Files:**

```mojo
from ini import parse

var config = parse("""
[Database]
host = localhost
port = 5432
user = admin

[Server]
debug = true
timeout = 30
""")

# Access values
print(config["Database"]["host"])    # localhost
print(config["Database"]["port"])    # 5432
print(config["Server"]["debug"])     # true
```

**Writing INI Files:**

```mojo
from ini import to_ini

var data = Dict[String, Dict[String, String]]()
data["App"] = Dict[String, String]()
data["App"]["name"] = "MyApp"
data["App"]["version"] = "1.0"

var ini_text = to_ini(data)
print(ini_text)
# Output:
# [App]
# name = MyApp
# version = 1.0
```

See `examples/read_example.mojo` and `examples/write_example.mojo` for complete working examples.

## Installation

### Option 1: pixi / Mojo Forge (recommended)

```toml
channels = [
  "https://conda.modular.com/max",
  "conda-forge",
  "https://forge.mojolang.org",  # last on purpose
]
```

```bash
pixi add mojo-ini
# from ini import parse, to_ini
```

Requires Mojo `>=1.3.0,<1.4.0`. Package: [mojo-ini on Forge](https://prefix.dev/channels/mojo-forge/packages/mojo-ini).

### Option 2: Git Submodule

```bash
git submodule add https://github.com/databooth/mojo-ini vendor/mojo-ini
```

Then in your Mojo code:
```bash
mojo -I vendor/mojo-ini/src your_app.mojo
```

### Option 3: Direct Copy

```bash
cp -r mojo-ini/src/ini your-project/lib/ini
```

## Usage

### Basic Parsing

```mojo
from ini import parse

var config = parse("""
[DEFAULT]
base_url = https://example.com

[API]
endpoint = /api/v1
timeout = 30
""")

print(config["API"]["endpoint"])  # /api/v1
print(config["API"]["timeout"])   # 30
```

### File I/O

```mojo
from ini import parse_file, write_file

# Read from file
var config = parse_file("config.ini")

# Modify
config["Server"]["port"] = "8080"

# Write back
write_file("config.ini", config)
```

See `examples/file_io_example.mojo` for a complete example.

### Multiline Values

Indented lines are treated as continuations (Python configparser behavior):

```mojo
from ini import parse

var config = parse("""
[Database]
connection_string = postgresql://host:5432/db
    ?sslmode=require
    &timeout=10
""")

# Result: connection_string contains all three lines with newlines
print(config["Database"]["connection_string"])
# postgresql://host:5432/db
# ?sslmode=require
# &timeout=10
```

**Important:** Lines starting with whitespace are ALWAYS treated as continuations, not as new keys. This matches Python `configparser` behavior.

### Python configparser Compatibility

> ⚠️ **Coming in v0.3.0** - ConfigParser API with type converters planned for future release.

For now, all values are strings. Manual conversion:

```mojo
from ini import parse

var config = parse("...")

# Manual type conversion
var port = int(config["Server"]["port"])                    # Int
var debug = config["Server"]["debug"] == "true"            # Bool
var timeout = float64(config["API"]["timeout"])            # Float64
```

## Supported INI Features

### Classic INI (Default)
- `[section]` headers
- `key = value` pairs
- `# comments` and `; comments`
- Multiline values (indented continuation)
- Inline comments

### Extended (configparser mode)
- `[DEFAULT]` section for shared values
- Value interpolation: `%(var)s` references
- Type conversion helpers (getint, getboolean, etc.)
- Case-insensitive section/key names (optional)

## Known Limitations

### Indented Keys Not Supported

**By design**, keys with leading whitespace are treated as multiline value continuations:

```ini
# ❌ This does NOT create a key named "indented_key"
[Section]
key1 = value1
  indented_key = value2  # This becomes part of key1's value!
```

This matches Python `configparser` behavior. If you need indented keys, consider:
- **TOML**: Native support for nested tables ([mojo-toml](https://github.com/databooth/mojo-toml))
- **YAML**: Indentation-based structure
- **Remove indentation**: Keep all keys at column 0

### Tab-Indented Keys (Git Config Style)

Git config files use tabs before keys, which mojo-ini treats as continuations. To use Git configs:

```bash
# Convert tabs to standard format
sed 's/^\t//' .git/config > config.ini
```

Or manually remove leading tabs from keys.

## Python Compatibility

mojo-ini aims for high compatibility with Python's `configparser`:

| Feature | Python configparser | mojo-ini v0.2 |
|---------|-------------------|---------------|
| Basic key=value | ✅ | ✅ |
| [Sections] | ✅ | ✅ |
| [DEFAULT] | ✅ | 🚧 Planned |
| Multiline values | ✅ | ✅ |
| Inline comments | ✅ | ✅ |
| Value interpolation | ✅ | 🚧 Planned |
|| Type converters | ✅ | 🚧 Planned |
| Case insensitive | ✅ | 🚧 Planned |

## Development

### Setup

```bash
# Install pixi (if not already installed)
curl -fsSL https://pixi.sh/install.sh | bash

# Install dependencies
pixi install

# Verify Mojo version
pixi run mojo-version
```

### Testing

```bash
# Run all tests
pixi run test-all

# Run individual test suites
pixi run test-lexer
pixi run test-parser
pixi run test-writer
pixi run test-configparser

# Build package
pixi run build-package
```

### Benchmarks

```bash
# Benchmark mojo-ini performance
pixi run benchmark-mojo

# Compare with Python configparser
pixi run benchmark-python
```

## Roadmap

**Shipped baseline — package line `0.10.0` (Mojo 1.3 + Mojo Forge):** install with `pixi add mojo-ini` from [`https://forge.mojolang.org`](https://forge.mojolang.org) (list the Forge channel **last**). Import as `ini`.
- Feature line remains **v0.2.x** (parser/writer); Forge package version is **0.10.0**.
- Packaging notes: [ROADMAP.md](ROADMAP.md).

### Shipped (feature line v0.2.x)
- ✅ Basic INI parsing (sections, `key = value`)
- ✅ INI writer and file I/O helpers (`parse_file`, `write_file`)
- ✅ Comments (`#` / `;`), multiline values, inline comments
- ✅ Test suite (46 tests) and benchmarks
- ✅ Mojo 1.3 + Mojo Forge package `0.10.0`

### Near term (feature line v0.3.x)
- 🚧 `[DEFAULT]` section support
- 🚧 Value interpolation `%(var)s`
- 🚧 configparser-shaped API surface
- 🚧 Type converters (`getint`, `getboolean`, …)

### Later (feature line v0.4.x)
- 🚧 Case-insensitive mode
- 🚧 Git config dialect / tab-indented keys (documented workarounds today)
- 🚧 Advanced interpolation

### Quiet-path notes
- Prefer small, test-backed changes; avoid large docstring-only churn that has tripped CI before.
- Keep indented-key behaviour aligned with Python `configparser` (continuation, not new keys).

### Maintenance (shared family practice)
- Keep Mojo `>=1.3.0,<1.4.0` and Pixi **≥ 0.87** for local/CI Forge builds (build-api v7).
- Prefer `actions/checkout@v5` in GitHub workflows.
- Release ritual: merge packaging to default branch → bind trusted publisher to `publish-forge.yml` → tag **only** from `origin/main` (tag must match `workspace.version`).
- After each tag, smoke-test a **live** Forge install (not only `file://`).
- Dual-publish to modular-community only if existing consumers still need it; Forge is the primary channel.

## Documentation

- [CHANGELOG.md](CHANGELOG.md) - Version history and changes
- [docs/planning/](docs/planning/) - Technical documentation and design docs
- [examples/](examples/) - Usage examples

## Related Projects

- [mojo-toml](https://github.com/databooth/mojo-toml) - TOML 1.0 parser/writer for modern configs
- [mojo-dotenv](https://github.com/databooth/mojo-dotenv) - Environment variable management

Together these provide comprehensive configuration file support for Mojo! 🎯

## Contributing

Contributions welcome! Please:
1. Follow existing code style (see mojo-toml for reference)
2. Add tests for new features
3. Update documentation
4. Use Australian English for docs, US spelling for code

## License

Apache 2.0 License - see [LICENSE](LICENSE) file for details

---

Made with 🔥 by [DataBooth](https://github.com/databooth)
