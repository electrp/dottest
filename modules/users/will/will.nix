{
  inputs,
  ...
}:
let
  username = "will";
in {
  flake.modules.nixos."${username}"= 
    {
      lib,
      config,
      pkgs,
      pkgs-main,
      ...
    }:
    {
      imports = with inputs.self.modules.nixos; [
        niri code firefox alacritty discord steam godot direnv dolphin pipewire musnix kde umbriel ssh noctalia
        inputs.nix-flatpak.nixosModules.nix-flatpak
      ];

      home-manager.users."${username}" = {
        imports = [
          inputs.self.modules.homeManager."${username}"
        ];
      };


      fonts = {
        enableDefaultPackages = true; # Ensures basic default system fonts are present
        
        # Crucial for older desktop environments or specific GTK/GNOME setups
        fontDir.enable = true; 

        packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          fira-code
          dejavu_fonts
          freefont_ttf
          noto-fonts
          # Add any other fonts you expect GNOME to use here
        ];
      };

      users.users."${username}" = {
        isNormalUser = true;
        initialPassword = "changeme";
        shell = pkgs.zsh;
        extraGroups = [ "wheel" "networkmanager" ]; # Add "wheel" here
      };

      programs.appimage.enable = true;
      programs.appimage.binfmt = true;
      programs.appimage.package = pkgs.appimage-run.override {
        extraPkgs = pkgs: with pkgs; [
          icu
          libxcrypt-legacy
          zlib
          stdenv.cc.cc.lib # Provides libstdc++.so.6
          sdl3
          webkitgtk_6_0
          gtk4
        ];
      };

      programs.zsh.enable = true;
      services.openssh.enable = true;

      # Enable udisks2 (usually needed for gnome-disks/thunar)
      services.udisks2.enable = true;
      # Recommended: Enable gvfs for userspace mounting in file managers
      services.gvfs.enable = true;


      # TODO: Add elsewhere
      nixpkgs.config.allowUnfree = true;
      nix.settings.experimental-features = [ "nix-command" "flakes" ];
      environment.systemPackages = [
        pkgs.git
        pkgs.gh

        # TODO: Get platform using varaible so this is portable
        inputs.tidaLuna.packages.x86_64-linux.default
        inputs.sone.packages.x86_64-linux.default
        pkgs.surge-xt 
        pkgs.vital
        pkgs.zynaddsubfx
        pkgs.decent-sampler
        pkgs.neural-amp-modeler-lv2
        pkgs.kdePackages.kwallet
        pkgs.kdePackages.kio
        pkgs.kdePackages.kio-fuse
        pkgs.kdePackages.kio-extras
        pkgs.kdePackages.qtwayland
        pkgs.qt5.qtwayland
        /* (pkgs.lutris.override {
          buildFHSEnv = args: pkgs.buildFHSEnv (args // {
            multiPkgs = envPkgs: let
              originalPkgs = args.multiPkgs envPkgs;
              customLdap = envPkgs.openldap.overrideAttrs (_: {
                doCheck = false;
              });
            in
              builtins.filter (p: (p.pname or "") != "openldap") originalPkgs ++ [ customLdap ];
          });
        }) */
        pkgs.obsidian
      ];

      services.udev.extraRules = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0666", TAG+="uaccess"
      '';

      services.flatpak.enable = true;
      programs.kdeconnect.enable = true;


      security.pam.services = {
        login.kwallet.enable = true;
        kwallet.enable = true;
        # Or use your specific username if needed, e.g., security.pam.services.<your-username>.kwallet.enable = true;
      };

      systemd.settings.Manager = {
        DefaultLimitNOFILE = 524288;
      };
      security.pam.loginLimits = [{
        domain = "will";
        type = "hard";
        item = "nofile";
        value = "524288";
      }];

      programs.partition-manager.enable = true;
      networking.firewall.allowedTCPPorts = [ 8080 ];

    };
  
  flake.modules.homeManager."${username}" = { pkgs, pkgs-main, ... }:
  let
    reaper-fixed = pkgs.reaper.overrideAttrs (oldAttrs: {
      nativeBuildInputs = (oldAttrs.nativeBuildInputs or []) ++ [
        # Pin to an older working version of patchelf
        (pkgs.patchelf.overrideAttrs (
          finalAttrs: _: {
            version = "0.15.2";
            src = pkgs.fetchurl {
              url = "https://github.com/NixOS/patchelf/releases/download/${finalAttrs.version}/patchelf-${finalAttrs.version}.tar.bz2";
              hash = "sha256-F3RfVkFZyOIo/EEtplogSLhGxLa0Igt3y/IkFuAvLXw=";
            };
          }
        ))
      ];
    });
  in
  {
    home.username = "${username}";
    home.stateVersion = "26.05";

    home.packages = with pkgs; [
      libreoffice-stable
      reaper-fixed
      kdePackages.plasma-systemmonitor
      prismlauncher
      # surge
      yabridgectl
      bs-manager
      (pkgs.yabridge.overrideAttrs (oldAttrs: { wine = pkgs.wineWow64Packages.staging; }))
      wineWow64Packages.waylandFull
      winetricks
      vintagestory
      heroic
      deadlock-mod-manager
      neovim
    ];

    home.file."./" = {
      source = ./home_env;
      recursive = true;
    };
  };
}
