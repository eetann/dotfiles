import {
  claudePromptJump,
  defaultAppearance,
  defineConfig,
  type SelectionMenuItem,
  type StatusBarComponentConfig,
  ui,
} from "@niwaterm/config";
import { commandTemplates } from "./command-templates.ts";
import { keybindings } from "./keybindings.ts";
import { layouts } from "./layouts.ts";
// NIWATERM_CONFIG_DIR=~/dotfiles/.config/niwaterm niwa-dev init で最新を反映

const isWindows = process.platform === "win32";

// グループ専用VPNの状態。キーはbin/groupvpnの`status --short`が出す値
const groupvpnViews = {
  on: { icon: "shield-check", tone: "success", tooltip: "グループ専用VPN: オン（クリックで切断）" },
  connecting: {
    icon: "shield-ellipsis",
    tone: "warning",
    tooltip: "グループ専用VPN: 接続中（クリックで中止）",
  },
  bypass: {
    icon: "shield-alert",
    tone: "destructive",
    tooltip: "グループ専用VPN: つながっているが、通信がVPNを通っていない（クリックで切断）",
  },
  off: { icon: "shield-off", tone: "muted", tooltip: "グループ専用VPN: オフ（クリックで接続）" },
} as const;

const groupvpnStatus: StatusBarComponentConfig = {
  // bin/groupvpnがオンオフしたときに、このidを指して更新する
  id: "groupvpn",
  // コマンドを使わずに切れたときも気付けるように、定期的にも見に行く。
  // niwa.shell.runは毎回ログインシェルを起動する（約0.2秒）ので、間隔は長めにする
  interval: 30_000,
  render: async (_ctx, niwa) => {
    const { stdout } = await niwa.shell.run("~/dotfiles/bin/groupvpn status --short");
    const state = stdout.trim();
    if (!(state in groupvpnViews)) return null;
    const { icon, tone, tooltip } = groupvpnViews[state as keyof typeof groupvpnViews];
    return {
      content: ui.Row({ gap: 1 }, ui.Icon({ name: icon, tone }), ui.Text({ tone }, "VPN")),
      tooltip,
    };
  },
  // sudoの認証（Touch IDかパスワード）が要るのでポップアップで動かす。
  // 終わると自動で閉じるので、失敗したときだけエラーを読めるように止める
  run: (_ctx, niwa) => {
    niwa.popup.open({
      command:
        "~/dotfiles/bin/groupvpn toggle || { printf '\\nEnterで閉じる'; read -r; }",
      width: 50,
      height: 30,
    });
  },
};

