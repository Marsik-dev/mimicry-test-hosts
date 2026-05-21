# mimicry-test-hosts

Локальная песочница из 3 OpenSSH-контейнеров для тестирования [mimicry-client](https://github.com/Marsik-dev/mimicry-client) — биометрической SSH-аутентификации.

## Запуск

```bash
docker compose up -d
```

## Хосты

| Контейнер              | Порт | Пользователь | sudo |
|------------------------|------|--------------|------|
| `mimicry-test-alpha`   | 2222 | `alice`      | ✓    |
| `mimicry-test-bravo`   | 2223 | `bob`        | ✓    |
| `mimicry-test-charlie` | 2224 | `charlie`    | ✓    |

Аутентификация — только по публичному SSH-ключу.

## Добавление ключа

Скрипт `./add-key.sh` принимает публичный ключ и кладёт его в `~/.ssh/authorized_keys` каждого контейнера.

```bash
# Из файла
./add-key.sh "$(cat ~/.ssh/id_ed25519.pub)"

# Через stdin
./add-key.sh < ~/.ssh/id_ed25519.pub

# Только на конкретные хосты
TARGETS=mimicry-test-alpha,mimicry-test-bravo ./add-key.sh "ssh-ed25519 AAAA..."
```

Скрипт безопасен к повторному запуску — дубликаты не добавляются.

## Проверка

```bash
ssh -i ~/.ssh/id_ed25519 -p 2222 alice@localhost
ssh -i ~/.ssh/id_ed25519 -p 2223 bob@localhost
ssh -i ~/.ssh/id_ed25519 -p 2224 charlie@localhost
```

## Остановка

```bash
docker compose down            # сохраняет authorized_keys
docker compose down --volumes  # удаляет всё
```

## Зачем

Тестировать `mimicry-ssh` — биометрическую SSH-аутентификацию через НПБК (ГОСТ Р 52633.5-2011) — нужно куда-то подключаться. Эти контейнеры — изолированная безопасная цель: можно генерировать произвольные ключи, ломать конфиги, всё локально.
