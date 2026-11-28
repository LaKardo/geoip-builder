#!/usr/bin/env bash
# Сборка наборов правил sing-box (.srs) из текстовых списков подсетей.
#   build-srs.sh <каталог вывода> <имя>=<файл со списком>...
# В списке — по одной подсети или адресу в строке; пустые строки и «#» пропускаются.
# Переменные: SING_BOX — путь к sing-box (по умолчанию из PATH),
#             SRS_VERSION — версия формата набора правил (по умолчанию 2, sing-box >= 1.10).
set -euo pipefail

out=${1:?нужен каталог вывода}
shift
[ "$#" -gt 0 ] || { echo "нужен хотя бы один список: имя=файл" >&2; exit 1; }
sb=${SING_BOX:-sing-box}
ver=${SRS_VERSION:-2}

mkdir -p "$out"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for spec in "$@"; do
	name=${spec%%=*}
	file=${spec#*=}
	[[ $name =~ ^[a-z0-9-]+$ ]] || { echo "недопустимое имя набора: $name" >&2; exit 1; }
	[ -f "$file" ] || { echo "нет файла $file" >&2; exit 1; }

	# Только строки, похожие на IPv4/IPv6-адрес или подсеть; остальное — в отчёт.
	sed -E 's/#.*//; s/\r$//; s/^[[:space:]]+//; s/[[:space:]]+$//' "$file" | grep -v '^$' > "$tmp/lines" || true
	grep -E '^([0-9]{1,3}(\.[0-9]{1,3}){3}|[0-9A-Fa-f:]*:[0-9A-Fa-f:.]*)(/[0-9]{1,3})?$' "$tmp/lines" | sort -u > "$tmp/cidr" || true
	total=$(wc -l < "$tmp/lines")
	good=$(wc -l < "$tmp/cidr")
	[ "$good" -gt 0 ] || { echo "$name: в $file нет подсетей" >&2; exit 1; }
	[ "$good" -eq "$total" ] || echo "$name: пропущено строк не в формате подсети: $((total - good))" >&2

	jq -R -s --argjson v "$ver" \
		'{version: $v, rules: [{ip_cidr: (split("\n") | map(select(length > 0)))}]}' \
		"$tmp/cidr" > "$tmp/geoip-$name.json"
	"$sb" rule-set compile "$tmp/geoip-$name.json" -o "$out/geoip-$name.srs"
	echo "geoip-$name.srs: подсетей $good"
done
