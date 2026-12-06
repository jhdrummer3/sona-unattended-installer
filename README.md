# Sona installer with no questions

An installer for [Sona](https://github.com/chasecichorz/Sona), the Linux for
blind people, that asks no questions. Start the computer from it, walk away,
and come back to a talking Sona.

It is Sona's own network installer, the small text-only one that talks with
Fenrir, with one thing added: it can install without asking anything. Sona
itself is downloaded from the internet while it installs, so you always get
the newest Sona, with the newest Linda.

## Download

The disc is on the Releases page, named sona-unattended-....iso, about
1.6 gigabytes. Write it to a USB stick of 4 gigabytes or more. Everything on
the stick is erased.

On Linux:

    sudo dd if=sona-unattended-....iso of=/dev/sdX bs=4M status=progress oflag=sync

Put the stick's name in place of /dev/sdX. Check it twice with lsblk first:
the wrong name erases the wrong drive.

## Using it

1. Plug in a network cable, if the computer can take one.
2. Start the computer from the USB stick.
3. The boot menu is silent. Wait about 10 seconds, or press Enter, and the
   install starts with no questions. Fenrir reads aloud what it is doing.

The boot menu has two entries:

- The first, chosen by itself after 10 seconds: no questions.
- The second (Down Arrow once, then Enter): the usual Sona network
  installer, which asks about your sound card, voice, network, time zone,
  keyboard, computer name, account and disk.

## What it sets up with no questions

- Sound: it speaks through every sound card at once (the speakers, a
  monitor's HDMI sound, a USB headset), so you hear it whichever one has
  the speakers. Any card below half volume is turned up to 70 percent.
- Voice: OpenEVV, the same voice as Linda.
- Network: the network cable. It waits up to two minutes for one. With
  no cable it has to ask about Wi-Fi, as it can't guess the password.
- Time zone: the one your internet connection is in, looked up the same
  way Ubuntu's installer does it. If that fails, UTC.
- Keyboard: US English.
- Computer name: sona.
- Your account: the username is sona, and the password is sona too.
- Disk: the only disk Sona can go on. A USB drive is never chosen by
  itself, nor a disk under 50 gigabytes. With more than one disk it could
  use, it asks which one, as the wrong disk would be erased.

Sona Manager changes all of these afterwards: the password in Sign-in and
Security, and the time zone, computer name and keyboard in System.

## Keeping you safe

- Before the disk is erased, it says which disk, then counts down for 30
  seconds. Press any key to stop, and nothing is changed. Control+C stops
  it too, at any time before then.
- After installing, it restarts by itself in 30 seconds (any key stays).
  Take the USB stick out. If the computer starts from the stick again, the
  installer sees Sona already on the disk and asks before erasing it, so
  it can't go round and round reinstalling.
- Nothing is changed until that countdown has finished.

## Building the disc yourself

You need Nix with flakes turned on.

    nix build

The disc ends up in result/iso. To build with Sona's newest version, run
`nix flake update sona` first.

## Files

- flake.nix: takes Sona from github.com/chasecichorz/Sona and builds the disc.
- unattended.nix: Sona's network installer disc, with the two boot menu
  entries and this folder's installer.
- sona-netinstall.py: Sona's network installer with the no-questions mode
  added. Try it on any Linux computer without changing anything:

      python3 sona-netinstall.py --check
      python3 sona-netinstall.py --dry-run --unattended

## License

GPL-3.0. See LICENSE.
