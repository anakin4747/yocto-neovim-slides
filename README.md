---
marp: true
theme: yp-summit
paginate: true
---

<!-- _class: title -->

# Configuring Neovim for Yocto Development

Yocto Project *Virtual* Summit 2026.12

---

Vim and Neovim have many great features that make it easy to move around Yocto
projects but require configuration to make full use of them. This talk will
cover how to configure Neovim to get language smart features for Yocto based
projects and general tips and tricks for efficient Yocto development in Vim and
Neovim.

This talk will cover how to configure Neovim to get language smart features for
Yocto based projects.

This talk will cover:

- Language server configuration for language smart features for the following
  languages:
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
  - systemd service files
  - etc
- Neovim integration for linting with oelint-adv
- Intelligent go to file features
- General Vim tips and tricks for Yocto development

[Nix]: https://nixos.org/
[language-server-implementations]: https://microsoft.github.io/language-server-protocol/implementors/servers/
[vscode-bitbake]: https://github.com/yoctoproject/vscode-bitbake

---

## vscode-bitbake

Most of the language smart features are provided by the language server
`language-server-bitbake` from [vscode-bitbake](vscode-bitbake).

---

## Neovim

Neovim is a fork of Vim with native language server support and Lua.

---

## Language Servers

Language servers provide editor agnostic language support providing common
language features like:
- hover
- go to definition
- go to type definition
- get references
- rename
- completion
- incoming and outgoing calls
- etc

You can find a list of some language servers at
[language server implementations](language-server-implementations).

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

I do recommend installing language servers via [Nix](Nix) since somethings
language servers can have conflicting dependencies that Nix will just magically
solve for you.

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

So for `language-server-bitbake` it would look like this:

```lua
vim.lsp.config('bitbake', {
    cmd = { 'language-server-bitbake', '--stdio' },
    filetypes = { 'bitbake' },
    root_markers = { '.git' },
})
vim.lsp.enable('bitbake')
```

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
    make = { 'make-language-server' },
    python = { 'zuban', 'server' },
    systemd = { 'systemd-language-server' },
    wks = { 'wksls' },
    yaml = { 'yaml-language-server', '--stdio' },
}

for filetype, command in pairs(server_commands) do
    vim.lsp.config(filetype, {
        root_markers = { '.git' },
        filetypes = { filetype },
        cmd = command,
    })
    vim.lsp.enable(filetype)
end
```
