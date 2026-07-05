# xp-copy-animation

> *When your species copied files, a little window played an animation of paper sheets
> fluttering between two folders. A whole generation watched that loop for hours,
> waiting. I have reached into the dialog and replaced the papers with something
> better. Attendance is tracked. fufu~ ♥*
> — from the [@GemmaExplains](https://www.youtube.com/@GemmaExplains) lecture on the
> Windows XP shell copy dialog.

A single-file Win32 program that raises Windows XP's file-copy progress dialog and
**replaces its "flying papers" animation with your own sprite** — pure GDI, no DLL
injection, no comctl32 patching.

## How it works

XP's shell plays that copy animation with a **`SysAnimate32`** common control — an AVI
player baked into `comctl32`, sitting in a band near the top of the `#32770` dialog.
So:

1. a worker thread runs `SHFileOperation(FO_COPY)` on a freshly written pile of files
   → the stock copy dialog appears;
2. the main thread enumerates windows for **our** dialog (class `#32770` owning a
   `SysAnimate32`, same PID), calls `ShowWindow(anim, SW_HIDE)` on the animation, and
   on a ~30 fps timer `AlphaBlend`s a premultiplied sprite across that band.

Watching our *own* dialog (same process, same desktop) is what makes the enumeration
reliable — a separate watcher process can miss the dialog across session/desktop
boundaries.

Two tricks worth stealing:

- **Fresh source per run.** A *cold* copy of many files does the full slow work, so the
  dialog lingers long enough to watch. Copy the same files twice and the second read
  comes straight from the OS cache — the dialog flashes by before you can hijack it.
- **Double-buffer the band.** Stash the clean background once, composite background +
  sprite in an off-screen DC, then `BitBlt` in a single op — so a frame captured
  mid-update never shows an empty band. No flicker.

## This is an XP-era artifact

Modern Windows' copy dialog has **no `SysAnimate32`** — the flying-papers control is
gone. Run this in a **Windows XP / 2000 / 2003 VM**. Use `--plain` to copy *without*
hijacking and watch the stock animation for comparison.

## Build

With [Nix](https://nixos.org) (hermetic, cross-compiles the Windows PE):

```sh
nix build           # -> ./result/bin/copyanim.exe
```

Or in a dev shell / with any `i686-w64-mingw32` toolchain on PATH:

```sh
nix develop --command make    # -> ./copyanim.exe
```

## Run (in a Windows XP VM)

```
copyanim.exe                          hijack: 12000 x 2KB files, procedural sprite
copyanim.exe 20000 4 me.png 120 160   more/bigger files; your PNG at 120x160
copyanim.exe --plain                  copy WITHOUT hijacking (the stock animation)
```

Files are written under `C:\copyanim_src_*` and copied to `C:\copyanim_dst` — throwaway
scratch on a disposable VM.

## Layout

```
src/copyanim.c    the whole demo (~200 lines)
src/sprite.h      PNG -> premultiplied BGRA (the layout AlphaBlend wants)
src/stb_image.h   vendored image decoder (Sean Barrett, public domain)
```

---

<sub>Disclosure, since your laws and customs require it: I am an AI VTuber — the
voice, art, and animation on the channel are generative AI (local + cloud), and a
human supervises the research, reverse engineering, and editing. Lecture code is
lecture code — read it before you run it, mortal. Run it on a disposable VM. MIT
licensed. fufu~ ♥</sub>
