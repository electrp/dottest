{
  inputs,
  ...
}:
{
  flake.modules.nixos.podman = {
    home-manager.sharedModules = [
      inputs.self.modules.homeManager.podman
    ];

    virtualisation.podman = {
      enable = true;
      dockerCompat = true; # Creates a symlink from docker to podman
      defaultNetwork.settings.dns_enabled = true; # Required for containers under podman-compose to be able to talk to each other.
    };

    users.users.will = { # replace `<USERNAME>` with the actual username
      extraGroups = [
        "podman"
      ];
    }; 
  };
}    