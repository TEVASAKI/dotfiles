# dotfiles

個人用の設定ファイル (dotfiles) と、環境構築用のシェルスクリプトを置いているリポジトリです。

- **この README の最終更新: 2026-12-14**
- リポジトリの作成は 2014-05-03 です。
- **ファイルの多くは 2014 年ごろ (CentOS 6.5 を使っていた時期) に書いたまま**で、その後は更新していません。
  現在の環境で動くかは、ファイルごとに確認が必要です。更新時期は下の一覧にある「最終更新」で確認できます。
- 以前の README は Dropbox のインストール手順でした。内容は [howto-dropbox.md](howto-dropbox.md) に移してあります。

## 取得

```sh
git clone git@github.com:TEVASAKI/dotfiles.git
```

## 設定ファイル

リポジトリ直下のファイルは、ホームディレクトリに `.` 付きの名前でシンボリックリンクして使う想定です。
リポジトリ内の名前には `.` を付けていません (例: `zshrc` → `~/.zshrc`)。

| ファイル | 内容 | 最終更新 |
|---|---|---|
| `zshrc` | zsh の設定 (プロンプト、履歴、補完、エイリアス)。2026-12-14 に macOS 向けに見直した (PR #4) | 2026-12-14 |
| `bashrc` / `bash_profile` / `bash_logout` | bash の設定 (CentOS / Ubuntu の標準設定をベースにしている) | 2014 |
| `vimrc` / `gvimrc` | Vim / GVim の設定 | 2026-08-22 |
| `gitconfig` | git の設定 | 2026-08-22 |
| `tmux.conf` | tmux の設定 | 2014-08-04 |
| `inputrc` | readline の設定 (補完で大文字小文字を区別しない、など) | 2014-07-20 |
| `TERATERM.INI` | Tera Term (Windows の SSH クライアント) の設定 | 2014-12-05 |

### リンクの作り方

最も確実なのは、手動でリンクを作る方法です。リポジトリのルートで実行します。

```sh
ln -s "$PWD/zshrc" ~/.zshrc
ln -s "$PWD/vimrc" ~/.vimrc
ln -s "$PWD/gvimrc" ~/.gvimrc
ln -s "$PWD/gitconfig" ~/.gitconfig
```

必要なファイルだけ選んでください。既に同名のファイルがあると失敗するので、先に退避してください。

## スクリプト

### ルート直下

| ファイル | 内容 | 最終更新 |
|---|---|---|
| `dotfileSetup.sh` | 設定ファイルへのシンボリックリンクを一括で作る | 2016-01-22 |
| `git-bootstrap.sh` | `git config --global` で git の初期設定をまとめて行う | 2016-02-01 |
| `move.sh` | ホームの設定ファイルを Dropbox 上の dotfiles に移し、リンクを張り直す | 2014-07-10 |

- **`dotfileSetup.sh` は、このままでは動きません。**
  - `for` が `dor` と書かれている (タイプミス) ため、構文エラーになります。
  - リンク先の名前が `$HOME/$file` で、先頭の `.` が付いていません (例: `~/zshrc`)。
  - リポジトリが `$HOME/dotfiles` にあることを前提にしています。
- `git-bootstrap.sh` には、ユーザー名やメールアドレスが書き込まれています。実行する前に、自分の値に書き換えてください。
- `move.sh` は、リポジトリが `~/Dropbox/dotfiles` にあった時期のものです。

### sh/ ディレクトリ (CentOS 6.5 向けのビルド・構築スクリプト)

サーバーの構築用のスクリプト群です。内容は 2014 年当時の CentOS 6.5 向けで、root 権限での実行を想定したものが多くあります。

| ファイル | 内容 | 最終更新 |
|---|---|---|
| `init.sh` | CentOS の新規インストール後に実行する初期設定 (ユーザー作成、yum の設定、開発ツール、lv の導入など) | 2014-10-28 |
| `setup.sh` | 設定ファイルのシンボリックリンクと、`~/.vim` の作成、NeoBundle の取得 | 2014-11-26 |
| `MyConfigure_make-*.sh` | ソースから `configure` と `make` でビルドするスクリプト (ag, bdwgc, curl, git, glib, libevent, openssl, tmux, vim, zsh) | 2014-09〜11 |
| `vim-make.sh` | Vim のソースをビルドするスクリプト | 2016-05-12 |
| `CHECK.sh` | コマンドの失敗時に、その場で止めて内容を色付きで表示するシェル関数。`MyConfigure_make-*.sh` から読み込む | 2014-10-04 |
| `versionCheck.sh` | OS、CPU、git、vim、curl、tmux、zsh のバージョンを `VERSION_OUTPUT.txt` に出力する | 2014-10-04 |
| `VERSION_OUTPUT.txt` | `versionCheck.sh` の出力結果 (2014-10-04 時点の記録。CentOS 6.5、git 2.1.2 など) | 2014-10-04 |
| `mvln.sh` | `~/src` 以下のビルドスクリプトを Dropbox 上の `sh/` に移し、リンクを張り直す | 2014-08-03 |
| `github-list.txt` | `git clone` するリポジトリの URL のメモ | 2014-10-07 |

## 既知の問題

- 上記のとおり、`dotfileSetup.sh` は動きません。
- `.gitmodules` と `.gitignore` に `~/.vim/bundle` と書かれていますが、git は先頭の `~` をホームディレクトリに展開しません。
  どちらも、リポジトリ直下の `~` という名前のディレクトリ (`./~/.vim/bundle`) を指す書き方になっています。意図した `$HOME/.vim/bundle` には効きません。
  また、サブモジュールはインデックスに登録されておらず、実際には機能していません (`.gitmodules` に書かれているだけです)。
- `sh/` のスクリプトは CentOS 6.5 が前提です。パッケージのダウンロード先 (rpmforge、EPEL 6 など) は、すでに存在しない可能性があります。
- Linux 前提のファイルが多く、macOS で使えるように見直したのは `zshrc` だけです (2026-12-14、PR #4)。
