
# <!-- {{{ --> CONFIGURING NEOVIM FOR YOCTO DEVELOPMENT

Yocto Project Virtual Summit 2026.12

Anakin Childerhose

<!-- }}} -->

# <!-- {{{ --> TALK OVERVIEW

- Vim features
- Neovim features
- Language server configuration for language smart features for:
   autotools, bash, bitbake, bpftrace, cmake, devicetree,
   kconfig, make, meson, python, systemd, and wks
- My plugin's features
- Nix for managing Neovim dependencies

<!-- }}} -->

# <!-- {{{ --> NEOVIM

Neovim is a fork of Vim with native language server support and Lua.

<!-- }}} -->

# <!-- {{{ --> NEOVIM CONFIG

Neovim can be configured in either Lua or Vimscript:
```
~/.config/nvim/init.lua
~/.config/nvim/init.vim
```
Throughout this talk we will build up our init.lua

<!-- }}} -->

# <!-- {{{ --> VIM FEATURES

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

<!-- }}} -->

# <!-- {{{ --> VIM FEATURES: `'path'`

The answer is a Vim option called `'path'`.

Note that I use single quotes because that is Vim notation for options. See the
help with these:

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
:set path?
```
Or in Lua:
```lua
vim.o.path = ".,,**"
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

<!-- }}} -->

# <!-- {{{ --> VIM FEATURES: `'suffixesadd'`

The reason this works is thanks to another Vim option called `'suffixesadd'`:
```vim
:help 'suffixesadd'

" empty in *.md filetypes
:set suffixesadd?
```

This was likely already set by Vim plugins that came with your Neovim or Vim
installation.

You can see which Vim plugins have been loaded so far with the `:scriptnames`
command and we can use the `:filter` command to filter its output for the
string `bitbake`:

```vim
" see loaded vim or lua scripts
:scriptnames

" essentially just `scriptnames | grep bitbake`
:filter bitbake scriptnames

" paste the output:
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
    foo_1.2.3.bb doesn't work

Because its just adding the suffix and testing only that.

<!-- }}} -->

# <!-- {{{ --> VIM FEATURES: `:!` COMMANDS

The next Vim feature I want to point out for Yocto development is `:!`
commands.

This is a feature that allows you to pipe your highlighted text to a command.

This can be useful for taking a md5sum of a licence that makes up a portion of
a file:

```vim
:'<,'>!md5sum
```

Or populating SRC_URI from the output of `:'<,'>!find files`:

```bitbake
SRC_URI:append = " \

