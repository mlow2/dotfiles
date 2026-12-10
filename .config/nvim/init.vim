" ==============================================================================
" >>>                         CORE NEOVIM SETTINGS                           <<<
" ==============================================================================
" Migrated from ~/.vimrc. Plain vim keeps its own config; this file is nvim's.

" --- Neovide (GUI only; terminal nvim skips this block) ---
" Window grid lives in ~/.config/neovide/config.toml (set columns here is halved on HiDPI).
if exists('g:neovide')
  let g:neovide_remember_window_size = v:false
  if exists('$TRIDACTYL_EDITOR')
    let g:neovide_opacity = 0.7
    let g:neovide_normal_opacity = 0.7
    " soft wrap instead of the 100-column hard wrap set further down
    autocmd VimEnter * set textwidth=0 wrap linebreak breakindent
  endif
  " Cmd shortcuts, per https://neovide.dev/faq.html#how-can-i-use-cmd-ccmd-v-to-copy-and-paste
  nnoremap <D-s> <Cmd>w<CR>
  inoremap <D-s> <Cmd>w<CR>
  vnoremap <D-s> <Cmd>w<CR>
  vnoremap <D-c> "+y
  nnoremap <D-v> <Cmd>call nvim_paste(getreg('+'), v:true, -1)<CR>
  inoremap <D-v> <Cmd>call nvim_paste(getreg('+'), v:true, -1)<CR>
  vnoremap <D-v> <Cmd>call nvim_paste(getreg('+'), v:true, -1)<CR>
  cnoremap <D-v> <C-R>+
  tnoremap <D-v> <Cmd>call nvim_paste(getreg('+'), v:true, -1)<CR>
  " Browser-style tab keys for nvim tab pages; Cmd-N stays Neovide's New Window.
  " Shifted brackets arrive as <D-{>/<D-}> or <D-S-[>/<D-S-]> depending on layout, so map both.
  nnoremap <D-t> <Cmd>tabnew<CR>
  inoremap <D-t> <Cmd>tabnew<CR>
  for s:k in ['<D-{>', '<D-S-[>']
    execute 'nnoremap ' . s:k . ' <Cmd>tabprevious<CR>'
    execute 'inoremap ' . s:k . ' <Cmd>tabprevious<CR>'
  endfor
  for s:k in ['<D-}>', '<D-S-]>']
    execute 'nnoremap ' . s:k . ' <Cmd>tabnext<CR>'
    execute 'inoremap ' . s:k . ' <Cmd>tabnext<CR>'
  endfor
  for s:n in range(1, 9)
    execute 'nnoremap <D-' . s:n . '> <Cmd>' . s:n . 'tabnext<CR>'
    execute 'inoremap <D-' . s:n . '> <Cmd>' . s:n . 'tabnext<CR>'
  endfor
  " Daily note: Neovide started with no file opens ~/notes/YYYY-MM-DD.md, and notes save themselves.
  " A second window gets a scratch buffer instead, since two instances writing one file lose text.
  lua << EOF
  local notes = vim.fn.expand('~/notes')
  local group = vim.api.nvim_create_augroup('daily_note', {})
  local function is_note(buf)
    return vim.api.nvim_buf_get_name(buf):find(notes .. '/', 1, true) == 1
  end
  vim.api.nvim_create_autocmd({ 'FocusLost', 'BufLeave', 'CursorHold', 'CursorHoldI', 'QuitPre', 'VimLeavePre' }, {
    group = group,
    callback = function()
      for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[b].modified and is_note(b) then
          vim.api.nvim_buf_call(b, function() vim.cmd('silent! update') end)
        end
      end
    end,
  })
  vim.api.nvim_create_autocmd('SwapExists', {
    group = group,
    pattern = notes .. '/*',
    callback = function()
      local pid = vim.fn.swapinfo(vim.v.swapname).pid
      if pid and pid > 0 and vim.api.nvim_get_proc(pid) then
        vim.v.swapchoice = 'q'
      end
    end,
  })
  vim.api.nvim_create_autocmd('VimEnter', {
    group = group,
    nested = true,
    callback = function()
      if vim.fn.argc() > 0 or vim.api.nvim_buf_get_name(0) ~= ''
          or vim.api.nvim_buf_line_count(0) > 1 or vim.fn.getline(1) ~= '' then
        return
      end
      vim.fn.mkdir(notes, 'p')
      pcall(vim.cmd.edit, vim.fn.fnameescape(notes .. '/' .. os.date('%Y-%m-%d') .. '.md'))
      if is_note(0) then
        vim.cmd('normal! G')
      else
        vim.notify("Today's note is open in another Neovide window; this is a scratch buffer.")
      end
    end,
  })
