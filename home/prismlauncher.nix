# Minecraft launcher, with a Java path that survives rebuilds.
#
# Prism saves the JDK's absolute path in prismlauncher.cfg. That store path
# disappears at the next garbage collection after a JDK bump, and Prism then
# opens its Java setup wizard. It also does so on a new hostname. So this:
#
#   1. Points JavaPath at a symlink Home Manager re-aims on every rebuild.
#   2. Sets IgnoreJavaWizard ("Skip Java setup prompt on startup").
#
# This only concerns the global default. Per instance, AutomaticJavaSwitch picks
# a matching JDK from the list the nixpkgs wrapper provides (25, 21, 17 and 8)
# and heals itself after a rebuild.

{
  config,
  pkgs,
  lib,
  ...
}:

let
  # The global fallback JDK, used when auto-switching finds nothing compatible
  # for an instance. 21 rather than the newest, because Prism matches the major
  # version *exactly* against the list the Minecraft version profile asks for,
  # and current Minecraft asks for 21 — a 25 fallback would simply never match.
  #
  # prismlauncher's wrapper already depends on it, so it adds nothing to the
  # closure.
  fallbackJdk = pkgs.jdk21;

  # Next to Prism's data directory rather than inside it, since Prism manages that
  # one itself.
  jdkLink = ".local/share/prismlauncher-jdk";

  javaPath = "${config.home.homeDirectory}/${jdkLink}/bin/java";

  prismCfg = "${config.xdg.dataHome}/PrismLauncher/prismlauncher.cfg";
in
{
  home.packages = [ pkgs.prismlauncher ];

  home.file.${jdkLink}.source = fallbackJdk;

  # Prism rewrites the whole file on exit, so it can't be a read-only link and
  # only these keys are patched. If Prism is running during a rebuild, closing it
  # undoes the change until the next activation.
  home.activation.prismJavaDefaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    prism_cfg="${prismCfg}"

    if [[ ! -v DRY_RUN ]]; then
      # Seed the file on a new machine, so even the first launch skips the wizard.
      if [ ! -e "$prism_cfg" ]; then
        mkdir -p "$(dirname "$prism_cfg")"
        printf '[General]\n' > "$prism_cfg"
      fi

      # Prefixed because all activation steps share one bash script. For the same
      # reason a failure below must not be fatal: it would abandon the rest.
      prism_set_key() {
        if ${pkgs.gnugrep}/bin/grep -q "^$1=" "$prism_cfg"; then
          ${pkgs.gnused}/bin/sed -i "s|^$1=.*|$1=$2|" "$prism_cfg"
        else
          ${pkgs.gnused}/bin/sed -i "/^\[General\]/a $1=$2" "$prism_cfg"
        fi
      }

      prism_set_key JavaPath "${javaPath}" || \
        echo "Prism: could not set JavaPath — continuing activation anyway." >&2
      prism_set_key IgnoreJavaWizard true || \
        echo "Prism: could not set IgnoreJavaWizard — continuing activation anyway." >&2
    else
      echo "Would point Prism's JavaPath at ${javaPath}"
    fi
  '';
}
