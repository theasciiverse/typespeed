#!/bin/sh
# Builds typespeed. Linux: run inside alpine:3.22 for a fully static binary
# (ncurses linked in); macOS: run on the runner with CC_ARCH set to x86_64
# or arm64, linking the system's ncurses.
#   docker run --rm -v "$PWD":/src -w /src alpine:3.22 sh asciiverse/build.sh
# Leaves src/typespeed. Translations are off (--disable-nls): the game's
# texts stay in English, and no gettext has to be linked in.
# Data folders are compiled in as /usr/share/typespeed/{words,rules} for
# the system packages; av's start script points TYPESPEED_WORDDIR and
# TYPESPEED_RULEDIR at the folders next to it instead.
set -eu
if [ -n "${MSYSTEM:-}" ]; then
  # Windows (MSYS2): upstream's own WIN32 code (Winsock for network play),
  # against PDCurses in the console (asciiverse/win-pdcurses.sh), static;
  # only the game (src/), not the test programs, which want <err.h>
  sh asciiverse/win-pdcurses.sh
  pdc=$(cygpath -m "$PWD/build/pdcurses")
  # named, since the old config.guess here does not know MSYS2 on ARM64
  ./configure --build="$(uname -m)-w64-mingw32" --disable-nls CC="${CC:-cc}" CFLAGS="-O2 -std=gnu11" \
    CPPFLAGS="-I$pdc -DPDC_WIDE -DPDC_FORCE_UTF8" \
    LIBS="$pdc/pdcurses.a -lws2_32" LDFLAGS=-static >/dev/null
  make -C src clean >/dev/null 2>&1 || true
  make -C src >/dev/null
  strip src/typespeed.exe
  exit 0
fi
if [ -f /etc/alpine-release ]; then
  apk add --no-cache build-base ncurses-dev ncurses-static automake >/dev/null
  # the shipped config.guess and config.sub (2007) predate arm64; use
  # automake's current ones
  cp /usr/share/automake-*/config.guess /usr/share/automake-*/config.sub .
  ldflags="-static"
else
  ldflags=""
fi
cc="cc${CC_ARCH:+ -arch $CC_ARCH}"
./configure --prefix=/usr --datadir=/usr/share --localstatedir=/var --disable-nls CC="$cc" LDFLAGS="$ldflags" >/dev/null
make clean >/dev/null 2>&1 || true
make >/dev/null
strip src/typespeed
