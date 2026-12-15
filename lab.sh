#!/usr/bin/env bash
# Лабораторна: дерево каталогів, файли, копіювання, перевірка email, пошук 404
set -euo pipefail
cd "$(dirname "$0")"
source ./config.env

ROOT="$SURNAME"

# 9. Дерево: AAA -> DEE/GR1, SEE, SSS/GR2
mkdir -p "$ROOT/DEE/GR1" "$ROOT/SEE" "$ROOT/SSS/GR2"
printf "%s\n" "$EMAIL" > "$ROOT/DEE/${FIRSTNAME}.txt"
printf "Група: %s; дата: %s\n" "$GROUP" "$DATE" > "$ROOT/SSS/GR2/${SURNAME}.txt"

# 10. Копіювання файлів у кореневий каталог (AAA)
cp "$ROOT/DEE/${FIRSTNAME}.txt" "$ROOT/"
cp "$ROOT/SSS/GR2/${SURNAME}.txt" "$ROOT/"

# 11. Перевірка email регулярним виразом
REGEX='^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
for f in "$ROOT/DEE/${FIRSTNAME}.txt" "$ROOT/SSS/GR2/${SURNAME}.txt"; do
  if grep -Eq "$REGEX" "$f"; then
    echo "$f: valid email ($(grep -Eo "$REGEX" "$f"))"
  else
    echo "$f: no valid email"
  fi
done

# 13. Помилки 404 в Apache-логах
COUNT=$(awk '$8 == 404 || $9 == 404 { c++ } END { print c + 0 }' "$LOGFILE")
echo "Кількість помилок 404: $COUNT"
awk '($8 == 404 || $9 == 404) {
  code = ($8 == 404 ? $8 : $9)
  url = $6
  if (length(url) > 60) url = substr(url, 1, 60) "..."
  gsub(/\[/, "", $3)
  print NR ": " $3 " " $5 " " url " -> " code
}' "$LOGFILE" | tr -d '"'
