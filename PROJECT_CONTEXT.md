# ore_forge — «Кузнец и Воин»

Контекст проекта для быстрого входа в работу. Читать первым делом.

## Что это

Офлайн-RPG для Android: добыча руды → ковка снаряжения → зональные поединки.
Без рекламы, без сбора данных, без сети. Весь прогресс хранится на устройстве.

- Репозиторий: https://github.com/sashkamsk/ore_forge (публичный)
- Публикация: RuStore
- applicationId / namespace: `ru.golosdev.ore_forge` — **менять нельзя**, смена package name
  означает другое приложение, обновление поверх не встанет
- Политика конфиденциальности: https://kuznetsivoin.netlify.app/#privacy
- Поддержка: sashkamsk1@yandex.ru

## Версии

| Версия | Статус |
|---|---|
| 1.0.0+1 | отправлена на модерацию RuStore (03.12.2026) |
| 1.1.0+2 | собрана, готовится к отправке |

`versionCode` (число после `+`) обязан расти при каждой загрузке в консоль.

## Стек

Flutter, Dart SDK `^3.6.0`.

- `flutter_bloc` 8.1.6 + `equatable` — состояние
- `drift` + `sqlite3_flutter_libs` — локальная БД
- `path_provider`, `path`, `uuid`
- dev: `flutter_test`, `flutter_lints` 4, `build_runner`, `drift_dev`

Фактические версии в `pubspec.lock`: drift 2.35.4, drift_dev 2.35.3,
sqlite3_flutter_libs 0.5.42 (поддержка 16 KB page size появилась в 0.5.25).
`pubspec.lock` и `app_database.g.dart` закоммичены.

## Окружение и сборка

**Локальной сборки нет.** На рабочем ПК Windows нет прав администратора,
режим разработчика включить нельзя. Всё собирается в GitHub Actions.

`.github/workflows/build.yml`:
- Flutter 3.27.4, Java 17 (zulu), ubuntu-latest
- `flutter pub get` → `dart run build_runner build --delete-conflicting-outputs`
  → `flutter analyze --no-fatal-infos` → `flutter test`
- `flutter test` попутно рендерит store-графику (`test/store_assets_test.dart`):
  иконку 512, feature 1024×500, mipmap-иконки
- пуш в ветку → debug APK
- пуш тега `v*` → подписанные release APK + AAB, артефакт `release`,
  файлы прикрепляются к GitHub Release

Секреты репозитория: `RELEASE_KEYSTORE` (base64), `RELEASE_KEYSTORE_PASSWORD`,
`RELEASE_KEY_PASSWORD`. Alias ключа — `upload`.
Файл ключа локально: `C:\Users\golovan\upload-keystore.jks`.
**Ключ и пароли нужно держать в резервной копии** — без них невозможно выпускать обновления.

`.github/workflows/pages.yml` — сломан (несуществующий скоуп `administration`
в `permissions`), политика переехала на Netlify. Подлежит удалению.

## Структура

```
lib/
  main.dart                      инициализация: ContentLoader → SaveRepository → AppBloc
  core/
    app/app_bloc.dart            глобальное состояние, stats через ItemStats
    brand.dart
    content/content_loader.dart  загрузка и валидация JSON-контента
    theme/forge_theme.dart       тёмная тема, ForgePalette
  data/
    db/app_database.dart         Drift-схема (+ .g.dart)
    db/save_repository.dart      сохранение прогресса и изделий
    net/duel_client.dart         LocalDuelClient — дуэли в процессе, без сети
  domain/
    models/                      battle, duel, forged_item, game_content, player_progress
    services/
      mining_engine.dart
      forging_engine.dart
      battle_engine.dart
      duel_server.dart
      item_stats.dart            единый расчёт характеристик игрока
      bot_profile.dart           единое масштабирование противника
  features/
    home_shell.dart
    mine/      mine_screen, mining_bloc
    forge/     forge_screen, forge_bloc
    character/ character_screen, character_bloc
    battle/    battle_screen, battle_bloc
    duel/      duel_screen, duel_bloc
assets/content/                  ores, caves, recipes, config, arenas
test/                            15 файлов, 51 тест
store/                           icon_512.png, feature_1024x500.png, ru_listing.md
docs/index.html                  лендинг + политика (залит на Netlify вручную)
tool/                            publish.ps1, finalize_listing.ps1
```

## Контент

| Файл | Сейчас |
|---|---|
| ores.json | 6 руд: copper, iron, silver, cobalt, etherium, valorite (tier 1–6) |
| caves.json | 6 пещер, уровни 1, 5, 8, 12, 18, 25 (отсортированы) |
| recipes.json | 24 рецепта: оружие 10, руки 5, голова 3, торс 3, ноги 3 |
| arenas.json | 4 круга: training 0.75, common 1.0, veteran 1.35, champion 1.75 |
| config.json | выносливость 100 / реген 120 с, pity 20 / tier 3,сплавы 10–30 % |

