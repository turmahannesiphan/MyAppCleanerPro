cd "$GITHUB_WORKSPACE"
git fetch -q origin main feat/v3.0.0
git worktree add -q --detach old origin/main
git worktree add -q --detach new origin/feat/v3.0.0
R="$PWD"; O="$R/old/build/AppCleaner Pro.app"; N="$R/new/build/AppCleaner Pro.app"
echo "##### OLD BUNDLE"; (cd old && ./Scripts/bundle_app.sh > ../ob.txt 2>&1; echo "exit $?"; grep -E "warning:|error:" ../ob.txt | head -5)
echo "##### 1 TESTS"; (cd new && swift test --enable-swift-testing --disable-xctest > ../t.txt 2>&1; echo "exit $?"; grep -cE "warning:" ../t.txt; grep -E "warning:|error:|✘" ../t.txt | head; grep -E "skipped|Test run|Suite .* passed" ../t.txt)
echo "##### 2 BUNDLE"; (cd new && ./Scripts/bundle_app.sh > ../nb.txt 2>&1; echo "exit $?"; echo "warnings: $(grep -c 'warning:' ../nb.txt)"; grep -vE "^\[[0-9]+/" ../nb.txt | sed "s#$R/new/##g")
echo "##### 3 PLIST+SIGN"; (cd new; plutil -lint "build/AppCleaner Pro.app/Contents/Info.plist"; codesign --verify --deep --strict --verbose=2 "build/AppCleaner Pro.app" 2>&1; echo "exit $?"; codesign -d --entitlements - "build/AppCleaner Pro.app/Contents/PlugIns/AppCleanerFinderSync.appex" 2>&1 | grep -E "sandbox|user-selected"; for p in "$N/Contents/Info.plist" "$N/Contents/PlugIns/AppCleanerFinderSync.appex/Contents/Info.plist"; do defaults read "$p" CFBundleShortVersionString; defaults read "$p" CFBundleVersion; done)
# personal data so that every scanner has something to find
H="$HOME"; mkdir -p "$H/Documents/Архив/2024" "$H/Documents/Архив/2025" "$H/Downloads" "$H/Movies"
for i in $(seq 1 60); do head -c $((RANDOM*200+700000)) /dev/urandom > "$H/Documents/Архив/2024/file$i.bin"; done
for i in $(seq 1 20); do cp "$H/Documents/Архив/2024/file$i.bin" "$H/Documents/Архив/2025/file$i copy.bin"; done
cp -c "$H/Documents/Архив/2024/file30.bin" "$H/Documents/Архив/2025/клон.bin"
ln "$H/Documents/Архив/2024/file31.bin" "$H/Documents/Архив/2025/жёсткая ссылка.bin"
head -c 180000000 /dev/urandom > "$H/Movies/Отпуск.mov"
mkfile -n 8g "$H/Documents/Docker.raw"; head -c 150000000 /dev/urandom | dd of="$H/Documents/Docker.raw" conv=notrunc bs=1m 2>/dev/null
echo "##### COMPARE"; df -h / | tail -1
for i in 1 2 3 4; do
  "$O/Contents/MacOS/AppCleanerPro" --smoke-scan > o$i.txt 2>&1; echo "old $i exit $? $(grep Elapsed o$i.txt)"
  "$N/Contents/MacOS/AppCleanerPro" --smoke-scan > n$i.txt 2>&1; echo "new $i exit $? $(grep Elapsed n$i.txt)"
done
/usr/bin/time -l "$O/Contents/MacOS/AppCleanerPro" --smoke-scan 2>&1 >/dev/null | grep -E "real|maximum resident|instructions"
/usr/bin/time -l "$N/Contents/MacOS/AppCleanerPro" --smoke-scan 2>&1 >/dev/null | grep -E "real|maximum resident|instructions"
echo "##### OLD OUTPUT"; head -40 o4.txt | cut -c1-200
echo "##### 4 SMOKE"; cut -c1-200 n4.txt | head -70
echo "##### JSON"; "$N/Contents/MacOS/AppCleanerPro" --smoke-scan --json | head -30
echo "##### 5 STATUS"; "$N/Contents/Helpers/macguard-smc" status; "$N/Contents/Helpers/macguard-smc" set-adapter off; echo "exit $?"; "$N/Contents/Helpers/macguard-smc" delete-snapshot --stamp "x"; echo "exit $?"; "$N/Contents/Helpers/macguard-smc" help | head -4
echo "##### 6 PACKAGE"; (cd new && ./Scripts/package_release.sh 2>&1 | sed "s#$R/new/##g" | tail -22); (cd old && ./Scripts/package_release.sh >/dev/null 2>&1; ls -l build/release)
ls -l "$O/Contents/MacOS/AppCleanerPro" "$N/Contents/MacOS/AppCleanerPro" "$O/Contents/Helpers/macguard-smc" "$N/Contents/Helpers/macguard-smc"
echo "##### IDLE"
for A in "$O" "$N"; do
  rm -rf "$HOME/Library/Application Support/AppCleanerPro"
  "$A/Contents/MacOS/AppCleanerPro" & P=$!; sleep 25; a=$(ps -o time= -p $P); sleep 90; echo "$(echo $A | sed "s#$R/##" | cut -c1-3) cpu $a -> $(ps -o time= -p $P) rss_kb $(ps -o rss= -p $P)"; footprint -p $P 2>/dev/null | grep -E "phys_footprint:" | head -1; kill $P; sleep 2
done
echo "##### SHOTS"
bash "$GITHUB_WORKSPACE/shots.sh" "$N" 2>&1 | tail -20
