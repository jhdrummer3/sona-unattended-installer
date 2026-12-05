# unattended.nix: Sona's network installer disc, with no questions.
#
# It starts from Sona's own network installer disc (netinst.nix in
# github.com/chasecichorz/Sona) and changes three things:
#   - the installer is the one in this folder (sona-netinstall.py), which
#     can install with no questions;
#   - the first boot menu entry installs with no questions, and a second
#     entry, just below it, asks the usual questions;
#   - the disc is named sona-unattended-....iso.
#
# sona is Sona's flake (flake.nix hands it in): the two other files the
# installer needs, flake.nix and sona-hardware.py, come from there, so they
# are always Sona's newest.

{ sona }:

{ config, lib, pkgs, ... }:

let
  installer = pkgs.runCommand "sona-netinstall-unattended" { } ''
    mkdir -p $out/bin $out/share/sona-netinstall
    cp ${./sona-netinstall.py} $out/share/sona-netinstall/sona-netinstall.py
    cp ${sona}/installer/flake.nix $out/share/sona-netinstall/flake.nix
    cp ${sona}/installer/sona-hardware.py $out/share/sona-netinstall/sona-hardware.py
    cat > $out/bin/sona-netinstall <<EOF
    #!${pkgs.runtimeShell}
    # No questions, unless the boot menu's second entry ("with questions")
    # was chosen: it puts sona.questions on the kernel's command line.
    if ${pkgs.gnugrep}/bin/grep -qw sona.questions /proc/cmdline; then
      exec ${pkgs.python3}/bin/python3 $out/share/sona-netinstall/sona-netinstall.py "\$@"
    fi
    exec ${pkgs.python3}/bin/python3 $out/share/sona-netinstall/sona-netinstall.py --unattended "\$@"
    EOF
    chmod +x $out/bin/sona-netinstall
  '';
in
{
  # Sona's disc has its own sona-netinstall; this one wins over it.
  environment.systemPackages = [ (lib.hiPrio installer) ];

  # What Fenrir reads first on the console.
  services.getty.greetingLine = lib.mkOverride 40 "Sona installer, with no questions.";

  # The boot menu. Sona's netinst.nix sets these with mkForce, so these
  # need a stronger priority still (a lower number is stronger).
  isoImage.appendToMenuLabel = lib.mkOverride 40 " Sona, no questions (erases the disk)";
  image.baseName = lib.mkOverride 40
    "sona-unattended-${config.system.nixos.label}-x86_64-linux";

  # The second entry on the boot menu: Down Arrow once, then Enter.
  specialisation.questions.configuration = {
    isoImage.appendToMenuLabel = lib.mkOverride 30 " Sona, with questions";
    boot.kernelParams = [ "sona.questions" ];
    # Without this, Fenrir would greet with "no questions" here too.
    services.getty.greetingLine = lib.mkOverride 30 "Sona installer, with questions.";
  };
}
