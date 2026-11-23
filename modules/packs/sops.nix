{
  inputs,
  ...
}:
{
  flake.modules.nixos.sops = {
    imports = [
      inputs.sops.nixosModules.sops
    ];
    home-manager.sharedModules = [
      inputs.self.modules.homeManager.sops
    ];

    # TODO: update this when you actually have a use for it. sops is cool!
    # sops.defaultSopsFile = ../../secrets//example.yaml;
    # sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    # sops.secrets.example_key = {};

    /* sops.secrets.github_token = {
      # The sops file can be also overwritten per secret...
      sopsFile = ./other-secrets.json;
      # ... as well as the format
      format = "json";
    } ;*/
  };

  flake.modules.homeManager.sops = {
  };
}