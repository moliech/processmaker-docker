#!/bin/bash
cron
service supervisor start
exec apache2ctl -D FOREGROUND
