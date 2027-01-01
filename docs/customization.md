# Customization

nvix is built on Nixvim - every option is overridable. The `.extend`
method lets you layer changes on top of any variant without forking.

---

## Extend a variant

```nix
{ pkgs, inputs, lib, ... }:
let
  nvix = inputs.nvix.packages.${pkgs.system}.core;
in
{
  home.packages = [
    (nvix.extend {
      config = {
        vimAlias = true;
        colorschemes.kanagawa.enable = lib.mkForce false;
        colorschemes.tokyonight = {
          enable = lib.mkForce true;
          settings.style = "night";
        };
        # Disable a plugin
        plugins.leetcode.enable = lib.mkForce false;
      };
    })
  ];
}
```

### Override with `mkForce`

When nvix sets a value and you need to replace it entirely:

```nix
nvix.extend {
  config.colorschemes.kanagawa.enable = lib.mkForce false;
  config.colorschemes.catppuccin.enable = lib.mkForce true;
}
```

## Change the leader key

```nix
nvix.extend {
  config.nvix.leader = ",";
}
```

Default is `" "` (space).

## Change the border style

```nix
nvix.extend {
  config.nvix.border = "solid";
}
```

Options: `single`, `double`, `rounded` (default), `solid`, `shadow`, `curved`, `bold`, `none`.

## Transparent background

```nix
nvix.extend {
  config.nvix.transparent = false;
}
```

Default is `true`. The kanagawa colorscheme respects this.

## Build your own variant

In a Home Manager configuration that already imports the Nixvim module,
include `common` for shared options and keymap helpers:

```nix
{ inputs, ... }:
{
  programs.nixvim = {
    enable = true;
    extraSpecialArgs.inputs = inputs.nvix.inputs;
    imports = with inputs.nvix.nvixPlugins; [
      common
      buffer
      ux
      snacks
      git
      lsp
      blink-cmp
      treesitter
      lang
    ];
  };
}
```

## Add Snacks and its shared settings

```nix
{ inputs, ... }: {
  programs.nixvim = {
    enable = true;
    extraSpecialArgs.inputs = inputs.nvix.inputs;
    imports = with inputs.nvix.nvixPlugins; [ common snacks ];
  };
}
```

## How `.extend` works

Each variant exposes Nixvim's `.extend` method. The
method merges a new module into the existing config and produces a new
wrapped binary. You can chain multiple `.extend` calls:

```nix
(nvix.extend { config.vimAlias = true; }).extend {
  config.plugins.leetcode.enable = lib.mkForce false;
}
```

## Custom colorschemes

nvix ships with kanagawa enabled and catppuccin/tokyonight defined but
disabled. To switch:

```nix
nvix.extend {
  config = {
    colorschemes.kanagawa.enable = lib.mkForce false;
    colorschemes.catppuccin.enable = lib.mkForce true;
  };
}
```

See the [per-host example](real-world.md) to share settings across machines.
