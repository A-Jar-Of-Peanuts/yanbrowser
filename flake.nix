{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = {nixpkgs, ...}: let
    eachSystem = f:
      nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (system:
        f {
          pkgs = import nixpkgs {
            inherit system;
          };
        });
    envpkgs = pkgs: {
      nativeBuildInputs = with pkgs; [
        gcc
        pkg-config
        cmake
        coreutils-full
        (writeShellScriptBin "buildyb" ''
          cd build
          cmake ..
          make -j$(nproc)
          cd ..
        '')
        (writeShellScriptBin "runyb" "exec build/ToyBrowser")
      ];
      buildInputs = with pkgs; [
        glfw
        curl
        xorg.libX11.dev
        xorg.libXcursor.dev
        xorg.libXi.dev
        xorg.libXinerama.dev
        xorg.libXrandr.dev
      ];
    };
  in {
    devShells = eachSystem ({pkgs}: {
      default = pkgs.mkShell ({
          shellHook = ''
            mkdir -p build
            buildyb
          '';
        }
        // (envpkgs pkgs));
      nobuild = pkgs.mkShell (envpkgs pkgs);
    });
  };
}
