# ディスク容量を圧迫しがちなものを定期的に掃除する。
# launchd.agents/systemd.userはそれぞれ対応OS以外では無視されるので、
# macOS(launchd)とNixOS-WSL(systemdのユーザータイマー)の両方を書いておけば分岐は不要。
{
  config,
  lib,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";

  # gomi(rmの代わりに使っているゴミ箱CLI)のゴミ箱を掃除するスクリプト
  cleanupTrash = "${dotfilesDir}/bin/cleanup-trash";

  # 消しても必要になったら再取得されるだけのキャッシュを削除するスクリプト
  cleanupCaches = "${dotfilesDir}/bin/cleanup-caches";

  # worktreeの削除後に残ったcomposeプロジェクトなどを削除するスクリプト
  cleanupDocker = "${dotfilesDir}/bin/cleanup-docker";

  # launchdのPATHは/usr/bin:/bin:/usr/sbin:/sbinだけなので、nixで入れたpnpm等が見つかるようにする
  servicePath = lib.concatStringsSep ":" [
    "${config.home.profileDirectory}/bin"
    "/run/current-system/sw/bin"
    "/opt/homebrew/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];
in
{
  # gomiのゴミ箱: 毎日
  launchd.agents.cleanup-trash = {
    enable = true;
    config = {
      ProgramArguments = [ cleanupTrash ];
      # スリープ中で実行時刻を逃した場合は、復帰後に1回だけ実行される
      StartCalendarInterval = [
        {
          Hour = 12;
          Minute = 0;
        }
      ];
      EnvironmentVariables.PATH = servicePath;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/cleanup-trash.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/cleanup-trash.log";
    };
  };

  systemd.user.services.cleanup-trash = {
    Unit.Description = "Prune old files from gomi trash";
    Service = {
      Type = "oneshot";
      ExecStart = cleanupTrash;
    };
  };
  systemd.user.timers.cleanup-trash = {
    Unit.Description = "Run gomi trash cleanup daily";
    Timer = {
      OnCalendar = "daily";
      # PCが止まっていて実行時刻を逃した場合は、次の起動時に実行する
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # キャッシュ: 毎月1日と15日（≒2週に1回）
  # launchdのStartIntervalは再起動のたびにカウントがリセットされるため、
  # 「2週間ごと」ではなく日付指定にしている
  launchd.agents.cleanup-caches = {
    enable = true;
    config = {
      ProgramArguments = [ cleanupCaches ];
      StartCalendarInterval = [
        {
          Day = 1;
          Hour = 12;
          Minute = 0;
        }
        {
          Day = 15;
          Hour = 12;
          Minute = 0;
        }
      ];
      EnvironmentVariables.PATH = servicePath;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/cleanup-caches.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/cleanup-caches.log";
    };
  };

  # NixOSはsystemdのユーザーサービスのPATHに/etc/profiles/per-user/$USER/binが入っているので設定不要
  systemd.user.services.cleanup-caches = {
    Unit.Description = "Clean up package manager and build caches";
    Service = {
      Type = "oneshot";
      ExecStart = cleanupCaches;
    };
  };
  systemd.user.timers.cleanup-caches = {
    Unit.Description = "Run cache cleanup on the 1st and 15th";
    Timer = {
      OnCalendar = "*-*-01,15 12:00:00";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # Docker: 毎日
  # ネットワークは上限に達すると新しいプロジェクトを起動できなくなるので、キャッシュより短い間隔にしている
  launchd.agents.cleanup-docker = {
    enable = true;
    config = {
      ProgramArguments = [ cleanupDocker ];
      StartCalendarInterval = [
        {
          Hour = 12;
          Minute = 0;
        }
      ];
      EnvironmentVariables.PATH = servicePath;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/cleanup-docker.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/cleanup-docker.log";
    };
  };

  # NixOSのdockerは/run/current-system/sw/binに入るのでPATHを明示する
  systemd.user.services.cleanup-docker = {
    Unit.Description = "Remove unused Docker resources";
    Service = {
      Type = "oneshot";
      Environment = "PATH=${servicePath}";
      ExecStart = cleanupDocker;
    };
  };
  systemd.user.timers.cleanup-docker = {
    Unit.Description = "Run Docker cleanup daily";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
