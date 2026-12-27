# Generada por ops/cicd/canales.mjs (tramoya-dev/tramoya) al publicar la versión 0.4.2: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.4.2"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.2/tramoya-0.4.2-osx-arm64.tar.gz"
      sha256 "d18f361f09701fc279882be87ad22c338f40b3fc5d1fb975ffa133b4dcd46471"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.2/tramoya-0.4.2-osx-x64.tar.gz"
      sha256 "b0a7ddfc9241d9ad0d0c1d592f877cab9022a0e397fe34909678f4e67c3bd89c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.2/tramoya-0.4.2-linux-arm64.tar.gz"
      sha256 "9555881a29c97fc72f21c86966e1bd4b301078b9ee4e70d9a6f906991fc7738e"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.4.2/tramoya-0.4.2-linux-x64.tar.gz"
      sha256 "7e143b8c08f46b1efa8932f74c9d1492419a4c72aa19b4cae2d4ea7b59c53b3a"
    end
  end

  def install
    libexec.install Dir["*"]
    (bin/"tramoya").write <<~SH
      #!/bin/bash
      # Lanzador de Tramoya (Homebrew). Opciones: --port N, --no-browser, --foreground.
      exec "#{opt_libexec}/iniciar-tramoya.sh" "$@"
    SH
  end

  # Recuento sin telemetría: una petición al marcador de la versión, 5 s como mucho y sin reintentos. Al actualizar,
  # la versión anterior sigue en el Cellar hasta la limpieza: así se distingue de una instalación nueva.
  def post_install
    return if ENV["HOMEBREW_TRAMOYA_NO_COUNT"] == "1" || ENV["TRAMOYA_NO_COUNT"] == "1"

    mark = rack.subdirs.count > 1 ? "actualizacion.txt" : "instalacion-nueva.txt"
    url = "https://github.com/tramoya-dev/releases/releases/download/v#{version}/#{mark}"
    return if quiet_system "curl", "-fsSL", "-m", "5", "-A", "Tramoya-Installer", "-o", File::NULL, url

    opoo "No se pudo contar la instalación (#{mark}); no afecta a nada."
  end

  def caveats
    <<~EOS
      Abre Tramoya con: tramoya   (opciones: --port N, --no-browser)
      Los datos están fuera de Homebrew y no se tocan al actualizar ni al desinstalar:
        macOS: ~/Library/Application Support/Tramoya   ·   Linux: ~/.local/share/Tramoya
      Homebrew no activa el arranque al iniciar sesión.
      Si macOS bloquea el programa (Gatekeeper; Tramoya no está firmado), permítelo en
      Ajustes del Sistema → Privacidad y seguridad, o ejecuta:
        xattr -dr com.apple.quarantine #{opt_libexec}
    EOS
  end

  test do
    assert_predicate libexec/"server/Tramoya", :executable?
    assert_equal version.to_s, (libexec/"VERSION").read.strip
  end
end
