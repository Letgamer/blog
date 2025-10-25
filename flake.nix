{
  description = "Let - hugo website";

  inputs = { };

  outputs = { self, nixpkgs }: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
  in
  {
    devShells.x86_64-linux.default = pkgs.mkShell {
      buildInputs = [
        pkgs.hugo
      ];

      shellHook = ''
        echo "Starting Hugo development server..."
        hugo server

	  # --- on exit ---
	  cleanup() {
		echo "Cleaning up..."
		rm -rf ./public
		rm -rf ./.hugo_build.lock
	  }
	  trap cleanup EXIT
      '';
    };

    packages.x86_64-linux = rec {
      let-hugo-website = pkgs.stdenv.mkDerivation {
        pname = "let-hugo-site";
        version = "1.0";

        src = ./.;

        nativeBuildInputs = [ pkgs.hugo ];

        buildPhase = ''
          cp -r $src/* .
          ls
          ${pkgs.hugo}/bin/hugo
        '';

        installPhase = ''
          runHook preInstall
          mkdir -p $out
          cp -r public/* $out/
          runHook postInstall
        '';
      };

      default = let-hugo-website;

      docker = pkgs.dockerTools.buildImage {
        name = "let-hugo-docker";
        tag = "latest";

        copyToRoot = pkgs.buildEnv {
          name = "let-hugo-env";
          paths = [ pkgs.busybox ];
        };

        config = {
          Cmd = [ "busybox" "httpd" "-f" "-p" "8080" "-h" "/usr/share/hugo" ];
          WorkingDir = "/usr/share/hugo";
        };

        extraCommands = ''
          mkdir -p usr/share/hugo
          cp -r ${let-hugo-website}/* usr/share/hugo
        '';
      };
    };
  };
}
