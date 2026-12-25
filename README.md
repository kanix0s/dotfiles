# Dotfiles
My nix configuration for my MacBook

## Project dev shells

In the project directory, run `flake-init` for an empty shell or choose
`rust`, `julia`, `node`, `go`, `cpp`, or `fortran`. For example,

```sh
flake-init node
direnv allow
nvim .
```

Review `.envrc` before allowing it. Zsh then loads the shell when you enter
the directory and unloads it when you leave. Start Neovim inside the shell
so it can find the project's language server.

Templates are copied once. To update an existing project, merge the relevant
changes from `templates/<language>/flake.nix` into its `flake.nix`.
