"                                ___           ___           ___
"      ___                      /\  \         /\  \         /\__\
"     /\  \        ___         |::\  \       /::\  \       /:/  /
"     \:\  \      /\__\        |:|:\  \     /:/\:\__\     /:/  /
"      \:\  \    /:/__/      __|:|\:\  \   /:/ /:/  /    /:/  /  ___
"  ___  \:\__\  /::\  \     /::::|_\:\__\ /:/_/:/__/___ /:/__/  /\__\
" /\  \ |:|  |  \/\:\  \__  \:\~~\  \/__/ \:\/:::::/  / \:\  \ /:/  /
" \:\  \|:|  |   ~~\:\/\__\  \:\  \        \::/~~/~~~~   \:\  /:/  /
"  \:\__|:|__|      \::/  /   \:\  \        \:\~~\        \:\/:/  /
"   \::::/__/       /:/  /     \:\__\        \:\__\        \::/  /
"    ~~~~           \/__/       \/__/         \/__/         \/__/
"
" 想定環境: Vim 8.2 以降 (Windows + PowerShell)
" プラグイン管理は使わない。Vim 本体の機能だけで完結させる。

"==========================================================================
" 環境
"==========================================================================
" 以降の設定から参照する作業ディレクトリ。
" Windows では標準の ~/vimfiles を使う。
if has('win32') || has('win64')
  " パス区切りを / に統一する。pwsh も netrw もこれで問題なく動く。
  set shellslash
  let $VIMDIR = expand('~/vimfiles')
else
  let $VIMDIR = expand('~/.vim')
endif

"==========================================================================
" 文字コードと日本語入力
"==========================================================================
" Vim 内部で使う文字コード。
set encoding=utf-8

" この vimrc 自身が UTF-8 であることを Vim に伝える。
" 日本語コメントを含むファイルでは encoding の直後に必要。
scriptencoding utf-8

" 新規ファイルを保存するときの文字コード。
" setglobal を使うのは、読み込んだ既存ファイルの判定結果を
" 上書きしないようにするため。
setglobal fileencoding=utf-8

" 読み込み時に試す文字コードの順序。上から順に判定する。
" ucs-bom を先頭に置いて BOM 付きファイルを取りこぼさない。
" utf-8 は cp932 より前に置く。cp932 はほぼ任意のバイト列を
" 受け付けてしまうため、後ろでないと誤判定する。
set fileencodings=ucs-bom,utf-8,cp932,euc-jp,iso-2022-jp,latin1

" 改行コードの自動判定。
set fileformats=unix,dos,mac

" 「あいまい幅」の文字 (○ ★ ※ ─ など) をどの幅で描画するか。
" ここは Vim 側の描画幅を宣言するだけで、端末の実際の描画とずれると
" カーソル位置と再描画が崩れる。端末に合わせる必要がある。
"
" Windows Terminal はあいまい幅を半角で描画するため single が正しい。
" 端末側が全角で描画する設定なら double にすること。
" gVim は全角で描画するので gvimrc 側で double に上書きしている。
"
" 判定方法: ○ を含む行を開き、カーソルを行末まで送って
" ずれなければ今の設定で合っている。
set ambiwidth=single

" 挿入モードに入った直後は IME をオフにする。
set iminsert=0
" 検索入力の IME 状態は iminsert に従わせる。
" これが無いと検索のたびに IME が勝手にオンになる。
set imsearch=-1

" 日本語を含む行の折り返しと整形を正しく行う。
"   m: 多バイト文字の間で行を折り返してよい
"   M: 行を連結するとき、多バイト文字の前後に空白を入れない
set formatoptions+=mM

" ヘルプは日本語版があればそちらを引く。
set helplang=ja,en

" 全角スペースを可視化する。
" listchars では全角スペースを扱えないため match で色を付ける。
" matchadd() は同じパターンでも呼ぶたびに登録が増えるため、
" ウィンドウごとに一度だけ登録したことを w: に覚えておく。
function! s:highlight_fullwidth_space() abort
  if !exists('w:fullwidth_space_match')
    let w:fullwidth_space_match = matchadd('FullWidthSpace', '　')
  endif
