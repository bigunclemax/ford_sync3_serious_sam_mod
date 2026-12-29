import QtQuick 2.6

import Hmi.Ford.Controls 1.0
import Hmi.Ford.Popups 1.0

import HmiGui 1.0
import HmiGuiFramework.Controls 1.0
import HmiGuiFramework.Styles 1.0

Rectangle {
    id: root
    width: 800
    height: 480

    color: "black"
    anchors.fill: parent

    property string installDir: "/fs/images/fmods_apps_data/serioussam-tfe"
    property string runScript: installDir + "/run_serioussam.sh"

    Component.onCompleted: launch()

    function executeCommand(command, onDone) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE && onDone) {
                onDone();
            }
        };
        xhr.open("PUT", "file:///fs/tmpfs/commands");
        xhr.send(command);
    }

    function launch() {
        executeCommand(runScript);
        autoCloseTimer.start();
    }

    Timer {
        id: autoCloseTimer
        interval: 5000
        repeat: false
        running: false
        onTriggered: back()
    }

    Text {
        anchors.centerIn: parent
        color: "white"
        font.pixelSize: 24
        text: "Launching Serious Sam TFE..."
    }
}
