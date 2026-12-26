# Conspectus

[![CI](https://github.com/matteoserina/conspectus/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/matteoserina/conspectus/actions/workflows/ci.yml)

Conspectus is a plugin for the [Tern](https://tern.io) terminal that shows your [OpenSpec](https://openspec.dev) changes and specs in a native Tern panel.

## Features

- **OpenSpec Dashboard**: View all open changes, their progress, and artifacts
- **Spec Browser**: Browse project specifications and see which changes affect them
- **Native Integration**: Opens markdown files in Tern's native file blocks
- **Live Updates**: Automatically refreshes when changes are made
- **Keyboard Navigation**: Full keyboard support for efficient workflow

## Installation

Conspectus is installed as a Tern plugin. See the [Tern plugin documentation](https://tern.io/docs/plugins) for installation instructions.

## Independence Notice

**Conspectus is an independent project, not affiliated with Fission AI (OpenSpec) or Stencil Labs (Tern).**

## Upgrading

Conspectus is installed as a Tern plugin. There is no plugin registry, so
updates are pulled directly from this repository.

**Update to the latest release**

Run the install again with `--force` to pull the default branch:

```
tern plugin install github.com/matteoserina/conspectus --force
```

**Pin a specific version**

Clone a release tag and install that folder:

```
git clone --branch v0.1.0 github.com/matteoserina/conspectus
tern plugin install ./conspectus
```

See [CHANGELOG.md](CHANGELOG.md) for the list of changes in each release.

## Compatibility

Conspectus is tested against the following Tern and OpenSpec version combinations:

| Tern | OpenSpec | Status |
|------|----------|--------|
| 0.5.0+ | 2.4.1+ | Supported |

Older OpenSpec versions may work but are not guaranteed: the panel shows a warning when the installed OpenSpec is below the minimum supported version.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines.

## License

MIT License - see [LICENSE](LICENSE) for details.

## Code of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## Security

See [SECURITY.md](SECURITY.md) for vulnerability reporting.
