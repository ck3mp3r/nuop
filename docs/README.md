# Documentation

The documentation is published at <https://ck3mp3r.github.io/nuop/>.

Its sources are the markdown files in `docs/content/`, built with Zola and the `adidoks` theme:

- `docs/config.toml` — site configuration
- `docs/content/` — the pages, one directory per section
- `docs/themes/adidoks/` — theme (git submodule)

The example manifests and scripts stay in `docs/examples/`. The operator tooling loads scripts from that path, so the tree does not move.

Preview the site locally:

```bash
cd docs
nix develop --no-pure-eval .#zola --command zola serve
```
