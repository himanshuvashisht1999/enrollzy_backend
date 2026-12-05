#!/bin/bash
# Builds Enrollzy-Calling.apk without Gradle: aapt2 -> javac -> d8 -> zip -> zipalign -> apksigner.
# Tools on D:\Android (JDK 17, SDK build-tools 35, platform android-35). Signing key: D:\Android\keys (NOT in git).
# Usage (Git Bash): bash mobile/calling-app/build.sh
set -e
APP="$(cd "$(dirname "$0")" && pwd)"
SDK=/d/Android/sdk
BT=$SDK/build-tools/35.0.0
JAR="D:/Android/sdk/platforms/android-35/android.jar"
export JAVA_HOME="D:\\Android\\jdk"
export PATH="/d/Android/jdk/bin:$PATH"
OUT=/d/Android/build/calling
KEYS=/d/Android/keys
KS=$KEYS/enrollzy-calling.jks
VERSION=$(grep -o 'android:versionName="[^"]*"' "$APP/AndroidManifest.xml" | cut -d'"' -f2)
CODE=$(grep -o 'android:versionCode="[^"]*"' "$APP/AndroidManifest.xml" | cut -d'"' -f2)
grep -q "VERSION = \"$VERSION\"" "$APP/src/com/enrollzy/calling/BuildInfo.java" || { echo "BuildInfo.VERSION must be $VERSION"; exit 1; }

rm -rf "$OUT" && mkdir -p "$OUT/gen" "$OUT/classes" "$OUT/dex" "$KEYS"
W() { cygpath -w "$1"; }

echo "[1/6] resources"
"$BT/aapt2.exe" compile --dir "$(W "$APP/res")" -o "$(W "$OUT/res.zip")"
"$BT/aapt2.exe" link -o "$(W "$OUT/base.apk")" -I "$JAR" --manifest "$(W "$APP/AndroidManifest.xml")" \
  --java "$(W "$OUT/gen")" --min-sdk-version 26 --target-sdk-version 35 \
  --version-code "$CODE" --version-name "$VERSION" "$(W "$OUT/res.zip")"

echo "[2/6] compile"
find "$APP/src" "$OUT/gen" -name '*.java' > "$OUT/sources.txt"
sed -i 's#^/\([a-z]\)/#\1:/#' "$OUT/sources.txt"
javac -encoding UTF-8 -source 1.8 -target 1.8 -Xlint:-options -bootclasspath "$JAR;$(W "$BT/core-lambda-stubs.jar")" -classpath "$JAR" \
  -d "$(W "$OUT/classes")" @"$(W "$OUT/sources.txt")"

echo "[3/6] dex"
(cd "$OUT/classes" && jar cf ../classes.jar .)
cmd //c "$(W "$BT/d8.bat")" --release --min-api 26 --lib "$JAR" --output "$(W "$OUT/dex")" "$(W "$OUT/classes.jar")"

echo "[4/6] package"
cp "$OUT/base.apk" "$OUT/unsigned.apk"
php -r '$z = new ZipArchive; $z->open($argv[1]) === true || exit(1); $z->addFile($argv[2], "classes.dex"); $z->setCompressionName("classes.dex", ZipArchive::CM_DEFLATE); $z->close();' "$(W "$OUT/unsigned.apk")" "$(W "$OUT/dex/classes.dex")"
"$BT/zipalign.exe" -f -p 4 "$(W "$OUT/unsigned.apk")" "$(W "$OUT/aligned.apk")"

echo "[5/6] signing key"
if [ ! -f "$KS" ]; then
  PASS=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')
  printf '%s' "$PASS" > "$KEYS/keystore-password.txt"
  keytool -genkeypair -keystore "$(W "$KS")" -alias enrollzy -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Enrollzy Calling, O=Enrollzy, C=IN" -storepass "$PASS" -keypass "$PASS" -noprompt
  echo "  new key made: $KS (back it up: app updates must be signed with this same key)"
fi
PASS=$(cat "$KEYS/keystore-password.txt")

echo "[6/6] sign"
cmd //c "$(W "$BT/apksigner.bat")" sign --ks "$(W "$KS")" --ks-key-alias enrollzy --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --out "$(W "$OUT/Enrollzy-Calling-$VERSION.apk")" "$(W "$OUT/aligned.apk")"
cmd //c "$(W "$BT/apksigner.bat")" verify --print-certs "$(W "$OUT/Enrollzy-Calling-$VERSION.apk")" | head -3
ls -la "$OUT/Enrollzy-Calling-$VERSION.apk"
echo "BUILD_OK $OUT/Enrollzy-Calling-$VERSION.apk"
