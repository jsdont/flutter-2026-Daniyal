# Практика 13 — список пользователей

Users загружает пользователей из JSONPlaceholder. Если интернет пропал, приложение показывает сохранённый список. Если список ещё не загружали, появляется кнопка **Retry**.

Экран получает список через `UsersModel`. Для проверки без сети в модель можно передать `FakeUserRepository`: он вернёт двух пользователей или ошибку соединения. [Тесты](test/features/users/) · [Разбор ошибки в поле `lat`](NOTES.md).

## Запуск

```sh
cd practice13
flutter pub get
flutter run
```

Для входа подойдёт, например, `student@example.org` и пароль `practice13`. Для демо без сети в [`lib/main.dart`](lib/main.dart) можно выбрать `FakeUserRepository` по комментариям в коде.

## Скриншоты

При первом запуске без интернета на Android-эмуляторе появился экран **No connection**. После включения сети и нажатия **Retry** загрузился список пользователей.

<img src="docs/offline.png" alt="Сообщение No connection и кнопка Retry" width="260"> <img src="docs/users.png" alt="Список пользователей с фильтром по городу после Retry" width="260">

## Проверка

```text
$ flutter analyze --no-pub
No issues found!
$ dart format .
Formatted 41 files (0 changed).
$ flutter test --no-pub
00:00 +10: All tests passed!
$ tool/check_layers.sh
```
