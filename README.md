# SDLC config

Valxel's deployment settings for the agentic SDLC tool ([valxel-platform/agentic-sdlc](https://github.com/valxel-platform/agentic-sdlc)).
Public and fair source, like the tool ([LICENSE](LICENSE), BSL 1.1). What steers the tool's agents
lives here and only here (ADR 0018): a change is a pull request, published as a signed config image
and rolled out as a release, evaluated before production. Which products exist is not here: that's
the private registry, [sdlc-register](https://github.com/valxel-platform/sdlc-register)
(`config/registry.yaml` stays until the tool reads the registry repo, T-211).

| File | What it sets |
| --- | --- |
| `config/registry.yaml` | Every product and shared lane: its GitHub org, governance repo, data class and API workspace; platform limits; where the platform constitution lives |
| `config/models.yaml` | Which model each agent role uses, and the providers each data class may use |
| `config/tools.yaml` | MCP servers (diagrams, work tracking) and the tools each data class may send content to |
| `config/quality.yaml` | Test and security suites, and the floors per data class |
| `config/knowledge.yaml` | Where agents find design knowledge |

Only what this deployment changes lives here. Any other config file (the golden path in
`repos.yaml`, the template contract, telemetry, plugins) comes from the tool's own `config/`, so
it can't fall behind the tool. Add a file here only to override the tool's version of it.

Product settings are not here: each product keeps them in its own `<product>-governance` repo, and
the platform rules are in `valxel-platform/sdlc-governance`.

## Using it

Check this repo out next to the tool and point the tool at it:

```bash
VALXEL_CONFIG_DIR=/path/to/sdlc-config/config
```

`registry.yaml` reads governance from GitHub (`governance.source: github`), so the tool needs a
GitHub token per org (`VALXEL_GITHUB_TOKEN__<ORG>`, or one `VALXEL_GITHUB_TOKEN`). For local work
against the example tree, leave `VALXEL_CONFIG_DIR` unset.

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
