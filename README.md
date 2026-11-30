
# <!-- {{{ --> Configuring Neovim for Yocto Development

Yocto Project Virtual Summit 2026.12

Anakin Childerhose

<!-- }}} -->

# <!-- {{{ --> Talk Overview

- Vim features
- Neovim features
- Language server configuration for language smart features for:
   autotools, bash, bitbake, bpftrace, cmake, devicetree,
   kconfig, make, meson, python, systemd, and wks
- My plugin's features
- Nix for managing Neovim dependencies

<!-- }}} -->

# <!-- {{{ --> Neovim

Neovim is a fork of Vim with native language server support and Lua.

<!-- }}} -->

# <!-- {{{ --> Neovim Config

Neovim can be configured in either Lua or Vimscript:
```
~/.config/nvim/init.lua
~/.config/nvim/init.vim
```
Throughout this talk we will build up our init.lua

<!-- }}} -->

# <!-- {{{ --> Vim Features

Vim provides `gf` and `gF` to go to files under the cursor or `v_gf` and `v_gF`
for going to files highlighted with visual mode.

So here I can put my cursor over this filepath and press `gf` and it will open
that file:

```
openembedded-core/meta/recipes-multimedia/pulseaudio/pulseaudio_17.0.bb
```

I can do the same with highlighting the filepath first and then pressing `gf`.

Then I can jump back and forth with `<C-i>` and `<C-o>`.

From there now we can also press `gf` on the included file:

```bitbake
require pulseaudio.inc
```

And it works as well but when we go to press `gf` on one of the file URIs:

```bitbake
SRC_URI = "http://www.freedesktop.org/software/pulseaudio/releases/${BP}.tar.xz \
           file://0001-client-conf-Add-allow-autospawn-for-root.patch \
```

It doesn't work. It creates a new file with that name. Why?

How come it worked for the inc file but not the patch?

The answer is a Vim option called `'path'`.

Note that I use single quotes because that is Vim notation for options. See the
help with:

```vim
:help options
:help 'option'
:help notation
```

We can see its value with the following command:
```vim
:set path?
```

We can get help with the following command to better understand what the value
of `'path'` means:
```vim
:help 'path'
```

My recommendation is to make `'path'` recursively search for files. That why it
will work for the file URI.

You can make `'path'` recursive by adding `**` to the list:
```vim
:set path+=**
```
Or in Lua like so:
```lua
vim.opt.path:append({ "**" })
```

Now let's try again:

```
openembedded-core/meta/recipes-multimedia/pulseaudio/pulseaudio_17.0.bb
```

Now that we have recursive `gf` and friends we have also unlocked some other
great Yocto features.

Let's go into this next file and see where else `gf` can be used:

```
openembedded-core/meta/recipes-multimedia/alsa/alsa-utils_1.2.16.bb:18
```

Putting your cursor on any bbclass and pressing `gf` now works to find the
associated bbclass file:

```bitbake
inherit autotools gettext pkgconfig manpages
```

The reason this works is thanks to another Vim option called `'suffixesadd'`:
```vim
:help 'suffixesadd'
:set suffixesadd?
```

This was likely already set by Vim plugins that came with your Neovim or Vim
installation.

You can see which Vim plugins have been loaded so far with the `:scriptnames`
command and we can use the `:filter` command to filter its output for the
string `bitbake`:

```vim
:filter bitbake scriptnames
" essentially just `scriptnames | grep bitbake`

" pastes the output:
:put =execute('filter bitbake scriptnames')
" 29: /nix/store/rfdfmw6rw9mj84g9kc8nkcmjfsxdm5wr-neovim-unwrapped-0976ce2/share/nvim/runtime/ftplugin/bitbake.vim
" 30: /nix/store/rfdfmw6rw9mj84g9kc8nkcmjfsxdm5wr-neovim-unwrapped-0976ce2/share/nvim/runtime/indent/bitbake.vim
" 32: /nix/store/rfdfmw6rw9mj84g9kc8nkcmjfsxdm5wr-neovim-unwrapped-0976ce2/share/nvim/runtime/syntax/bitbake.vim

" $VIMRUNTIME/share/nvim/runtime/ftplugin/bitbake.vim
" $VIMRUNTIME/share/nvim/runtime/indent/bitbake.vim
" $VIMRUNTIME/share/nvim/runtime/syntax/bitbake.vim

:help $VIMRUNTIME
```

So that now works for .bb and .bbclass extensions but not when there are
versions in the file path for .bb files. So this sometimes works for `DEPENDS`
and `RDEPENDS`.

    foo.bb works
    foo_git.bb doesn't work
    foo_%.bb doesn't work

The next Vim feature I want to point out for Yocto development is `:!`.

This is a feature that allows you to pipe your highlighted text to a command.

This can be useful for taking a md5sum of a licence that makes up a portion of
a file.

```vim
:'<,'>!find files

Or populating SRC_URI from the output of `:'<,'>!find files`

- md5sum piping
- !find
- terminal multiplexer

<!-- }}} -->

## Neovim Features

    - Man pager
    - Man pages without any config in bb files
    - Language server client
    - terminal multiplexer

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
