# kriol.zed

Zed extension for Kriol.

This extension adds the Kriol language to Zed for `.kr` and `.kriol` files:
syntax highlighting, bracket matching, indentation and the outline.

The parser comes from `kriol-tree-sitter`, pinned to a commit in
`extension.toml`. `kriol.zed` does not copy the grammar, so the grammar
repository remains the single source of truth. The highlight queries live
here, because Zed reads its own capture names and pattern order.

## Requirements

- Zed (tested with 1.31)
- Git, so Zed can fetch the grammar

Zed compiles the grammar to WebAssembly by itself. It downloads the WASI SDK
the first time and needs no C compiler or Node.js.

## Installation

The extension is not in the Zed extension registry yet. Install it as a dev
extension:

```sh
git clone https://github.com/kriol-lang/kriol.zed
```

In Zed, open the command palette and run `zed: install dev extension`, then
choose the `kriol.zed` folder. Zed fetches `kriol-tree-sitter` at the pinned
commit and compiles it; the log shows `compiled grammar kriol`.

After a `git pull`, open Extensions (`cmd-shift-x`) and press **Rebuild** on
the Kriol extension.

## Configuration

Files ending in `.kr` or `.kriol` open as Kriol. To map another extension,
add it to your Zed `settings.json`:

```json
{
  "file_types": {
    "Kriol": ["krl"]
  }
}
```

Colours follow your theme. The queries use the standard captures
(`@keyword`, `@type.builtin`, `@function.builtin`, `@string`, ...), so any Zed
theme highlights Kriol without changes.

## Development

```sh
bun install
bun run test
```

`bun run test` reads the grammar repository and `rev` from `extension.toml`,
checks out that commit in `.cache/`, parses `test/fixtures/*.kr`, compiles
every query and checks the captures listed in `test/expected/`.

To follow a new grammar release, set `rev` in `extension.toml` to the new
`kriol-tree-sitter` commit, run `bun run test`, fix any query whose node
names changed, then press **Rebuild** in Zed.

## Verification

Open a `.kr` or `.kriol` file. The language picker in the status bar shows
`Kriol`, and the breadcrumb shows the current `fn` or `molda`.

## License

MIT. See [LICENSE](LICENSE).
