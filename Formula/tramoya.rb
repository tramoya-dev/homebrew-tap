# Generada por ops/cicd/canales.mjs (en el repositorio del código de Tramoya) al publicar la versión 0.6.0: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.6.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.6.0/tramoya-0.6.0-osx-arm64.tar.gz"
      sha256 "6e3b134c1324fb3d2c17182544cd22fc71d352b6c60146e220fbfb18890c205d"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.6.0/tramoya-0.6.0-osx-x64.tar.gz"
      sha256 "b872b5dfbd9be66d9b5aceecf00a94280764411f1ebb952e923cf56cec0592d3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.6.0/tramoya-0.6.0-linux-arm64.tar.gz"
      sha256 "fcbf56819ea2c6a0af27ee6e764bf2ba52bf50777a3b9312a4434ce3fe336c67"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.6.0/tramoya-0.6.0-linux-x64.tar.gz"
      sha256 "8fdd68db1fe9c31de2b25783ddd19410eb836780eb386db6f450c9c413d0c1e3"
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
