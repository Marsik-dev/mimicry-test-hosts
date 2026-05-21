#!/usr/bin/env bash
#
# Добавить публичный SSH-ключ в authorized_keys всех тестовых хостов.
#
# Usage:
#   ./add-key.sh "ssh-ed25519 AAAA... user@host"
#   ./add-key.sh < ~/.ssh/id_ed25519.pub
#   TARGETS=mimicry-test-alpha,mimicry-test-bravo ./add-key.sh "ssh-..."
#
set -euo pipefail

DEFAULT_TARGETS="mimicry-test-alpha mimicry-test-bravo mimicry-test-charlie"
TARGETS="${TARGETS:-$DEFAULT_TARGETS}"
TARGETS="${TARGETS//,/ }"

KEY="${1:-}"
if [ -z "$KEY" ] && [ ! -t 0 ]; then
    KEY="$(cat -)"
fi
KEY="$(echo -n "$KEY" | tr -d '\r\n')"

if [ -z "$KEY" ]; then
    echo "Usage: $0 'ssh-ed25519 AAAA... user@host'" >&2
    echo "       $0 < pubkey.pub" >&2
    exit 1
fi

case "$KEY" in
    "ssh-rsa "*|"ssh-ed25519 "*|"ssh-ecdsa "*|"ecdsa-"*|"sk-"*) ;;
    *) echo "Это не похоже на SSH публичный ключ: '$KEY'" >&2; exit 2 ;;
esac

for host in $TARGETS; do
    if ! docker inspect "$host" >/dev/null 2>&1; then
        echo "✗ $host: контейнер не найден (запустите docker compose up -d)" >&2
        continue
    fi

    user="$(docker exec "$host" sh -c 'echo $USER_NAME')"
    home="/config"

    docker exec "$host" sh -c "
        mkdir -p $home/.ssh &&
        touch $home/.ssh/authorized_keys &&
        grep -qxF '$KEY' $home/.ssh/authorized_keys || echo '$KEY' >> $home/.ssh/authorized_keys &&
        chmod 700 $home/.ssh &&
        chmod 600 $home/.ssh/authorized_keys &&
        chown -R \$USER_NAME:\$USER_NAME $home/.ssh
    " >/dev/null

    port="$(docker port "$host" 2222/tcp | head -1 | cut -d: -f2)"
    echo "✓ $host  →  ${user}@localhost:${port}"
done
