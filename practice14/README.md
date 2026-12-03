# Практика 14 — релиз Users

[Скачать APK для Android (arm64)](https://github.com/jsdont/flutter-2026-Daniyal/releases/download/v1.0.1/app-arm64-v8a-release.apk) · [Страница релиза](https://github.com/jsdont/flutter-2026-Daniyal/releases/tag/v1.0.1)

Для входа подойдёт, например, `student@example.org` и пароль `practice14`. Открой **Settings → About**: там видны версия `1.0.1 (2)`, режим `release`, окружение `prod` и адрес сервера.

## Скриншоты

Экран **About** на Android-эмуляторе и страница GitHub с подписанным APK:

<img src="docs/about-emulator.png" alt="About на эмуляторе: версия 1.0.1 (2), release, prod" width="205"> <img src="screenshot_release_page.png" alt="Релиз Users 1.0.1+2 на GitHub с прикреплённым APK" width="490">

## Запуск из кода

```sh
cd practice14
flutter pub get
flutter run
```

Другие варианты:

```sh
flutter run --dart-define=USE_FAKES=true                  # Два пользователя без интернета
flutter run --dart-define-from-file=env/local.json         # Настройки из файла
flutter build apk --release --dart-define-from-file=env/prod.json
```

Для самостоятельной сборки релиза нужен свой ключ подписи и локальный файл `android/key.properties`.

<details>
<summary>Чек-лист релиза — 13 из 14</summary>

- [x] ID приложения — `kz.daniyal.users`.
- [x] Версия в `pubspec.yaml` обновлена с `1.0.0+1` до `1.0.1+2`.
- [x] Название — Users, своя иконка — `assets/icon.png`.
- [x] Заставка для Android 12 — `assets/splash12.png`.
- [x] Анализатор без замечаний, форматирование без изменений, 10 тестов прошли, `tool/check_layers.sh` не выводит нарушений.
- [x] В `lib/` нет `print()`; логи включены только в debug.
- [x] Ключ подписи и файлы с паролями исключены через `.gitignore`.
- [x] Разрешения для камеры и интернета указаны в `AndroidManifest.xml`, для фото и камеры на iOS — в `Info.plist`.
- [x] Запросы идут по HTTPS, таймаут — 10 секунд (`lib/core/api/api_client.dart`).
- [x] APK собран с `env/prod.json` и подписан. [Сертификат и SHA-256](NOTES.md).
- [x] Для сборки использованы `--obfuscate` и `--split-debug-info`. APK и символы сохранены в `releases/1.0.1+2/` вне Git.
- [ ] Установить APK на настоящий телефон, проверить на мобильном интернете и приложить `screenshot_about_release.png`.
- [x] На эмуляторе проверены первый вход, повторный запуск без сети, отказ в доступе к камере и поворот экрана.
- [x] Версия и адрес сервера в установленной сборке проверены на экране **About** (скриншот выше).

</details>
