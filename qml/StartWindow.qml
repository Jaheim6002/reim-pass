import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import ReimPass

ApplicationWindow {
    id: startWindow;
    width: 600; height: 480;
    visible: true;
    color: Theme.defBackground;
    title: {
        if (!bridge.registered) {
            qsTr("Reim Pass — Sign Up");
        } else {
            qsTr("Reim Pass — Log in");
        }
    }
    
    LogInQml {
        id: bridge;
    }

    Settings {
        id: settingsBridge;
    }

    Component.onCompleted: {
        let currentTheme;
         switch (settingsBridge.theme) {
            case "black-pass":
                currentTheme = 1;
                break;
            case "white-pass":
                currentTheme = 2;
                break;
            case "violet":
                currentTheme = 3;
                break;
            case "navy":
                currentTheme = 4;
                break;
            default:
                currentTheme = 0;
                break;
        }
        Theme.setTheme(currentTheme);
    }

    Component {
        id: managerComponent;
        ManagerWindow { }
    }

    function openManager() {
        var w = managerComponent.createObject(null);
        w.show();
        startWindow.hide();
    }

    Text {
        id: titleText;
        text: "Reim Pass";
        font.family: "DejaVu Math TeX Gyre"
        y: 40;
        anchors.horizontalCenter: parent.horizontalCenter;
        anchors.horizontalCenterOffset: 30;
        font.pointSize: 42; font.bold: true;
        color: Theme.headerText;

        Image {
            width: 48; height: 110; 
            x: -60; y: -20;

            source: Icons.logo;
            sourceSize.width: width; sourceSize.height: height;

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                colorizationColor: Theme.headerText;
            }
        }

        Text {
            id: subtitleText;
            text: "FOSS Password Manager";
            font.family: "DejaVu Math TeX Gyre"
            y: 60;
            anchors.horizontalCenter: parent.horizontalCenter;
            font.pointSize: 16;
            color: Theme.lightText;
        }
    }

    TextField {
        id: firstPassphrase;
        width: 270; height: 44;
        x: (parent.width - width) / 2 - 20; y: 150;
        placeholderText: qsTr("Enter Passphrase");
        
        color: Theme.lightText;
        leftPadding: 12;
        selectByMouse: true;

        echoMode: if (firstEcho.selected) {
            TextInput.Normal;
        } else {
            TextInput.Password;
        }
        passwordCharacter: "•";

        background: Rectangle {
            radius: 8;
            width: parent.width + 30;
            color: Theme.buttonBackground;
            border.width: 0.5; border.color: firstPassphrase.activeFocus ?  Theme.selectedBorder : Theme.containerBorder;
        }

        Keys.onReturnPressed: {
            if (secondPassphrase.visible) {
                firstPassphrase.activeFocus = false;
                secondPassphrase.activeFocus = true;
            } else {
                logInButton.clicked();
            }
        }

        EchoButton {
            id: firstEcho;
            width: 18; height: width;
            x: parent.width;
            anchors.verticalCenter: parent.verticalCenter;
        }
    }

    TextField {
        id: secondPassphrase;
        width: 270; height: 44;
        x: (parent.width - width) / 2 - 20; y: 200;
        placeholderText: qsTr("Enter it once again");
        
        color: Theme.lightText;
        leftPadding: 12;
        selectByMouse: true;
        visible: !bridge.registered;

        echoMode: if (secondEcho.selected) {
            TextInput.Normal;
        } else {
            TextInput.Password;
        }
        passwordCharacter: "•";

        Keys.onReturnPressed: {
            logInButton.clicked();
        }

        background: Rectangle {
            radius: 8;
            width: parent.width + 30;
            color: Theme.buttonBackground;
            border.width: 0.5; border.color: secondPassphrase.activeFocus ? Theme.selectedBorder : Theme.containerBorder;
        }

        EchoButton {
            id: secondEcho;
            width: 18; height: width;
            x: parent.width;
            anchors.verticalCenter: parent.verticalCenter;
        }
    }

    Button {
        id: logInButton;
        y: {
            if (!bridge.registered) {
                300;
            } else {
                225;
            }
        }
        anchors.horizontalCenter: parent.horizontalCenter;
        text: {
            if (!bridge.registered) {
                "Sign up";
            } else {
                "Log in";
            }
        }
        onClicked: {
            bridge.firstPassphrase = firstPassphrase.text;
            bridge.secondPassphrase = secondPassphrase.text;
            if (bridge.tryLogIn()) {
                startWindow.openManager();
            }
        }

        background: Rectangle {
            radius: 8;
            width: 64; height: 28;
            anchors.horizontalCenter: parent.horizontalCenter;
            anchors.verticalCenter: parent.verticalCenter;
            color: Theme.buttonBackground;
            border.width: 0.5; border.color: logInButton.pressed ? Theme.selectedBorder : Theme.containerBorder;
        }
    }

    Text {
        text: bridge.errorMessage;
        y: {
            if (!bridge.registered) {
                250;
            } else {
                200;
            }
        }
        anchors.horizontalCenter: parent.horizontalCenter;
        color: Theme.lightText;
    }

    footer: Rectangle {
        height: 24;
        color: Theme.panelBackground;

        Text {
            text: "Reim Pass FOSS Password Manager | Made by Jaheim6002 | v2.1.1 GUI";
            color: Theme.lightText;
            leftPadding: 4; y: 4;
            anchors.horizontalCenter: parent.horizontalCenter;
        }
    }
}
