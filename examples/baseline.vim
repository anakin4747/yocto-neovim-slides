set number nowrap nowrapscan virtualedit=all background=dark termguicolors nohlsearch

set foldmethod=marker

tnoremap <esc><esc> <C-\><C-n>
nnoremap <PageDown> zM/{{{<cr>zozt<C-y>
nnoremap <PageUp> zM?{{{<cr>zozt<C-y>

highlight! link Folded LineNr
