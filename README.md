# Chocolate Keen for Solaris 7 SPARC

Chocolate Keen runs the first three Commander Keen episodes. This package includes the engine. Supply your own episode files.

Install Sunstorm's libsolcompat, sparchw, libiconv, and SDL2 packages, then install `SSTchkeen` with `pkgadd`. For TCX, create a directory under your home directory named `.chocolate-keen`, then put the original episode files in `GAMEDATA/KEEN1`, `GAMEDATA/KEEN2`, or `GAMEDATA/KEEN3` under that directory. Set `SST_KEEN_WORKDIR` to use a different directory.

Run `chocolate-keen-tcx -showlauncher` to select an episode or `keen1` to start the first episode directly.

The engine is distributed under GPL 2.0 or later. The replacement CP437 glyph tables are generated from GNU Unifont 16.0.02. The source, generator, and license are in `font-source/`.
