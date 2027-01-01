set positional-arguments

doc:
    nix run "${DOCS_THEME:-github:semi710/docs-theme/v1}" -- serve

# Run a variant (bare, core, or full)
run variant="core":
    nix run .#{{variant}}

# Build a variant (bare, core, or full)
build variant="core":
    nix build .#{{variant}}

# Format nix files
fmt:
    treefmt

# Update flake lock
update:
    nix flake update

# Check flake (eval all configs)
check:
    nix flake check

# Garbage collect — all profiles (needs sudo)
gc:
    sudo nh clean all
