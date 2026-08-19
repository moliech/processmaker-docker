#!/bin/bash
cron
exec apache2ctl -D FOREGROUND
