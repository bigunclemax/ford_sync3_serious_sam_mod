#!/bin/sh
###############################################################################
# Installation Script for Serious Sam Classic: The First Encounter
###############################################################################

APP_ID="com.bigunclemax.serioussam-tfe"
APP_AUTHOR="bigunclemax"
APP_NAME="Serious Sam TFE"
APP_FOLDER="serioussam-tfe"
APP_FILE="serioussam.qml"
APP_HIDETITLE="true"
APP_VERSION="1.0"
AUTHOR="bigunclemax"

###############################################################################
# Environment variables
###############################################################################

PATH=/fs/rwdata/dev:/fs/mp/usr/bin:/fs/mp/bin:$PATH
export PATH

APIM_APPS_PATH=/fs/mp/fordhmi/qml/hmicustomapps/apps
APIM_JSON_PATH=/fs/mp/fordhmi/qml/hmicustomapps/apps.json

SCRIPT_DIR="${0%/*}"
LOCAL_APP_PATH="$SCRIPT_DIR/app/"

DISPLAY=/fs/tmpfs/status
POPUP=/tmp/popup.txt

MODTOOLS="FMODS_TOOLS"
MIN_MODTOOLS_VERSION="3.5"
DEPENDENCY="CUSTOM_APPS_LOADER"

FILES_DIR="${SCRIPT_DIR}/files/"
ENGINE_ARCHIVE="${FILES_DIR}/engine/engine.tar.gz"
GAME_DATA_DIR="${FILES_DIR}/game_data/serioussam"
GAME_DATA_ALT="${FILES_DIR}/game_data/Serious Sam Classic The First Encounter"

FMODS_DATA_DIR=/fs/images/fmods_apps_data
INSTALLATION_DIR=${FMODS_DATA_DIR}/serioussam-tfe/

VERSION="${APP_VERSION}"
if grep -q "${APP_ID}" "${APIM_JSON_PATH}"; then
    PREV_VERSION=$(jq -r --arg APP_ID "$APP_ID" \
        '.apps[] | select(.appId==$APP_ID).appVersion' "${APIM_JSON_PATH}")
elif [ -f "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}/version.txt" ]; then
    PREV_VERSION=$(cat "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}/version.txt")
else
    PREV_VERSION=""
fi

###############################################################################
# Functions
###############################################################################

output() {
    echo "${1}" > $DISPLAY
    sleep "${2}" 2> /dev/null
}

progress() {
    echo "PROGRESS ${1}" > $DISPLAY
}

displayMessage() {
    echo "${1}" >> $POPUP
    utserviceutility popup $POPUP
    exit 0
}

installationTerminated() {
    while [ -e /fs/usb0 ]; do
        sleep 1
    done

    output "REBOOT" 3
    exit 0
}

