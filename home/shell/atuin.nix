# Searchable shell history on Ctrl-R, with directory, exit code and duration.

{
  programs.atuin = {
    enable = true;
    settings = {
      style = "compact";
      inline_height = 20; # lines
    };
  };
}
