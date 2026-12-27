#!/bin/sh
# Mozaika / Мозайка: Mac & Linux.  curl -fsSL --retry 3 https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.sh | sh
# Options: --server (this machine is a server), --lang bg|en, --yes (no questions)
set -eu
RAW="https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.sh"
FEED="${MOZAIKA_FEED:-https://github.com/eddiekoysie-cmd/mozaika/releases/latest/download/}"
UV=0.14.0

main() {
  LANG_=""; SERVER=""; YES=""
  while [ $# -gt 0 ]; do case "$1" in --server) SERVER=1;; --yes) YES=1;; --lang) shift; LANG_="$1";; *) die "Unknown option: $1";; esac; shift; done
  TTY=""; if [ -z "$YES" ]; then if (: </dev/tty) 2>/dev/null; then TTY=1; else YES=1; fi; fi
  for x in curl tar; do command -v $x >/dev/null 2>&1 || die "Missing / Липсва: $x"; done

  if [ -z "$LANG_" ]; then LANG_=en; case "${LC_ALL:-${LANG:-}}" in bg*) LANG_=bg;; esac
    if [ -n "$TTY" ]; then printf 'Език / Language:  1) Български  2) English  [1]: '; read -r a </dev/tty; case "$a" in 2) LANG_=en;; *) LANG_=bg;; esac; fi; fi
  if [ -z "$SERVER" ] && [ -n "$TTY" ]; then
    echo; say "Къде да работи Мозайка?" "Where should Mozaika run?"
    say "  1) На тази машина" "  1) On this machine"
    say "  2) На мой сървър с Linux (свързвам се през SSH)" "  2) On my own Linux server (I connect over SSH)"
    printf '[1]: '; read -r a </dev/tty
    if [ "$a" = 2 ]; then
      say "Адрес на сървъра, например ivan@192.168.1.20:" "Server address, for example john@192.168.1.20:"; read -r host </dev/tty
      case "$host" in ""|-*|*[!A-Za-z0-9@._:%-]*) die "Bad address / Невалиден адрес";; esac
      exec ssh -t "$host" "curl -fsSL --retry 3 '$RAW' | sh -s -- --server --lang $LANG_" </dev/tty
    fi
  fi

  case "$(uname -s)" in
    Darwin) BASE="$HOME/Library/Application Support/Mozaika"; os=apple-darwin;;
    Linux) BASE="${XDG_DATA_HOME:-$HOME/.local/share}/mozaika"; os=unknown-linux-musl;;
    *) die "Unsupported system / Неподдържана система: $(uname -s)";; esac
  arch="$(uname -m)"; [ "$os" = apple-darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ] && arch=arm64
  case "$arch" in x86_64|amd64) arch=x86_64;; arm64|aarch64) arch=aarch64;; *) die "Unsupported processor / Неподдържан процесор: $arch";; esac
  case "$arch-$os" in
    aarch64-apple-darwin) sum=9f29a3f22aff771cb5695eb5e3f77e359177e6d09ea0278b0aa3928ec6b63fb1;;
    x86_64-apple-darwin) sum=07fdb9ee2c47f75a690aa112499a47795d16f4d4c6003e1fb039d129a7f75f45;;
    aarch64-unknown-linux-musl) sum=b2e6fd5c9810c7a510850c23d53b673c46c38cbdf88c20c20a4e2f2fcc6c699c;;
    x86_64-unknown-linux-musl) sum=faea6f7a44be208b108a0356a889cad02491e558920276c8622cf8c9d2caca08;; esac

  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT; trap 'exit 1' INT TERM
  mkdir -p "$BASE/bin"; chmod 700 "$BASE"
  echo; say "Свалям…" "Downloading…"
  if [ "$("$BASE/bin/uv" --version 2>/dev/null | cut -d' ' -f2)" != "$UV" ]; then
    get "https://github.com/astral-sh/uv/releases/download/$UV/uv-$arch-$os.tar.gz" "$TMP/uv.tgz"; check "$TMP/uv.tgz" "$sum"
    tar -xzf "$TMP/uv.tgz" -C "$TMP"; mv -f "$TMP/uv-$arch-$os/uv" "$BASE/bin/uv"
  fi
  get "${FEED}mozaika.zip" "$TMP/mozaika.zip"
  export UV_PYTHON_INSTALL_DIR="$BASE/python" UV_CACHE_DIR="$BASE/cache" UV_NO_CONFIG=1 UV_PYTHON_PREFERENCE=only-managed UV_PYTHON_INSTALL_BIN=0
  [ -x "$BASE/runtime/bin/python" ] || "$BASE/bin/uv" venv -q --python 3.14 "$BASE/runtime"
  PY="$BASE/runtime/bin/python"
  "$PY" -I -c 'import sys,zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$TMP/mozaika.zip" "$TMP/new"
  set -- install --base "$BASE" --package "$TMP/mozaika.zip" --lang "$LANG_"; [ -n "$SERVER" ] && set -- "$@" --server; [ -n "$YES" ] && set -- "$@" --yes
  if [ -n "$TTY" ]; then "$PY" "$TMP/new/install/manage.py" "$@" </dev/tty; else "$PY" "$TMP/new/install/manage.py" "$@"; fi
}
say() { if [ "$LANG_" = bg ]; then echo "$1"; else echo "$2"; fi; }
die() { echo "$1" >&2; exit 1; }
get() { curl -fL --proto '=https,http' --retry 3 -sS -o "$2" "$1" || die "Download failed / Не успях да сваля: $1"; }
check() { s="$( (sha256sum "$1" 2>/dev/null || shasum -a 256 "$1") | cut -d' ' -f1)"; [ "$s" = "$2" ] || die "Checksum mismatch / Грешна контролна сума: $1"; }
main "$@"
