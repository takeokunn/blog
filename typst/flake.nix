{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
    typst-packages = {
      url = "github:typst/packages";
      flake = false;
    };
    # The talk theme needs Typst 0.15, but bumping `nixpkgs` breaks codly 1.2.0
    # in the polylux decks, so talk decks get their own nixpkgs.
    nixpkgs-talk.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # typstage 0.4.0 is not published to Typst Universe yet.
    typstage = {
      url = "github:Loewe1000/typstage";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      typst-packages,
      nixpkgs-talk,
      typstage
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        emacsPkg = pkgs.emacs.override {
          withNativeCompilation = false;
        };
        typstPackagesCache = pkgs.stdenvNoCC.mkDerivation {
          name = "typst-packages-cache";
          src = pkgs.symlinkJoin {
            name = "typst-packages-src";
            paths = [ "${typst-packages}/packages" ];
          };
          dontBuild = true;
          installPhase = ''
            mkdir -p $out/typst/packages
            cp -LR --reflink=auto --no-preserve=mode -t $out/typst/packages $src/*
          '';
        };

        buildTypstProject = { name, type }:
          let
            _ = assert builtins.elem; type [ "article" "slide" ];
            emacsBuildPhase = name: if type == "article"
                                    then
                                      "emacs --batch --load scripts/ox-typst.el --file org/${name}/article.org --funcall org-typst-export-to-typst"
                                    else
                                      "emacs --batch --load scripts/ox-typst.el --file org/${name}/article.org --funcall org-typst-slide-export-to-typst";
          in
            pkgs.stdenv.mkDerivation {
              inherit name;
              src = ./.;
              nativeBuildInputs = with pkgs; [
                typst
                polylux2pdfpc
                xits-math
                hackgen-font
                (emacsPkg.pkgs.withPackages (epkgs: with epkgs; [ org ox-typst citeproc ]))
              ];
              buildPhase = ''
                # references.bibが存在する場合はコピー（org-cite用）
                if [ -f org/${name}/references.bib ]; then
                  echo "Found references.bib, bibliography support enabled"
                fi

                ${emacsBuildPhase name}

                export TYPST_FONT_PATHS="${pkgs.xits-math}/share/fonts/opentype"
                export TYPST_FONT_PATHS="$TYPST_FONT_PATHS:${pkgs.hackgen-font}/share/fonts/hackgen"
                export TYPST_PACKAGE_PATH="${typstPackagesCache}/typst/packages"

                cp ./themes/base.typ org/${name}/base.typ
                cp ./themes/dracula.typ org/${name}/dracula.typ
                cp ./themes/Dracula.tmTheme org/${name}/Dracula.tmTheme

                cp ./themes/alucard.typ org/${name}/alucard.typ
                cp ./themes/Alucard.tmTheme org/${name}/Alucard.tmTheme

                typst compile org/${name}/article.typ
                polylux2pdfpc org/${name}/article.typ
              '';
              installPhase = ''
                mkdir -p $out
                cp org/${name}/article.pdf $out/${name}.pdf
                cp org/${name}/article.pdfpc $out/${name}.pdfpc
              '';
            };

        pkgsTalk = import nixpkgs-talk { inherit system; };
        typstagePackage = pkgs.runCommand "typstage-package" { } ''
          mkdir -p $out/preview/typstage
          ln -s ${typstage} $out/preview/typstage/0.4.0
        '';

        # Slide deck on the typstage-based talk theme (themes/talk): an animated
        # HTML for presenting and a PDF for handing out.
        buildTalkDeck = { name }:
          pkgs.stdenv.mkDerivation {
            inherit name;
            src = ./.;
            nativeBuildInputs = [
              pkgsTalk.typst
              (emacsPkg.pkgs.withPackages (epkgs: with epkgs; [ org ox-typst ]))
            ];
            buildPhase = ''
              emacs --batch --load scripts/ox-typst.el --file org/${name}/article.org --funcall org-typst-slide-export-to-typst

              export TYPST_FONT_PATHS="${pkgsTalk.noto-fonts-cjk-sans}/share/fonts:${pkgsTalk.jetbrains-mono}/share/fonts"
              export TYPST_PACKAGE_PATH="${typstagePackage}"

              cp ./themes/talk/talk.typ ./themes/talk/dracula.tmTheme ./themes/talk/alucard.tmTheme org/${name}/

              typst compile --ignore-system-fonts org/${name}/article.typ
              typst compile --ignore-system-fonts org/${name}/article.typ org/${name}/article.html --format html --features html
            '';
            installPhase = ''
              mkdir -p $out
              cp org/${name}/article.pdf $out/${name}.pdf
              cp org/${name}/article.html $out/${name}.html
            '';
          };
      in
        {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [ typst ];
          };

          packages = {
            example-slide = buildTypstProject {
              name = "example-slide";
              type = "slide";
            };
            example-slide-light-theme = buildTypstProject {
              name = "example-slide-light-theme";
              type = "slide";
            };
            example-slide-talk-theme = buildTalkDeck {
              name = "example-slide-talk-theme";
            };
            nix-meetup-3-my-nix-usecase = buildTypstProject {
              name = "nix-meetup-3-my-nix-usecase";
              type = "slide";
            };
            phperkaigi-2025-pamphlet = buildTypstProject {
              name = "phperkaigi-2025-pamphlet";
              type = "article";
            };
            phperkaigi-2026-pamphlet = buildTypstProject {
              name = "phperkaigi-2026-pamphlet";
              type = "article";
            };
            typst-presentation-practice = buildTypstProject {
              name = "typst-presentation-practice";
              type = "slide";
            };
            publishing-nix-series-software-design = buildTypstProject {
              name = "publishing-nix-series-software-design";
              type = "slide";
            };
            develop-emacs-nskk = buildTypstProject {
              name = "develop-emacs-nskk";
              type = "slide";
            };
          };
        }
    );
}
