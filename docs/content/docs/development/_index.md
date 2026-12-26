+++
title = "Development"
description = "Set up the development environment and work with the nuop codebase."
sort_by = "weight"
template = "docs/section.html"
weight = 5
draft = false
+++

This guide covers setting up your development environment and working with the Nushell Operator codebase.

## Prerequisites

- **Nix**: Install Nix with flakes support ([Determinate Systems installer](https://install.determinate.systems/) recommended)
- **direnv**: Install direnv for automatic environment activation ([installation guide](https://direnv.net/docs/installation.html))

## Quick Start

1. **Clone and enter the repository**:
   ```bash
   git clone https://github.com/ck3mp3r/nuop.git
   cd nuop
   direnv allow  # Automatically activates development environment
   ```

2. **Verify setup**:
   ```bash
   # Check tools are available
   cargo --version
   nu --version
   kind --version

   # Run tests
   op-tests
   ```

3. **Start local Kubernetes cluster**:
   ```bash
   kind-start  # Creates local cluster with proper configuration
   ```

## Development Environment

The project uses Nix flakes for reproducible development environments with two configurations:

- **Default shell** (`nix develop`): Full development environment with all tools
- **CI shell** (`nix develop .#ci`): Minimal environment for testing only

### Available Tools & Scripts

| Command | Description |
|---------|-------------|
| `op-build` | Build and load the operator Docker image into kind |
| `op-buildx` | Build and push multi-arch Docker images |
| `op-tests` | Run all tests (default profile) |
| `op-tests-ci` | Run all tests with the CI profile (JUnit XML) |
| `op-coverage` | Generate code coverage report ([docs](@/docs/development/coverage.md)) |
| `op-clippy` | Run Rust linter |
| `op-fmt` | Format Rust code |
| `op-crds` | Generate CRD manifests |
| `op-clean` | Clean cargo build artifacts |
| `op-run-standard` | Run operator in standard mode locally |
| `op-run-manager` | Run operator in manager mode locally |
| `op-run-managed` | Run operator in managed mode locally |
| `cluster-start` | Start colima and the kind cluster |
| `tilt-up` | Start colima, kind, and tilt |
| `tilt-down` | Stop tilt |
| `act-test` | Run the test workflow locally with act |
| `act-buildx` | Run the buildx workflow locally with act |

### Manual Environment Setup

If you prefer not to use direnv:

```bash
# Enter development shell manually
nix develop

# Or use the minimal CI shell
nix develop .#ci
```

## Building and Testing

```bash
# Build the operator
op-build

# Run all tests (includes script execution tests)
op-tests

# Run specific test modules
cargo nextest run --manifest-path operator/Cargo.toml config
cargo nextest run --manifest-path operator/Cargo.toml standard

# Generate coverage report
op-coverage
```

See [testing.md](@/docs/development/testing.md) for the test organization and [coverage.md](@/docs/development/coverage.md) for coverage tooling.

## Local Development Workflow

1. **Start the cluster**: `cluster-start` (starts colima + kind)
2. **Make code changes** in `operator/src/`
3. **Test changes**: `op-tests`
4. **Deploy with tilt**: `tilt-up` (builds the image, deploys the manager, and applies the managed example)
5. **Stop tilt**: `tilt-down`

## Nix Flake Structure

The project provides multiple development shells:

```bash
# Full development environment (default)
nix develop

# Minimal CI environment (faster, fewer dependencies)
nix develop .#ci

# Show all available outputs
nix flake show
```

### Checks

`nix flake check` builds the checks defined in `operator/nix/default.nix`:

- `nextest` — `cargo nextest run`, the full unit suite; Nushell is on `PATH`, so script-execution tests run
- `clippy` — `cargo clippy --locked --all-targets -- -D warnings`
- `fmt` — `cargo fmt -- --check`

Run a single check with `nix build .#checks.<system>.nextest` (substitute `clippy` or `fmt` for the others).

## Project Structure

```
.
├── operator/           # Rust operator crate
│   ├── src/nuop/       # Main operator code
│   │   ├── manager/    # Manager mode implementation
│   │   ├── reconciler/ # Core reconciliation logic
│   │   └── config.rs   # Configuration handling
│   ├── scripts/        # Example operator scripts
│   ├── test/           # Test files (mirrors src/ layout)
│   └── docker/         # Container build files
└── nix/                # Nix build configuration (repo root)
```

## Troubleshooting

### Nix / direnv Issues

- **Environment not active**: Run `direnv reload` or restart your shell
- **Build issues**: Ensure you're in the development shell (`direnv status`)
- **Test failures**: Ensure you've run `op-tests` inside the development environment

### Script Issues

**Test scripts locally:**
```bash
# Test script configuration
echo '{}' | nu docs/examples/your-script/scripts/mod.nu config

# Test with sample resource
cat test-resource.yaml | nu --stdin docs/examples/your-script/scripts/mod.nu reconcile
```

**Common script errors:**
- **"Script not found"** - Ensure `mod.nu` exists in script directory
- **"Invalid configuration"** - Check script config returns all required fields (name, group, version, kind)
- **Exit code issues** - Scripts should exit 0 (no changes) or 2 (changes made)

### General Kubernetes Troubleshooting

For general Kubernetes debugging, see:
- [Kubernetes Troubleshooting Guide](https://kubernetes.io/docs/tasks/debug/)
- [Debugging Pods](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/)
- [Debugging Services](https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/)

## Contributing

See [contributing.md](@/docs/development/contributing.md) for the PR process, code style, and commit conventions.
