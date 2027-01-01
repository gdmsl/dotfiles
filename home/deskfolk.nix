# Deskfolk: the coding agents of every machine as people in an office building,
# one building per machine. `deskfolk` starts the game.
#
# The module also runs deskfolk-node, a user service that shows this machine's
# office to the other machines. It listens on port 47615 of the Tailscale
# addresses, and only once the machine knows another one. Connect two machines
# once from the game: Esc, Shared world, Connect another machine.
#
# flake.nix gives this to every NixOS host. system/shed.nix adds the wall screen.

{ inputs, ... }:

{
  imports = [ inputs.deskfolk.homeModules.default ];

  services.deskfolk.enable = true;
}
