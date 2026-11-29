#!/bin/sh
[ "$1" = "--startup" ] || sleep $(( $(date +%s) % 40 ))
[ -e /TS/cron.env ] && set -a && . /TS/cron.env && set +a

ARCH_SED() { dpkg --print-architecture | sed 's/^amd64$/linux-64/; s/^arm64$/linux-arm64/; s/^armhf$/linux-armhf/'; }
ARCH_SED2() { dpkg --print-architecture | sed 's/^armhf$/arm7/; s/^i386$/386/'; }

mkdir -p /TS/updates || exit 1
updates_dir=$(mktemp -d /TS/updates/update.XXXXXX) || exit 1
trap 'rm -rf "$updates_dir"' EXIT
restart=false

echo "$(date): ffprobe update..."
ffprobe_url=$(curl -fsSL --connect-timeout 10 --max-time 60 "$FFBINARIES" | \
  jq -er --arg arch "$(ARCH_SED)" '.bin[$arch].ffprobe') || ffprobe_url=
if [ -n "$ffprobe_url" ] && \
   wget --user-agent="$USER_AGENT" -qO "$updates_dir/ffprobe.zip" --timeout=30 --tries=3 "$ffprobe_url" && \
   unzip -o "$updates_dir/ffprobe.zip" ffprobe -d "$updates_dir" >/dev/null && \
   chmod +x "$updates_dir/ffprobe" && mv -f "$updates_dir/ffprobe" /usr/local/bin/ffprobe; then
    echo "ffprobe updated."
else
    echo "Warning: ffprobe update failed; keeping the installed version." >&2
fi

if [ -n "$BIP_URL" ]; then
    echo "$(date): IP blacklist update..."
    cd "$updates_dir" || exit 1
    EXT=$(basename "$(wget --spider --user-agent="$USER_AGENT" "$BIP_URL" -O - 2>&1 | grep -oE 'https?://[^" ]+' | head -1)" | grep -oE '[^.]+$')
    wget --user-agent="$USER_AGENT" -qO "bip_raw.$EXT" "$BIP_URL"
    (file -b --mime-type "bip_raw.$EXT" | grep -q text/plain && cat "bip_raw.$EXT" || gunzip -c "bip_raw.$EXT" 2>/dev/null) | \
      sed '/^#/d; s/[[:blank:]]//g' | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}(-[0-9]{1,3}(\.[0-9]{1,3}){3})?' | \
      sed -r 's/\b0+([0-9])/\1/g' | grep -vE '^(0|22[4-9]|2[3-5]|192\.168)' | sort -t. -k1,1n -k2,2n -k3,3n -k4,4n -u > bip.txt
    rm -f "bip_raw.$EXT"
    if [ $(wc -l <bip.txt) -gt 0 ]; then
      cp -f bip.txt "$TS_CONF_PATH/bip.txt" && chmod a+r "$TS_CONF_PATH/bip.txt"
      restart=true
    fi
fi

echo "$(date): TorrServer update..."

# Always use GitHub Releases API for updates (always up-to-date)
GITHUB_API="https://api.github.com/repos/YouROK/TorrServer/releases/latest"
ARCH_NAME="TorrServer-linux-$(ARCH_SED2)"

echo "Checking GitHub Releases for updates..."
TS_DOWNLOAD_URL=$(curl -fsSL --connect-timeout 10 --max-time 60 "$GITHUB_API" | \
  jq -er --arg name "$ARCH_NAME" '.assets[] | select(.name == $name) | .browser_download_url') || TS_DOWNLOAD_URL=

if [ -z "$TS_DOWNLOAD_URL" ]; then
  echo "Error: Could not determine download URL from GitHub." >&2
  update_failed=true
elif ! wget --user-agent="$USER_AGENT" -qO "$updates_dir/TorrServer" --timeout=30 --tries=3 "$TS_DOWNLOAD_URL" || \
     ! chmod +x "$updates_dir/TorrServer" || \
     ! VER=$("$updates_dir/TorrServer" --version 2>/dev/null) || [ -z "$VER" ]; then
  echo "Error: Could not download or run the new TorrServer; keeping the installed version." >&2
  update_failed=true
else
  echo "Downloading: $TS_DOWNLOAD_URL"
  CUR=$(/TS/TorrServer --version 2>/dev/null)
  if [ "$VER" != "$CUR" ]; then
    echo "Update to $VER..."
    if mkdir -p "$TS_CONF_PATH/backup" && cp -f /TS/TorrServer "$TS_CONF_PATH/backup/TorrServer" && \
       mv -f "$updates_dir/TorrServer" /TS/TorrServer; then
      restart=true
    else
      echo "Error: Could not install TorrServer update." >&2
      update_failed=true
    fi
  else
    echo "TorrServer is up to date ($CUR)"
  fi
fi

if [ "$restart" = true ] && pgrep -x TorrServer >/dev/null; then
  pkill -x TorrServer || exit 1
  retries=0
  while pgrep -x TorrServer >/dev/null; do
    retries=$((retries + 1))
    if [ "$retries" -ge 15 ]; then
      echo "Error: TorrServer did not stop; not starting another process." >&2
      exit 1
    fi
    sleep 1
  done
  cd "$TS_TORR_DIR" || exit 1
  /TS/TorrServer --path="$TS_CONF_PATH/" --torrentsdir="$TS_TORR_DIR" --port="$TS_PORT" $TS_OPTIONS &
fi

[ "${update_failed:-false}" = false ]
