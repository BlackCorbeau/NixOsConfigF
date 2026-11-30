{ config, pkgs, lib, ... }:
let
  iptables = "${pkgs.iptables}/bin/iptables";

  # Bypass zapret NFQUEUE processing for VPN tunnel interfaces so that
  # Clash Verge (TUN mode) and zapret can work together without interfering
  # with each other's traffic.
  zapretVpnBypass = pkgs.writeShellScript "zapret-vpn-bypass" ''
    set -euo pipefail

    add_bypass() {
      local table="$1" chain="$2" dir_flag="$3" iface="$4"
      # Insert RETURN before zapret's NFQUEUE rules if not already present.
      if ! ${iptables} -w -t "$table" -C "$chain" "$dir_flag" "$iface" -j RETURN 2>/dev/null; then
        ${iptables} -w -t "$table" -I "$chain" 1 "$dir_flag" "$iface" -j RETURN
      fi
    }

    for iface in Mihomo Meta tun0 tun1 tun2 utun0 utun1 clash0; do
      # Outgoing packets routed into the VPN tunnel / replies from it.
      add_bypass mangle POSTROUTING -o "$iface"
      add_bypass mangle OUTPUT      -o "$iface"
      add_bypass mangle PREROUTING  -i "$iface"
      add_bypass mangle INPUT       -i "$iface"
    done

    # Also support common TUN name prefix used by some cores.
    for iface in tun+ utun+; do
      if ! ${iptables} -w -t mangle -C POSTROUTING -o "$iface" -j RETURN 2>/dev/null; then
        ${iptables} -w -t mangle -I POSTROUTING 1 -o "$iface" -j RETURN
      fi
      if ! ${iptables} -w -t mangle -C OUTPUT -o "$iface" -j RETURN 2>/dev/null; then
        ${iptables} -w -t mangle -I OUTPUT 1 -o "$iface" -j RETURN
      fi
      if ! ${iptables} -w -t mangle -C PREROUTING -i "$iface" -j RETURN 2>/dev/null; then
        ${iptables} -w -t mangle -I PREROUTING 1 -i "$iface" -j RETURN
      fi
      if ! ${iptables} -w -t mangle -C INPUT -i "$iface" -j RETURN 2>/dev/null; then
        ${iptables} -w -t mangle -I INPUT 1 -i "$iface" -j RETURN
      fi
    done
  '';
in
{
  # VPN TUN interfaces (e.g. Clash Verge) require loose reverse path filtering.
  networking.firewall.checkReversePath = "loose";

  services.zapret-discord-youtube = {
    enable = true;
    # general(ALT) uses "fake,fakedsplit" with 6 repeats and TCP timestamp
    # fooling for every host in list-general. On a direct connection that
    # rewrites/splits TLS handshakes and can throttle or break ordinary HTTPS
    # (including API calls). SIMPLE FAKE only injects fake packets and leaves
    # the original packet intact, so it is much safer.
    configName = "general (SIMPLE FAKE)";

    # Game Filter: "null" (отключен), "all" (TCP+UDP), "tcp" (только TCP), "udp" (только UDP)
    gameFilter = "null";

    # Never desync services that must stay reachable while zapret is on.
    listExclude = [
      "opencode.ai"
      "openai.com"
      "anthropic.com"
      "cloudflare.com"
    ];

    # Upstream ipset-all.txt contains 1.1.1.0/24, while Clash resolves via
    # https://1.1.1.1/dns-query and https://8.8.8.8/dns-query. When TUN is off
    # those DoH requests went through nfqws and got mangled, which broke DNS
    # and made the whole connection crawl. Keep resolvers out of desync.
    ipsetExclude = [
      "1.1.1.0/24"
      "8.8.8.0/24"
      "64.188.64.0/24"
    ];

    # Telegram domains to run through the DPI bypass. Subdomains are matched
    # automatically (web.telegram.org, api.t.me, static.telegram.org, ...), so
    # listing the base domain is enough. Collected from the upstream zapret
    # issue #5820 and the ru-routing-dat/AdGuard Telegram lists.
    listGeneral = [
      # core / web / messaging
      "telegram.org"
      "t.me"
      "telegram.me"
      "telegra.ph"
      "tx.me"
      "telesco.pe"
      "tg.dev"
      "tg.org"
      "tgram.org"
      "torg.org"

      # CDN, media and auxiliary Telegram services
      "telegram-cdn.org"
      "cdn-telegram.org"
      "telega.one"
      "telegram.dog"
      "telegram.space"
      "tdesktop.com"
      "comments.app"
      "contest.com"
      "graph.org"
      "quiz.directory"
      "fragment.com"
      "usercontent.dev"
      "nicegram.app"
      "telegramdownload.com"
      "telegramapp.org"

      # other Telegram domains / country TLDs
      "teleg.xyz"
      "telegram.ai"
      "telegram.asia"
      "telegram.biz"
      "telegram.cloud"
      "telegram.cn"
      "telegram.co"
      "telegram.com"
      "telegram.de"
      "telegram.dev"
      "telegram.eu"
      "telegram.fr"
      "telegram.host"
      "telegram.in"
      "telegram.info"
      "telegram.io"
      "telegram.jp"
      "telegram.net"
      "telegram.qa"
      "telegram.ru"
      "telegram.services"
      "telegram.solutions"
      "telegram.team"
      "telegram.tech"
      "telegram.uk"
      "telegram.us"
      "telegram.website"
      "telegram.xyz"

      # Nix substituters declared in flake.nix (extra-substituters). Without a
      # VPN/bypass these are unreachable from this network, so route them
      # through the same DPI bypass.
      "nix.lair.moe"
      "nix-community.cachix.org"
      "cache.garnix.io"
      "hyprland.cachix.org"
      "ezkea.cachix.org"
      "risdeveau.cachix.org"
      "yazi.cachix.org"
      "noctalia.cachix.org"
    ];

    # ipset-all already ships ~33k upstream ranges; only add explicit entries
    # when a specific IP needs desyncing.
    ipsetAll = [ ];
  };

  # Clash Verge TUN mode sends all traffic through a tunnel interface. Without
  # these RETURN rules nfqws would try to desync packets already handled by the
  # proxy, which breaks the proxy connection. Effectively zapret only works on
  # direct (non-TUN) connections; that is expected and intentional.
  systemd.services.zapret-discord-youtube.serviceConfig.ExecStartPost =
    lib.mkAfter [ zapretVpnBypass ];
}
