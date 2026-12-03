# Авто-генерация сообщений коммитов

Хук `prepare-commit-msg` сам придумывает название коммита по staged-изменениям.

## Как пользоваться

```bash
git add .
git commit          # сообщение уже заполнено — просто жмём Ctrl+O, Ctrl+X
```

Без открытия редактора (например, через алиас):

```bash
git ca              # git commit + автоматическое сообщение
git caa             # git commit -a + автоматическое сообщение
```

Если ты сам написал сообщение через `git commit -m "..."`, хук его **не трогает**.
Чтобы отключить генерацию для одного коммита:

```bash
NO_AUTO_COMMIT=1 git commit
```

## Как это работает

1. Хук берёт `git diff --cached` (список файлов + сам diff).
2. Отправляет его в `opencode run` (модель по умолчанию `opencode/big-pickle`, отдельный API-ключ не нужен — используется твоя настройка OpenCode).
3. Если модель недоступна, используется простой fallback по именам файлов.

## Настройки

```bash
git config commitmsg.lang en      # язык сообщений: ru (по умолчанию) или en
git config commitmsg.model opencode/big-pickle   # другая модель
```

Таймаут можно задать переменной `COMMIT_MSG_TIMEOUT` (секунды, по умолчанию 30),
модель — переменной `COMMIT_MODEL`.

## Подключение на другой машине / после клонирования

```bash
git config core.hooksPath .githooks
chmod +x .githooks/prepare-commit-msg
git config alias.ca '!GIT_EDITOR=true git commit'
git config alias.caa '!GIT_EDITOR=true git commit -a'
```
