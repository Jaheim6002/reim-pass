pragma Singleton
import QtQuick

QtObject {
    // Background
    readonly property color defBackground: '#1e0c11';
    readonly property color defHoveredBackground: '#2a1118';
    readonly property color defSelectedBackground: '#38141f';
    readonly property color buttonBackground: '#351118';
    readonly property color panelBackground: '#4b101d';
    readonly property color panel2Background: '#340c14';
    readonly property color panelHoveredBackground: '#5d1323';
    readonly property color panelSelectedBackground: '#80192f';
    // Text
    readonly property color lightText: "#fdc9d4";
    readonly property color selectedText: '#f8a6b8';
    readonly property color grayText: "#a53048";
    readonly property color headerText: "#e2214a";
    // Borders
    readonly property color containerBorder: "#882036";
    readonly property color selectedBorder: "#e2214a";
}