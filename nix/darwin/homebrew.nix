{
  homebrew = {
    enable = true;

    onActivation = {
      # ここに書いてないパッケージを勝手にアンインストールしない（既存brewを守る）
      cleanup = "none";
      autoUpdate = false;
      upgrade = false;
    };

    taps = [
      "cameroncooke/axe"
      {
        # リポジトリ名が`homebrew-`始まりではないため、URLの明示が必要
        name = "meltype/meltype";
        clone_target = "https://github.com/meltype/Meltype.git";
      }
    ];

    brews = [
      # AXe: iOSシミュレータ操作CLI。nixpkgs未収録で、配布物はバイナリ＋同梱frameworkを
      # インストール後にad-hoc署名する前提のため、公式tapのformulaで入れる
      "cameroncooke/axe/axe"
    ];

    casks = [
      # MeetingBar: Nix(home.packages)で入れると、アプリ本体が
      # /nix/store配下の読み取り専用＆シンボリックリンクになり、
      # macOSの通知許可(TCC)に正しく登録されず「通知パネルに設定されていません」となる。
      # Homebrew caskなら/Applicationsに実体が置かれ署名も保たれるため通知が機能する。
      "meetingbar"

      # Thaw: メニューバー管理アプリ。TCC(アクセシビリティ等)権限が必要になるため
      # meetingbarと同様にNix(home.packages)ではなくHomebrew caskで入れる。
      # `thaw`はmacOS 26向けで、macOS 27対応のThaw 3は`thaw@beta`で配布されている
      "thaw@beta"

      # Tailscale: 公式が推奨するStandalone版（GUI）。システム拡張とVPNの許可が必要で、
      # アプリ自身が自動更新するため、Nix(home.packages)ではなくHomebrew caskで入れる。
      # CLIのみの`services.tailscale`（nix-darwin）とは併用しないこと
      "tailscale-app"

      # Claude Desktop: アプリ自身が自動更新するため、Nix(home.packages)ではなくHomebrew caskで入れる。
      # クラウドのClaude CodeセッションからこのMacを使うときの中継にもなる
      "claude"

      # Meltype: 日本語IME。nixpkgs未収録で本家のflakeもLinux専用。macOSでは
      # ~/Library/Input Methodsへの配置と入力ソースの登録が必要なため、公式tapのcaskで入れる。
      # 短い名前だとtapが信頼されずスキップされるので、フルネームで書く
      "meltype/meltype/meltype"
    ];
  };
}
