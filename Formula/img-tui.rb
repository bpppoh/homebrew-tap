class ImgTui < Formula
  desc "Offline keyboard-first image and video compressor TUI (iLoveIMG + FFmpeg)"
  homepage "https://github.com/bpppoh/img-tui"
  url "https://github.com/bpppoh/img-tui/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "65d31c3a47673e521aeca5ea77cb5ba795435f9ea3b79d610fd914ba14bc392d"
  license "MIT"

  bottle do
    root_url "https://github.com/bpppoh/homebrew-tap/releases/download/bottles-img-tui-1.1.0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2be240aea3c8faf44dc7112929e11b04a35e1c3503f2ecd6ae6f6be2ccc2a78e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "0ba9466fdcbd3b97aaa44283c25b94f2a564e07d082ba936ad23b8077aafe0c5"
  end

  depends_on "ffmpeg"
  depends_on "gifsicle"
  depends_on "mozjpeg"
  depends_on "oxipng"
  depends_on "pillow"
  depends_on "pngquant"
  depends_on "python@3.14"
  depends_on "webp"

  def install
    libexec.install "src"

    (libexec/"img-tui").write <<~SH
      #!/bin/sh
      SELF="$0"
      CALL_DIR="$(cd "$(dirname "$0")" && pwd)"
      while [ -L "$SELF" ]; do
        TARGET="$(readlink "$SELF")"
        case "$TARGET" in
          /*) SELF="$TARGET" ;;
          *) SELF="$(dirname "$SELF")/$TARGET" ;;
        esac
      done
      CELLAR_ROOT="$(cd "$(dirname "$SELF")/.." && pwd)"
      PY=""
      for candidate in \\
        "$CALL_DIR/../opt/python@3.14/libexec/bin/python" \\
        "$CELLAR_ROOT/../../opt/python@3.14/libexec/bin/python"; do
        if [ -x "$candidate" ]; then
          PY="$candidate"
          break
        fi
      done
      [ -n "$PY" ] || PY="python3.14"
      PYTHONPATH="$CELLAR_ROOT/libexec/src${PYTHONPATH:+:$PYTHONPATH}" exec "$PY" -m img_tui "$@"
    SH

    chmod 0755, libexec/"img-tui"
    bin.install_symlink libexec/"img-tui"
  end

  test do
    assert_match "img-tui #{version}", shell_output("#{bin}/img-tui --version")
    python = formula_opt_libexec("python@3.14")/"bin/python"
    system python, "-c",
           "import sys; sys.path.insert(0, '#{libexec}/src'); " \
           "from PIL import Image; " \
           "import img_tui.app, img_tui.compressor, img_tui.config_store, " \
           "img_tui.models, img_tui.preview, img_tui.video"
  end
end