EOF
  " Zoom, per https://github.com/neovide/neovide/discussions/2301
  nnoremap <C-+> <Cmd>let g:neovide_scale_factor += 0.1<CR>
  vnoremap <C-+> <Cmd>let g:neovide_scale_factor += 0.1<CR>
  nnoremap <C-=> <Cmd>let g:neovide_scale_factor += 0.1<CR>
  vnoremap <C-=> <Cmd>let g:neovide_scale_factor += 0.1<CR>
  nnoremap <C--> <Cmd>let g:neovide_scale_factor -= 0.1<CR>
  vnoremap <C--> <Cmd>let g:neovide_scale_factor -= 0.1<CR>
  nnoremap <C-0> <Cmd>let g:neovide_scale_factor = 1.0<CR>
  vnoremap <C-0> <Cmd>let g:neovide_scale_factor = 1.0<CR>
endif

" --- General ---
" Markdown: fold on headings (za/zc/zo per section), code blocks and nested lists, files open unfolded.
" Treesitter folds, since g:markdown_folding counts # lines in code blocks as headings.
autocmd FileType markdown setlocal foldmethod=expr foldexpr=v:lua.vim.treesitter.foldexpr()
      \ foldtext=MarkdownFoldText() foldlevel=99

syntax on                  " Enable syntax highlighting
filetype plugin indent on   " Enable filetype-based indentation

" --- Line Numbers ---
set number                  " Absolute line number for current line
set relativenumber          " Relative line numbers for others

" --- Indentation ---
set tabstop=4               " Number of spaces a <Tab> counts for
set shiftwidth=4            " Spaces for each level of (auto)indent
set expandtab               " Use spaces instead of tabs
set smartindent             " Auto-indent new lines

" --- Text Wrapping ---
set textwidth=100           " Auto-wrap at 100 columns while typing
" Some ftplugins (c, vim, ...) strip 't' from formatoptions; re-add it after they run
autocmd FileType * setlocal formatoptions+=t
" Manual reformat: select text in visual mode and press gq to re-wrap it to
" textwidth. gqip re-wraps the current paragraph; gqq re-wraps the current line.

" --- Spelling ---
" On everywhere; in code the syntax limits it to comments and strings.
" ]s/[s jump, z= suggests, zg adds to the tracked word list below.
" Only where the runtime ships the English list, so no machine prompts to download one.
set spelllang=en_us
let &spell = !empty(globpath(&runtimepath, 'spell/en.utf-8.spl', 0, 1))
let s:spelladd = stdpath('config') . '/spell/en.utf-8.add'
let &spellfile = s:spelladd
" nvim reads only the compiled .spl, which is untracked; rebuild it after a pull or bootstrap.
if filereadable(s:spelladd) && getftime(s:spelladd) > getftime(s:spelladd . '.spl')
  silent! execute 'mkspell! ' . fnameescape(s:spelladd)
endif
autocmd BufWinEnter * if &buftype !=# '' | setlocal nospell | endif
autocmd TermOpen * unlet! b:scratch_text | setlocal nospell filetype=
" Unsaved scratch buffers count as plain text; naming one on save re-detects its type.
autocmd VimEnter,BufEnter * if @% ==# '' && &buftype ==# '' && &filetype ==# ''
      \ | let b:scratch_text = 1 | setlocal filetype=text | endif
autocmd BufWritePost * if exists('b:scratch_text') && @% !=# ''
      \ | unlet b:scratch_text
      \ | let &l:filetype = luaeval("vim.filetype.match({ buf = 0 }) or 'text'") | endif

" --- Paste ---
" Nothing to configure: nvim handles bracketed paste natively, and
" 'pastetoggle' was removed (E519), so the <F2> fallback is gone with it.

" --- Search ---
set ignorecase              " Case-insensitive search...
set smartcase               " ...unless uppercase letters are used
set incsearch               " Highlight while typing
set hlsearch                " Highlight search results

" --- Interface ---
set cursorline              " Highlight the current line
set scrolloff=10            " Keep 10 lines above/below cursor
set showcmd                 " Show incomplete commands
set wildmenu                " Enhanced command-line completion
set lazyredraw              " Redraw only when needed (faster)
set mouse=a                 " Enable mouse support

