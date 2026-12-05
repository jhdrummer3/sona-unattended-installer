# flake.nix: the Sona installer with no questions.
#
# Build the disc with:
#     nix build
# It ends up in result/iso, named sona-unattended-....iso.
#
# Sona comes from github.com/chasecichorz/Sona. To build with Sona's
# newest, first run:
#     nix flake update sona

{
  description = "Sona's network installer, with no questions: start it and walk away";

  inputs.sona.url = "github:chasecichorz/Sona";

  outputs = { self, sona, ... }:
    let
      # Sona's own network installer disc, with unattended.nix on top.
      iso = sona.nixosConfigurations.sona-netinst-iso.extendModules {
        modules = [ (import ./unattended.nix { inherit sona; }) ];
      };
    in
    {
      nixosConfigurations.sona-unattended-iso = iso;
      packages.x86_64-linux.sona-unattended-iso = iso.config.system.build.isoImage;
      packages.x86_64-linux.default = iso.config.system.build.isoImage;
    };
}
