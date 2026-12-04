# AGENTS

To work on this mod, you will need to reference several other codebases:

1. The Battle Brothers source code at https://github.com/ninkjin/Battle-Brothers-Scripts
2. The Reforged Overhaul mod code at https://github.com/Battle-Modders/mod-reforged
3. The Hardened Reforged Overhaul mod at https://github.com/Darxo/Hardened
4. More Backgrounds and Events (XBE) at https://github.com/Suor/battle-brothers-xbe

When working, clone these repositories once for easy reference (but don't add them to the current repo!).  

Do not try to find these repositories elsewhere on the filesystem - make your
own copy in the working directory.
When doing this, add them to the .gitignore of the root directory so that they
don't end up in this repository.

## Updating Background Stats

`mod_balanced_backgrounds/config/background_stats.nut` (along with the base attribute ranges and asymmetry parameters in `mod_balanced_backgrounds/config/params.nut`) is the single source of truth for all background higher minimums (`MinBoosts`), Asymmetrical Bro flags, and extra starting level-up ranges.

Whenever you edit background minimums, asymmetry flags, pending level-up ranges, or base attribute ranges, always regenerate `BACKGROUND_STATS.md` using the generator script instead of editing `BACKGROUND_STATS.md` manually:

```bash
python3 generate_background_stats.py
```
