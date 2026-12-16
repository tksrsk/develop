---
name: update-neovim
description: Update the Neovim editor to the latest nightly build in the develop container when asked to update Neovim or nvim. Excludes plugin and configuration updates.
license: MIT
---

## What I do

Refresh the global mise-managed Neovim nightly used by the develop Dockerfile.

## When to use me

Use for editor updates in the develop container. If the user requests a stable or pinned release, follow their version choice outside this nightly workflow.

## Important Instructions

1. Run `mise current neovim`, `mise which nvim` and `nvim --version`. Record the first version line, including the commit hash. Check for project overrides if the active version differs from nightly.
2. Run the following from the home directory. The nightly tag stays the same across builds, so force a reinstall even when mise already lists it.

   ```bash
   cd "$HOME" &&
     mise use --global --force neovim@nightly &&
     mise reshim &&
     mise which nvim &&
     nvim --version
   ```

   Limit the update to Neovim. Leave other mise tools, the npm neovim provider, tree-sitter-cli, plugins and the Dockerfile unchanged.
3. Verify that the resolved binary belongs to the nightly installation. Recheck `nvim --version` in the original directory. If it differs, inspect `command -v nvim` and `mise current neovim` there and report any override without editing project settings.
4. Report the before and after version lines. If identical, say the build is unchanged. If a command failed, report the failing step and check whether `nvim --version` still works.
