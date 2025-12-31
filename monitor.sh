#!/bin/sh

ADB="/opt/homebrew/bin/adb"
NOTIFY="/opt/homebrew/bin/terminal-notifier"

PREV_STATE=""
FAIL_COUNT=0
MAX_FAILS=5
SLEEP_SECS=10

notify() {
  "$NOTIFY" -title "Pixel Hotspot Monitor" -message "$1"
}

while :; do
  if "$ADB" get-state >/dev/null 2>&1; then
    FAIL_COUNT=0
  else
    FAIL_COUNT=$((FAIL_COUNT + 1))
  fi

  if [ "$FAIL_COUNT" -ge "$MAX_FAILS" ]; then
    notify "ADB connection lost. Monitoring stopped."
    exit 1
  fi

  STATE=$(
    "$ADB" shell dumpsys telephony.registry 2>/dev/null |
    grep -i "mPhysicalChannelConfigs"
  )
  if [ -z "$STATE" ]; then
    FAIL_COUNT=$((FAIL_COUNT + 1))
    sleep "$SLEEP_SECS"
    continue
  fi

  CURRENT="UNKNOWN"
  if echo "$STATE" | grep -qi "mNetworkType=NR"; then
    CURRENT="5G"
  elif echo "$STATE" | grep -qi "mNetworkType=LTE"; then
    CURRENT="LTE"
  fi

  NOW=$(date +%s)
  echo "$NOW $CURRENT"

  if [ "$PREV_STATE" = "5G" ] && [ "$CURRENT" != "5G" ]; then
    notify "Pixel hotspot dropped from 5G"
  fi

  PREV_STATE="$CURRENT"
  sleep "$SLEEP_SECS"
done
