+++
title = "Quick Start"
description = "Clone nuop, run the test suite, and pick a deployment mode."
weight = 1
draft = false
template = "docs/page.html"

[extra]
toc = true
+++

## Run nuop locally

```bash
git clone https://github.com/ck3mp3r/nuop.git
cd nuop
direnv allow    # Activates development environment
op-tests        # Run tests
```

## Pick a deployment mode

nuop supports two deployment modes. Pick the one that matches how you manage operator scripts.

| Mode | Scripts come from | Best for |
|------|-------------------|----------|
| [Standard mode](@/docs/deployment/standard-mode.md) | Baked into a custom container image | Most production deployments with a fixed set of operators |
| [Manager + Managed mode](@/docs/deployment/managed-mode.md) | Fetched at runtime from git sources declared on a `NuOperator` CR | Platform teams, multi-tenant clusters, runtime script updates |

Both modes share [automatic CRD installation](@/docs/deployment/crd-auto-installation.md): CRD manifests under `/sources/**/crds/` are installed and waited on before controllers start.

## Next steps

- [Architecture](@/docs/getting-started/architecture.md) — system design, components, and how the operator reconciles resources
- [Script Development Tutorial](@/docs/scripting/tutorial.md) — write your first operator script
- [Script API Reference](@/docs/scripting/api-reference.md) — config/reconcile/finalize protocol, exit codes, environment variables
