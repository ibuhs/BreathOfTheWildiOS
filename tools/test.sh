#!/bin/bash
# The engine tests that cover this port's changes, under a minute. No game files needed.
set -euo pipefail
cd "$(dirname "$0")/../nx18"; out=$(mktemp -d); trap 'rm -rf "$out"' EXIT; id=01007EF00011E000
for t in test_game_profile test_global_memory test_jump_copies; do .venv/bin/python dm/tools/tests/$t.py; done
# Two checks skipped: they fail on this NX 18 commit without our patches too, over another game's profile (docs/FIXES.md#tests)
.venv/bin/python - <<'E'
import sys, unittest
sys.path.insert(0, 'dm/tools/tests')
import test_patches as t, test_docs as d
why = 'fails on the unchanged engine too'
t.Registry.test_entry_forms = unittest.skip(why)(t.Registry.test_entry_forms)
d.PatchIndex.test_index_is_current = unittest.skip(why)(d.PatchIndex.test_index_is_current)
s = unittest.TestSuite(unittest.defaultTestLoader.loadTestsFromModule(m) for m in (t, d))
sys.exit(not unittest.TextTestRunner().run(s).wasSuccessful())
E
for t in t_symbols t_cheats; do make -s -C dm/host/tests GAME=$id B="$out" "$out/$t"; "$out/$t"; done
