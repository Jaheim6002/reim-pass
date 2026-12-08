pragma Singleton
import QtQuick

QtObject {
    // Background
    property color defBackground: '#1e0c11';
    property color defHoveredBackground: '#2a1118';
    property color defSelectedBackground: '#38141f';
    property color buttonBackground: '#351118';
    property color panelBackground: '#4b101d';
    property color panel2Background: '#340c14';
    property color panelHoveredBackground: '#5d1323';
    property color panelSelectedBackground: '#80192f';
    // Text
    property color lightText: "#fdc9d4";
    property color selectedText: '#f8a6b8';
    property color grayText: "#a53048";
    property color headerText: "#e2214a";
    // Borders
    property color containerBorder: "#882036";
    property color selectedBorder: "#e2214a";

    function setTheme (t) {
        switch (t) {
            case 1:
                defBackground = '#161119';
                defHoveredBackground = '#1f1824';
                defSelectedBackground = '#281d2f';
                buttonBackground = '#271a2c';
                panelBackground = '#331f3c';
                panel2Background = '#24162a';
                panelHoveredBackground = '#3f264a';
                panelSelectedBackground = '#573465';

                lightText = '#e8d7ef';
                selectedText = '#d7bbe3';
                grayText = '#764e87';
                headerText = "#9453b0";

                containerBorder = '#5e3b6d';
                selectedBorder = '#9453b0';

                break;

            default:
                defBackground = '#1e0c11';
                defHoveredBackground = '#2a1118';
                defSelectedBackground = '#38141f';
                buttonBackground = '#351118';
                panelBackground = '#4b101d';
                panel2Background = '#340c14';
                panelHoveredBackground = '#5d1323';
                panelSelectedBackground = '#80192f';

                lightText = "#fdc9d4";
                selectedText = '#f8a6b8';
                grayText = "#a53048";
                headerText = "#e2214a";

                containerBorder = "#882036";
                selectedBorder = "#e2214a";

                break;
        }
    }
}