" GUI (gVim) 専用の設定。
" vimrc の後に読み込まれるため、$VIMDIR やカラースキームなど
" 共通の設定はここで重複させない。

"==========================================================================
" フォント
"==========================================================================
" 日本語が等幅で並ぶフォントを指定する。
" 未インストールだと Vim が E596 を出して起動が止まるため、
" silent! で失敗を許容し、候補を順に試す。
for s:font in ['Ricty\ Regular:h14', 'Myrica\ M:h14', 'Consolas:h12']
  silent! execute 'set guifont=' . s:font
  if !empty(&guifont)
    break
  endif
endfor

" guifontwide は指定しない。空のままにしておくと Vim が guifont に
" 合う全角用フォントを自動で選び、日本語が半角の丁度2倍幅で描画される。

"==========================================================================
" 描画
"==========================================================================
" gVim は「あいまい幅」の文字を全角で描画するため double が正しい。
" vimrc 側では端末 (Windows Terminal) に合わせて single にしてあるので、
" GUI 起動後のここで上書きする。
set ambiwidth=double

"==========================================================================
" ウィンドウ
"==========================================================================
" 起動時のサイズ。下の復元処理が走れば上書きされる。
set lines=32
set columns=92

" ツールバーを隠す。
set guioptions-=T

" ダイアログをコンソール表示にする。
set guioptions+=c

" 終了時のウィンドウ位置とサイズを保存し、次回起動時に復元する。
let g:save_window_file = expand('$VIMDIR/Winpos')

function! s:save_window() abort
  let l:options = [
        \ 'set columns=' . &columns,
        \ 'set lines=' . &lines,
        \ ]

  " getwinposx() は取得できない環境で -1 を返す。
  " その値を保存すると次回起動時にウィンドウが画面外へ飛ぶため、
  " 正の値が取れたときだけ winpos を書き出す。
  let l:x = getwinposx()
  let l:y = getwinposy()
  if l:x >= 0 && l:y >= 0
    call add(l:options, 'winpos ' . l:x . ' ' . l:y)
  endif

  call writefile(l:options, g:save_window_file)
endfunction

augroup SaveWindow
  autocmd!
  autocmd VimLeavePre * call s:save_window()
augroup END

if filereadable(g:save_window_file)
  execute 'source' g:save_window_file
endif

"==========================================================================
" ビープ
"==========================================================================
" GUI では GUI 起動後に t_vb を空にし直す必要がある。
" vimrc の時点で設定しても gVim 側で戻されるため、ここで上書きする。
set noerrorbells
set visualbell
augroup DisableGuiBell
  autocmd!
  autocmd GUIEnter * set visualbell t_vb=
augroup END
