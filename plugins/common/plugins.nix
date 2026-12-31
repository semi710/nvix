{ pkgs, config, ... }:
let
  inherit (config.nvix.mkKey) mkKeymap mkKeymapWithOpts;
in
{
  extraPlugins = with pkgs.vimPlugins; [
    stay-centered-nvim
    mini-icons
  ];
  plugins = {
    # Must have plugins to have a decent flow of work
    cord = {
      enable = true;
      # Discord presence only matters once a buffer is open.
      lazyLoad.settings.event = [ "BufRead" ];
    };
    codesnap = {
      enable = true;
      lazyLoad.settings.cmd = [
        "CodeSnap"
        "CodeSnapSave"
        "CodeSnapHighlight"
        "CodeSnapHighlightSave"
        "CodeSnapASCII"
      ];
      settings = {
        snapshot_config = {
          background.stops = [
            { color = "#00000000"; }
            { color = "#00000000"; }
          ];
          theme = "vercel@https://raw.githubusercontent.com/Railly/one-hunter-vscode/refs/heads/main/themes/OneHunter-Vercel-color-theme.json";
          watermark.content = "";
        };
      };
    };
    direnv.enable = true;
    tmux-navigator = {
      enable = true;
      # Multicursor clear lives on <M-l> (common/mappings.nix); native CTRL-L
      # default map stays shadowed by window-right navigation
      settings.no_mappings = true;
      keymaps = [
        {
          key = "<C-h>";
          action = "left";
        }
        {
          key = "<C-j>";
          action = "down";
        }
        {
          key = "<C-k>";
          action = "up";
        }
        {
          key = "<C-l>";
          action = "right";
        }
        {
          key = "<C-\\>";
          action = "previous";
        }
      ];
    };
    smart-splits.enable = true;
    web-devicons.enable = true;
    nvim-surround.enable = true;
    nvim-autopairs.enable = true;
    lz-n.enable = true;
    flash = {
      enable = true;
      settings = {
        modes.char.enabled = false;
      };
    };
    which-key = {
      enable = true;
      settings.spec = config.wKeyList;
      settings.preset = "helix";
      settings.icons = {
        colors = true;
        mappings = false;
        rules = [
          {
            pattern = "preview";
            icon = "󰋭";
            color = "cyan";
          }
          {
            pattern = "link";
            icon = "󰌷";
            color = "blue";
          }
          {
            pattern = "rename";
            icon = "󰑴";
            color = "yellow";
          }
          {
            pattern = "backlink";
            icon = "󰆋";
            color = "blue";
          }
          {
            pattern = "outgoing";
            icon = "󰈙";
            color = "blue";
          }
          {
            pattern = "yank";
            icon = "󰆴";
            color = "yellow";
          }
          {
            pattern = "numbering";
            icon = "󰲔";
            color = "cyan";
          }
        ];
      };
    };
  };
  opts = {
    timeout = true;
    timeoutlen = 250;
  };
  keymaps = [
    (mkKeymap "n" "<leader>vt" "<cmd>:lua require('flash').treesitter()<cr>" "Select Treesitter Node")
    # gc/gcc are runtime default mappings, not builtin operators; remap=true resolves them
    (mkKeymapWithOpts "n" "<leader>/" "gcc" "Toggle comment line" {
      desc = "Toggle comment line";
      silent = true;
      remap = true;
    })
    (mkKeymapWithOpts "v" "<leader>/" "gc" "Toggle comment" {
      desc = "Toggle comment";
      silent = true;
      remap = true;
    })
    (mkKeymap "v" "<leader>us" ":CodeSnap<cr>" "SnapShot the selected code")
  ];
}
