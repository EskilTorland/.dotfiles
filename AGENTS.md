# AGENTS.md — Dotfiles Repository

## Repository Overview

Personal dotfiles for a macOS ARM64 development environment. Manages configuration
for Neovim, Zsh, Herdr, Git, and Ghostty terminal. The directory layout is GNU
Stow-compatible: each tool gets a top-level directory mirroring its home-directory
target paths (e.g., `nvim/.config/nvim/` maps to `~/.config/nvim/`).

Primary development stack: C#/.NET, TypeScript/JavaScript, Lua, YAML, Liquid (Shopify).

## Directory Structure

```
.dotfiles/
  agents/.agents/skills/<name>/     # Agent skills shared by every harness (SKILL.md each)
  agents/.agents/AGENTS.md         # Global agent instructions shared by every harness
  agents/.agents/.skill-lock.json  # `npx skills` lock for third-party skills
  claude/.claude/                  # Claude Code: CLAUDE.md and skills link into agents/
  copilot/.copilot/                # Copilot CLI settings, MCP servers, instructions link
  omo/.omo/                        # omo model routing (omo.jsonc), settings, MCP servers
  ghostty/.config/ghostty/config   # Ghostty terminal config
  git/.gitconfig                   # Git identity, delta pager, merge settings
  git/.gitignore_global            # Global gitignore
  jj/.config/jj/config.toml       # Jujutsu (jj) VCS config
  mise/.config/mise/config.toml   # Global mise tools (node, terraform, tflint, k9s, yazi, gh-dash)
  nvim/.config/nvim/               # Neovim config (lazy.nvim)
    init.lua                       # Entry point: bootstraps lazy.nvim, sets leader
    lua/set.lua                    # Vim options (tabs, undo, numbers, scroll)
    lua/remap.lua                  # Key remappings
    lua/plugins/*.lua              # One file per plugin (lazy.nvim spec)
  herdr/.config/herdr/config.toml  # Herdr multiplexer config (prefix C-a, Kanagawa theme)
  scripts/projects.zsh             # fzf project picker (herdr popup on prefix+p)
  scripts/workspace.zsh            # Herdr workspace helpers used by the picker
  scripts/copilot-quota.sh         # Copilot usage for the herdr tab bar (via `gh api`)
  zsh/.zshrc                       # Zsh config (Oh My Zsh, P10k, aliases, tools)
  install_mac.sh                   # macOS bootstrap script (Homebrew)
  install_ubuntu.sh                # Ubuntu bootstrap script (apt)
```

## Build / Install / Setup Commands

There is no traditional build system. Setup is handled by platform-specific scripts.

```bash
# macOS setup (requires Homebrew, installs all dependencies)
chmod +x install_mac.sh
./install_mac.sh

# Ubuntu setup
bash install_ubuntu.sh

# Neovim plugins are managed by lazy.nvim — open Neovim and run:
:Lazy sync

# Herdr plugins are installed by install_mac.sh; apply config edits with:
herdr server reload-config

# Symlink a tool config into the home directory
stow -d ~/.dotfiles -t ~ nvim
```

## Testing

There are no tests for this dotfiles repository. The Neovim config includes
`neotest` with `neotest-dotnet` (xUnit) for running tests in external projects.

## Linting and Formatting

Formatting is configured inside Neovim via `conform.nvim` (`lua/plugins/conform.lua`)
with format-on-save. There is no CI or pre-commit enforcement.

| Language     | Formatter/Linter | Notes                                    |
|--------------|------------------|------------------------------------------|
| Lua          | Stylua           | Tabs, double quotes, trailing commas     |
| JS/TS        | Prettier         | Uses project-local `./node_modules/.bin` |
| YAML         | Prettier         | 2-space tab width                        |
| Liquid       | Prettier         | With `@shopify/prettier-plugin-liquid`   |
| Go           | goimports, gofumpt |                                        |
| Terraform    | terraform fmt    |                                          |
| C#           | CSharpier        | Only when the repo's dotnet tool manifest has it |
| JS/TS (lint) | ESLint           | ESLint language server (Mason)           |

No `.editorconfig`, `.shellcheckrc`, or pre-commit hooks exist in this repo.

## Code Style — Lua (Neovim Config)

- **Indentation:** Tabs (stylua default). Do not use spaces.
- **String quotes:** Always double quotes (`"string"`), never single quotes.
- **Trailing commas:** Always include trailing commas in table literals.
- **Plugin files:** Each file in `lua/plugins/` returns a table of lazy.nvim specs:
  ```lua
  return {
  	{
  		"author/plugin-name",
  		dependencies = { "dep/plugin" },
  		opts = { ... },
  	},
  }
  ```
- **Config patterns** (in order of preference):
  1. `opts = { ... }` — declarative, for simple configs
  2. `config = function() ... end` — imperative, for complex setup
  3. `config = function(_, opts) ... end` — hybrid when both are needed
  4. `config = true` — when defaults suffice
- **Requires:** Use `require("module")` with double-quoted strings.
- **Comments:** `--` prefix. TODOs use `--TODO:` (no space after `--`).

## Code Style — Shell Scripts (Bash/Zsh)

