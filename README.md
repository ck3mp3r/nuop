# Nushell Operator

⚠️ **Work in Progress** ⚠️

The Nushell Operator (nuop) enables you to build Kubernetes controllers using [Nushell](https://www.nushell.sh/) scripts instead of traditional programming languages.

## 📚 Documentation

- **[Documentation Site](https://ck3mp3r.github.io/nuop/)** - Full documentation, guides, and reference
- **[Architecture](docs/content/docs/getting-started/architecture.md)** - System design, components, and how the operator reconciles resources
- **[Development Guide](docs/content/docs/development/_index.md)** - Get started in minutes
- **[Script Development Tutorial](docs/content/docs/scripting/tutorial.md)** - Write your own operators
- **[Examples](docs/examples/README.md)** - Sample configurations and patterns
- **[Testing](docs/content/docs/development/testing.md)** - Test organization and how to run the suite

## 🚀 Quick Start

```bash
git clone https://github.com/ck3mp3r/nuop.git
cd nuop
direnv allow    # Activates development environment
op-tests        # Run tests
```

## ✨ Key Features

- **Script-based Controllers**: Define controllers using Nushell's powerful scripting
- **Multiple Deployment Modes**: Standard (recommended), Manager, and Managed modes
- **Flexible Resource Mapping**: Target any Kubernetes resource with selectors
- **Dynamic Sources**: Fetch scripts from Git repositories or container images

## How It Works

**Standard Mode (Recommended)**: Bundle Nushell scripts into container images. Scripts are automatically discovered and registered as controllers based on their metadata.

**Manager + Managed Mode**: Dynamic provisioning system where a manager watches `NuOperator` custom resources and creates managed operator deployments that fetch scripts from external sources.

See the [documentation site](https://ck3mp3r.github.io/nuop/) for detailed deployment approaches and architecture.

## Contributing

See our [Contributing Guide](docs/content/docs/development/contributing.md) for development setup and submission process.
