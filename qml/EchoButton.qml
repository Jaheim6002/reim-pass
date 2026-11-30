import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import ReimPass

// A custom button for the sidebar

Image {
    id: root;

    source: if (selected) {
        Icons.eyeopen
    } else {
        Icons.eyeclosed
    }
    sourceSize.width: width; sourceSize.height: height;

    property bool selected: false;

    layer.enabled: true;
    layer.effect: MultiEffect {
        colorization: 1.0;
        brightness: 1.0;
        colorizationColor: Theme.lightText;
    }

    MouseArea {
        id: mouseArea;

        anchors.fill: parent;
        hoverEnabled: true;

        onClicked: root.selected = !root.selected;
    }
}
