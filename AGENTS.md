# Repository Instructions

## Scope

This is the declarative configuration for a personal Apple Silicon MacBook.
The root flake exposes `darwinConfigurations.macbook` for `aarch64-darwin`.
Home Manager runs as part of nix-darwin and shares its pinned nixpkgs input.

- `hosts/macbook/default.nix` defines the host, user, and Nix settings.
- `modules/system.nix` manages macOS defaults. `modules/homebrew.nix` manages
  Homebrew apps and tools that need Brew.
- `home/` manages user packages and shell settings. `init.lua` is the source
  for the Home Manager-managed Neovim configuration.
- `templates/` contains standalone project flakes and their `.envrc` files.
  The root flake exports them for `flake-init`.

## Operating Principles

- Make changes in the declarative source. Put laptop-wide CLI tools in
  `home/packages.nix`, GUI casks in `modules/homebrew.nix`, and project-specific
  toolchains in the relevant dev shell.
- Keep changes scoped to the request. Preserve existing worktree edits and
  leave `flake.lock` and the system and Home Manager state versions alone
  unless the task calls for changing them.
- Keep template exports, template directories, and README examples in sync
  when adding, renaming, or removing a template. Existing projects have their
  own copies and need separate updates.

## Command Execution

Run checks from the repo root. For an individual Nix file, use
`nix-instantiate --parse FILE >/dev/null`. For changes to the MacBook
configuration, evaluate the system derivation without activating it:

```sh
nix eval --no-write-lock-file '.#darwinConfigurations.macbook.system.drvPath'
```

Use `nix build --no-link --no-write-lock-file '.#darwinConfigurations.macbook.system'`
when a full build is warranted. For a template change, check from that
template directory with `nix develop --no-write-lock-file -c true` so the
check exercises its own dev shell. The root flake uses Alejandra. Run
`nix fmt -- FILE` for Nix files you touched and review the formatting diff.

Git-backed flakes omit files Git does not know about. For local checks that
need newly created files, use an explicit `path:.` flake reference or check
the files individually. Keep staging and commits separate from validation.

Never apply the configuration yourself, that is up the user to apply after they review the schema which has been written. Avoid direct changes to live settings or packages while editing the repo.

## Before Editing

- Check `git status --short` and inspect relevant diffs so you can work around
  changes already in progress.
- Follow the relevant imports from `flake.nix` or `home/default.nix` to find
  where the setting belongs. The login name `mlabrecqu` and home directory
  `/Users/mlabrecque` intentionally differ.
- Review template `.envrc` files before running them or allowing them with
  direnv.

## Code Formatting/Rules
- Use `nix fmt` to format nix code after every edit
- The goal is minimal lines of code while maintaining ease of understanding and the modularity that has been implemented in this codebase
