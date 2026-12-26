+++
title = "nuop documentation"
description = "Documentation for the Nushell Operator."
sort_by = "weight"
template = "index.html"

[extra]
lead = "nuop builds Kubernetes controllers from Nushell scripts. Write a mod.nu, declare the resources to watch, and the operator runs it on every change."
url = "/docs/getting-started/quick-start/"
url_button = "Quick start"
repo_url = "https://github.com/ck3mp3r/nuop"
repo_license = "MIT"
repo_version = "GitHub v0.3.0"

[[extra.list]]
title = "Script-based controllers"
content = "Define a controller in Nushell: a config record names the resource kind, selectors, finalizer and requeue intervals, and the reconcile and finalize commands do the work."

[[extra.list]]
title = "Three deployment modes"
content = "Standard mode bundles scripts into an image. Manager + Managed mode provisions operators from NuOperator custom resources and fetches scripts from git sources."

[[extra.list]]
title = "Flexible resource mapping"
content = "Target any Kubernetes resource, core or custom, with label and field selectors."

[[extra.list]]
title = "Dynamic sources"
content = "Scripts and CRDs can come from container images or git repositories. CRD manifests under /sources/**/crds/ are installed before controllers start."
+++
