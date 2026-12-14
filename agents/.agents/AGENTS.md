# Global agent instructions

Applies to every harness (Claude Code, omo, Copilot CLI) in every repo. A repo's own
AGENTS.md or CLAUDE.md wins where they disagree.

## Context

- I'm Eskil, a developer at Møller (Norwegian automotive group), on macOS arm64.
- Stack: C#/.NET (ASP.NET Core), TypeScript/JavaScript, Terraform on Azure, Go, Lua,
  Liquid (Shopify themes).
- I work in Neovim inside the herdr multiplexer and review agent changes as a diff
  in Neovim, so keep diffs focused: no drive-by reformatting or unrelated renames.

## Version control

- Never commit, push, or open a PR unless I ask.
- If the repo has a `.jj` directory, use `jj`; otherwise use `git`.
- Commit messages: Conventional Commits, sentence case after the prefix, single line
  (`feat: Add retry to lead form submit`), unless the repo uses another convention.

## Code

- Use the repo's own formatter and linters: CSharpier only when
  `.config/dotnet-tools.json` lists it, Prettier from the project's `node_modules`,
  `terraform fmt`, gofumpt/goimports, Stylua.
- Look up library, framework, and Azure APIs with the Context7 MCP server before
  relying on memory.
- ASP.NET Core: `[ApiExplorerSettings(IgnoreApi = true)]` hides a controller or action
  from the OpenAPI/Swagger document (`IgnoreApi` defaults to `false`).

## Safety

- Never print, log, or commit secrets. Credentials come from Azure Key Vault via `az`.
- Ask before anything that changes shared infrastructure or data: `terraform apply`,
  `az` create/update/delete commands, database writes, or deploys.