Слоты: `weapon`, `head`, `torso`, `arms`, `legs`. Зоны боя: голова, корпус, руки, ноги.

## Ключевые формулы

**Характеристики игрока** (`ItemStats.compute`):
```
qualityMult = 1 + qualityRoll / 1000        // 1.0 … 1.999
tierMult    = 1 + 0.15 * (oreTier - 1)      // медь 1.0 … валорит 1.75
attack += round(recipe.attack  * qualityMult * tierMult)
defense[slot] += round(recipe.defense * qualityMult * tierMult)
```
Используется и `AppState.stats` (бой, дуэли), и `CharacterState.stats` (экран).

**Противник** (`BotProfile.forLevel(level, difficulty)`):
```
hp     = (40 + 6 * L) * d
attack = (6 + 2.2 * L) * d
head   = (3 + 0.15 * L) * d
torso  = (4 + 0.20 * L) * d
arms/legs = (2 + 0.12 * L) * d
```
На 1-м уровне броня совпадает с исторической `{head:3, torso:4, arms:2, legs:2}`.

**Бой** (`BattleEngine`): митигация `armor / (armor + 10)`, крит 15 % ×1.6,
блок ×0.35, бот блокирует прошлую зону игрока с вероятностью 70 %.
HP игрока `50 + 10 * L`. Опыт берётся из арены (по умолчанию 50 / 10).

**Ковка**: `baseSuccess + 0.012 * forgingSkill − 0.10 * (tier − 1)`, clamp 0.05…0.99.
При провале возвращается 40 % руды. Цвет — линейное смешивание с примесью.

**Добыча**: вес руды зависит от навыка (`skillWeightK` 0.015), pity гарантирует
tier 3+ после 20 неудач, руды с `minSkill` выше навыка не выпадают.

**Дуэли**: HP симметричны (`50 + 10 * L` у обоих), дедлайн хода 20 с,
при просрочке автоматический ход в корпус/корпус. Соперник — из `BotProfile`.

## Правила, которые нельзя нарушать

1. **id руд и рецептов только добавляются.** Переименование или удаление ломает
   существующие сохранения: в `forge_screen` стоит `recipesById[...]!` и
   `oresById[...]!` — форс-анврап упадёт на старом сейве.
2. **JSON сохраняется в UTF-8 без BOM.** BOM ломает `jsonDecode`, приложение не стартует.
   PowerShell 5.1 `Set-Content -Encoding UTF8` добавляет BOM — использовать
   `[IO.File]::WriteAllText($p, $t, (New-Object Text.UTF8Encoding $false))` или редактор.
3. **Ассеты объявлены папкой** `assets/content/` — новый JSON подхватывается без правки pubspec.
4. **Тесты проверяют инварианты, а не константы.** Не фиксировать число рецептов —
   контент растёт, CI не должен краснеть от добавления предмета.
5. **Подпись релиза неизменна.** Тот же keystore, тот же alias `upload`.

## Грабли окружения

- PowerShell 5.1: `&&` не поддерживается. Команды построчно или `cmd /c '... && ...'`.
- Кириллица в `git commit -m` из PowerShell 5.1 может превратиться в кракозябры —
  латиница или `git commit -F msg.txt` (UTF-8).
- `git config user.email` должен быть `34303338+sashkamsk@users.noreply.github.com`.
  Префикс `12345678` атрибутирует коммиты чужому аккаунту.
- release APK не встанет поверх debug — подписи разные, сначала удалить debug.
- Netlify-сайт залит вручную и **не связан с репозиторием**: после правки `docs/`
  нужно перезаливать, иначе сайт и репо расходятся.

## Процесс релиза

1. Поднять `version: X.Y.Z+N` в `pubspec.yaml` (N обязательно больше предыдущего).
2. Обновить `store/ru_listing.md`, включая блок «Что нового».
3. Пуш в `main`, дождаться зелёного CI.
4. `git tag vX.Y.Z && git push origin vX.Y.Z`.
5. Скачать `app-release.aab` из GitHub Release.
6. Переснять скриншоты, если менялся UI.
7. В консоли RuStore: загрузить AAB, вставить «Что нового», проверить поля
   политики и контакта (черновик иногда их сбрасывает), отправить на модерацию.

## Бэклог

- Группировка рецептов в кузне по слотам — 24 чипа вперемешку.
- Показывать уровень открытия на заблокированных пещерах.
- Скриншоты положить в `screenshots/` в репозитории (сейчас не версионируются).
- Связать Netlify с репозиторием, удалить `pages.yml`.
- Выровнять `drift` 2.35.4 и `drift_dev` 2.35.3.
- Проверить соответствие закреплённого Flutter 3.27.4 и свежих пакетов в lock.
- README всё ещё дефолтный шаблон Flutter.

## Как начать новую сессию

Приложить этот файл и, при необходимости, `pubspec.yaml` с деревом `lib/`.
Этого достаточно, чтобы продолжить работу без восстановления истории переписки.