#!/usr/bin/env bash
# tests/turbo-test-dusk.sh: runs one test file, given as the last argument.
set -uo pipefail

# start NAME URL COMMAND...: runs COMMAND unless URL answers, then waits until it does.
start() {
  local name=$1 url=$2
  shift 2
  curl --silent --output /dev/null "$url" && return 0
  setsid "$@" >>"/tmp/$name.log" 2>&1 </dev/null &
  if ! timeout 60 bash -c "until curl --silent --output /dev/null $url; do sleep 1; done"; then
    echo "$name didn't start:"
    tail -n 50 "/tmp/$name.log"
    exit 1
  fi
}

start chromedriver http://127.0.0.1:9515/status chromedriver --port=9515
start server http://127.0.0.1:8000 php artisan serve --host 127.0.0.1 --port 8000 --no-reload

exec php artisan dusk "$@"
