# Stoneshard Co-op

Неофициальный фанатский мод: кооператив на двоих для Stoneshard через Steam.
Unofficial fan mod: two-player co-op for Stoneshard over Steam. [English below](#english)

> Мод в тестировании, баги возможны. Он не связан с разработчиками игры. Нужна своя купленная копия Stoneshard в Steam, у каждого игрока.

## Установка

1. Steam → Stoneshard → Свойства → Бета-версии → выбери `modbranch` и дождись загрузки.
2. Скачай [StoneshardCoopLauncher.exe](https://github.com/Vangola2/stoneshard-coop/raw/updates/StoneshardCoopLauncher.exe) и запусти.
3. Поставь галочку «Тестовые версии»: обычной версии пока нет.
4. Нажми «Играть». Дальше лаунчер обновляет мод сам.

Оригинальные файлы игры не меняются: мод лежит рядом отдельным файлом. Кнопка «Удалить мод» убирает всё.

## Как играть вдвоём

1. Хост нажимает `Home` в главном меню, приглашает друга и загружает своего персонажа.
2. Гость принимает приглашение, ждёт в меню надпись `HOST WORLD RECEIVED` и загружает своего персонажа.

| Клавиша | Действие |
|---|---|
| `Home` | Создать лобби, пригласить |
| `Enter` | Чат |
| `End` | Выйти из лобби |
| `Delete` | Не ждать напарника |
| `PageDown` | Скрыть надписи; в меню: вернуться в прошлую игру |
| `PageUp` | В меню: копии сохранений |

Мир, квесты и караван принадлежат хосту. Опыт и вещи у каждого свои. Версия мода должна совпадать.

## Сборка

- `mod/`: исходники мода для [ModShardLauncher](https://github.com/ModShardTeam/ModShardLauncher).
- `launcher/`: исходники лаунчера, C# для .NET Framework 4.

Обновления лежат в ветке [updates](../../tree/updates). Там только патчи с отличиями, файлов игры в них нет. Код мода и лаунчера написан с помощью ИИ (Claude).

## English

1. Steam → Stoneshard → Properties → Betas → choose `modbranch` and wait for the download.
2. Get [StoneshardCoopLauncher.exe](https://github.com/Vangola2/stoneshard-coop/raw/updates/StoneshardCoopLauncher.exe) and run it.
3. Tick "Test versions": there is no regular version yet.
4. Press Play. The launcher keeps the mod up to date.

The host presses `Home` in the main menu, invites a friend and loads a character. The guest accepts, waits for `HOST WORLD RECEIVED` and loads a character. Both players need their own Steam copy of the game and the same mod version. The original game files are not changed. The code was written with the help of AI (Claude).
