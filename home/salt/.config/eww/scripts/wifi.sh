#!/bin/sh
nmcli radio wifi | grep -q enabled || { echo off; exit; }

nmcli -t -f NAME,TYPE connection show --active |
  awk -F: '$2 == "802-11-wireless" { print $1; found = 1 } END { if (!found) print "none" }'
