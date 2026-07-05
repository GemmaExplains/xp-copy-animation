# xp-copy-animation — cross-compile copyanim.exe with mingw-w64.
# Run inside `nix develop` (see flake.nix), or with any i686-w64-mingw32 toolchain
# on PATH. `nix build` does the same thing hermetically.
MINGW ?= i686-w64-mingw32-gcc

CFLAGS := -O2 -s -Isrc -D_WIN32_WINNT=0x0501
# Stamp the PE subsystem as Windows 5.1 — this is an XP-era demo; it must load on XP.
XPLDV  := -Wl,--major-subsystem-version=5,--minor-subsystem-version=1

copyanim.exe: src/copyanim.c src/sprite.h src/stb_image.h
	$(MINGW) src/copyanim.c -o $@ -mconsole -lgdi32 -luser32 -lmsimg32 -lshell32 $(CFLAGS) $(XPLDV)

clean:
	rm -f copyanim.exe

.PHONY: clean
