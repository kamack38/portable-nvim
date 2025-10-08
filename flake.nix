/*
Steps to build:
curl -L https://github.com/DavHau/nix-portable/releases/latest/download/nix-portable-$(uname -m) > ./nix-portable
chmod +x ./nix-portable
ln -s ./nix-portable ./nix-shell
./nix-shell -p cachix --run "cachix use nix-portable"
NIX_IGNORE_SYMLINK_STORE=1 NP_RUNTIME=bwrap ./nix-portable nix run nixpkgs#{bashInteractive,nix}
nix bundle --bundler github:DavHau/nix-portable -o bundle
*/
{
  description = "Portable development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system: 
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        # Your original devShell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            ripgrep eza fish fd neovim git clang-tools
          ];
          EDITOR = "nvim";
          SHELL = "${pkgs.fish}/bin/fish";
          shellHook = ''
            echo "🚀 Development environment ready!"
            echo "Tools: rg, eza, fish, fd, nvim, git, clangd"
          '';
        };

        # Bundleable package version
        packages.default = pkgs.writeShellScriptBin "dev-env" ''
          export EDITOR="nvim"
          export SHELL="${pkgs.fish}/bin/fish"
          export PATH="${pkgs.lib.makeBinPath (with pkgs; [
            ripgrep eza fish fd neovim git clang-tools
          ])}:$PATH"

          echo "🚀 Development environment ready!"
          echo "Tools: rg, eza, fish, fd, nvim, git, clangd"
          exec ${pkgs.fish}/bin/fish "$@"
        '';
      });
}
