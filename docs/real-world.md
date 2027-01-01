# Choose a variant per host

Follow [Usage](usage.md) to pass `inputs` to Home Manager. Instead of
adding a fixed package, save this shared module as `nvix.nix` next to
your Home Manager configuration. The module defines `nvix.variant` locally.

```nix
{ config, inputs, lib, pkgs, ... }:
{
  options.nvix.variant = lib.mkOption {
    type = lib.types.enum [ "bare" "core" "full" ];
    default = "core";
  };

  config = let
    nvix = inputs.nvix.packages.${pkgs.system}.${config.nvix.variant};
  in {
    home.sessionVariables.EDITOR = "nvim";
    home.packages = [ nvix ];
  };
}
```

## Use the module

For a machine where you edit LaTeX documents, add this to the user's configuration:

```nix
{
  imports = [ ./nvix.nix ];
  nvix.variant = "full";
}
```

Omit `nvix.variant` to use `core`, or set it to `"bare"` for quick edits
and code review. Import the module only once per configuration.
