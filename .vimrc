" ==============================================================================
" >>>                          CORE VIM SETTINGS                             <<<
" ==============================================================================

" --- General ---
set nocompatible            " Don't be Vi-compatible
syntax on                   " Enable syntax highlighting
filetype plugin indent on   " Enable filetype-based indentation

" --- Line Numbers ---
set number                  " Absolute line number for current line
set relativenumber          " Relative line numbers for others

" --- Indentation ---
set tabstop=4               " Number of spaces a <Tab> counts for
set shiftwidth=4            " Spaces for each level of (auto)indent
set expandtab               " Use spaces instead of tabs
set smartindent             " Auto-indent new lines

" --- Paste (bracketed paste) ---
" Stop pasted text (Cmd-V) from cascading its indentation or gaining phantom
" comment leaders. Bracketed paste lets Vim recognize a paste and suspend
" autoindent/smartindent + formatoptions for its duration. Vim 8+ does this
" automatically once these terminal codes are set; under tmux/screen they are
" often not auto-detected, so set them explicitly. (nvim/GUI handle paste
" natively, so skip them.)
if has('patch-8.0.0238') && !has('nvim') && !has('gui_running')
  let &t_BE = "\<Esc>[?2004h"   " enable bracketed paste while Vim runs
  let &t_BD = "\<Esc>[?2004l"   " disable it on exit
  let &t_PS = "\<Esc>[200~"     " what the terminal sends just before a paste
  let &t_PE = "\<Esc>[201~"     " ...and just after
endif
" Manual fallback for terminals without bracketed paste: <F2> toggles paste mode.
if exists('&pastetoggle')
  set pastetoggle=<F2>
endif

" --- Spelling ---
" On everywhere; in code the syntax limits it to comments and strings.
" ]s/[s jump, z= suggests, zg adds to the tracked word list below.
" Only where vim has +spell and its runtime ships the English list, so no
" machine prompts to download one (vim-tiny has neither).
if has('spell')
  set spelllang=en_us
  let &spell = !empty(globpath(&runtimepath, 'spell/en.utf-8.spl', 0, 1))
  let s:spelladd = expand('~/.vim/spell/en.utf-8.add')
  let &spellfile = s:spelladd
  " vim reads only the compiled .spl, which is untracked; rebuild it after a pull or bootstrap.
  if filereadable(s:spelladd) && getftime(s:spelladd) > getftime(s:spelladd . '.spl')
    silent! execute 'mkspell! ' . fnameescape(s:spelladd)
  endif
  autocmd BufWinEnter * if &buftype !=# '' | setlocal nospell | endif
  if exists('##TerminalOpen')
    autocmd TerminalOpen * unlet! b:scratch_text | setlocal nospell filetype=
  endif
endif
" Unsaved scratch buffers count as plain text; naming one on save re-detects its type.
autocmd VimEnter,BufEnter * if @% ==# '' && &buftype ==# '' && &filetype ==# ''
      \ | let b:scratch_text = 1 | setlocal filetype=text | endif
autocmd BufWritePost * if exists('b:scratch_text') && @% !=# ''
      \ | unlet b:scratch_text | filetype detect | endif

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
set undofile                " Persistent undo
set undodir=~/.vim/undodir  " Set the undo directory
set backupdir=~/.vim/tmp//  " Keep backup files in a safe place
set directory=~/.vim/tmp//  " Swap files location

" --- Misc ---
set encoding=utf-8
set timeout
set timeoutlen=500          " Timeout for mapped sequences after <leader>

" ==============================================================================
" >>>                         CUSTOM KEY MAPPINGS                            <<<
" ==============================================================================

" --- Leader Key Setup ---
let mapleader = " "
nnoremap <Space> :noh<CR>   " Space clears search highlight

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
