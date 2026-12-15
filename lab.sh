#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
source ./config.env

ROOT="$SURNAME"

# 9. Дерево каталогов и файлы
mkdir -p "$ROOT/DEE/GR1" "$ROOT/SEE" "$ROOT/SSS/GR2"
printf "%s\n" "$EMAIL" > "$ROOT/DEE/${FIRSTNAME}.txt"
printf "Група: %s; дата: %s\n" "$GROUP" "$DATE" > "$ROOT/SSS/GR2/${SURNAME}.txt"

# 10. Копирование файлов в корневой каталог ($ROOT)
cp "$ROOT/DEE/${FIRSTNAME}.txt" "$ROOT/"
cp "$ROOT/SSS/GR2/${SURNAME}.txt" "$ROOT/"

# 11. Проверка email регулярным выражением
REGEX='^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
for f in "$ROOT/DEE/${FIRSTNAME}.txt" "$ROOT/SSS/GR2/${SURNAME}.txt"; do
  if grep -Eq "$REGEX" "$f"; then
    echo "$f: valid email -> $(grep -Eo "$REGEX" "$f")"
  else
    echo "$f: no valid email"
  fi
done

# 13. Поиск ошибок 404 в Apache-логах
if [[ -f "$LOGFILE" ]]; then
  COUNT=$(awk '$8 == 404 || $9 == 404 { c++ } END { print c + 0 }' "$LOGFILE")
  echo "Кількість помилок 404: $COUNT"
  awk '($8 == 404 || $9 == 404) {
    code = ($8 == 404 ? $8 : $9)
    url = $6
    if (length(url) > 60) url = substr(url, 1, 60) "..."
    gsub(/\[/, "", $3)
    print NR ": " $3 " " $5 " " url " -> " code
  }' "$LOGFILE" | tr -d '"'
else
  echo "Файл лога не найден: $LOGFILE" >&2
  exit 1
fi
