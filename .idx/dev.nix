# To learn more about how to use Nix to configure your environment
# see: https://developers.google.com/idx/guides/customize-idx-env
{ pkgs, ... }: {
  # Which nixpkgs channel to use.
  channel = "stable-25.05"; # or "unstable"
  # Use https://search.nixos.org/packages to find packages
  packages = [
    pkgs.ghc
    pkgs.cabal-install
    pkgs.ghcid
    pkgs.hlint
    pkgs.haskellPackages.haskell-language-server
    pkgs.haskellPackages.ghcide
    pkgs.haskellPackages.fourmolu
    pkgs.haskellPackages.hoogle
    # Haskell GHCi Debug Adapter Phoityne
    # pkgs.haskellPackages.haskell-debug-adapter
    # pkgs.haskellPackages.ghci-dap
    # An experiment of formatting .cabal files
    pkgs.haskellPackages.cabal-fmt
    # Require by haskell-docs-cli
    # pkgs.haskellPackages.haskell-docs-cli
    pkgs.pkg-config
    pkgs.tree
    pkgs.libgcc
    pkgs.zlib
  ];
  # Sets environment variables in the workspace
  env = {
    # Resolve error:
    #   rejecting: streaming-utils; 0.2.6.0, 0.2.5.0, 0.2.4.0, 0.2.3.0, 0.2.2.0, 0.2.1.0 
    #              (conflict: pkg-config package zlib-any, not found in the pkg-config database)
    # Solution:
    #   pkgs.zlib.dev: This is a specific output of the zlib package. 
    #   In Nix, a package can have multiple outputs. By convention, the .dev output contains 
    #   the files needed for developing software that uses that library. 
    #   
    #   This includes:
    #     Header files (e.g., zlib.h): Required when compiling C or Haskell code that calls functions from zlib.
    #     pkg-config files (e.g., zlib.pc): Metadata files that help build tools (such as cabal, make, gcc) 
    #                                       automatically locate the correct compilation and linking flags for the library.
    #
    # find /nix/store -type f -name 'zlib.pc' 2>/dev/null
    PKG_CONFIG_PATH = "${pkgs.zlib.dev}/lib/pkgconfig:$PKG_CONFIG_PATH";
  };
  idx = {
    # Search for the extensions you want on https://open-vsx.org/ and use "publisher.id"
    extensions = [
      # "vscodevim.vim"
      "haskell.haskell"
      "justusadam.language-haskell"
      "gattytto.phoityne-vscode"
      "google.gemini-cli-vscode-ide-companion"
    ];
    # Enable previews
    previews = {
      enable = true;
      previews = {
        # web = {
        #   # Example: run "npm run dev" with PORT set to IDX's defined port for previews,
        #   # and show it in IDX's web preview panel
        #   command = ["npm" "run" "dev"];
        #   manager = "web";
        #   env = {
        #     # Environment variables to set for your server
        #     PORT = "$PORT";
        #   };
        # };
      };
    };
    # Workspace lifecycle hooks
    workspace = {
      # Runs when a workspace is first created
      onCreate = {
        update-cabal = "cabal update";
        initial-build = "cabal build";
        # Open editors for the following files by default, if they exist:
        default.openFiles = [ "README.md" ];
      };
      # Runs when the workspace is (re)started
      onStart = {
        # Example: start a background task to watch and re-build backend code
        # watch-haskell = "ghcid";
      };
    };
  };
}
