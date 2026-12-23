APP="$1"; cd "$GITHUB_WORKSPACE"; mkdir -p shots
mkdir -p "$HOME/.ollama/models/manifests/registry.ollama.ai/library/llama3.2" "$HOME/.ollama/models/blobs" "$HOME/.cache/huggingface/hub/models--mlx-community--whisper-large" "$HOME/Library/Developer/Xcode/DerivedData/MyApp-abcdefghijklmnopqrstuvwxyzab" "$HOME/Library/LaunchAgents"
h=$(printf 'a%.0s' $(seq 1 64)); head -c 90000000 /dev/urandom > "$HOME/.ollama/models/blobs/sha256-$h"
echo "{\"layers\":[{\"digest\":\"sha256:$h\"}]}" > "$HOME/.ollama/models/manifests/registry.ollama.ai/library/llama3.2/latest"
head -c 60000000 /dev/urandom > "$HOME/.cache/huggingface/hub/models--mlx-community--whisper-large/m.safetensors"
head -c 40000000 /dev/urandom > "$HOME/Library/Developer/Xcode/DerivedData/MyApp-abcdefghijklmnopqrstuvwxyzab/x.o"
cat > "$HOME/Library/LaunchAgents/com.apple.fake.updater.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>Label</key><string>com.apple.fake.updater</string><key>ProgramArguments</key><array><string>$HOME/helper</string></array><key>RunAtLoad</key><true/></dict></plist>
P
cp /bin/ls "$HOME/helper"; codesign --remove-signature "$HOME/helper"
"$APP/Contents/MacOS/AppCleanerPro" > app.log 2>&1 & P=$!
sleep 12
key() { osascript -e "tell application \"System Events\" to keystroke \"$1\" using command down" 2>&1; }
shot() { screencapture -x shots/$1.png; }
key r; sleep 30; shot 01-dashboard
key 2; sleep 3; shot 02-apps
key 4; sleep 8; shot 03-map
key 7; sleep 6; shot 04-dev
key 8; sleep 8; shot 05-space
key 9; sleep 8; shot 06-startup
key 5; sleep 4; shot 07-memory
key 3; sleep 4; shot 08-hidden
key 0; sleep 3; shot 09-battery
key k; sleep 2; osascript -e 'tell application "System Events" to keystroke "map"'; sleep 1; shot 10-palette
ps -o rss=,time= -p $P; kill -0 $P && echo alive; kill $P; cat app.log | head -20
for f in shots/*.png; do sips -Z 1280 -s format jpeg -s formatOptions 60 "$f" --out "${f%.png}.jpg" >/dev/null 2>&1; done
ls -l shots | head -20 >&2
