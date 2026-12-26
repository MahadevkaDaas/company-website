#!/bin/bash
set -e

mkdir -p /opt/company
nohup java -jar /opt/company/app.jar --server.port=80 >/opt/company/app.log 2>&1 &
echo $! >/opt/company/app.pid
