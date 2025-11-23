{
  description = "Jekyll development environment for correctsoftware.io";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        rubyEnv = pkgs.ruby_3_3.withPackages (ps: with ps; [
          jekyll
          jekyll-seo-tag
          jekyll-sitemap
          jekyll-paginate
          webrick
        ]);
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            rubyEnv
            git
            nodejs_20
            yarn
          ];

          shellHook = ''
            echo "Jekyll development environment loaded"
            echo ""
            echo "Available commands:"
            echo "  bundle install    - Install Ruby dependencies"
            echo "  jekyll serve      - Start local development server (http://localhost:4000)"
            echo "  jekyll build      - Build the static site"
            echo ""
            echo "Quick start:"
            echo "  bundle install && bundle exec jekyll serve --livereload"
            echo ""
          '';

          LANG = "en_US.UTF-8";
          LC_ALL = "en_US.UTF-8";
        };

        packages.default = pkgs.stdenv.mkDerivation {
          pname = "correctsoftware-site";
          version = "1.0.0";

          src = ./.;

          buildInputs = [ rubyEnv ];

          buildPhase = ''
            export HOME=$TMPDIR
            bundle config set --local path 'vendor/bundle'
            bundle install
            bundle exec jekyll build
          '';

          installPhase = ''
            mkdir -p $out
            cp -r _site/* $out/
          '';
        };

        apps.default = flake-utils.lib.mkApp {
          drv = pkgs.writeShellScriptBin "serve" ''
            ${rubyEnv}/bin/bundle install
            ${rubyEnv}/bin/bundle exec jekyll serve --livereload --host 0.0.0.0
          '';
        };
      });
}