# Copy one game-data directory, skipping user/runtime files that may be
# present if the user copied an already installed game folder.
copy_game_dir() {
    src="$1"
    dst="$2"
    top="$3"

    [ -d "$src" ] || return 0
    mkdir -p "$dst"

    for entry in "$src"/*; do
        [ -e "$entry" ] || continue
        name="${entry##*/}"

        case "$top/$name" in
            Controls/Controls[0-9].ctl|Controls/Controls[0-9].ctl.*) continue ;;
            Data/SeriousSam.gms) continue ;;
            Scripts/PersistentSymbols.ini|Scripts/PersistentSymbols.ini.*) continue ;;
            Scripts/autocheat.ini|Scripts/*.bak|Scripts/*.swp) continue ;;
        esac

        cp -R "$entry" "$dst/"
    done
}

###############################################################################
# Check if FMods Tools is installed
###############################################################################

if ! grep -q ${MODTOOLS} /fs/rwdata/dev/mods_tools.txt; then
    displayMessage "FMods Tools not found. Installation aborted."
else
    LINE=$(grep "$MODTOOLS" /fs/rwdata/dev/mods_tools.txt)
    MODS_TOOLS_VERSION=$(echo "$LINE" | awk -F'_' '{print $NF}')

    if ! awk 'BEGIN {exit !('"$MODS_TOOLS_VERSION"' >= '"$MIN_MODTOOLS_VERSION"') }'; then
        displayMessage "FMods Tools ${MIN_MODTOOLS_VERSION} or higher not found. Installation aborted."
    fi
fi

###############################################################################
# Launch Installer Utility
###############################################################################

sleep 1

instutility &
sleep 2

output "DEV ${APP_NAME} v${VERSION} - Developed by ${AUTHOR}" 2

###############################################################################
# Check if Custom Apps Loader is installed
###############################################################################

progress 5
output "Checking if Custom Apps Loader is installed..." 2

if ! grep -q "${DEPENDENCY}" /fs/mp/etc/installed_mods.txt; then
    output "ERROR Custom Apps Loader not installed. Please install it." 1
    installationTerminated
fi

###############################################################################
# Check package files
###############################################################################

if [ ! -f "${ENGINE_ARCHIVE}" ]; then
    output "ERROR Package is missing files/engine/engine.tar.gz" 3
    installationTerminated
fi

# Allow the user to drop either the contents of the game folder directly into
# game_data/serioussam, or the whole "Serious Sam Classic The First Encounter"
# folder next to / inside it.
if [ ! -f "${GAME_DATA_DIR}/1_00c.gro" ] && [ ! -f "${GAME_DATA_DIR}/SE1_10b.gro" ]; then
    if [ -f "${GAME_DATA_DIR}/Serious Sam Classic The First Encounter/1_00c.gro" ] || \
       [ -f "${GAME_DATA_DIR}/Serious Sam Classic The First Encounter/SE1_10b.gro" ]; then
        GAME_DATA_DIR="${GAME_DATA_DIR}/Serious Sam Classic The First Encounter"
    elif [ -f "${GAME_DATA_ALT}/1_00c.gro" ] || \
         [ -f "${GAME_DATA_ALT}/SE1_10b.gro" ]; then
        GAME_DATA_DIR="${GAME_DATA_ALT}"
    fi
fi

if [ ! -d "${GAME_DATA_DIR}" ] || \
   { [ ! -f "${GAME_DATA_DIR}/1_00c.gro" ] && [ ! -f "${GAME_DATA_DIR}/SE1_10b.gro" ]; }; then
    output "ERROR Serious Sam TFE game data not found. Copy your game files (1_00c.gro etc.) into SyncMyMod/files/game_data/serioussam/ and reinstall." 4
    installationTerminated
fi

if ! command -v tar >/dev/null 2>&1 || ! command -v gzip >/dev/null 2>&1; then
    output "ERROR tar/gzip not found on the device" 3
    installationTerminated
fi

if [ ! -f "${LOCAL_APP_PATH}/${APP_FILE}" ]; then
    output "ERROR Package is missing ${APP_FILE}" 3
    installationTerminated
fi

###############################################################################
# Remount FS as RW
###############################################################################

progress 7
output "Setting RW permissions to FS..." 1
remount_rw.sh
sleep 1

################################################################################
# Copying new files
################################################################################

output "Detecting previous ${APP_NAME} installation..." 1
progress 10
sleep 2

if [ -z "$(jq -r --arg appName "${APP_NAME}" \
        '.apps[] | select(.appName == $appName) | .appName' "$APIM_JSON_PATH")" ]; then
    progress 25
    output "Previous installation not detected. Adding JSON entry for Apps Launcher..." 2
    mkdir -p "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}"

    jq --arg appId "${APP_ID}" \
       --arg appName "${APP_NAME}" \
       --arg appAuthor "${APP_AUTHOR}" \
       --arg appFolder "${APP_FOLDER}" \
       --arg appFile "${APP_FILE}" \
       --arg appIcon "${APP_AUTHOR}/${APP_FOLDER}/Icon" \
       --arg appVersion "${APP_VERSION}" \
       --argjson appHideTitle "${APP_HIDETITLE}" \
       '.apps += [{"appId": $appId, "appName": $appName, "appFile": "\($appAuthor)/\($appFolder)/\($appFile)", "appIcon": $appIcon, "appVersion": $appVersion, "appHideTitle": $appHideTitle}]' \
       "$APIM_JSON_PATH" > /tmp/tmp.json
    mv /tmp/tmp.json "$APIM_JSON_PATH"
else
    progress 35
    output "Previous ${APP_NAME} version ${PREV_VERSION} detected. Updating to version ${APP_VERSION}..." 2

    jq --arg appName "${APP_NAME}" \
       --arg appVersion "${APP_VERSION}" \
       '(.apps[] | select(.appName == $appName) | .appVersion) = $appVersion' \
       "$APIM_JSON_PATH" > /tmp/tmp.json
    mv /tmp/tmp.json "$APIM_JSON_PATH"
    sleep 1
fi

progress 45
output "Installing ${APP_NAME} launcher files..." 1
mkdir -p "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}"
cp -R "${LOCAL_APP_PATH}"* "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}"
chmod +x "${APIM_APPS_PATH}/${APP_AUTHOR}/${APP_FOLDER}/uninstall.sh"
sleep 1

progress 55
output "Copying ${APP_NAME} game data..." 1
mkdir -p "${INSTALLATION_DIR}"

for f in "${GAME_DATA_DIR}"/*.gro; do
    [ -f "$f" ] || continue
    cp -f "$f" "${INSTALLATION_DIR}/"
done

for d in Levels Controls Data Demos Mods Scripts; do
    if [ -d "${GAME_DATA_DIR}/${d}" ]; then
        copy_game_dir "${GAME_DATA_DIR}/${d}" "${INSTALLATION_DIR}/${d}" "${d}"
    fi
done

mkdir -p "${INSTALLATION_DIR}/Players" "${INSTALLATION_DIR}/SaveGame" "${INSTALLATION_DIR}/Temp"

progress 70
output "Extracting ${APP_NAME} engine..." 1

if ! gzip -dc "${ENGINE_ARCHIVE}" | \
     tar -xf - -C "${INSTALLATION_DIR}"; then
    output "ERROR Failed to extract engine.tar.gz" 3
    installationTerminated
fi

for f in SeriousSam Bin/libSDL2-2.0.so.0 Bin/libs3input.so.1 Bin/libGL.so.1 run_serioussam.sh start_hid.sh; do
    if [ ! -f "${INSTALLATION_DIR}/${f}" ]; then
        output "ERROR Extraction failed: missing ${f}" 3
        installationTerminated
    fi
done

if [ -f "${LOCAL_APP_PATH}version.txt" ]; then
    cp -f "${LOCAL_APP_PATH}version.txt" "${INSTALLATION_DIR}/version.txt"
fi

progress 88
output "Configuring file permissions..." 1
chmod +x "${INSTALLATION_DIR}/SeriousSam"
chmod +x "${INSTALLATION_DIR}/run_serioussam.sh"
chmod +x "${INSTALLATION_DIR}/start_hid.sh"
sleep 1

###############################################################################
# Remount FS as RO
###############################################################################

progress 95
output "Setting RO permissions to FS..." 1
remount_ro.sh
sync
sync
sync

###############################################################################
# Display success and reboot
###############################################################################

progress 100
output "Installation completed. Please remove the USB stick to reboot." 1
installationTerminated
