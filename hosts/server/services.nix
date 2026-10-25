{
  pkgs,
  unstablePkgs,
  config,
  ...
}: let
  ip = "192.168.1.65";
  #ip = "ekko"; # Defined in configuration.nix
in {
  #services.displayManager.ly.enable = true; # login manager (broken)

  services.logind.settings.Login = {
    # keep running when lid closed
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
  };

  # sudo smbpasswd -a aved has to be run first to set a valid pswd
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "NixOS Server";
        "netbios name" = "myserver";
        security = "user";
        "map to guest" = "never";
      };
      dropin = {
        path = "/home/aved/dropIn";
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "valid users" = "aved";
        "create mask" = "0664";
        "directory mask" = "0775";
      };
    };
  };

  services.prometheus = {
    # Server monitoring (not a dashboard)
    enable = false;
    exporters.node = {
      enable = true;
      port = 9100;
      enabledCollectors = [
        "systemd"
        "processes"
      ]; # TODO add more
      openFirewall = true; # true when you want it on lan
    };
    scrapeConfigs = [
      {
        job_name = "local-node";
        static_configs = [{targets = ["localhost:9100"];}];
      }
    ];
  };

  services.grafana = {
    # prometheus dashboard
    enable = false;
    settings.server = {
      http_addr = "0.0.0.0";
      http_port = 3000;
    };
  };

  services.cgit.main = {
    #TODO make it pretty
    enable = false;
    #scanPath = "/var/lib/git";
    group = "git";
    settings = {
      repository-sort = "age";
      "repo.defbranch" = "main";
      scan-hidden-path = true;
      scan-tree = "/var/lib/git";
      root-title = "Ekko git server";
      root-desc = "Git backups and projects not worthy of Codeberg";
      "options.enable-git-config" = 1; # Ai says I need it
    };
    gitHttpBackend = {
      enable = true;
      checkExportOkFiles = false; #IDk what this does
    };
    repos.".dotfiles" = {
      desc = "My NixOs dotfiles";
      path = "/var/lib/git/.dotfiles";
    };
    repos.serverDots = {
      desc = "Dotfiles for a NixOs home server";
      path = "/var/lib/git/serverDots";
    };
  };

  services.forgejo = {
    enable = false;
    database.type = "sqlite3";
    settings = {
      server = {
        DOMAIN = "${ip}";
        HTTP_PORT = 3001;
        HTTP_ADDR = "0.0.0.0";
        SSH_PORT = 22;
      };
      repository = {
        DEFAULT_BRANCH = "main";
      };

      ui.DEFAULT_THEME = "arc-green";
    };
  };

  services.minecraft-server = {
    enable = true;
    eula = true;
    declarative = true;
    openFirewall = true;
    package = pkgs.minecraftServers.vanilla-1-21;
    serverProperties = {
      server-port = 25565; # Default
      #level-seed = "k";
      gamemode = "survival";
      difficulty = "hard";
      hardcore = true;
      simulation-distance = 20;
      motd = "Ekko minecraft";
      #online-mode = false; #I think this enables cracked
    };
  };

  # Minecraft server in Rust
  # Stable doesnt have a builtin module for it yet
  systemd.services.pumpkin = {
    enable = false;
    description = "Pumpkin Minecraft Server";
    wantedBy = ["multi-user.target"];
    after = ["network.target"];

    serviceConfig = {
      ExecStart = "${unstablePkgs.pumpkin}/bin/pumpkin --port 25566";
      Restart = "on-failure";

      # Optional hardening
      DynamicUser = true;
      StateDirectory = "pumpkin";
      WorkingDirectory = "/var/lib/pumpkin";
    };
  };

  services.jellyfin = {
    enable = true;
    openFirewall = true;
    user = "aved";
    group = "users";
  };

  services.qbittorrent = {
    enable = true;
    openFirewall = true;
    webuiPort = 8081;
  };

  # https://wiki.nixos.org/wiki/Pi-Hole
  services.pihole-ftl = {
    enable = false;
    openFirewallDNS = true;
    openFirewallWebserver = true;
    lists = [
      {
        url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
        type = "block";
        enabled = true;
        description = "StevenBlack blocklist";
      }
    ];
    settings = {
      dns.upstreams = ["9.9.9.9" "1.1.1.1"];
      dns.hosts = ["192.168.1.65 ekko"]; # Custom domains
    };
  };

  services.pihole-web = {
    enable = false;
    ports = [80];
  };

  systemd.services.copyparty = {
    description = "Copyparty file server";

    after = ["network-online.target"];
    wants = ["network-online.target"];

    wantedBy = ["multi-user.target"];
    serviceConfig = {
      ExecStart = "${pkgs.copyparty}/bin/copyparty -c /home/aved/.config/copyparty/copyparty.conf";
      Restart = "on-failure";

      User = "aved"; # Could give it its own user
      Group = "users";
    };
  };

  # Very nixy use of "let" here ;)
  services.kiwix-serve = let
    kiwixPath = "/var/lib/kiwix";
  in {
    enable = true;
    port = 8082;
    openFirewall = true;
    extraArgs = ["--verbose" "--skipInvalid"];
    # You have to install these in that path manually (to avoid long rebuilds)
    library = {
      # In /var to avoid permission issues
      wikipedia = "${kiwixPath}/wikipedia_en_all_maxi_2026-08.zim";
      nix = "${kiwixPath}/devdocs_en_nix_2026-07.zim";
      bash = "${kiwixPath}/devdocs_en_bash_2026-04.zim";
    };
  };

  services.glance = {
    # Dashboard, maybe just move this to yaml cuz this is messy
    enable = true;
    openFirewall = true;
    settings.server = {
      "host" = ""; # kept overriding the port
      "listen-address" = "0.0.0.0";
      "port" = 8080;
    };

    settings.pages = [
      {
        name = "Dashboard";
        columns = [
          {
            size = "small";
            widgets = [
              {type = "calendar";}
              {
                type = "weather";
                location = "Seville";
                unit = "metric";
              }
            ];
          }
          {
            size = "full";
            widgets = [
              {
                type = "monitor";
                title = "Ekko server";
                sites = [
                  {
                    title = "Git";
                    url = "http://${ip}";
                    icon = "si:git"; #Todo customize this
                  }
                  {
                    title = "Jellyfin";
                    url = "http://${ip}:8096";
                    icon = "si:jellyfin";
                  }
                  {
                    title = "qBittorrent";
                    url = "http://${ip}:${builtins.toJSON config.services.qbittorrent.webuiPort}";
                    icon = "si:qbittorrent";
                  }
                  {
                    title = "Minecraft";
                    url = "http://${ip}:${builtins.toJSON config.services.minecraft-server.serverProperties.server-port}";
                    icon = "si:minecraft";
                  }
                  {
                    title = "Grafana";
                    url = "http://${ip}:3000";
                    icon = "si:grafana";
                  }
                  {
                    title = "PiHole";
                    url = "http://${ip}:80";
                    icon = "si:raspberrypi";
                  }
                  {
                    title = "Copyparty";
                    url = "http://${ip}:3923";
                    icon = "si:files";
                  }
                  {
                    title = "Kiwix";
                    url = "http://${ip}:${builtins.toJSON config.services.kiwix-serve.port}";
                    icon = "si:wikipedia";
                  }
                ];
              }
            ];
          }
        ];
      }
    ];
  };
}
