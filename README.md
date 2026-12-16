# SDLC config

Valxel's deployment settings for the agentic SDLC tool ([valxel-platform/agentic-sdlc](https://github.com/valxel-platform/agentic-sdlc)).
Public and fair source, like the tool ([LICENSE](LICENSE), BSL 1.1). What steers the tool's agents
lives here and only here (ADR 0018): a change is a pull request, published as a signed config image
and rolled out as a release, evaluated before production. Which products exist is not here: that's
the private registry, [sdlc-register](https://github.com/valxel-platform/sdlc-register)
(`config/registry.yaml` stays until the tool reads the registry repo, T-211).

| File | What it sets |
| --- | --- |
| `config/personas/*.md` | Who each agent role is: its instructions. The rules every role must follow (untrusted text, the turn budget) are added by the tool's code, not here |
| `config/models.yaml` | Which model each agent role uses, its caps, fallbacks and second opinions, and the providers each data class may use |
| `config/inception.yaml` | Product inception: its documents, rubrics and diagrams |
| `config/plugins.yaml` | The agents' plugin and skill pins |
| `config/knowledge.yaml` | Where agents find design knowledge |
| `config/tools.yaml` | MCP servers (diagrams, work tracking, metrics) and the tools each data class may send content to |
| `config/evals.yaml` | What triggers the release evals, the bar, and the cases per phase |

This is the only copy of these files. The tool pins this repo (its `sdlc-config` submodule) for its
tests and as its image's default, and production runs the config image pinned in platform-foundation's
`releases.yaml`. The tool's other config (the golden path in `repos.yaml`, the template contract,
quality suites, egress, and files checked against its code) stays in the tool's own `config/`.

Product settings are not here: each product keeps them in its own `<product>-governance` repo, and
the platform rules are in `valxel-platform/sdlc-governance`.

## Using it

Check this repo out next to the tool and point the tool at it:

```bash
VALXEL_CONFIG_DIR=/path/to/sdlc-config/config
```

Which products exist comes from a registry of the deployment's own (`VALXEL_REGISTRY_FILE`;
Valxel's is the private sdlc-register). Without one, the tool uses its example registry and the
example governance tree.

## How it reaches the tool

On every merge to `main`, `publish.yml` builds this config into a signed image
(`ghcr.io/valxel-platform/sdlc-config`, files at `/config`). platform-foundation pins it by digest in
`gitops/clusters/tools/releases.yaml` (`sdlc_config_image`), and the tool's pods copy it into
`VALXEL_CONFIG_DIR` before they start (the chart's `configImage`). The tool proposes the pin's move
as a release pull request; the release is rehearsed, and when it changes what steers the models
(`models.yaml`, the rubrics, the plugin pin...) its evals run before a person merges it
(agentic-sdlc `valxel_sdlc.release_evals`). Nothing here runs until that pull request merges.

## No secrets

Tokens, keys and webhook secrets never go in this repo. They stay in environment variables or the
secret store, as listed in the tool's `.env.example`.
