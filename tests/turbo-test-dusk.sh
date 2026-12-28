#!/usr/bin/env bash
# Runs one Dusk test file on a Turbo Test machine (see .turbo_test.toml).
# Starts ChromeDriver and the app server unless they are already running.
set -uo pipefail

start() {
  local name=$1 url=$2
  shift 2
  curl --silent --output /dev/null "$url" && return 0
  nohup "$@" >> "storage/logs/$name.log" 2>&1 < /dev/null &
  if ! timeout 30 bash -c "until curl --silent --output /dev/null $url; do sleep 1; done"; then
    echo "$name did not start:"
    tail -n 50 "storage/logs/$name.log"
    exit 1
  fi
}

start chromedriver http://localhost:9515/status chromedriver --port=9515
start serve http://127.0.0.1:8000 php artisan serve --host 127.0.0.1 --port 8000 --no-reload

php artisan dusk "$@"
rc=$?

if [ "$rc" -ne 0 ]; then
  echo "--- diagnostics"
  pgrep -af 'chromedriver|artisan serve' || echo "no chromedriver or server process"
  tail -n 20 storage/logs/chromedriver.log storage/logs/serve.log 2>/dev/null
fi
exit "$rc"
