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
  - set path+=**
  - gf, v_gf
  - md5sum piping
  - !find
  - terminal multiplexer
- Neovim features
  - Man pager
  - Language server client
  - terminal multiplexer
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
- My plugin's features
  - oelint
  - language server integration
- Nix for managing Neovim dependencies

[Nix]: https://nixos.org/
[language-server-implementations]: https://microsoft.github.io/language-server-protocol/implementors/servers/
[vscode-bitbake]: https://github.com/yoctoproject/vscode-bitbake

---

<style scoped>
.editor-logos { display: flex; gap: 64px; justify-content: center; margin-top: 32px; }
.editor-logos img { height: 200px; width: auto; }
</style>

## Neovim

Neovim is a fork of Vim with native language server support and Lua.

<div class="editor-logos">
  <img src="theme/assets/vim-logo.svg" alt="Vim logo">
  <img src="theme/assets/neovim-logo.svg" alt="Neovim logo">
</div>

---

## Neovim Config

Neovim can be configured in either Lua or Vimscript:
```
~/.config/nvim/init.lua
~/.config/nvim/init.vim
```
Throughout this talk we will build up our init.lua

---

## Neovim Config

I'll start Neovim with no config file to start off
```sh
nvim -u NORC
```

But I do want to at least set this one option:

```vim
set termguicolors number
```

---

## Vim Features

Vim provides `gf` and `gF` to go to files under the cursor or `v_gf` and `v_gF`
for going to files highlighted with visual mode

---

## Vim Features

So here I can put my cursor over this filepath and press `gf` and it will open
that file:

```
openembedded-core/meta/recipes-multimedia/pulseaudio/pulseaudio_17.0.bb
```

I can do the same with highlighting the filepath first and then pressing `gf`.

Then I can jump back and forth with `<C-i>` and `<C-o>`.

---

## Vim Features

But now we can do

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

## Language Servers

Microsoft created the Language Server Protocol (LSP) to abstract the language
smart features out of editors so that any editor can make use of those
features.

https://microsoft.github.io/language-server-protocol/

*But VSCode for some reason requires language servers to have VSCode extensions
to make use of them. So now every language server needs a VSCode extension for
people to use it in VSCode.*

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

### Example LSP Client Config

<style scoped>
section { display: grid; grid-template-columns: minmax(0, 7fr) minmax(0, 5fr); column-gap: 32px; align-content: start; }
section > p { grid-column: 1 / -1; }
section pre { font-size: 0.55em; margin: 0; min-width: 0; width: 100%; box-sizing: border-box; }
section pre:last-of-type { align-self: start; }
</style>

So for Yocto here is a possible list of language servers you could use:

```lua
local server_commands = {
    -- key: filetype value: command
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

---

## Keybinding Glossary

- `<C-o>` jump out (think back arrow in browser)
- `<C-i>` jump in (think forward arrow in browser)
- `gf` go to file
- `gF` go to file respecting line number specified
- `v_gf` visual mode go to file
- `v_gF` visual mode go to file respecting line number specified