- **Shebang:** `#!/bin/bash` for scripts. No shebang for sourced configs (`.zshrc`).
- **Indentation:** 2 spaces.
- **Variable naming:**
  - `UPPER_SNAKE_CASE` for exported/environment variables and constants
  - `lower_snake_case` for local/function-scoped variables
- **Function naming:**
  - `lower_snake_case` for utility functions (e.g., `command_exists`)
  - `_underscore_prefix` for framework integration functions (e.g., `_fzf_comprun`)
  - `lowercase` for short user functions (e.g., `projects`, `ghd`)
- **Quoting:** Always double-quote variable expansions (`"$HOME"`, `"$var"`).
- **Command substitution:** Always use `$()`, never backticks.
- **Idempotency:** Guard installs with `command -v <tool> &> /dev/null` or
  `[ ! -d "..." ]` checks before installing or cloning.
- **Error handling:** No `set -e` or `set -o pipefail` is used.
  Suppress expected errors with `2>/dev/null`.
- **Comments:** `# Comment text` with a space after `#`. Comments go above code.

## File and Directory Naming

- All lowercase for directories and files.
- Hyphens (`-`) as word separators in Lua plugin filenames:
  `herdr-navigation.lua`, `dap-ui.lua`, `render-markdown.lua`.
- Single-word filenames where possible: `lsp.lua`, `snacks.lua`, `trouble.lua`.
- Install scripts follow `install_<platform>.sh` pattern.
- Top-level directories match the tool they configure: `nvim/`, `zsh/`,
  `git/`, `herdr/`, `ghostty/`.

## Commit Message Conventions

Use Conventional Commits format. Sentence case after the prefix. Single line.

```
feat: Add Ghostty terminal configuration file
fix: Resolve lazy.nvim initialization circular dependency
refactor: Simplify Neotree configuration and update toggle keymap
chore: Update tools and plugin lockfile
```

Prefixes: `feat:`, `fix:`, `refactor:`, `chore:`, `docs:`, `style:`.

## Secrets and Sensitive Files

- `.env` contains API keys and is gitignored. **Never commit secrets.**
- `.claude/` is gitignored (Claude Code local config).
- `git/.gitignore_global` ignores `.aider*` files globally.

## Key Architecture Patterns

- **Stow-compatible layout:** Each tool directory mirrors the home-directory
  structure. `nvim/.config/nvim/init.lua` maps to `~/.config/nvim/init.lua`.
- **Neovim plugin organization:** One file per plugin in `lua/plugins/`, each
  auto-discovered by lazy.nvim via `{ import = "plugins" }` in `init.lua`.
- **Leader key:** Space (`<leader>` = `" "`), set in `init.lua` before plugins load.
- **Color theme:** Kanagawa (Wave) across Neovim, Ghostty, herdr, bat, and the
  projects picker.
- **Herdr:** Terminal multiplexer, prefix `C-a`. `nvim-herdr-navigation` (Neovim
  plugin plus the `local.vim-navigator` herdr plugin) gives Ctrl+hjkl navigation
  across Neovim splits and herdr panes.
- **LSP servers:** Managed by Mason. Configured in `lua/plugins/lsp.lua`.
- **DAP (debugging):** netcoredbg for .NET on macOS ARM64, with VS Code
  `launch.json` support. Config across `dap.lua`, `dap-ui.lua`, `dap-mason.lua`.
- **AI tools:** GitHub Copilot via `copilot.lua` (completions through blink.cmp,
  next edit suggestions through `sidekick.nvim`). `sidekick.nvim` also runs CLI
  agents in a split: `<leader>ac` Claude Code, `<leader>ao` omo.
- **Reviewing agent changes:** `codediff.nvim` (`<leader>gd`) shows a live,
  VS Code style diff of the working tree that updates as agents edit files.
- **Agent configs:** Global instructions live in `agents/.agents/AGENTS.md`,
  linked as `~/.claude/CLAUDE.md` (also read by omo) and
  `~/.copilot/copilot-instructions.md`. The `claude` and `omo` packages stow
  Claude Code and omo settings, model routing, and MCP servers.
- **Agent skills:** One harness-agnostic folder. The `agents` package stows
  `~/.agents` as a symlink into the repo, so `~/.agents/skills` (read natively
  by omo and Copilot CLI) is the repo. Claude Code gets `~/.claude/skills ->
  ../.agents/skills`. Add skills by creating `agents/.agents/skills/<name>/SKILL.md`
  or with `npx skills add <repo> -g`, which writes straight into the repo. The
  `herdr` skill is `herdr --skill` output; regenerate it after `herdr update`.
- **Zsh workflow:** Oh My Zsh + Powerlevel10k. Key tools: fzf, fd, bat, eza,
  zoxide, delta. Custom `projects()` for fzf-powered herdr workspace switching.
  `y` opens yazi and cds into its last directory on quit.
- **Tool versions:** mise manages node and terraform (replacing nvm and tfenv)
  plus tflint, terraform-docs, k9s, yazi and gh-dash. Repo `.nvmrc` and
  `.terraform-version` pins are honored. herdr popups: `prefix+d` gh-dash,
  `prefix+y` yazi.