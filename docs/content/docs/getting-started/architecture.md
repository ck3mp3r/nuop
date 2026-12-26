+++
title = "Architecture"
description = "System design, components, and how the operator reconciles resources."
weight = 2
draft = false
template = "docs/page.html"

[extra]
toc = true
+++

This document provides a comprehensive overview of the Nushell Operator (nuop) architecture, covering its design principles, component interactions, and operational modes.

## System Overview

The Nushell Operator enables building Kubernetes controllers using Nushell scripts instead of traditional programming languages. It bridges the gap between Kubernetes APIs and shell scripting by providing a framework for script-based reconciliation.

```mermaid
flowchart TB
    subgraph cluster["Kubernetes Cluster"]
        resources["Resources<br/>ConfigMaps, Secrets, etc"]
        operator["nuop Operator<br/>Pod(s)"]
        scripts["Nushell Scripts<br/>mod.nu files"]

        resources <--> operator
        operator --> scripts
    end
```

## Core Components

### 1. Operator Runtime

The core Rust application built on kube-rs that provides:

- **Kubernetes API Integration**: Watches and manages Kubernetes resources
- **Script Execution Engine**: Invokes Nushell scripts for reconciliation logic
- **Resource Management**: Handles finalizers, status updates, and error handling
- **Configuration Discovery**: Automatically discovers and loads operator scripts

**Key Files**:
- `src/main.rs` - Application entry point and mode selection
- `src/nuop/reconciler/` - Core reconciliation logic
- `src/nuop/config.rs` - Script discovery and configuration

### 2. Script Framework

Nushell scripts organized in a modular directory structure:

```
scripts/
├── operator-name/
│   ├── mod.nu          # Required entry point
│   ├── helpers.nu      # Optional helper functions
│   └── config.nu       # Optional configuration utilities
```

Each script implements three main functions:
- `main config` - Returns operator metadata and configuration
- `main reconcile` - Handles resource create/update events
- `main finalize` - Handles resource deletion events

### 3. Configuration System

**Static Configuration** (Standard Mode):
- Scripts bundled into container images
- Configuration defined in script metadata
- No external dependencies

**Dynamic Configuration** (Manager + Managed Mode):
- `NuOperator` CRDs define script sources and mappings
- Runtime script fetching from Git repositories
- Dynamic resource mapping configuration

## Operational Modes

### Standard Mode (Recommended)

```mermaid
flowchart TB
    subgraph operator["Standard Mode Operator"]
        discovery["Script Discovery<br/>/sources/*/mod.nu"] --> controllers["Resource Controllers<br/>one per script"]
        controllers --> api["Kubernetes API<br/>ConfigMaps, Secrets, CRDs"]
    end
```

**Flow**:
1. Operator starts and scans `/sources` directory
2. For each script directory containing `mod.nu`:
   - Executes `nu mod.nu config` to get metadata
   - Creates a controller for the specified resource kind
   - Starts watching resources matching the configuration
3. When resources change:
   - Executes `nu mod.nu reconcile` with the resource as YAML on stdin
   - Logs the script's stdout and stderr, and reads the exit code
   - Requeues the resource after the configured interval; the script itself changes the cluster

**Advantages**:
- Self-contained deployment
- No external dependencies
- Predictable behavior
- Faster startup

### Manager + Managed Mode

```mermaid
flowchart TB
    subgraph manager["Manager Mode"]
        crd["NuOperator CRD Watch"] --> controller["Manager Controller"]
        controller --> deployments["Managed Deployments<br/>one per NuOperator CR"]
    end

    subgraph managed["Managed Mode, per instance"]
        sources["Script Sources<br/>Git repos, volumes"] --> controllers["Resource Controllers<br/>per mapping"]
        controllers --> api["Kubernetes API<br/>mapped resources only"]
    end
```

**Flow**:
1. Manager watches for `NuOperator` CRDs
2. For each `NuOperator`:
   - Creates a managed deployment with specific configuration
   - Injects source and mapping configuration
3. Managed instances:
   - Fetch scripts from configured sources
   - Create controllers based on mappings
   - Execute reconciliation for mapped resources

**Advantages**:
- Dynamic script deployment
- Multi-tenant isolation
- Centralized management
- Runtime updates

## Script Execution Model

### 1. Configuration Phase

```mermaid
flowchart LR
    startup["Operator Startup"] --> nu["Nushell Interpreter"]
    nu --> config["mod.nu config"]
    config --> response["Configuration YAML<br/>name, kind, selectors"]
```

### 2. Reconciliation Phase

```mermaid
sequenceDiagram
    participant Event as Resource Change Event
    participant Nu as Nushell Interpreter (--stdin)
    participant Script as mod.nu reconcile

    Event->>Nu: resource as YAML on stdin
    Nu->>Script: reconcile
    Script-->>Nu: stdout, stderr, exit code
    Note over Nu: stdout logged at info, stderr at error<br/>0 = noop, 2 = changed
```

### 3. Finalization Phase

```mermaid
sequenceDiagram
    participant Event as Resource Deletion Event
    participant Nu as Nushell Interpreter (--stdin)
    participant Script as mod.nu finalize

    Event->>Nu: resource as YAML on stdin
    Nu->>Script: finalize
    Script-->>Nu: exit code 0
    Note over Nu: the operator removes the finalizer
```

## Resource Flow

### Standard Mode Resource Flow

