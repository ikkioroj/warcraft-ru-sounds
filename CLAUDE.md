# warcraft-ru-sounds

## Что это
Плагин Claude Code: случайная реплика из русской озвучки Warcraft III на отправку сообщения, запрос разрешения и конец ответа.

## Стек
Bash, хуки Claude Code, WAV.

## Команды
- Запуск: `claude --plugin-dir .`
- Тесты: `tests/test.sh` (нужен `jq`)
- Линтер: `uvx --from shellcheck-py shellcheck scripts/play.sh tests/test.sh`
- Манифесты: `claude plugin validate .`

## Структура
- `.claude-plugin/` — манифесты плагина и маркетплейса
- `hooks/hooks.json` — какое событие какую папку играет
- `scripts/play.sh` — выбор случайного файла и плеера
- `sounds/{prompt,permission,stop}/` — реплики по событиям

## Договорённости
- Новые реплики: `.wav` PCM, пик −6 dB, без тишины по краям, имя файла по-английски.
- При изменении набора реплик обновлять таблицы в `README.md`.
- При любом изменении поднимать `version` в `.claude-plugin/plugin.json`, иначе обновление не дойдёт до тех, кто уже установил плагин.
