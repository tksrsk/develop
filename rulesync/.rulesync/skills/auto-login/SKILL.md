---
name: auto-login
description: Automatically log in to web pages using predefined credentials matched by URL
targets: ["*"]
license: MIT
---

## What I do

Matches the current page URL against a credentials file and performs login using the corresponding username and password.

Credentials are defined in `credentials.yml` located alongside this skill.

### credentials.yml structure

```yaml
credentials:
  - name: <identifier>       # Referenced by sites
    username: <login user>
    password: <login password>

sites:
  - name: <display name>
    url: <URL pattern to match>
    credentials: [<credential name>, ...]  # Available credentials for this site
    note: <optional login instructions>
```

- Match the current page URL against `sites[].url`
- Use the first credential listed in `sites[].credentials` unless otherwise specified
- Follow `note` if present (e.g. tab selection)

## When to use me

Use when a login screen is displayed and the current URL matches an entry in the credentials file.

## Important Instructions

Use only the following `envim-browser` MCP tools for browser operations in an existing shared tab. If a required tool is unavailable or the intended tab cannot be verified, stop and report the issue. Never launch Docker, standalone Playwright, a separate browser, or any fallback automation.

1. Call `mcp__envim-browser__browser_tabs` with `{"action":"list"}`. Identify the intended login page by matching its URL against `sites[].url` in `credentials.yml`.
2. Call `mcp__envim-browser__browser_tabs` with `{"action":"select","index":N}`, replacing N with the tab index from the latest list. The Envim tab ID is a separate identifier.
3. Use `mcp__envim-browser__browser_snapshot` to confirm the selected URL and locate the login form. Follow the site's `note` if present. If it specifies a login tab, select it with `mcp__envim-browser__browser_click` and repeat the snapshot.
4. Only after confirming the URL and form, enter the selected username and password with `mcp__envim-browser__browser_fill_form`. Never include credentials in the user-facing response.
5. Submit with `mcp__envim-browser__browser_click` and check the result with `mcp__envim-browser__browser_snapshot`.