export default defineConfig({
  keybindings,
  appearance: {
    ...defaultAppearance,
    // 夕方の海。左上に沈みかけの夕日の丸い光、右下に薄暮の雲の紫を滲ませ、地は夕凪の深い藍
    background: "#0d2635",
    backgroundOpacity: 0.93,
    foreground: "#d6e2e7",
    backgroundImage: [
      "radial-gradient(circle at 4% 2%,",
      "rgba(255, 158, 102, 0.55) 0px,",
      "rgba(255, 140, 96, 0.32) 200px,",
      "rgba(226, 118, 128, 0.14) 420px,",
      "rgba(13, 38, 53, 0) 680px),",
      "radial-gradient(circle at 100% 100%,",
      "rgba(104, 92, 148, 0.30) 0px,",
      "rgba(104, 92, 148, 0.12) 300px,",
      "rgba(13, 38, 53, 0) 620px)",
    ].join(" "),
    ansiColors: [
      "#2c4356", // 0 黒: 夕闇の海面
      "#e8836f", // 1 赤: 陽の名残
      "#7fc7a6", // 2 緑: 浅瀬
      "#f0c070", // 3 黄: 水面の照り返し
      "#6fa8dc", // 4 青: 沖
      "#b98cc4", // 5 マゼンタ: 薄暮の雲
      "#6fc6c9", // 6 シアン: 波間
      "#c3d3da", // 7 白: 白波
      "#3e5a70", // 8-15 bright: 水平線寄りの明るい側
      "#f59a84",
      "#97d9ba",
      "#ffd489",
      "#8cbeeb",
      "#cfa2d8",
      "#8adadd",
      "#e2ecf0",
    ],
    titleBar: "hidden",
    ui: {
      ...defaultAppearance.ui,
      border: "#4f6f86", // 薄暮の水平線
      accent: "#b4dcf7", // 白波寄りの明るい沖。border（薄暮の水平線）と見分けがつく明るさにする
      scrollbar: "#3e5a70", // ansi 8
    },
  },
  board: {
    // 並行して動かしているワークツリーが今どの段階かをサイドバーのバッジで出す。
    // 色はappearance.ansiColorsと同じ海テーマの配色から選ぶ
    phases: [
      { id: "plan", label: "プラン作成", color: "#6fa8dc" },
      { id: "plan-review", label: "プランレビュー", color: "#f0c070" },
      { id: "implement", label: "実装", color: "#7fc7a6" },
      { id: "ai-review", label: "AIレビュー", color: "#6fc6c9" },
      { id: "human-review", label: "人間レビュー", color: "#b98cc4" },
      { id: "pr-review", label: "PR自動レビュー", color: "#f59a84" },
      { id: "need-apply", label: "apply必須", color: "#e8836f" },
      { id: "test-functionality", label: "動作確認", color: "#f59a84" },
    ],
  },
  statusBar: {
    // bin/groupvpnはMac専用
    right: isWindows ? ["builtin:cwd"] : [groupvpnStatus, "builtin:cwd"],
  },
  mouse: {
    copyOnSelect: false,
    // 選択範囲を右クリックした時のメニュー項目
    selectionMenu: (selection, niwa) => {
      const path = selection.text.trim();
      const isUrl = /^https?:\/\//.test(path);
      const items: SelectionMenuItem[] = [
        {
          // OSの既定のアプリ（URLなら既定のブラウザ）で開く。
          // Windowsのshell.runはWSLで動くため、パスはwslpathでWindowsの形に直してからexplorer.exeへ渡す
          label: "openコマンド",
          run: () =>
            isUrl
              ? niwa.link.openExternal(path)
              : niwa.shell.run(
                isWindows ? `explorer.exe "$(wslpath -w '${path}')"` : `open '${path}'`,
                { cwd: selection.cwd },
              ),
        },
      ];
      if (isUrl) {
        // 同じタイルにniwatermのブラウザタブを開く
        items.push({
          label: "タブで開く",
          run: () => niwa.tab.create({ tileId: selection.tileId, url: path }),
        });
      }
      return items;
    },
  },
  hoverButtons: [
    // Claude Codeのタブの右下の取っ手から、打ったプロンプトの目次を出す。
    // クリックしたプロンプトへClaude Codeの表示を移す（Claude Code側のmodと対で動く。
    // modはnix/home/niwaterm-prompt-jump.nixが置く）
    claudePromptJump({ position: "bottom-right" }),
    {
      id: "git",
      position: "bottom-right",
      show: (tab) => tab.cwd !== undefined,
      items: (tab, niwa) => [
        {
          label: "pull",
          tooltip: "このディレクトリでgit pullする",
          run: async () => {
            const result = await niwa.shell.run("git pull", { cwd: tab.cwd });
            niwa.notify({
              title: result.exitCode === 0 ? "git pullしました" : "git pullに失敗しました",
              body: (result.exitCode === 0 ? result.stdout : result.stderr).trim(),
              tabId: tab.tabId,
            });
          },
        },
      ],
    },
  ],
  shell: {
    // WindowsはNixOS(WSL)、Macはdefaultを未指定にしてOS標準の/bin/zsh -ilへフォールバックさせる
    default: isWindows ? "wsl.exe -d NixOS" : undefined,
  },
  layouts,
  commandTemplates,
});
