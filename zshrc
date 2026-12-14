### Environment

# ロケール: macOS はターミナルアプリが LANG を設定するので、Linux のときだけ設定する。
# 判定は $UID ではなく $TERM で行う (TeraTerm からのログインは 'xterm' 扱いになる)。
if [[ "$(uname)" != "Darwin" ]]; then
  case $TERM in
    linux) LANG=C ;;
    *) LANG=ja_JP.UTF-8 ;;
  esac
fi

# Homebrew (Apple Silicon: /opt/homebrew, Intel: /usr/local)
# 後続の vim / bat などの存在判定より前に PATH を通しておく。
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

### Prompt

PROMPT='[%n@%m]%# '
PROMPT2=''

# 右プロンプトに git のブランチ名を表示する。色は作業ツリーの状態を表す。
#   緑        : クリーン
#   黄        : 未追跡ファイルのみ
#   赤        : 追跡ファイルに変更あり
#   太字の赤  : 追跡ファイルに変更あり かつ 未追跡ファイルあり
# merge / rebase などの途中なら、ブランチ名の後ろにカッコ付きで表示する。

# プロンプト内で変数展開・コマンド置換を行う
setopt prompt_subst

# git の情報は zsh 標準の vcs_info で取得する。
#   %b: ブランチ名  %a: 途中状態 (merge / rebase など)
#   %c: ステージ済みの変更あり  %u: 未ステージの変更あり
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr 'M'
zstyle ':vcs_info:git:*' unstagedstr 'M'
zstyle ':vcs_info:git:*' formats '%b' '%c%u'
zstyle ':vcs_info:git:*' actionformats '%b(%a)' '%c%u'
zstyle ':vcs_info:git+set-message:*' hooks git-untracked

# 未追跡ファイルがあれば、変更の印に '?' を足す (vcs_info は未追跡を検出しない)
function +vi-git-untracked {
  # 2 つ目のメッセージ (変更の印) のときだけ処理する
  (( $1 == 1 )) || return 0
  if git status --porcelain 2> /dev/null | grep -q '^??'; then
    hook_com[unstaged]+='?'
  fi
}

# プロンプトを描画する直前に、右プロンプト用の文字列を作る
function _update_git_prompt {
  local branch st color
  _git_prompt=''
  # .git ディレクトリの中では表示しない
  [[ "$PWD" =~ '/\.git(/.*)?$' ]] && return

  vcs_info
  branch=$vcs_info_msg_0_
  st=$vcs_info_msg_1_
  [[ -z $branch ]] && return

  if [[ -z $st ]]; then
    color=%F{green}
  elif [[ $st == '?' ]]; then
    # 未追跡ファイルのみ
    color=%F{yellow}
  elif [[ $st == *'?'* ]]; then
    # 変更あり かつ 未追跡ファイルあり
    color=%B%F{red}
  else
    color=%F{red}
  fi
  _git_prompt="$color$branch%f%b "
}
add-zsh-hook precmd _update_git_prompt

RPROMPT='[${_git_prompt}%~]'

# 入力が右端まで来たら右プロンプトを消す
setopt transient_rprompt

### Basic

# 補完一覧表示時のビープ音を鳴らさない
setopt nolistbeep

# Ctrl+S / Ctrl+Q による出力の停止・再開 (フロー制御) を無効にする
setopt no_flow_control

# キーバインドは vi 風にする (EDITOR=vim でも自動で決まるが、明示しておく)
bindkey -v

# vi モードで Esc を押してから切り替わるまでの待ち時間を短くする (単位: 1/100 秒)
KEYTIMEOUT=1

# 挿入モードでも Ctrl+A / Ctrl+E で行頭・行末へ移動できるようにする
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line

# EDITOR: vim があるときだけ設定する
if type vim > /dev/null 2>&1; then
  alias vi='vim'
  export EDITOR="vim"
fi

# PAGER: bat があるときだけ設定する
if type bat > /dev/null 2>&1; then
  export PAGER="bat"
fi

# 色名 ($fg, $bg など) を使えるようにする
autoload -Uz colors
colors

# 補完機能を有効にする (-u: 所有者の違うファイルがあっても警告せず読み込む)
autoload -Uz compinit
compinit -u

# 補完時に大文字小文字を区別しない
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# 補完候補を矢印キーなどで選べるメニュー形式にする
zstyle ':completion:*' menu select

# cd のたびにディレクトリスタックへ積む (cd - や popd で戻れる)
setopt autopushd

# 補完候補にファイル種別の記号 (/ や * など) を付けて表示する
setopt list_types

# ディレクトリ名だけで cd する
#setopt auto_cd

# cd でディレクトリを移動したら自動で ls する
chpwd() { ls }

# 補完候補を詰めて表示する
#setopt list_packed

# コマンドのスペルチェックを有効にする
#setopt correct

### History

# 履歴ファイル
HISTFILE=~/.zsh_history

# メモリ上に保持する履歴の件数
HISTSIZE=1000000

# ファイルに保存する履歴の件数
SAVEHIST=1000000

# 直前と同じコマンドは記録しない
setopt hist_ignore_dups

# 余分な空白を詰めて記録する
setopt hist_reduce_blanks

# 先頭にスペースを付けたコマンドは記録しない
setopt hist_ignore_space

# 履歴検索で重複したコマンドを飛ばす
setopt hist_find_no_dups

# 履歴が満杯になったら、重複しているものから先に消す
setopt hist_expire_dups_first

# 複数のシェルで履歴を共有する
setopt share_history

# 実行時刻と実行時間も記録する
setopt EXTENDED_HISTORY

# 入力済みの文字列で前方一致する履歴を Ctrl+P / Ctrl+N でたどる
# (history-search-end で、検索後にカーソルを行末へ移動する)
autoload history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^P" history-beginning-search-backward-end
bindkey "^N" history-beginning-search-forward-end

# Ctrl+R の履歴検索でワイルドカード (* や ?) を使えるようにする
bindkey '^R' history-incremental-pattern-search-backward

### Alias

# 補完候補の色 (ディレクトリ、リンク、ソケット、実行ファイルなど)
zstyle ':completion:*' list-colors 'di=34' 'ln=35' 'so=32' 'ex=31' 'bd=46;34' 'cd=43;34'

if [[ "$(uname)" == "Darwin" ]]; then
  # BSD ls には --color が無いので -G を使う
  alias ls='ls -FG'
else
  alias ls='ls -F --color=always'
fi
alias ll='ls -alFh'
alias la='ls -A'
alias l='ls -CF'
alias less='less -iM'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
