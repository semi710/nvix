# Usage

## Run directly

Enable `nix-command` and `flakes` in Nix. Choose one variant to run
without installing it. The first run may download or build dependencies:

```bash
nix run github:semi710/nvix#bare
nix run github:semi710/nvix#core
nix run github:semi710/nvix#full
```

Files open as arguments:

```bash
nix run github:semi710/nvix#core -- file.py
```

## As a flake input

Add this line inside the top-level attribute set in `flake.nix`:

```nix
inputs.nvix.url = "github:semi710/nvix";
```

Bind the flake inputs with `outputs = inputs: ...`. For standalone Home
Manager, pass `extraSpecialArgs = { inherit inputs; };` to
`homeManagerConfiguration`. For NixOS, pass `specialArgs = { inherit inputs; };`
to `nixosSystem`. If Home Manager runs inside NixOS, also set
`home-manager.extraSpecialArgs = { inherit inputs; };` in a NixOS module.

### Home Manager

```nix
{ inputs, pkgs, ... }:
{
  home.packages = [ inputs.nvix.packages.${pkgs.system}.core ];
  home.sessionVariables.EDITOR = "nvim";
}
```

For different variants on different machines, see the
[per-host example](real-world.md).

### NixOS

```nix
{ pkgs, inputs, ... }: {
  environment.systemPackages = [ inputs.nvix.packages.${pkgs.system}.core ];
}
```

### Nixvim (cherry-pick plugins)

To use individual modules in an existing Nixvim configuration, pass
`extraSpecialArgs = { inputs = inputs.nvix.inputs; };` to
`makeNixvimWithModule`. This gives the modules access to nvix's pinned
`nix-wire` and `nixvim` inputs. Keep the outer flake's `inputs` in scope
when defining the module:

```nix
module = {
  imports = [
    inputs.nvix.nvixPlugins.common
    inputs.nvix.nvixPlugins.git
    inputs.nvix.nvixPlugins.lsp
    inputs.nvix.nvixPlugins.blink-cmp
  ];
};
```

### Module path reference

| File | Flake attribute |
|------|-----------------|
| `plugins/foo.nix` | `inputs.nvix.nvixPlugins.foo` |
| `plugins/foo/default.nix` | `inputs.nvix.nvixPlugins.foo` |

Discovery only scans the top level of `plugins/`. A subdirectory needs a
`default.nix` that imports its nested files.

## Binary cache

If you trust the optional nvix cache, add these settings to your NixOS
or nix-darwin configuration:

```nix
nix.settings = {
  substituters = [ "https://nvix.cachix.org" ];
  trusted-public-keys = [
    "nvix.cachix.org-1:qVYAfj2oiH0DF3pSs8OfPYI6B0mAZ+h5mMajN+EOL2E="
  ];
};
```

## Development

```bash
git clone https://github.com/semi710/nvix.git
cd nvix
nix develop  # devshell with nil, nixd, just, nom
```

Pre-commit runs `treefmt` (which uses `nixfmt`) on all `.nix` files.
