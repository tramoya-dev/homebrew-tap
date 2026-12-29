# Generada por ops/cicd/canales.mjs (tramoya-dev/tramoya) al publicar la versión 0.5.0: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.5.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.5.0/tramoya-0.5.0-osx-arm64.tar.gz"
      sha256 "a321f7b850fa6a4c886feaa80c1c56db3ddbb04f371a2743f10a1b14ab28ae96"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.5.0/tramoya-0.5.0-osx-x64.tar.gz"
      sha256 "34b7ace0a4a06cb701923ebd929967181789283cccf759a39e335a8d09d0ed7f"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.5.0/tramoya-0.5.0-linux-arm64.tar.gz"
      sha256 "a65fe1007274e2165f0cb4fc604189c320fb349d87566f5add466921ef44630e"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.5.0/tramoya-0.5.0-linux-x64.tar.gz"
      sha256 "e383a06e2b804426f7c21ef1d652af29c301e272bda522a98092539b9efef224"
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
