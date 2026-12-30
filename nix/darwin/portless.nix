# portlessのプロキシをroot権限で常駐させる。
# 443番で待ち受けるにはrootが要り、常駐していないとportless runのたびにsudoの認証が走る
{ config, pkgs, ... }:
let
  user = config.users.users.${config.system.primaryUser};
in
{
  launchd.daemons.portless-proxy = {
    command = "${pkgs.nodejs}/bin/node ${user.home}/.bun/bin/portless proxy start --foreground --port 443 --https --skip-trust";
    environment = {
      HOME = user.home;
      PORTLESS_STATE_DIR = "${user.home}/.portless";
      # rootで動くportlessが、状態ファイルの所有者をこのユーザーに戻すために使う
      SUDO_USER = user.name;
      SUDO_UID = "501";
      SUDO_GID = "20";
    };
    serviceConfig = {
      # `portless service install`が使うラベルに合わせる
      Label = "sh.portless.proxy";
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "${user.home}/.portless/service.log";
      StandardErrorPath = "${user.home}/.portless/service.log";
    };
  };
}
