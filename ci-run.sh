cd "$GITHUB_WORKSPACE"
git fetch -q origin main feat/v3.0.0
git worktree add -q --detach new origin/feat/v3.0.0
cd new
echo "##### BUILD (debug, strict concurrency)"
swift build -Xswiftc -strict-concurrency=complete > ../strict.txt 2>&1; echo "exit $?"
grep -E "(error|warning):" ../strict.txt | sed "s#$PWD/##" | sort -u | head -80
grep -q "error:" ../strict.txt && exit 1
echo "##### TESTS"
rm -rf .build
swift test --enable-swift-testing --disable-xctest > ../test.txt 2>&1; echo "exit $?"
grep -E "(error|warning):" ../test.txt | sort -u | head -40
grep -E "✘|recorded an issue|Test run|skipped" ../test.txt | head -40
echo "##### BUNDLE"
./Scripts/bundle_app.sh > ../bundle.txt 2>&1; echo "exit $?"
grep -vE "^\[[0-9]+/" ../bundle.txt | tail -40
