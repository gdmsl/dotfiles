# Starship prompt, shared by fish, bash and zsh. Only settings that differ from
# `starship print-config --default` are listed: https://starship.rs/config/

{
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    enableBashIntegration = true;
    enableZshIntegration = true;

    settings = {
      aws = {
        format = "on [$symbol($profile )(\\($region\\) )(\\[$duration\\])]($style)";
      };

      buf = {
        format = "with [$symbol ($version)]($style)";
        symbol = "";
      };

      character = {
        success_symbol = "[╰─>](bold cyan)";
        error_symbol = "[╰─](bold red)[×](bold red)";
      };

      cmd_duration = {
        show_milliseconds = true;
        format = "took [$duration](bold yellow) ";
        disabled = true;
        show_notifications = true;
      };

      deno = {
        detect_files = [
          "deno.json"
          "deno.jsonc"
          "mod.ts"
          "deps.ts"
          "mod.js"
          "deps.js"
        ];
      };

      directory = {
        format = "[$path](bold #89dceb)[$read_only](bold yellow) ";
        repo_root_format = "[$before_root_path]($style)[$repo_root]($repo_root_style)[$path]($style)[$read_only]($read_only_style) ";
        style = "bold underline";
        read_only = " 🔒";
      };

      docker_context = {
        detect_files = [
          "docker-compose.yml"
          "docker-compose.yaml"
          "Dockerfile"
        ];
      };

      elixir = {
        format = "via [$symbol($version \\(OTP $otp_version\\) )]($style)";
      };

      git_branch = {
        format = "on [$symbol$branch]($style)(:[$remote]($style)) ";
      };

      golang = {
        detect_files = [
          "go.mod"
          "go.sum"
          "glide.yaml"
          "Gopkg.yml"
          "Gopkg.lock"
          ".go-version"
        ];
      };

      hg_branch = {
        format = "on [$symbol$branch]($style) ";
      };

      hostname = {
        ssh_only = false;
        format = "[$hostname](#94e2d5) in ";
        style = "bold";
      };

      java = {
        detect_files = [
          "pom.xml"
          "build.gradle.kts"
          "build.sbt"
          ".java-version"
          "deps.edn"
          "project.clj"
          "build.boot"
        ];
      };

      jobs = {
        disabled = true;
      };

      kotlin = {
        symbol = " ";
      };

      lua = {
        symbol = " ";
      };

      nodejs = {
        detect_files = [
          "package.json"
          ".node-version"
          ".nvmrc"
        ];
      };

      purescript = {
        detect_files = [ "spago.dhall" ];
      };

      python = {
        python_binary = [
          "python"
          "python3"
          "python2"
        ];
        detect_extensions = [ "py" ];
      };

      rlang = {
        detect_files = [ ".Rprofile" ];
      };

      status = {
        symbol = "✖";
        pipestatus_format = "\\[$pipestatus\\] => [$symbol$common_meaning$signal_name$maybe_int]($style)";
      };

      terraform = {
        detect_extensions = [
          "tf"
          "tfplan"
          "tfstate"
        ];
      };

      username = {
        format = "[╭─](#b4befe)[$user](#b4befe)[@](bold)";
        style_root = "bold";
        style_user = "bold";
        show_always = true;
      };
    };
  };
}
