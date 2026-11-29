#!/bin/sh
mkdir -p "$TS_CONF_PATH" "$TS_TORR_DIR"
ln -sf "$TS_TORR_DIR" /torrents
rm -f "$TS_TORR_DIR/torrents"

GH="https://raw.githubusercontent.com/tarmets/tortor/main"

download() { [ -e "$2" ] || wget -q --no-check-certificate --user-agent="$USER_AGENT" -O "$2" "$1"; }
download "$GH/ts.ini" "$TS_CONF_PATH/ts.ini"
download "$GH/accs.db" "$TS_CONF_PATH/accs.db"
download "$GH/config.db" "$TS_CONF_PATH/config.db"

[ -e "$TS_CONF_PATH/ts.ini" ] && sed -i 's/\r//' "$TS_CONF_PATH/ts.ini" && . "$TS_CONF_PATH/ts.ini"
mkdir -p "$TS_CONF_PATH" "$TS_TORR_DIR"

rm -f /TS/cron.env

$LINUX_UPDATE 2>/dev/null && apt-get update && apt-get upgrade -y && apt-get clean

if [ "$TS_UPDATE" = "true" ]; then
    for name in TS_PORT TS_CONF_PATH TS_TORR_DIR TS_OPTIONS BIP_URL USER_AGENT FFBINARIES; do
        eval "value=\${$name-}"
        printf '%s=%s\n' "$name" "$(jq -nr --arg value "$value" '$value | @sh')"
    done >/TS/cron.env
    /update_TS.sh --startup || echo "TorrServer update failed; starting the installed version."
fi

/TS/TorrServer --path="$TS_CONF_PATH/" --torrentsdir="$TS_TORR_DIR" --port="$TS_PORT" $TS_OPTIONS &
sleep 5

if ! pgrep TorrServer >/dev/null 2>&1; then
    /TS/TorrServer --path="$TS_CONF_PATH/" --torrentsdir="$TS_TORR_DIR" --port="$TS_PORT" &
    sleep 3
    if ! pgrep TorrServer >/dev/null 2>&1 && [ -e "$TS_CONF_PATH/backup/TorrServer" ]; then
        cp -f "$TS_CONF_PATH/backup/TorrServer" /TS/TorrServer
        chmod +x /TS/TorrServer
        /TS/TorrServer --path="$TS_CONF_PATH/" --torrentsdir="$TS_TORR_DIR" --port="$TS_PORT" &
        sleep 5
        pgrep TorrServer >/dev/null 2>&1 || echo "Fatal!"
    fi
fi

if [ "$TS_UPDATE" = "true" ]; then
    cron_task="${cron_task:-20 4 * * *}"
    echo "$cron_task /update_TS.sh >>/var/log/cron.log 2>&1" | crontab -
    cron
fi

tail -f /dev/null
