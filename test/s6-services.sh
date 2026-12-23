#!/bin/sh
set -eu

active=$(s6-rc -a list)
printf '%s\n' "$active" | grep -qx config

case "$1" in
  web)
    expected="nginx php-fpm"
    absent="cron"
    # Disposable CI container only. Check that tiny PHP writes arrive apart.
    probe="/opt/flarum/public/check-$$.php"
    trap 'rm -f "$probe"' EXIT
    cat >"$probe" <<'PHP'
<?php
header('Content-Type: application/x-ndjson');
header('X-Accel-Buffering: no');
echo "1\n";
flush();
usleep(1000000);
echo "2\n";
flush();
PHP
    chmod 644 "$probe"
    curl -fsSN --max-time 10 -D /tmp/stream.headers "http://127.0.0.1:8000/${probe##*/}" |
      php -r '
        if (trim((string) fgets(STDIN)) !== "1") exit(1);
        $start = microtime(true);
        if (trim((string) fgets(STDIN)) !== "2" || microtime(true) - $start < 0.3) exit(1);
      '
    grep -iq '^X-Accel-Buffering: no' /tmp/stream.headers
    rm -f "$probe" /tmp/stream.headers
    trap - EXIT
    curl -fsS -o /dev/null http://127.0.0.1:8000
    ;;
  cron)
    expected="cron"
    absent="nginx php-fpm"
    ;;
  *)
    exit 1
    ;;
esac

for service in $expected; do
  printf '%s\n' "$active" | grep -qx "$service"
  test "$(s6-svstat -o up,wantedup "/run/service/$service")" = "true true"
done

for service in $absent; do
  if printf '%s\n' "$active" | grep -qx "$service"; then
    echo "Unexpected active service: $service" >&2
    exit 1
  fi
done
