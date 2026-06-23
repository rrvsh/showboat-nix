# showboat-nix

A minimal Nix flake packaging Simon Willison's [`showboat`](https://github.com/simonw/showboat) CLI.

Showboat creates executable Markdown demo documents that combine prose, code blocks, and captured command output.

## Usage

Run directly from this flake:

```sh
nix run . -- --help
```

Build the package:

```sh
nix build
./result/bin/showboat --help
```

Run the app output explicitly:

```sh
nix run .#showboat -- --help
```

Enter a development shell with Go and the packaged `showboat` available:

```sh
nix develop
showboat --help
```

Run checks:

```sh
nix flake check --print-build-logs
```

## Flake outputs

- `packages.<system>.showboat`
- `packages.<system>.default`
- `apps.<system>.showboat`
- `apps.<system>.default`
- `checks.<system>.help`
- `checks.<system>.smoke`
- `devShells.<system>.default`

## Upstream references

- Showboat repository: <https://github.com/simonw/showboat>
- Showboat announcement: <https://simonwillison.net/2026/Feb/10/showboat-and-rodney/>
- PyPI package: <https://pypi.org/project/showboat/>

## Packaging notes

The package uses `buildGoModule` against upstream tag `v0.6.1` and verifies the built binary with:

- a basic help check that runs `showboat --help` and greps for the expected heading
- a smoke check that creates a demo document, appends a note, executes a command, and runs `showboat verify`