"
```

<!-- }}} -->

# <!-- {{{ --> VIM FEATURES: TERMINAL MULTIPLEXER

It is sick! Check it out!

```vim
:terminal
```

But that needs config as well.

It has completely replaced tmux for me.

<!-- }}} -->

# <!-- {{{ --> NEOVIM FEATURES: MAN PAGER

Neovim has a great man pager:

```vim
:Man
```

And by default in bitbake files its mapped to `K`:

```
openembedded-core/meta/recipes-multimedia/libpng/libpng_1.6.59.bb:49
```

Works in many languages out of the box like bitbake, C, C++, bash, etc.

Note that when you have a language server setup, Neovim rebinds `K` to hover.

<!-- }}} -->

# <!-- {{{ --> LANGUAGE SERVERS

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

You can find a list of some language servers at:

    https://microsoft.github.io/language-server-protocol/implementors/servers/

<!-- }}} -->

# <!-- {{{ --> LANGUAGE SERVERS

Microsoft created the Language Server Protocol (LSP) to abstract the language
smart features out of editors so that any editor can make use of those
features.

    https://microsoft.github.io/language-server-protocol/

*But VSCode for some reason requires language servers to have VSCode extensions
to make use of them. So now every language server needs a VSCode extension for
people to use it in VSCode.*

<!-- }}} -->

# <!-- {{{ --> EDITOR SUPPORT FOR LANGUAGE SERVERS

VSCode requires an extension to use language servers while Neovim can use
language servers directly without a plugin.

So typically with VSCode you install extensions to use language servers while
with Neovim you just install the language servers directly.

Neovim plugins are more used for functionality that you can't get from language
servers.

<!-- }}} -->

# <!-- {{{ --> LANGUAGE SERVER INSTALLATION

Language servers are just applications so they can be installed however you
typically install things on Linux.

I do recommend installing language servers via Nix since sometimes language
servers can have conflicting dependencies that Nix will just magically solve
for you.

<!-- }}} -->

# <!-- {{{ --> vscode-bitbake

Most of the language smart features are provided by the language server
`language-server-bitbake` from
[vscode-bitbake](https://github.com/yoctoproject/vscode-bitbake).

<!-- }}} -->

# <!-- {{{ --> LANGUAGE SERVER CONFIGURATION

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

So for `language-server-bitbake` it could look like this:

```lua
vim.lsp.config('bitbake', {
    cmd = { 'language-server-bitbake', '--stdio' },
    filetypes = { 'bitbake' },
    root_markers = { '.git' },
})
vim.lsp.enable('bitbake')
```

<!-- }}} -->

# <!-- {{{ --> EXAMPLE LSP CLIENT CONFIG

So for Yocto here is a possible list of language servers you could use:

```lua
local server_commands = {
    -- key: filetype value: command
    automake = { 'autotools-language-server' },
    awk = { 'awk-language-server' },
    sh = { 'bash-language-server', 'start' },
    bitbake = { 'language-server-bitbake', '--stdio' },
    c = { 'clangd' },
    cmake = { "neocmakelsp", "stdio" },
    cpp = { 'clangd' },
    dockerfile = { 'docker-language-server', 'start', '--stdio' },
    make = { 'make-ls' },
    meson = { 'mesonlsp', '--lsp' },
    python = { 'zuban', 'server' },
    systemd = { 'systemd-language-server' },
    yaml = { 'yaml-language-server', '--stdio' },

    -- my language servers
    bpftrace = { 'bpfls' },
    dts = { 'anakins-dtls' },
    kconfig = { 'kconfig-language-server' },
    wks = { 'wksls' },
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

Now we can check the health of our language server configs with the following
command:

```vim
:checkhealth vim.lsp
```

<!-- }}} -->

# <!-- {{{ --> USING YOUR LANGUAGE SERVERS

I recommend using the default keybindings for language servers since it makes
it easy to use when you don't have your full config like on someone else's
machine.

```vim
:help lsp-defaults
```

- autotools  openembedded-core/meta/recipes-extended/bzip2/bzip2/Makefile.am
- bitbake    openembedded-core/meta/recipes-graphics/wayland/weston_16.0.2.bb
- bpftrace   files/hello.bt
- c          openembedded-core/meta/recipes-devtools/qemu/qemu-helper/qemu-oe-bridge-helper.c
- cmake      openembedded-core/meta/lib/oeqa/sdkext/files/myapp_cmake/CMakeLists.txt
- devicetree openembedded-core/meta-selftest/recipes-test/ext-dtb/files/test-ext.dts
- kconfig    files/Kconfig
- make       openembedded-core/meta/lib/oeqa/sdkext/files/myapp/Makefile
- meson      openembedded-core/meta-selftest/recipes-test/cpp/files/meson.build
- python     openembedded-core/meta/lib/oeqa/utils/httpserver.py
- shell      openembedded-core/meta/recipes-core/initrdscripts/files/init-install-efi-testfs.sh
- systemd    openembedded-core/meta/recipes-connectivity/bind/bind/named.service
- wksls      openembedded-core/meta/files/wic/sdimage-bootpart.wks

<!-- }}} -->

# <!-- {{{ --> CONNECTING BITBAKE, BASH, AND PYTHON

The `vscode-bitbake` project has the language server but also client side code
that is specific to VSCode. The language server relies on some of these client
side features.

So to get more of these features in Neovim, Neovim needs some of that client
side code.

That's why I wrote my Yocto plugin `yocto.nvim`.

You can install the plugin with the new `vim.pack` builtin plugin manager:
```lua
vim.pack.add({
    "https://github.com/anakin4747/yocto.nvim"
})
```

The plugin will use `.vscode/settings.json` for configuring where to tell it
where your build folder is, where oe-init script is, and where bitbake is.

    ./openembedded-core/meta/recipes-devtools/perl/perl_5.44.0.bb
    ./openembedded-core/meta/recipes-multimedia/x264/x264_git.bb

<!-- }}} -->