```mermaid
flowchart TB
    created["Resource Created or Updated"] --> detected["Controller Detects Change"]
    detected --> exec["Execute Script: nu --stdin mod.nu reconcile, resource YAML on stdin"]
    exec --> read["Log stdout and stderr, then read the exit code"]
    read -->|Exit Code 0| noop["No changes: requeue after requeue_after_noop"]
    read -->|Exit Code 2| changed["Changes made: requeue after requeue_after_change"]
    read -->|Any other code| failed["Log error and requeue after 300 s"]
    noop --> applied["The script has applied its own cluster changes"]
    changed --> applied
    applied --> next["Schedule Next Reconciliation"]
    failed --> next
```

### Manager + Managed Mode Resource Flow

```mermaid
flowchart TB
    crd["NuOperator CRD Created or Updated"] --> deploy["Manager Controller Creates or Updates Deployment"]
    deploy --> start["Managed Instance Starts"]
    start --> fetch["Fetch Scripts from Sources"]
    fetch --> controllers["Create Controllers per Mapping"]
    controllers --> reconcile["Standard Reconciliation Flow"]
```

## Data Structures

### Script Configuration

```nushell
{
  name: "script-name",           # Unique identifier
  kind: "ConfigMap",             # K8s resource kind
  version: "v1",                 # API version
  group: "",                     # API group (optional)
  labelSelectors: {              # Label filtering (optional)
    "app": "my-app"
  },
  fieldSelectors: {},            # Field filtering (optional)
  finalizer: "example.com/finalizer",  # Cleanup handling (optional)
  namespace: null,               # Parsed, never read; the controller watches all namespaces
  requeue_after_change: 10,      # Requeue interval after changes (seconds)
  requeue_after_noop: 300        # Requeue interval when no changes (seconds)
}
```

### Resource Processing

**Input** (stdin, YAML):
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: example
  namespace: default
  labels: {...}
  annotations: {...}
data: {...}
```

**Output** (stdout): logged only. The script does not return a modified resource; it applies its changes to the cluster itself.

## Error Handling

### Script Execution Errors

1. **Exit code other than 0 or 2**: Script error
   - Log error message
   - Requeue after a flat 300 s (`error_policy` in `reconciler/controller.rs`)

2. **Script cannot start**: missing script file or `nu` process failure
   - Log error message
   - Requeue after a flat 300 s

3. **Script Timeout**: none. The operator sets no timeout on the script process

### Controller Errors

1. **Kubernetes API Errors**:
   - Network failures: Retry after a flat 300 s (`error_policy`)
   - Permission errors: Log and skip resource
   - Resource conflicts: Retry with fresh resource version

2. **Script Discovery Errors**:
   - Missing mod.nu: Log warning and skip directory
   - Invalid configuration: Log error and skip script
   - Permission errors: Log error and fail startup

## Performance Characteristics

### Resource Usage

**Standard Mode**:
- Memory: ~64MB base + script execution overhead
- CPU: Low baseline, spikes during reconciliation
- Storage: Container image size only

**Manager + Managed Mode**:
- Memory: Manager ~128MB + (Managed instances × ~64MB)
- CPU: Manager overhead + per-instance reconciliation
- Storage: Script fetching and caching

### Scalability

**Resource Watching**:
- Each script creates one controller
- Controllers use Kubernetes watch APIs (efficient)
- Resource filtering reduces event volume

**Reconciliation**:
- Scripts executed serially per resource
- Concurrent processing across different resources
- No built-in rate limiting (relies on Kubernetes)

### Bottlenecks

1. **Script Execution**: Nushell interpreter startup overhead
2. **Resource Updates**: Kubernetes API rate limits
3. **Git Fetching**: Network latency for script sources (managed mode)

## Security Model

### Process Isolation

- Scripts executed in subprocess (process isolation)
- No shared state between script executions
- Resource access limited by Kubernetes RBAC

### Container Security

- Runs as non-root user (UID 1000)
- Read-only root filesystem support
- Minimal container attack surface

### RBAC Integration

- ServiceAccount-based permissions
- Principle of least privilege
- Resource-specific access controls

### Script Security

- No direct filesystem access (beyond container)
- Environment variables for configuration
- Kubernetes client credentials via ServiceAccount

## Extension Points

### Custom Scripts

- Implement required functions: config, reconcile, finalize
- Use helper modules for complex logic
- Follow exit code conventions

### Resource Types

- Core Kubernetes resources (Pods, Services, etc.)
- Custom Resource Definitions (CRDs)
- Cluster-scoped and namespaced resources

### Integration Patterns

- External API integration via HTTP calls
- Database operations via connection tools
- File processing via volume mounts
- Secret management via Kubernetes Secrets

## Future Architecture Considerations

### Planned Enhancements

1. **Health Endpoints**: HTTP server for liveness/readiness probes
2. **Metrics Exposure**: Prometheus metrics for observability
3. **Leader Election**: High availability support
4. **Webhooks**: Admission and conversion webhook support
5. **Script Validation**: Static analysis and testing framework

### Scalability Improvements

1. **Parallel Execution**: Concurrent script execution
2. **Resource Caching**: Intelligent caching strategies
3. **Event Filtering**: Advanced filtering to reduce noise
4. **Batch Processing**: Group similar operations

### Security Enhancements

1. **Script Sandboxing**: Enhanced process isolation
2. **Code Signing**: Verify script authenticity
3. **Audit Logging**: Comprehensive operation logging
4. **Network Policies**: Restrict script network access

This architecture enables powerful script-based Kubernetes controllers while maintaining the flexibility and simplicity that makes Nushell attractive for automation tasks.
