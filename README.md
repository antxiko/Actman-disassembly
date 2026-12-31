# Actman - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Actman** (Mass Tael Ltd / ASCII, 1984) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 11,161 bytes of code and 5,223 of named data; not one byte unassigned.
- **40.1 %** of the instructions commented, 852 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The nine layouts, and how far our program gets: [THE SCREENS](docs/THE-SCREENS.md).
- When a rat can be hit: [THE ENEMIES](docs/THE-ENEMIES.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/Actman-disassembly/>
(in Spanish: <https://antxiko.github.io/Actman-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `actman.rom` (sha1 `cb48969f...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
