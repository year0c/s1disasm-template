{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShell {
  packages = with pkgs; [
    lua5_4
    python3
  ];

  buildInputs = [ pkgs.icu ];
  nativeBuildInputs = [ pkgs.pkg-config ];

  shellHook = ''
    export LD_LIBRARY_PATH="${pkgs.icu}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  '';
}
