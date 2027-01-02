# Generada por ops/cicd/canales.mjs (en el repositorio del código de Tramoya) al publicar la versión 0.8.0: no editar a mano.
class Tramoya < Formula
  desc "Local web UI to orchestrate Claude Code sessions"
  homepage "https://tramoya.dev"
  version "0.8.0"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.8.0/tramoya-0.8.0-osx-arm64.tar.gz"
      sha256 "6d304c9343b914b9cb564a634d4f92ee8b52cd82be6c92be5a071c55798ac674"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.8.0/tramoya-0.8.0-osx-x64.tar.gz"
      sha256 "3be37fb5c0411a31b15020997dd84a3de0dd85014dbeb3c778eb109bcd60ee50"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.8.0/tramoya-0.8.0-linux-arm64.tar.gz"
      sha256 "1d76aa73343f16da5b0e7aede60c5f1af55f177275e1168913a7ba6d634089ec"
    end
    on_intel do
      url "https://github.com/tramoya-dev/releases/releases/download/v0.8.0/tramoya-0.8.0-linux-x64.tar.gz"
      sha256 "130348968ed730d127389f140f6d8f502c1795b8cfced3ae2adab7bcf29b9449"
    end
  end

  def install
    libexec.install Dir["*"]
    (bin/"tramoya").write <<~SH
      #!/bin/bash
      # Lanzador de Tramoya (Homebrew). Opciones: --port N, --no-browser, --foreground; con una orden
      # (tramoya estado, tramoya --help…), la orden de terminal.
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
      En la terminal: tramoya estado, tramoya sesiones… (tramoya --help)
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
    assert_predicate libexec/"bin/tramoya", :executable?
    assert_equal version.to_s, (libexec/"VERSION").read.strip
    assert_equal version.to_s, shell_output("#{bin}/tramoya --version").strip
  end
end
