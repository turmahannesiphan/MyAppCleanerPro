set -x
git checkout -q --detach origin/main || git checkout -q --detach main
time swift test --enable-swift-testing --disable-xctest 2>&1 | grep -E "warning:|error:|✘|Test run|Build complete" | head -40
./Scripts/bundle_app.sh 2>&1 | grep -E "warning:|error:|✅|Build complete"
for i in 1 2 3; do "build/AppCleaner Pro.app/Contents/MacOS/AppCleanerPro" --smoke-scan > s$i.txt 2>&1; echo "exit $?"; sed -n 1,20p s$i.txt; done
