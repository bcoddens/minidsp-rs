{
  description = "MiniDSP daemon REST API environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        rustToolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;

        buildInputs = with pkgs; [
          rustToolchain
          pkg-config
          openssl
          # Windows-specific dependencies would go here if needed
        ] ++ lib.optionals stdenv.isLinux [
          libusb1
          udev
        ] ++ lib.optionals stdenv.isDarwin [
          libusb
        ];

        nativeBuildInputs = with pkgs; [
          pkg-config
        ];

        # Development shell
        devShell = pkgs.mkShell {
          inherit buildInputs nativeBuildInputs;

          RUST_LOG = "info";
          RUST_BACKTRACE = "1";

          shellHook = ''
            echo "MiniDSP Daemon Development Environment"
            echo "Available commands:"
            echo "  cargo build --release -p minidsp-daemon"
            echo "  cargo run -p minidsp-daemon -- --help"
            echo ""
          '';
        };

        # Package the daemon
        minidsp-daemon = pkgs.rustPlatform.buildRustPackage {
          pname = "minidsp-daemon";
          version = "0.1.12";

          src = ./.;

          cargoLock.lockFile = ./Cargo.lock;

          inherit buildInputs nativeBuildInputs;

          # Only build the daemon package
          cargoBuildFlags = [ "-p" "minidsp-daemon" ];

          # Test the daemon
          checkPhase = ''
            cargo test -p minidsp-daemon
          '';

          meta = with pkgs.lib; {
            description = "MiniDSP control daemon with REST API";
            homepage = "https://github.com/mrene/minidsp-rs";
            license = licenses.asl20;
            platforms = platforms.all;
          };
        };

      in
      {
        packages = {
          default = minidsp-daemon;
          minidsp-daemon = minidsp-daemon;
        };

        devShells.default = devShell;
      });
}