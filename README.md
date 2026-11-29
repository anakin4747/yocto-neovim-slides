---
marp: true
theme: yp-summit
paginate: true
---

<!-- _class: title -->

# Configuring Neovim for Yocto Development

Yocto Project Virtual Summit 2026.12

---

<style scoped>
ul ul { columns: 3; }
</style>

# Talk Overview

- Vim features
- Neovim features
- My plugin's features
- Language server configuration for language smart features for:
  - Bash
  - Bitbake
  - CMake
  - Devicetree
  - Kconfig
  - Make
  - Meson
  - Python
  - WKS
  - autotools
  - bpftrace
  - systemd
- Neovim integration for linting with oelint-adv
- Nix for managing Neovim dependencies

[Nix]: https://nixos.org/
[language-server-implementations]: https://microsoft.github.io/language-server-protocol/implementors/servers/
[vscode-bitbake]: https://github.com/yoctoproject/vscode-bitbake

<!--

what you can do with one and what you can do with the other
plain vim and language server and plugin

like how you did for your neovim talk
-->

---

<style scoped>
.editor-logos { display: flex; gap: 64px; justify-content: center; margin-top: 32px; }
.editor-logos img { height: 200px; width: auto; }
</style>

## Neovim

Neovim is a fork of Vim with native language server support and Lua.

The maintenance Neovim and Vim overlap

<div class="editor-logos">
  <img src="theme/assets/vim-logo.svg" alt="Vim logo">
  <img src="theme/assets/neovim-logo.svg" alt="Neovim logo">
</div>

---

## vscode-bitbake

Most of the language smart features are provided by the language server
`language-server-bitbake` from [vscode-bitbake].

---

## Language Servers

<style scoped>
ul { columns: 2; }
</style>

Language servers provide editor agnostic language support providing common
language features like:
- hover
- go to definition
- go to type definition
- get references
- rename
- completion
- diagnostics
- code actions (quick fix)

You can find a list of some language servers at
[language server implementations][language-server-implementations].

---

### Editor Support for Language Servers

VSCode requires an extension to use language servers while Neovim can use
language servers directly without a plugin.

So typically with VSCode you install extensions to use language servers while
with Neovim you just install the language servers directly.

Neovim plugins are more used for functionality that you can't get from language
servers.

---

### Language Server Installation

Language servers are just applications so they can be installed however you
typically install things on Linux.

I do recommend installing language servers via [Nix] since sometimes language
servers can have conflicting dependencies that Nix will just magically solve
for you.

---

### Language Server Configuration

Essentially to start a language server you just need to tell your editor how to
run the language server, where to run it, and what filetypes this language
server is for.

In recent Neovim this can be done like so:

```lua
vim.lsp.config('foo_client_config', {
    cmd = { 'command', 'to', 'run', 'server' },
    filetypes = { 'foo' },
    root_markers = {
        'files that indicate the root of a project in this language'
    },
})
vim.lsp.enable('foo_client_config')
```

---

So for `language-server-bitbake` it could look like this:

```lua
vim.lsp.config('bitbake', {
    cmd = { 'language-server-bitbake', '--stdio' },
    filetypes = { 'bitbake' },
    root_markers = { '.git' },
})
vim.lsp.enable('bitbake')
```

---

<style scoped>
section { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); column-gap: 32px; align-content: start; }
section > p { grid-column: 1 / -1; }
section pre { font-size: 0.55em; margin: 0; min-width: 0; width: 100%; box-sizing: border-box; }
section pre:last-of-type { align-self: start; }
</style>

So for Yocto here is a list of language servers you could use:

```lua
local server_commands = {
    automake = { 'autotools-language-server' },
    awk = { 'awk-language-server' },
    sh = { 'bash-language-server', 'start' },
    bitbake = { 'language-server-bitbake', '--stdio' },
    bpftrace = { 'bpfls' },
    c = { 'clangd' },
    cmake = { "neocmakelsp", "stdio" },
    cpp = { 'clangd' },
    dockerfile = { 'docker-language-server', 'start', '--stdio' },
    dts = { 'anakins-dtls' },
    kconfig = { 'kconfig-language-server' },
    make = { 'make-ls' },
    python = { 'zuban', 'server' },
    systemd = { 'systemd-language-server' },
    wks = { 'wksls' },
    yaml = { 'yaml-language-server', '--stdio' },
}
```

```lua
for filetype, command in pairs(server_commands) do
    vim.lsp.config(filetype, {
        root_markers = { '.git' },
        filetypes = { filetype },
        cmd = command,
    })
    vim.lsp.enable(filetype)
end
```
