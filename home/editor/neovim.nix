# Neovim, configured through nvf. What nvf has no option for is in
# `extraPlugins` or raw Lua (`luaConfigPre`, `luaConfigRC`).

{ pkgs, inputs, ... }:

{
  imports = [
    inputs.nvf.homeModules.default
  ];

  programs.nvf = {
    enable = true;
    settings.vim = {
      # Editor options
      options = {
        shiftwidth = 4;
        tabstop = 4;
        # Plain `y`/`p` use the system clipboard, so `d` and `x` overwrite it
        # too. See luaConfigPre for hosts without a display.
        clipboard = "unnamedplus";
      };

      # Theme
      theme = {
        enable = true;
        themes.onedark = {
          enable = true;
          setupOpts.style = "darker";
        };
        default = "onedark";
      };

      lsp.enable = true;

      treesitter = {
        enable = true;
        autotagHtml = true;
        # Pin the enclosing function or class header while scrolling
        context.enable = true;
      };

      languages = {
        clang.enable = true;
        rust = {
          enable = true;
          format.enable = true;
        };
        python = {
          enable = true;
          lsp.servers = [ "pyright" ];
          format.enable = true;
        };
        lua = {
          enable = true;
          format.enable = true;
        };
        bash = {
          enable = true;
          format.enable = true;
        };
        tex = {
          enable = true;
          format.enable = true;
        };
        cmake = {
          enable = true;
          format.enable = true;
        };
        typescript = {
          enable = true;
          format.enable = true;
        };
        nix = {
          enable = true;
          format.enable = true;
        };
        julia.enable = true;
        markdown = {
          enable = true;
          # Draws headings, tables, lists and code blocks in the buffer.
          # The raw text comes back on the line under the cursor.
          extensions.render-markdown-nvim.enable = true;
        };
      };

      formatter.conform-nvim = {
        enable = true;
        setupOpts.formatters_by_ft.cpp = [ "clang_format" ];
      };

      autocomplete.blink-cmp.enable = true;

      # `-` opens the parent directory as an editable buffer. Oil replaces
      # netrw; the sidebar tree is Snacks.explorer on <leader>e.
      utility.oil-nvim.enable = true;

      dashboard.alpha.enable = true;

      statusline.lualine.enable = true;

      # Neovim's experimental message UI, without hit-enter prompts. Called
      # directly because nvf's `ui.ui2` module always passes `msg.msg.timeout`
      # and `msg.cmd.height`, which Neovim 0.13 rejects.
      luaConfigRC.ui2 = ''
        require("vim._core.ui2").enable({ msg = { targets = "msg" } })
      '';

      tabline.nvimBufferline = {
        enable = true;
        setupOpts.options.numbers = "none"; # no ordinal before the icon
        # <leader>bp is "toggle pin" below
        mappings.cyclePrevious = null;
      };

      # The picker also replaces vim.ui.select (code actions and other prompts).
      utility.snacks-nvim = {
        enable = true;
        setupOpts.picker.enabled = true;
      };

      git.gitsigns.enable = true;

      utility.motion.flash-nvim.enable = true;
      utility.grug-far-nvim.enable = true; # search and replace
      binds.whichKey.enable = true;

      mini.ai.enable = true;
      mini.icons.enable = true;
      mini.pairs.enable = true;
      # Flash owns `s`, so surround uses LazyVim's `gs` prefix
      mini.surround = {
        enable = true;
        setupOpts.mappings = {
          add = "gsa";
          delete = "gsd";
          find = "gsf";
          find_left = "gsF";
          highlight = "gsh";
          replace = "gsr";
          update_n_lines = "gsn";
        };
      };

      # shiftwidth/tabstop above apply only to new or ambiguous files
      utility.guess-indent-nvim.enable = true;

      diagnostics.nvim-lint.enable = true;
      lsp.trouble.enable = true;
      notes.todo-comments.enable = true;

      extraPlugins = {
        # Saves a session per directory on exit, never auto-loads: <leader>qs
        persistence-nvim = {
          package = pkgs.vimPlugins.persistence-nvim;
          setup = "require('persistence').setup()";
        };
        # Claude Code in a terminal split that sees the open file and selection.
        # Keymaps under <leader>a.
        claudecode-nvim = {
          package = pkgs.vimPlugins.claudecode-nvim;
          setup = "require('claudecode').setup()";
        };
        # Continuous compilation (<localleader>ll, localleader is `,`) and
        # zathura forward search (<localleader>lv)
        vimtex = {
          package = pkgs.vimPlugins.vimtex;
          setup = "vim.g.vimtex_view_method = 'zathura'";
        };
        ts-comments-nvim = {
          package = pkgs.vimPlugins.ts-comments-nvim;
          setup = "require('ts-comments').setup()";
        };
        # Not in nixpkgs
        JuliaFormatter-vim = {
          package = pkgs.vimUtils.buildVimPlugin {
            pname = "JuliaFormatter-vim";
            version = "unstable";
            src = pkgs.fetchFromGitHub {
              owner = "kdheepak";
              repo = "JuliaFormatter.vim";
              rev = "2db5c22703fae588dad8ef5d43559a1b235fa312";
              hash = "sha256-KcIAFw8Sthaqp2aTTG0MJQTJoO0N4AhS9BNnp9IstfM=";
            };
          };
        };
      };

      keymaps = [
        # Window navigation (Ctrl+hjkl)
        {
          mode = "n";
          key = "<C-h>";
          action = "<C-w>h";
          desc = "Go to left window";
        }
        {
          mode = "n";
          key = "<C-j>";
          action = "<C-w>j";
          desc = "Go to lower window";
        }
        {
          mode = "n";
          key = "<C-k>";
          action = "<C-w>k";
          desc = "Go to upper window";
        }
        {
          mode = "n";
          key = "<C-l>";
          action = "<C-w>l";
          desc = "Go to right window";
        }

        # Window resize
        {
          mode = "n";
          key = "<C-Up>";
          action = "<cmd>resize +2<cr>";
          desc = "Increase window height";
        }
        {
          mode = "n";
          key = "<C-Down>";
          action = "<cmd>resize -2<cr>";
          desc = "Decrease window height";
        }
        {
          mode = "n";
          key = "<C-Left>";
          action = "<cmd>vertical resize -2<cr>";
          desc = "Decrease window width";
        }
        {
          mode = "n";
          key = "<C-Right>";
          action = "<cmd>vertical resize +2<cr>";
          desc = "Increase window width";
        }

        # Move lines (Alt+jk)
        {
          mode = "n";
          key = "<A-j>";
          action = "<cmd>m .+1<cr>==";
          desc = "Move line down";
        }
        {
          mode = "n";
          key = "<A-k>";
          action = "<cmd>m .-2<cr>==";
          desc = "Move line up";
        }
        {
          mode = "i";
          key = "<A-j>";
          action = "<esc><cmd>m .+1<cr>==gi";
          desc = "Move line down";
        }
        {
          mode = "i";
          key = "<A-k>";
          action = "<esc><cmd>m .-2<cr>==gi";
          desc = "Move line up";
        }
        {
          mode = "v";
          key = "<A-j>";
          action = ":m '>+1<cr>gv=gv";
          desc = "Move selection down";
        }
        {
          mode = "v";
          key = "<A-k>";
          action = ":m '<-2<cr>gv=gv";
          desc = "Move selection up";
        }

        # Better indenting (keeps selection)
        {
          mode = "v";
          key = "<";
          action = "<gv";
        }
        {
          mode = "v";
          key = ">";
          action = ">gv";
        }

        # Save with Ctrl-S
        {
          mode = [
            "i"
            "x"
            "n"
            "s"
          ];
          key = "<C-s>";
          action = "<cmd>w<cr><esc>";
          desc = "Save file";
        }

        # Buffer navigation
        {
          mode = "n";
          key = "<S-h>";
          action = "<cmd>BufferLineCyclePrev<cr>";
          desc = "Prev buffer";
        }
        {
          mode = "n";
          key = "<S-l>";
          action = "<cmd>BufferLineCycleNext<cr>";
          desc = "Next buffer";
        }
        {
          mode = "n";
          key = "[b";
          action = "<cmd>BufferLineCyclePrev<cr>";
          desc = "Prev buffer";
        }
        {
          mode = "n";
          key = "]b";
          action = "<cmd>BufferLineCycleNext<cr>";
          desc = "Next buffer";
        }

        # Diagnostics navigation
        # ]d / [d are Neovim defaults.
        {
          mode = "n";
          key = "]e";
          action = "<cmd>lua vim.diagnostic.jump({count=1, severity=vim.diagnostic.severity.ERROR, on_jump=function() vim.diagnostic.open_float({scope='cursor', focus=false}) end})<cr>";
          desc = "Next error";
        }
        {
          mode = "n";
          key = "[e";
          action = "<cmd>lua vim.diagnostic.jump({count=-1, severity=vim.diagnostic.severity.ERROR, on_jump=function() vim.diagnostic.open_float({scope='cursor', focus=false}) end})<cr>";
          desc = "Prev error";
        }
        {
          mode = "n";
          key = "]w";
          action = "<cmd>lua vim.diagnostic.jump({count=1, severity=vim.diagnostic.severity.WARN, on_jump=function() vim.diagnostic.open_float({scope='cursor', focus=false}) end})<cr>";
          desc = "Next warning";
        }
        {
          mode = "n";
          key = "[w";
          action = "<cmd>lua vim.diagnostic.jump({count=-1, severity=vim.diagnostic.severity.WARN, on_jump=function() vim.diagnostic.open_float({scope='cursor', focus=false}) end})<cr>";
          desc = "Prev warning";
        }

        # Todo comments
        {
          mode = "n";
          key = "]t";
          action = "<cmd>lua require('todo-comments').jump_next()<cr>";
          desc = "Next todo comment";
        }
        {
          mode = "n";
          key = "[t";
          action = "<cmd>lua require('todo-comments').jump_prev()<cr>";
          desc = "Previous todo comment";
        }

        # File tree
        {
          mode = "n";
          key = "<leader>e";
          action = "<cmd>lua Snacks.explorer()<cr>";
          desc = "Explorer";
        }
        {
          mode = "n";
          key = "-";
          action = "<cmd>Oil<cr>";
          desc = "Open parent directory";
        }

        # Find / Files (<leader>f)
        {
          mode = "n";
          key = "<leader><space>";
          action = "<cmd>lua Snacks.picker.files()<cr>";
          desc = "Find files";
        }
        {
          mode = "n";
          key = "<leader>ff";
          action = "<cmd>lua Snacks.picker.files()<cr>";
          desc = "Find files";
        }
        {
          mode = "n";
          key = "<leader>fg";
          action = "<cmd>lua Snacks.picker.git_files()<cr>";
          desc = "Find files (git)";
        }
        {
          mode = "n";
          key = "<leader>fr";
          action = "<cmd>lua Snacks.picker.recent()<cr>";
          desc = "Recent files";
        }
        {
          mode = "n";
          key = "<leader>fb";
          action = "<cmd>lua Snacks.picker.buffers()<cr>";
          desc = "Buffers";
        }
        {
          mode = "n";
          key = "<leader>fn";
          action = "<cmd>enew<cr>";
          desc = "New file";
        }

        # Search (<leader>s)
        {
          mode = "n";
          key = "<leader>/";
          action = "<cmd>lua Snacks.picker.grep()<cr>";
          desc = "Grep";
        }
        {
          mode = "n";
          key = "<leader>,";
          action = "<cmd>lua Snacks.picker.buffers()<cr>";
          desc = "Switch buffer";
        }
        {
          mode = "n";
          key = "<leader>:";
          action = "<cmd>lua Snacks.picker.command_history()<cr>";
          desc = "Command history";
        }
        {
          mode = "n";
          key = "<leader>sg";
          action = "<cmd>lua Snacks.picker.grep()<cr>";
          desc = "Grep";
        }
        {
          mode = "n";
          key = "<leader>sw";
          action = "<cmd>lua Snacks.picker.grep_word()<cr>";
          desc = "Word under cursor";
        }
        {
          mode = "n";
          key = "<leader>sb";
          action = "<cmd>lua Snacks.picker.lines()<cr>";
          desc = "Buffer lines";
        }
        {
          mode = "n";
          key = "<leader>sd";
          action = "<cmd>lua Snacks.picker.diagnostics()<cr>";
          desc = "Diagnostics";
        }
        {
          mode = "n";
          key = "<leader>sh";
          action = "<cmd>lua Snacks.picker.help()<cr>";
          desc = "Help";
        }
        {
          mode = "n";
          key = "<leader>sk";
          action = "<cmd>lua Snacks.picker.keymaps()<cr>";
          desc = "Keymaps";
        }
        {
          mode = "n";
          key = "<leader>sm";
          action = "<cmd>lua Snacks.picker.marks()<cr>";
          desc = "Marks";
        }
        {
          mode = "n";
          key = "<leader>sM";
          action = "<cmd>lua Snacks.picker.man()<cr>";
          desc = "Man pages";
        }
        {
          mode = "n";
          key = "<leader>sr";
          action = "<cmd>lua Snacks.picker.resume()<cr>";
          desc = "Resume search";
        }
        {
          mode = "n";
          key = "<leader>sc";
          action = "<cmd>lua Snacks.picker.command_history()<cr>";
          desc = "Command history";
        }
        {
          mode = "n";
          key = "<leader>sC";
          action = "<cmd>lua Snacks.picker.commands()<cr>";
          desc = "Commands";
        }
        {
          mode = "n";
          key = "<leader>s\"";
          action = "<cmd>lua Snacks.picker.registers()<cr>";
          desc = "Registers";
        }
        {
          mode = "n";
          key = "<leader>ss";
          action = "<cmd>lua Snacks.picker.lsp_symbols()<cr>";
          desc = "LSP symbols";
        }
        {
          mode = "n";
          key = "<leader>sS";
          action = "<cmd>lua Snacks.picker.lsp_workspace_symbols()<cr>";
          desc = "LSP workspace symbols";
        }

        # Messages
        {
          mode = "n";
          key = "<leader>n";
          action = "<cmd>messages<cr>";
          desc = "Message history";
        }

        # Git (<leader>g)
        {
          mode = "n";
          key = "<leader>gg";
          action = "<cmd>lua Snacks.lazygit()<cr>";
          desc = "Lazygit";
        }
        {
          mode = "n";
          key = "<leader>gl";
          action = "<cmd>lua Snacks.picker.git_log()<cr>";
          desc = "Git log";
        }
        {
          mode = "n";
          key = "<leader>gs";
          action = "<cmd>lua Snacks.picker.git_status()<cr>";
          desc = "Git status";
        }
        {
          mode = "n";
          key = "<leader>gb";
          action = "<cmd>lua Snacks.picker.git_branches()<cr>";
          desc = "Git branches";
        }

        # LSP / Code (<leader>c)
        {
          mode = "n";
          key = "<leader>cd";
          action = "<cmd>lua vim.diagnostic.open_float()<cr>";
          desc = "Line diagnostics";
        }
        {
          mode = [
            "n"
            "x"
          ];
          key = "<leader>ca";
          action = "<cmd>lua vim.lsp.buf.code_action()<cr>";
          desc = "Code action";
        }
        {
          mode = "n";
          key = "<leader>cr";
          action = "<cmd>lua vim.lsp.buf.rename()<cr>";
          desc = "Rename";
        }
        {
          mode = [
            "n"
            "x"
          ];
          key = "<leader>cf";
          action = "<cmd>lua require('conform').format({async=true})<cr>";
          desc = "Format";
        }
        {
          mode = "n";
          key = "<leader>cl";
          action = "<cmd>checkhealth vim.lsp<cr>";
          desc = "LSP info";
        }

        # Diagnostics / Trouble (<leader>x)
        {
          mode = "n";
          key = "<leader>xx";
          action = "<cmd>Trouble diagnostics toggle<cr>";
          desc = "Diagnostics";
        }
        {
          mode = "n";
          key = "<leader>xX";
          action = "<cmd>Trouble diagnostics toggle filter.buf=0<cr>";
          desc = "Buffer diagnostics";
        }
        {
          mode = "n";
          key = "<leader>xl";
          action = "<cmd>Trouble loclist toggle<cr>";
          desc = "Location list";
        }
        {
          mode = "n";
          key = "<leader>xq";
          action = "<cmd>Trouble qflist toggle<cr>";
          desc = "Quickfix list";
        }
        {
          mode = "n";
          key = "<leader>xt";
          action = "<cmd>Trouble todo toggle<cr>";
          desc = "Todo (Trouble)";
        }

        # Buffers (<leader>b)
        {
          mode = "n";
          key = "<leader>bd";
          action = "<cmd>bdelete<cr>";
          desc = "Delete buffer";
        }
        {
          mode = "n";
          key = "<leader>bD";
          action = "<cmd>bdelete!<cr>";
          desc = "Delete buffer (force)";
        }
        {
          mode = "n";
          key = "<leader>bo";
          action = "<cmd>BufferLineCloseOthers<cr>";
          desc = "Delete other buffers";
        }
        {
          mode = "n";
          key = "<leader>bp";
          action = "<cmd>BufferLineTogglePin<cr>";
          desc = "Toggle pin";
        }
        {
          mode = "n";
          key = "<leader>bb";
          action = "<cmd>e #<cr>";
          desc = "Switch to other buffer";
        }
        {
          mode = "n";
          key = "<leader>`";
          action = "<cmd>e #<cr>";
          desc = "Switch to other buffer";
        }

        # Windows (<leader>w)
        {
          mode = "n";
          key = "<leader>wd";
          action = "<C-W>c";
          desc = "Delete window";
        }
        {
          mode = "n";
          key = "<leader>-";
          action = "<C-W>s";
          desc = "Split below";
        }
        {
          mode = "n";
          key = "<leader>|";
          action = "<C-W>v";
          desc = "Split right";
        }

        # Tabs (<leader><tab>)
        {
          mode = "n";
          key = "<leader><tab><tab>";
          action = "<cmd>tabnew<cr>";
          desc = "New tab";
        }
        {
          mode = "n";
          key = "<leader><tab>d";
          action = "<cmd>tabclose<cr>";
          desc = "Close tab";
        }
        {
          mode = "n";
          key = "<leader><tab>]";
          action = "<cmd>tabnext<cr>";
          desc = "Next tab";
        }
        {
          mode = "n";
          key = "<leader><tab>[";
          action = "<cmd>tabprevious<cr>";
          desc = "Previous tab";
        }

        # UI toggles (<leader>u)
        {
          mode = "n";
          key = "<leader>us";
          action = "<cmd>set spell!<cr>";
          desc = "Toggle spelling";
        }
        {
          mode = "n";
          key = "<leader>uw";
          action = "<cmd>set wrap!<cr>";
          desc = "Toggle wrap";
        }
        {
          mode = "n";
          key = "<leader>ul";
          action = "<cmd>set number!<cr>";
          desc = "Toggle line numbers";
        }
        {
          mode = "n";
          key = "<leader>uL";
          action = "<cmd>set relativenumber!<cr>";
          desc = "Toggle relative numbers";
        }
        {
          mode = "n";
          key = "<leader>ud";
          action = "<cmd>lua vim.diagnostic.enable(not vim.diagnostic.is_enabled())<cr>";
          desc = "Toggle diagnostics";
        }
        {
          mode = "n";
          key = "<leader>uu";
          action = "<cmd>Undotree<cr>";
          desc = "Undo tree";
        }
        {
          mode = "n";
          key = "<leader>uh";
          action = "<cmd>lua vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())<cr>";
          desc = "Toggle inlay hints";
        }

        # Terminal on Ctrl+/. Many terminals send <C-_> for it, so bind both.
        {
          mode = "n";
          key = "<C-/>";
          action = "<cmd>lua Snacks.terminal(nil, { win = { position = 'bottom', height = 0.35 } })<cr>";
          desc = "Terminal";
        }
        {
          mode = "n";
          key = "<C-_>";
          action = "<cmd>lua Snacks.terminal(nil, { win = { position = 'bottom', height = 0.35 } })<cr>";
          desc = "Terminal";
        }
        {
          mode = "t";
          key = "<C-/>";
          action = "<cmd>close<cr>";
          desc = "Hide terminal";
        }
        {
          mode = "t";
          key = "<C-_>";
          action = "<cmd>close<cr>";
          desc = "Hide terminal";
        }

        # Claude Code (<leader>a)
        {
          mode = "n";
          key = "<leader>ac";
          action = "<cmd>ClaudeCode<cr>";
          desc = "Toggle Claude";
        }
        {
          mode = "n";
          key = "<leader>af";
          action = "<cmd>ClaudeCodeFocus<cr>";
          desc = "Focus Claude";
        }
        {
          mode = "n";
          key = "<leader>ar";
          action = "<cmd>ClaudeCode --resume<cr>";
          desc = "Resume Claude";
        }
        {
          mode = "n";
          key = "<leader>aC";
          action = "<cmd>ClaudeCode --continue<cr>";
          desc = "Continue Claude";
        }
        {
          mode = "n";
          key = "<leader>am";
          action = "<cmd>ClaudeCodeSelectModel<cr>";
          desc = "Select Claude model";
        }
        {
          mode = "n";
          key = "<leader>ab";
          action = "<cmd>ClaudeCodeAdd %<cr>";
          desc = "Add buffer to Claude";
        }
        {
          mode = "v";
          key = "<leader>as";
          action = "<cmd>ClaudeCodeSend<cr>";
          desc = "Send selection to Claude";
        }
        {
          mode = "n";
          key = "<leader>aa";
          action = "<cmd>ClaudeCodeDiffAccept<cr>";
          desc = "Accept diff";
        }
        {
          mode = "n";
          key = "<leader>ad";
          action = "<cmd>ClaudeCodeDiffDeny<cr>";
          desc = "Deny diff";
        }

        # Quit / Session (<leader>q)
        {
          mode = "n";
          key = "<leader>qq";
          action = "<cmd>qa<cr>";
          desc = "Quit all";
        }
        {
          mode = "n";
          key = "<leader>qs";
          action = "<cmd>lua require('persistence').load()<cr>";
          desc = "Restore session";
        }
        {
          mode = "n";
          key = "<leader>ql";
          action = "<cmd>lua require('persistence').load({ last = true })<cr>";
          desc = "Restore last session";
        }
      ];

      luaConfigPre = ''
        -- :Undotree and :DiffTool ship with Neovim as optional plugins
        vim.cmd.packadd('nvim.undotree')
        vim.cmd.packadd('nvim.difftool')

        -- Over SSH there is no wl-copy. Neovim's own OSC 52 fallback only works
        -- while 'clipboard' is empty, so select it by name.
        if vim.env.WAYLAND_DISPLAY == nil and vim.env.DISPLAY == nil then
          vim.g.clipboard = 'osc52'
        end

        -- Variables rather than neovide/config.toml entries: Neovide re-reads
        -- them at runtime.
        if vim.g.neovide then
          -- seconds, 0 disables
          vim.g.neovide_cursor_animation_length = 0.06
          vim.g.neovide_scroll_animation_length = 0.3
          vim.g.neovide_position_animation_length = 0.15

          vim.g.neovide_cursor_vfx_mode = "railgun"

          vim.g.neovide_hide_mouse_when_typing = true
          vim.g.neovide_remember_window_size = true

          vim.g.neovide_opacity = 0.95
        end
      '';
    };
  };
}
