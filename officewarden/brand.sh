#!/usr/bin/env bash
# OfficeWarden branding for the remote-access engine. It is applied at build time, so this file is the public
# record of every change we make to RustDesk, as its AGPL-3.0 licence asks. Run from the repository root.
set -euo pipefail
NAME="OfficeWardenConnect"            # internal name: service, folders, settings. No spaces (used unquoted in sc.exe lines).
TITLE="OfficeWarden"                  # what people read
SERVER="connect.officewarden.com"     # our own connection server; never RustDesk's public servers
KEY="${OW_CONNECT_KEY:-}"             # our server's public key (a repository variable)

cfg=libs/hbb_common/src/config.rs
sed -i "s/RwLock::new(\"RustDesk\".to_owned())/RwLock::new(\"$NAME\".to_owned())/" "$cfg"
sed -i "s/RwLock::new(\"com.carriez\".to_owned())/RwLock::new(\"com.officewarden\".to_owned())/" "$cfg"
sed -i "s/^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[.*\];/pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"$SERVER\"];/" "$cfg"
if [ -n "$KEY" ]; then sed -i "s|^pub const RS_PUB_KEY: &str = \".*\";|pub const RS_PUB_KEY: \&str = \"$KEY\";|" "$cfg"; fi
grep -q "\"$NAME\"" "$cfg" && grep -q "\"$SERVER\"" "$cfg" || { echo "branding did not apply to $cfg"; exit 1; }

# Live inside OfficeWarden's own folder. OfficeWarden's installer copies the files there and creates the service
# itself, so the engine adds no Apps entry, shortcuts or tray icon of its own.
win=src/platform/windows.rs
sed -i 's|format!("{}\\\\{}", pf, crate::get_app_name())|format!("{}\\\\OfficeWarden\\\\connect", pf)|' "$win"
grep -q 'OfficeWarden\\\\connect' "$win" || { echo "install path did not apply to $win"; exit 1; }

rc=flutter/windows/runner/Runner.rc
sed -i "s/\"RustDesk Remote Desktop\"/\"$TITLE remote access\"/" "$rc"
sed -i "s/VALUE \"ProductName\", \"RustDesk\"/VALUE \"ProductName\", \"$TITLE\"/" "$rc"
sed -i "s/VALUE \"CompanyName\", \"[^\"]*\"/VALUE \"CompanyName\", \"$TITLE\"/" "$rc"

cp officewarden/icon.ico flutter/windows/runner/resources/app_icon.ico
cp officewarden/icon.ico res/icon.ico
cp officewarden/icon.ico res/tray-icon.ico
cp officewarden/icon.png flutter/assets/icon.png
cp officewarden/icon.png flutter/assets/logo.png
echo "branded as $NAME ($TITLE), server $SERVER"
