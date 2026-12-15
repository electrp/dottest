{ inputs, lib, config, ... }:
{
  flake.nixosConfigurations = inputs.self.lib.clib.mkNixos "aarch64-linux" "thor";

  flake.modules.nixos.thor = { pkgs, config, ...}: {
    imports = with inputs.self.modules.nixos; [ 
      home-manager
      tailscale
    ];


    nixpkgs.buildPlatform.system = "x86_64-linux";

    boot = {
      /* loader.grub.enable = true;
      loader.grub.efiSupport = true;
      loader.grub.efiInstallAsRemovable = true;
      loader.grub.device = "nodev";
      loader.grub.configurationLimit = 20;
      #loader.efi.canTouchEfiVariables = true;
      loader.efi.efiSysMountPoint = "/boot"; */

      kernelParams = [
        "efi=noruntime"
        "clk_ignore_unused"
        "pd_ignore_unused"
        "arm64.nopauth"
        # "iommu.passthrough=0"
        # "iommu.strict=0"
        "pcie_aspm.policy=powersupersave"
      ];
      initrd = {
        includeDefaultModules = false;
        availableKernelModules = [
          "nvme"
          "phy_qcom_qmp_pcie"
          # "pcie_qcom"
          "i2c_hid_of"
          "i2c_qcom_geni"
          "leds_qcom_lpg"
          "pwm_bl"
          "qrtr"
          "pmic_glink_altmode"
          "gpio_sbu_mux"
          "phy_qcom_qmp_combo"
          "panel-edp"
          "msm"
          "phy_qcom_edp"
        ];
      };
    };

    # fileSystems."/" = {
    #   device = "none";
    #   fsType = "tmpfs"; # Can be set to "ramfs", though tmpfs is safer
    #   options = [ "defaults" "size=2G" "mode=755" ];
    # };

    networking.hostName = "thor"; 
    networking.networkmanager.enable = true;

    time.timeZone = "America/Los_Angeles";

    /*
    boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "usbhid" "sd_mod" ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ 
      "kvm-amd"
    ];
    boot.extraModulePackages = [ ];
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

    boot.kernelParams = [  ];

    fileSystems."/" =
      { device = "/dev/disk/by-uuid/4fb01360-40e1-4b28-be6c-de2d323b0fea";
        fsType = "ext4";
      };

    fileSystems."/boot" =
      { device = "/dev/disk/by-uuid/5CD4-89AC";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" ];
      };

    # fileSystems."/home/will/mnt/big" =
    #   { device = "/dev/disk/by-uuid/B6B89216B891D569";
    #     fsType = "ntfs";
    #     options = [ "uid=1000" "gid=100" "dmask=007" "fmask=117" "nofail" ];
    #   };

    # fileSystems."/mnt/alt" =
    #   { device = "/dev/disk/by-uuid/760c2efe-1aa6-4968-9796-ee7655dd39c9";
    #     fsType = "ext4";
    #     options = [ "users" "nofail" ];
    #   };

    swapDevices = [ {
      device = "/var/lib/swapfile";
      size = 16*1024; # 16 GB
    }];

    programs.gamemode.enable = true;

    time.timeZone = "America/Los_Angeles";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    services.xserver.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ]; 
    
    hardware = {
      graphics = {
        enable = true;
        enable32Bit = true;
      };
      amdgpu = {
        opencl.enable = true;
        initrd.enable = true;
      };
      nvidia = {
        open = true;
        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;
      };
    };
    hardware.enableRedistributableFirmware = true;
    hardware.nvidia.modesetting.enable = true;

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    boot.supportedFilesystems = [ "ntfs" ];

    services.printing = {
      enable = true;
      drivers = with pkgs; [
        cups-filters
        cups-browsed
      ];
    };
    services.ipp-usb.enable = true;

    # temp git server
    users.users.git = {
      isSystemUser = true;
      group = "git";
      home = "/var/lib/git-server";
      createHome = true;
      shell = "${pkgs.git}/bin/git-shell";
      openssh.authorizedKeys.keys = [
        # FIXME: Add pubkeys of authorized users
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF38sHxXn/r7KzWL1BVCqcKqmZA/V76N/y5p52UQghw7 example"
      ];
    };

    users.groups.git = {};

    services.openssh = {
      enable = true;
      extraConfig = ''
        Match user git
          AllowTcpForwarding no
          AllowAgentForwarding no
          PasswordAuthentication no
          KbdInteractiveAuthentication no
          PermitTTY no
          X11Forwarding no
      '';
    };

    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    */
  };
}