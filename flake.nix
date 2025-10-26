{
  description = "asm64_io - A simple x86-64 assembly I/O library";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # The library package (without examples)
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "asm64_io";
        version = "0.1.0";
        
        src = ./src;
        
        nativeBuildInputs = [ pkgs.nasm ];
        
        buildPhase = ''
          # Build only the library object file
          nasm -f elf64 asm64_io.asm -o asm64_io.o
        '';
        
        installPhase = ''
          mkdir -p $out/lib
          mkdir -p $out/include
          
          # Install the object file
          cp asm64_io.o $out/lib/
          
          # Install the header file
          cp asm64_io.inc $out/include/
        '';
        
        meta = {
          description = "A simple x86-64 assembly I/O library";
          platforms = [ "x86_64-linux" ];
        };
      };
      
      # Development shell with examples
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          nasm
          gcc # provides `make`
          gdb
          mold
          nixd
        ];
        
        shellHook = ''
          echo "asm64_io development environment"
          echo "================================"
          echo "Available tools:"
          echo "  - nasm: $(nasm -v)"
          echo "  - gcc: $(gcc --version | head -n1)"
          echo "  - gdb: $(gdb --version | head -n1)"
          echo "  - mold: $(mold --version)"
          echo ""
          echo "To build the library and examples:"
          echo "  cd src && make"
          echo ""
          echo "To build only the library:"
          echo "  cd src && make asm64_io.o"
          echo ""
          echo "To run examples:"
          echo "  cd src && ./starter"
          echo "  cd src && ./example"
        '';
      };
    };
}
