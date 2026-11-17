# SDLC config

Valxel's deployment settings for the agentic SDLC tool ([valxel-platform/agentic-sdlc](https://github.com/valxel-platform/agentic-sdlc)).
The tool's own repo is public and ships fictional example products; this private repo holds the
real ones. Changes are pull requests.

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

## No secrets

Tokens, keys and webhook secrets never go in this repo. They stay in environment variables or the
secret store, as listed in the tool's `.env.example`.
