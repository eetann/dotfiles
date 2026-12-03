// deno-lint-ignore no-unversioned-import
import type { Snippet } from "jsr:@yuki-yano/zeno";

// 長いコマンドの展開
export const commandSnippets: Snippet[] = [
  {
    name: "blog new article",
    keyword: "BLOG",
    snippet: "node bin/new.mjs --slug",
  },
  {
    name: "my claude code",
    keyword: "mcc",
    snippet: "CLAUDE_CONFIG_DIR=~/.claude claude",
  },
  {
    name: "my claude code continue",
    keyword: "mccc",
    snippet: "CLAUDE_CONFIG_DIR=~/.claude claude --continue",
  },
  {
    name: "work claude code",
    keyword: "wcc",
    snippet: "CLAUDE_CONFIG_DIR=~/.claude_work CODEX_HOME=~/.codex_work claude",
  },
  {
    name: "work claude code continue",
    keyword: "wccc",
    snippet:
      "CLAUDE_CONFIG_DIR=~/.claude_work CODEX_HOME=~/.codex_work claude --continue",
  },
  {
    name: "my codex",
    keyword: "mcx",
    snippet: "CODEX_HOME=~/.codex codex",
  },
  {
    name: "work codex",
    keyword: "wcx",
    snippet: "CODEX_HOME=~/.codex_work codex",
  },
  {
    name: "docker compose",
    keyword: "DC",
    snippet: "docker compose",
  },
  {
    name: "explorer",
    keyword: "E",
    snippet: "/mnt/c/windows/explorer.exe .",
  },
  {
    name: "php artisan",
    keyword: "PA",
    snippet: "php artisan",
  },
  {
    name: "nb add today's daily",
    keyword: "nbd",
    snippet: 'date "+nb a daily-%Y-%m-%d.md"',
    evaluate: true,
  },
  {
    name: "difit すべての未コミット差分（ステージングエリア + 未ステージ）",
    snippet: "difit .",
  },
  {
    // difitで今のHEADとデフォルトブランチ（origin/HEADが指すブランチ）の比較
    // origin/HEADが未設定なら `git remote set-head origin --auto` で設定する
    name: "difit to default branch",
    keyword: "difitt",
    snippet:
      `sh -c "echo difit @ $(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's@^origin/@@') --merge-base"`,
    evaluate: true,
  },
  // {
  //   name: "difit from PR by AUTO",
  //   keyword: "difitpr",
  //   snippet: 'sh -c "echo difit --pr $(gh pr view --json url -q .url)"',
  //   evaluate: true,
  // },
  {
    name: "open PR",
    keyword: "openpr",
    snippet: 'sh -c "echo open $(gh pr view --json url -q .url)"',
    evaluate: true,
  },
  {
    name: "nvim-noplugin",
    keyword: "nvimno",
    snippet: "nvim --noplugin -u NONE",
  },
  {
    name: "SJIS to UTF-8",
    keyword: "UTF",
    snippet: "nkf -w --overwrite",
  },
  {
    name: "tmux popup neovim",
    keyword: "TN",
    snippet:
      `tmux popup -E -w 95% -h 95% -d '#{pane_current_path}' 'nvim -c "{{command_here)}}"'`,
  },
  {
    name: "tree",
    keyword: "TREE",
    snippet:
      "tree -a -I '.git|node_modules|dist|vendor|platforms' --charset unicode",
  },
  {
    name: "git switch",
    keyword: "gs",
    snippet: "git switch",
  },
  {
    name: "git worktree new brach",
    keyword: "gwn",
    snippet: "git worktree add -b",
  },
  {
    name: "git worktree already exists brach",
    keyword: "gwe",
    snippet: "git worktree add ../",
  },
  {
    name: "link mise.local.toml in worktree",
    keyword: "wtmise",
    snippet:
      'ln -s "$(git rev-parse --path-format=relative --git-common-dir | xargs dirname)/mise.local.toml" mise.local.toml && mise trust',
  },
  {
    name: "nix rebuild switch",
    keyword: "ns",
    snippet: "~/dotfiles/bin/nix-switch-cmd",
  },
  {
    // 指定したcsvの2列目に重複したデータがないか調べる
    // 列を変えるなら`-f2`の部分を変更する
    name: "csv checker for duplicates col2",
    keyword: "csv_checker_for_duplicates_col2",
    snippet: "tail -n +2 {{csv_here}} | cut -d, -f2 | sort | uniq -d",
  },
  {
    // カレントディレクトリのcsvファイルを全部tsvに変換
    // ログをスプレッドシートに貼るときに便利
    name: "all csv to tsv",
    keyword: "all_csv_to_tsv",
    snippet: "for f (*.csv) bun run ~/dotfiles/bin/csv_to_tsv.ts --file $f",
  },
  {
    name: "mdjanai",
    keyword: "mdjanai",
    snippet: "node ~/ghq/github.com/eetann/mdjanai/dist/index.js",
  },
  {
    name: "convert to avif",
    keyword: "AVIF",
    snippet:
      'ffmpeg -i screenshot.png "$R2_BACKUP_PATH/works/{{image_name}}.avif"',
  },
  {
    // mdechoで今のHEADとデフォルトブランチ（origin/HEADが指すブランチ）の比較
    // origin/HEADが未設定なら `git remote set-head origin --auto` で設定する
    name: "mdecho git",
    keyword: "mdeg",
    snippet:
      `sh -c "echo node ~/ghq/github.com/eetann/mdecho/dist/index.js --git $(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's@^origin/@@')"`,
    evaluate: true,
  },
  {
    name: "mdecho file",
    keyword: "mdef",
    snippet: "node ~/ghq/github.com/eetann/mdecho/dist/index.js --file",
  },
];
