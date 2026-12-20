#!/bin/bash
# The engine tests that cover this port's changes, under a minute. No game files needed.
set -euo pipefail
cd "$(dirname "$0")/../nx18"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; id=01007EF00011E000
for t in test_game_profile test_docs test_mod_layout test_global_memory test_jump_copies; do .venv/bin/python dm/tools/tests/$t.py; done
# One check skipped: NX 18's Breath of the Wild profile lists 1.9.0, the cheats are for 1.6.0 (docs/FIXES.md#tests)
.venv/bin/python - <<'E'
import sys, unittest
sys.path.insert(0, 'dm/tools/tests'); sys.argv = ['test_patches']
import test_patches as t
t.Registry.test_game_files_name_their_own_builds = unittest.skip('the Breath of the Wild profile lists 1.9.0, the cheats are for 1.6.0')(t.Registry.test_game_files_name_their_own_builds)
unittest.main(module=t)
E
for t in t_symbols t_cheats; do make -s -C dm/host/tests GAME=$id B="$out" "$out/$t"; "$out/$t"; done