endfunction

augroup HighlightFullWidthSpace
  autocmd!
  autocmd ColorScheme * highlight FullWidthSpace ctermbg=DarkGreen guibg=DarkGreen
  autocmd VimEnter,WinEnter,BufWinEnter * call s:highlight_fullwidth_space()
augroup END

"==========================================================================
" 表示
"==========================================================================
syntax enable

" 行番号は絶対値と相対値の併用。
" 旧設定の `set rnu!` はトグルだったため、vimrc を再読み込みするたびに
" 相対行表示が反転してしまっていた。
set number
set relativenumber

" カーソル周辺に常に確保する行数。
set scrolloff=7

" タブ・行末の空白・全角スペース以外の不可視文字を明示する。
set list
set listchars=tab:>-,trail:~,extends:>,precedes:<,nbsp:%

" 現在のモードとコマンド入力状況を表示する。
set showmode
set showcmd

" 対応する括弧を一瞬強調する。
set showmatch

" ステータスラインを常に表示する。
set laststatus=2
set ruler

" 長い行を @ で省略せず、入る分だけ表示する。
set display=lastline

" コマンドライン補完を強化する。
set wildmenu

" ビープ音と画面フラッシュの両方を止める。
" visualbell を有効にした上で、その動作 (t_vb) を空にするのが定石。
" ビープを鳴らす経路が visualbell 側へ寄せられ、そこが無音になる。
set noerrorbells
set visualbell
set t_vb=

"==========================================================================
" 検索
"==========================================================================
" 大文字小文字を区別しない。
set ignorecase

" ただし検索語に大文字が混じっていたら区別する。
"   foobar -> 区別しない
"   FOOBAR -> 区別する
"   FooBar -> 区別する
set smartcase

" 入力中から候補を絞り込む。
set incsearch

" マッチ箇所を強調する。
set hlsearch

" Esc 二連打で強調を消す。
nnoremap <Esc><Esc> :<C-u>nohlsearch<CR>

"==========================================================================
" インデントと編集
"==========================================================================
" タブ入力を空白に置き換える。
set expandtab

" タブ幅・インデント幅ともに 2。
set tabstop=2
set shiftwidth=2
set softtabstop=2

" 行頭では shiftwidth 単位でインデントする。
set smarttab

" 改行時に直前の行のインデントを引き継ぐ。
set autoindent
set smartindent

" Backspace で改行・自動インデント・挿入開始位置より前を削除できるようにする。
set backspace=eol,indent,start

" 旧設定にあった `set paste` は削除した。
" 常時有効にすると挿入モードのマッピングと自動インデントが全て無効になり、
" 下の inoremap やクリップボード連携が動かなくなるため。
" 端末での貼り付け崩れは Vim 8.0 以降の括弧付き貼り付けが自動で処理する。

" ビジュアルモードでインデントしても選択を解除しない。
vnoremap < <gv
vnoremap > >gv

"==========================================================================
" バックアップ・スワップ・アンドゥ
"==========================================================================
" 出力先を $VIMDIR 配下へまとめる。
" ディレクトリが無いと Vim は編集中のファイルと同じ場所に書いてしまうため、
" 起動時に作成しておく。
let s:backupdir = expand('$VIMDIR/backup')
let s:swapdir   = expand('$VIMDIR/swap')
let s:undodir   = expand('$VIMDIR/undo')
for s:dir in [s:backupdir, s:swapdir, s:undodir]
  if !isdirectory(s:dir)
    call mkdir(s:dir, 'p')
  endif
endfor

set backup
let &backupdir = s:backupdir

" 末尾の // はフルパスをスワップファイル名に含める指定。
" 別ディレクトリの同名ファイルを同時に開いても衝突しない。
let &directory = s:swapdir . '//'

" 終了後もアンドゥ履歴を残す。
" 旧設定は undodir を Windows でだけ指定していたが undofile を有効に
" していなかったため、永続アンドゥは全く機能していなかった。
set undofile
let &undodir = s:undodir

