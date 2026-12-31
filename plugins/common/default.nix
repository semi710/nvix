# This is common neovim settings with basic plugin sets
{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (lib.nixvim) mkRaw;
in
{
  imports = inputs.nix-wire.lib.autoImport ./.;
  # allowUnfree is handled at the flake pkgs level, not in nixvim module
  # nixpkgs.config.allowUnfree = true;
  luaLoader.enable = false;
  # no plugin here uses the ruby provider; skipping it keeps the ruby
  # interpreter + gem closure (~0.8 GB) out of every variant
  withRuby = false;
  extraConfigLua = # lua
    ''
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { undercurl = true })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn",  { undercurl = true })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo",  { undercurl = true })
      vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint",  { undercurl = true })
      vim.api.nvim_set_hl(0, "WhichKeyIcon", { link = "NONE", underline = false, undercurl = false })
      if (os.getenv('SSH_TTY') ~= nil)
        then
          vim.g.clipboard = {
            name = 'OSC 52',
            copy = {
              ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
              ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
            },
            -- tmux answers OSC 52 reads with its clipboard buffer (set-clipboard on)
            paste = {
              ["+"] = require('vim.ui.clipboard.osc52').paste("+"),
              ["*"] = require('vim.ui.clipboard.osc52').paste("*"),
            },
          }
        end

      -- mirror yanks to the system clipboard without unnamedplus (which also made p read it)
      vim.api.nvim_create_autocmd('TextYankPost', {
        callback = function()
          local ev = vim.v.event
          if ev.operator == "y" and ev.regname == "" then
            vim.fn.setreg('+', ev.regcontents, ev.regtype)
          end
        end,
      })

      vim.opt.whichwrap:append("<>[]hl")
      vim.opt.listchars:append("space:·")
    '';

  globals = {
    mapleader = config.nvix.leader; # sets <space> as my leader key
    floating_window_options.border = config.nvix.border;
  };

  opts = {

    # unnamedplus made p paste whatever the shell last OSC52-yanked; "+p is the deliberate clipboard paste
    cursorline = true;
    cursorlineopt = "number";

    pumblend = 0;
    pumheight = 10;

    expandtab = true;
    shiftwidth = 2;
    smartindent = true;
    tabstop = 2;
    softtabstop = 2;

    ignorecase = true;
    smartcase = true;
    mouse = "a";
    cmdheight = 0;

    number = true;
    relativenumber = true;
    numberwidth = 2;
    ruler = false;

    signcolumn = "yes";
    splitbelow = true;
    splitright = true;
    splitkeep = "screen";
    termguicolors = true;

    conceallevel = 2;

    undofile = true;

    wrap = false;

    virtualedit = "block";
    winminwidth = 5;
    fileencoding = "utf-8";
    list = true;
    smoothscroll = true;
    autoread = true;
    autowrite = true;
    swapfile = false;
    fillchars = {
      eob = " ";
    };

    updatetime = 500;
  };

  autoCmd = [
    {
      desc = "Mark buffers whose FileType fired natively";
      event = [ "FileType" ];
      callback =
        # lua
        mkRaw ''
          function(args)
            vim.b[args.buf]._nvix_ft_native = true
          end
        '';
    }
    {
      desc = "Fire FileType only if Neovim skipped it (command-line edge cases)";
      event = [ "BufEnter" ];
      callback =
        # lua
        mkRaw ''
          function(args)
            if vim.b[args.buf]._nvix_ft_fired then return end
            if vim.b[args.buf]._nvix_ft_native then return end
            if vim.bo[args.buf].filetype == "" then return end
            vim.b[args.buf]._nvix_ft_fired = true
            vim.api.nvim_exec_autocmds("FileType", { buffer = args.buf })
          end
        '';
    }
    {
      desc = "Highlight on yank";
      event = [ "TextYankPost" ];
      callback =
        # lua
        mkRaw ''
          function()
            vim.hl.on_yank()
          end
        '';
    }
    {
      desc = "Reload files from disk when we focus vim";
      event = [ "FocusGained" ];
      pattern = [ "*" ];
      callback =
        # lua
        mkRaw ''
          function()
            if vim.fn.getcmdwintype() == "" then
              vim.cmd("checktime")
            end
          end
        '';
    }

    {
      desc = "Watch files for external changes using libuv";
      event = [
        "BufRead"
        "BufWritePost"
      ];
      pattern = [ "*" ];
      callback = mkRaw ''
        function(args)
          local bufnr = args.buf
          local filepath = vim.api.nvim_buf_get_name(bufnr)

          -- Only watch normal files
          if filepath == "" or vim.bo[bufnr].buftype ~= "" then
            return
          end

          -- Use a Lua table to store watchers (can't store userdata in vim.b)
          if not _G._nvix_watchers then
            _G._nvix_watchers = {}
          end

          local uv = vim.uv or vim.loop

          local function watch()
            -- Stop existing watcher for this buffer
            if _G._nvix_watchers[bufnr] then
              _G._nvix_watchers[bufnr]:stop()
              _G._nvix_watchers[bufnr] = nil
            end

            local watcher = uv.new_fs_event()
            if not watcher then return end

            _G._nvix_watchers[bufnr] = watcher

            local function on_change(err, fname, status)
              if err then return end
              vim.schedule(function()
                -- rename-replace (atomic writes: git, formatters, llm tools)
                -- orphans the watch; re-arm on the file now at this path
                if status and status.rename and vim.api.nvim_buf_is_valid(bufnr) then
                  watch()
                end
                -- Double-check buffer is still valid and unmodified
                if vim.api.nvim_buf_is_valid(bufnr) and not vim.bo[bufnr].modified then
                  vim.api.nvim_buf_call(bufnr, function()
                    vim.cmd('checktime')
                  end)
                end
              end)
            end

            -- Try watching the file directly
            pcall(function()
              watcher:start(filepath, {}, on_change)
            end)
          end

          watch()

          -- Cleanup when buffer is deleted
          vim.api.nvim_create_autocmd("BufDelete", {
            buffer = bufnr,
            once = true,
            callback = function()
              if _G._nvix_watchers[bufnr] then
                _G._nvix_watchers[bufnr]:stop()
                _G._nvix_watchers[bufnr] = nil
              end
            end
          })
        end
      '';
    }

    {
      desc = "Trim trailing whitespace and blank lines at EOF on write";
      event = [ "BufWritePre" ];
      pattern = [ "*" ];
      callback =
        # lua
        mkRaw ''
          function()
            local save = vim.fn.winsaveview()
            vim.cmd([[keeppatterns %s/\s\+$//e]])
            vim.cmd([[keeppatterns %s/\n\{2,}\%$/\r/e]])
            vim.fn.winrestview(save)
          end
        '';
    }
    {
      desc = "Close the popup-menu automatically";
      event = [
        "CursorMovedI"
        "InsertLeave"
      ];
      pattern = [ "*" ];
      callback =
        # lua
        mkRaw ''
          function()
            if vim.fn.pumvisible() == 0
              and not vim.wo.pvw
              and vim.fn.getcmdwintype() == ""
            then
              vim.cmd("pclose")
            end
          end
        '';
    }
  ];

  performance.byteCompileLua = {
    enable = true;
    luaLib = true;
    nvimRuntime = true;
    plugins = true;
  };
}
