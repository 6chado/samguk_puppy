#!/usr/bin/env bash
# 번역판 웹 빌드. 원본(LANG = "ko", docs/)은 건드리지 않고 복사본에서 빌드해요.
# 사용: GODOT=<godot 실행 파일> tools/build_lang.sh <ja|zh_TW> <결과 폴더>
set -euo pipefail
LANG_CODE="$1"; OUT="$(realpath -m "$2")"; ROOT="$(cd "$(dirname "$0")/.." && pwd)"
case "$LANG_CODE" in
  ja)    TITLE="三国志ワンニャン育成"; HTML_LANG="ja" ;;
  zh_TW) TITLE="三國志汪喵養成";       HTML_LANG="zh-Hant" ;;
  *) echo "언어는 ja 또는 zh_TW" >&2; exit 1 ;;
esac
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
tar -C "$ROOT" --exclude=./.git --exclude=./.godot --exclude='./docs/*' --exclude='*.bak' -cf - . | tar -C "$TMP" -xf -
sed -i "s/^const LANG := .*/const LANG := \"$LANG_CODE\"/" "$TMP/scripts/lang.gd"
sed -i "s/^config\/name=.*/config\/name=\"$TITLE\"/" "$TMP/project.godot"
# 띄어쓰기가 없는 일본어·중국어도 화면 폭에 맞춰 줄바꿈되게 (줄바꿈 규칙 데이터 포함)
printf '\n[internationalization]\n\nlocale/include_text_server_data=true\n' >> "$TMP/project.godot"
rm -rf "$OUT"; mkdir -p "$OUT"
"$GODOT" --headless --path "$TMP" --import
"$GODOT" --headless --path "$TMP" --export-release Web "$OUT/index.html"
sed -i "s/<html lang=\"[^\"]*\"/<html lang=\"$HTML_LANG\"/" "$OUT/index.html"
touch "$OUT/.nojekyll"
