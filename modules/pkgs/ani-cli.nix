final: prev: {
  ani-cli = prev.stdenv.mkDerivation {
    pname = "ani-cli";
    version = "git";

    src = prev.fetchFromGitHub {
      owner = "pystardust";
      repo = "ani-cli";
      rev = "main";
      sha256 = prev.lib.fakeSha256;
    };

    dontBuild = true;

    nativeBuildInputs = [ prev.makeWrapper ];

    installPhase = ''
      mkdir -p $out/bin
      cp ani-cli $out/bin/ani-cli
      chmod +x $out/bin/ani-cli

      wrapProgram $out/bin/ani-cli \
        --prefix PATH : ${prev.lib.makeBinPath [
          prev.openssl
          prev.curl
          prev.fzf
          prev.mpv
          prev.yt-dlp
          prev.aria2
          prev.gawk
          prev.gnugrep
          prev.coreutils
        ]}
    '';
  };
}
