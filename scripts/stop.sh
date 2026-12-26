#!/bin/bash
set -e

if [ -f /opt/company/app.pid ]; then
  PID=$(cat /opt/company/app.pid)
  if kill -0 "$PID" 2>/dev/null; then
    kill "$PID"
    for _ in {1..20}; do
      kill -0 "$PID" 2>/dev/null || break
      sleep 1
    done
    kill -0 "$PID" 2>/dev/null && kill -9 "$PID"
  fi
  rm -f /opt/company/app.pid
fi

exit 0