" --- Backups & Undo ---
" Kept out of ~/.vim so nvim and vim never write undo/swap files for the same
" source file in the same place.
set undofile                " Persistent undo
set undodir=~/.local/state/nvim/undodir
set backupdir=~/.local/state/nvim/tmp//
set directory=~/.local/state/nvim/tmp//

" --- Misc ---
set timeout
set timeoutlen=500          " Timeout for mapped sequences after <leader>

" ==============================================================================
" >>>                         CUSTOM KEY MAPPINGS                            <<<
" ==============================================================================

" --- Leader Key Setup ---
let mapleader = " "
nnoremap <Space> :noh<CR>   " Space clears search highlight

" --- Commenting ---
" No vim-commentary here: nvim ships gc/gcc as built-in default mappings.

" --- Safe Registers (Black Hole & Vault) ---
" Delete into the void (preserves clipboard)
nnoremap <leader>d "_d
vnoremap <leader>d "_d
" Paste the last explicitly yanked text
nnoremap <leader>P "0p
vnoremap <leader>P "0p

" --- Clipboard (Cross-Platform / SSH / macOS Bridge) ---
" Yank to system clipboard via clip: native locally, OSC 52 over SSH/tmux
vnoremap <leader>y y:call system('clip', @0)<CR>
nnoremap <leader>Y :.w !clip<CR><CR>

" ==============================================================================
" >>>                 LATEX & TEXT OBJECT CUSTOMIZATIONS                     <<<
" ==============================================================================

" --- 1. VISUAL MODE BINDS (The Text Objects) ---
" Inside math: jumps back after first $, swaps sides, jumps forward before second $
vnoremap i$ T$ot$
" Around math: jumps onto first $, starts visual, jumps onto second $
vnoremap a$ F$vf$

" --- 2. NORMAL MODE BINDS (Recursive - MUST BE 'nmap') ---
" Inside Math ($)
nmap ci$ vi$c
nmap di$ vi$d
nmap yi$ vi$y

" Around Math ($)
nmap ca$ va$c
nmap da$ va$d
nmap ya$ va$y

" --- 3. CUSTOM ACTIONS & OVERRIDES (Non-Recursive) ---
" Line navigation
nnoremap H ^
nnoremap L $
nnoremap j gj
nnoremap k gk
nnoremap Y y$
" Same motions in visual mode so a selection matches: vL selects to EOL, etc.
" (Y is left normal-only: in visual mode Y already yanks the selected lines.)
vnoremap H ^
vnoremap L $
vnoremap j gj
vnoremap k gk

" Operator-pending equivalents so things like cL and yH operate to the line edge.
" The `zz` recenter is dropped because it only makes sense for standalone motions.
" j/k are intentionally NOT remapped here: gj/gk are not linewise, so dj would
" delete a single display line instead of two whole lines.
onoremap H ^
onoremap L $

" Paragraph jumping with screen centering; keepjumps so hops stay out of the Ctrl-o list
nnoremap K <Cmd>execute 'keepjumps normal! ' .. v:count1 .. '{zz'<CR>
nnoremap J <Cmd>execute 'keepjumps normal! ' .. v:count1 .. '}zz'<CR>
vnoremap K {zz
vnoremap J }zz
onoremap K {
onoremap J }

" Swap mark keys: home-row ' jumps to the exact column, ` to the line
nnoremap ' `
nnoremap ` '
xnoremap ' `
xnoremap ` '
onoremap ' `
onoremap ` '

" File top/bottom jumping with screen centering
nnoremap gg ggzz
nnoremap G Gzz

" LaTeX Environment Jumpers with screen centering
nnoremap ]e /\\end{<CR>zz
nnoremap [e ?\\begin{<CR>zz
onoremap ]e /\\end{<CR>
onoremap [e ?\\begin{<CR>

" Fast inline math generation in Insert mode
inoremap $$ $$<Left>

" Search jumping with screen centering
nnoremap n nzz
nnoremap N Nzz

" Center the screen immediately after hitting Enter on a new search
cnoremap <expr> <CR> getcmdtype() =~ '[/?]' ? "<CR>zz" : "<CR>"

" ==============================================================================
" >>>                              MARKDOWN                                  <<<
" ==============================================================================

" Markdown folds are set in General

" gO outline window: <CR> jumps and closes the outline, q closes it
autocmd FileType qf if exists('w:qf_toc')
      \ | nnoremap <buffer> <CR> <CR><Cmd>lclose<CR>
      \ | nnoremap <buffer> q <Cmd>lclose<CR>
      \ | endif