"==========================================================================
" シェル (PowerShell)
"==========================================================================
" :! や :terminal で使うシェルを pwsh にする。
" pwsh が無ければ Windows PowerShell、それも無ければ既定のまま。
if has('win32') || has('win64')
  if executable('pwsh')
    set shell=pwsh
  elseif executable('powershell')
    set shell=powershell
  endif

  if &shell =~# 'pwsh\|powershell'
    " -NoLogo         起動バナーを出さない
    " -NonInteractive 対話プロンプトで止まらない
    " -Command        以降を実行する。必ず最後に置く
    " プロファイルを読ませたくない場合は -NoProfile を足す。
    set shellcmdflag=-NoLogo\ -NonInteractive\ -Command

    " :make や :grep の出力を UTF-8 で受け取る。
    " Out-File の既定は UTF-16 で、そのままでは文字化けする。
    set shellredir=2>&1\ \|\ Out-File\ -Encoding\ utf8\ %s
    set shellpipe=2>&1\ \|\ Out-File\ -Encoding\ utf8\ %s

    " PowerShell は Vim 側でのクォート付与を必要としない。
    set shellquote=
    set shellxquote=
  endif
endif

"==========================================================================
" キーマップ
"==========================================================================
" Space + . で vimrc を開く。
nnoremap <Space>.  :<C-u>edit $MYVIMRC<CR>

" Space + s . で vimrc を読み直す。
nnoremap <Space>s. :<C-u>source $MYVIMRC<CR>

" 保存せずに閉じる ZZ を無効化する。誤爆防止。
nnoremap ZZ <Nop>

" ビジュアルモードで v をもう一度押すと行末まで選択する。
vnoremap v $h

" 挿入モードのままカーソルを動かす。
inoremap <C-j> <Down>
inoremap <C-k> <Up>
inoremap <C-h> <Left>
inoremap <C-l> <Right>

" ヤンクレジスタ (0番) から貼り付ける。
" 削除で上書きされないので、消しては貼るを繰り返せる。
noremap PP "0p

" OS のクリップボードと連携する。
if has('clipboard')
  vnoremap ,y "+y
  nnoremap ,p "+gp

  " 無名レジスタを OS のクリップボードへ繋ぐ。
  " 旧設定は has('gui_running') で判定していたが、この関数は vimrc の
  " 読み込み時点ではまだ false を返す (GUI の起動は vimrc の後)。
  " そのため gVim でも端末 Vim でも、この分岐は事実上
  " has('xterm_clipboard') だけで決まっており、Windows では常に
  " 素通りしていた。機能の有無で判定するよう変更する。
  if has('win32') || has('win64')
    " Windows は + と * が同じ OS クリップボードを指す。
    set clipboard^=unnamed
  elseif has('unnamedplus')
    set clipboard^=unnamedplus
  endif
endif

"==========================================================================
" ファイルタイプとカラースキーム
"==========================================================================
" ファイルタイプ判定・ファイルタイプ別プラグイン・インデントを有効化する。
filetype plugin indent on

" Markdown として扱う拡張子を追加する。
augroup MarkdownFileType
  autocmd!
  autocmd BufRead,BufNewFile *.{md,mdwn,mkd,mkdn,markdown} setfiletype markdown
augroup END

" 背景は暗色前提。
set background=dark

" 24bit カラーを使う。これが無いと端末では 256 色に丸められ、
" habamax の配色が意図した色にならない。
" $WT_SESSION は Windows Terminal が設定する環境変数。
" 対応していない端末 (conhost など) で有効にすると色が化けるため、
" 確実に判定できる場合だけ有効にする。
if has('termguicolors')
  if !empty($WT_SESSION) || $COLORTERM ==# 'truecolor' || $COLORTERM ==# '24bit'
    set termguicolors
  endif
endif

" 旧設定は solarized をプラグインとして読んでいたが、プラグイン管理を
" やめたので Vim 同梱のものを使う。
" habamax は Vim 8.2.3520 以降に同梱。無ければ desert へ落とす。
if !empty(globpath(&runtimepath, 'colors/habamax.vim'))
  colorscheme habamax
else
  colorscheme desert
endif
