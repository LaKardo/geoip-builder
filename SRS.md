# Наборы правил sing-box (.srs)

Этот форк [kirilllavrov/geoip-builder](https://github.com/kirilllavrov/geoip-builder) дополнительно
собирает наборы правил sing-box из тех же списков подсетей, из которых исходный репозиторий
собирает `geoip.dat`. Файлы лежат в ветке [`rule-set`](../../tree/rule-set).

| Набор | Ссылка |
|-------|--------|
| `ru` — российские подсети | `https://raw.githubusercontent.com/LaKardo/geoip-builder/rule-set/geoip-ru.srs` |
| `private` — частные подсети | `https://raw.githubusercontent.com/LaKardo/geoip-builder/rule-set/geoip-private.srs` |
| `whitelist` — белый список | `https://raw.githubusercontent.com/LaKardo/geoip-builder/rule-set/geoip-whitelist.srs` |

Зеркало через jsDelivr: `https://cdn.jsdelivr.net/gh/LaKardo/geoip-builder@rule-set/geoip-ru.srs`
(обновляется с задержкой до 12 часов).

## Использование

В AWG Manager ссылка вставляется как удалённый набор правил sing-box. В конфиге sing-box:

```json
{
  "route": {
    "rule_set": [
      {
        "tag": "geoip-ru",
        "type": "remote",
        "format": "binary",
        "url": "https://raw.githubusercontent.com/LaKardo/geoip-builder/rule-set/geoip-ru.srs"
      }
    ],
    "rules": [
      { "rule_set": "geoip-ru", "outbound": "direct" }
    ]
  }
}
```

## Сборка

Workflow [Build SRS](.github/workflows/build-srs.yml) запускается ежедневно в 04:10 UTC и вручную.
Он скачивает списки, проверяет их `scripts/validate_inputs.py`, собирает наборы скриптом
`scripts/build-srs.sh` и публикует их в ветку `rule-set`, если они изменились. Формат наборов —
версия 2 (sing-box 1.10 и новее).

Остальные workflow исходного репозитория в форке отключены: им нужны его секреты.
