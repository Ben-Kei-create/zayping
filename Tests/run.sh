#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
test_output=$(mktemp -d "${TMPDIR:-/tmp}/zayping-romaji-tests.XXXXXX")
trap 'rm -rf "$test_output"' EXIT
swiftc Zayping/Models/TriviaItem.swift \
    Zayping/Models/RomajiMatcher.swift \
    Zayping/Models/TriviaCollection.swift \
    Zayping/Models/GameManager.swift \
    Zayping/Data/TriviaBank.swift \
    Zayping/Components/RomajiKeyboardInput.swift \
    Zayping/Support/GameHaptics.swift \
    Tests/main.swift -o "$test_output/tests"
"$test_output/tests"
