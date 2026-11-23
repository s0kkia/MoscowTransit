# Сборка Москва Транспорт 3.8

Приложение — WebView-оболочка: интерфейс лежит в `apktool-project/assets`, нативная часть — в
`apktool-project/smali` (включая `UpdateManager` для OTA-обновлений).

## Требования

- JDK (keytool, apksigner)
- apktool 2.7+
- aapt/aapt2, zipalign

## Пересборка

```bash
cd apktool-project
apktool b --use-aapt2 -o ../MoscowTransit-v3.8-unsigned.apk .
zipalign -p -f 4 ../MoscowTransit-v3.8-unsigned.apk ../MoscowTransit-v3.8-aligned.apk
apksigner sign --ks /path/to/moscowtransit.keystore --ks-key-alias moscowtransit \
  --ks-pass pass:ПАРОЛЬ --key-pass pass:ПАРОЛЬ \
  --out ../MoscowTransit-v3.8.apk ../MoscowTransit-v3.8-aligned.apk
```

## Важно

- Все следующие версии нужно подписывать тем же ключом, иначе OTA-обновление не установится.
- Ключ подписи (`moscowtransit.keystore`) в репозитории не хранится.
- После выпуска новой версии обновите `version.json` в корне репозитория и загрузите APK в Releases.

## OTA

`UpdateManager` читает `https://raw.githubusercontent.com/s0kkia/MoscowTransit/main/version.json`,
сравнивает `versionCode` с установленным, скачивает APK через `DownloadManager` и открывает установщик.
