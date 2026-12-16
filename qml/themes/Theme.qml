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
                defBackground = '#101010';
                defHoveredBackground = '#161616';
                defSelectedBackground = '#1d1d1d';
                buttonBackground = '#1a1a1a';
                panelBackground = '#222222';
                panel2Background = '#181818';
                panelHoveredBackground = '#2a2a2a';
                panelSelectedBackground = '#393939';

                lightText = "#fdc9d4";
                selectedText = '#f8a6b8';
                grayText = "#a53048";
                headerText = "#e2214a";

                containerBorder = "#882036";
                selectedBorder = "#e2214a";

                break;

            case 2:
                defBackground = '#f4e0e5';
                defHoveredBackground = '#f0d3db';
                defSelectedBackground = '#eec4d1';
                buttonBackground = '#f1c7cf';
                panelBackground = '#f4afbe';
                panel2Background = '#f6c8d1';
                panelHoveredBackground = '#f29caf';
                panelSelectedBackground = '#ee7790';

                lightText = "#38000c";
                selectedText = '#5d0317';
                grayText = "#a53048";
                headerText = "#e2214a";

                containerBorder = "#882036";
                selectedBorder = "#e2214a";

                break;

            case 3:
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


            case 4:
                defBackground = '#111218';
                defHoveredBackground = '#181a23';
                defSelectedBackground = '#1d1f2d';
                buttonBackground = '#1a1b2a';
                panelBackground = '#20213a';
                panel2Background = '#161728';
                panelHoveredBackground = '#272847';
                panelSelectedBackground = '#353661';

                lightText = '#d4d5e9';
                selectedText = '#b9bbdd';
                grayText = '#4f5182';
                headerText = "#5559a9";

                containerBorder = '#3c3e69';
                selectedBorder = '#5559a9';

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