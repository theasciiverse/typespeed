#!/bin/sh
# Lays out the av archive in stage/: the start script at the top, the
# binary in lib/, and the word lists and rules beside them.
set -eu
rm -rf stage && mkdir -p stage/lib stage/words stage/rules
if [ -f src/typespeed.exe ]; then
  # Windows: typespeed.exe at the top finds words\ and rules\ beside it
  rmdir stage/lib
  cp src/typespeed.exe stage/typespeed.exe
else
  cp src/typespeed stage/lib/typespeed
  cp asciiverse/typespeed stage/typespeed
fi
cp words/words.* stage/words/
cp rules/rule.* stage/rules/
cp COPYING README stage/
