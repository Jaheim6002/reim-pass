import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import ReimPass

ApplicationWindow {
    id: root;
    width: 1280; height: 720;
    minimumWidth: 900; minimumHeight: 600;
    visible: true;
    color: Theme.defBackground;
    title: qsTr("Reim Pass — Manager");
    onClosing: {
        syncBox.visible = true;
        sync.Quit();
        Qt.quit();
    }

    property string currentPage: "passwords";

    BrowseData {
        id: bridge;
    }

    Synchronising {
        id: sync;
    }

    Settings {
        id: settingsBridge;
    }

    Component.onCompleted: {
        bridge.SelectList();
        Theme.setTheme(themeBox.currentIndex);
    }

    // Sidebar
    Rectangle {
        id: sidebarBackground;
        
        visible: true;
        width: 350; height: root.height;
        z: 3;

        color: Theme.panelBackground;

        Image {
            id: reimPassLogo;

            width: 24; height: 55; 
            x: 12; y: 12;

            source: Icons.logo;
            sourceSize.width: width; sourceSize.height: height;

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                colorizationColor: Theme.headerText;
            }
        }

        Text {
            id: titleText;
            x: 42; y: 22;

            font.family: "DejaVu Math TeX Gyre"
            font.pointSize: 24; font.bold: true;

            text: "Reim Pass";
            color: Theme.lightText;
        }

        Column {
            topPadding: 80;
            anchors.fill: parent;

            spacing: 2;

            SidebarButton {
                id: passwordsButton;

                selected: root.currentPage === "passwords";
                onClicked: {
                    root.currentPage = "passwords";
                    settingsList.currentIndex = -1;
                }

                Image {
                    id: keyicon

                    width: 32; height: width;
                    x: 12;

                    anchors.verticalCenter: parent.verticalCenter;
                    sourceSize.width: width; sourceSize.height: height;

                    source: Icons.key;

                    layer.enabled: true;
                    layer.effect: MultiEffect {
                        colorization: 1.0;
                        brightness: 1.0;
                        colorizationColor: Theme.lightText;
                    }
                }

                Text {
                    anchors.fill: parent;
                    anchors.leftMargin: 12 + keyicon.x + keyicon.width;
                    verticalAlignment: Text.AlignVCenter;

                    text: "Passwords";
                    font.pointSize: 16;
                    color: Theme.lightText;
                }
            }
            SidebarButton {
                id: settingsButton;

                selected: root.currentPage === "settings";
                onClicked: {
                    root.currentPage = "settings";
                    listedDataList.currentIndex = -1;
                    siteField.visible = false;
                    loginField.visible = false;
                    passwordField.visible = false;
                    addButton.visible = false;
                    editButton.visible = false;
                    deleteWarning.visible = false;
                    deleteButton.visible = false;
                }

                Image {
                    id: cogicon

                    width: 32; height: width;
                    x: 12;

                    anchors.verticalCenter: parent.verticalCenter;
                    sourceSize.width: width; sourceSize.height: height;

                    source: Icons.cog;

                    layer.enabled: true;
                    layer.effect: MultiEffect {
                        colorization: 1.0;
                        brightness: 1.0;
                        colorizationColor: Theme.lightText;
                    }
                }

                Text {
                    anchors.fill: parent;
                    anchors.leftMargin: 12 + cogicon.x + cogicon.width;
                    verticalAlignment: Text.AlignVCenter;

                    text: "Settings";
                    font.pointSize: 16;
                    color: Theme.lightText;
                }
            }

            SidebarButton {
                id: syncButton;

                selected: syncBox.visible;
                onClicked: {
                    syncBox.visible = true;
                    sync.Replicate();
                    bridge.SelectList();
                    listedDataList.currentIndex = -1;
                    syncBox.visible = false;
                }

                visible: sync.enabled;

                Image {
                    id: cloudicon

                    width: 32; height: width;
                    x: 12;

                    anchors.verticalCenter: parent.verticalCenter;
                    sourceSize.width: width; sourceSize.height: height;

                    source: Icons.cloud;

                    layer.enabled: true;
                    layer.effect: MultiEffect {
                        colorization: 1.0;
                        brightness: 1.0;
                        colorizationColor: Theme.lightText;
                    }
                }

                Text {
                    anchors.fill: parent;
                    anchors.leftMargin: 12 + cloudicon.x + cloudicon.width;
                    verticalAlignment: Text.AlignVCenter;

                    text: "Synchronise";
                    font.pointSize: 16;
                    color: Theme.lightText;
                }
            }
        }
    }

    Rectangle {
        id: footer;

        width: root.width - sidebarBackground.width; height: 24;
        x: sidebarBackground.width; y: root.height - height; z: 2;

        color: Theme.panel2Background;

        Text {
            id: footerText;

            anchors.fill: parent;
            anchors.rightMargin: 4;
            horizontalAlignment: Text.AlignRight;
            verticalAlignment: Text.AlignVCenter;

            text: "Reim Pass FOSS Password Manager | Made by Jaheim6002 | v2.1.1 GUI";
            color: Theme.grayText;
        }
    }

    //
    // Content
    //

    // Searcher
    Rectangle {
        id: searcher;

        width: root.width - sidebarBackground.width; height:80;
        x: sidebarBackground.width; z: 2;

        color: Theme.panel2Background;

        TextField {
            id: searchField;

            width: parent.width - (parent.height - height); height: 44;
            x: (parent.height - height) / 2; y: (parent.height - height) / 2;
            placeholderText: qsTr("Search...");
            color: Theme.lightText;
            leftPadding: 12;
            selectByMouse: true;
            visible: true;

            Keys.onReturnPressed: {
                bridge.filter = text;
                bridge.SelectList();
            }

            background: Rectangle {
                radius: 8;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: searchField.activeFocus ? Theme.selectedBorder : Theme.containerBorder;
            }
        }
    }

    // Selected Data
    Rectangle {
        id: selectedData;

        width: root.width / 2.25; height: root.height;
        x: root.width - width + 1; z: 1;

        color: Theme.defBackground;
        border.width: 0.5; border.color: Theme.containerBorder;

        // Toolbar
        Rectangle {
            id: toolbar;

            visible: if (addButton.visible == true || deleteButton.visible == true || editButton.visible == true || root.currentPage != "passwords") {
                false;
            } else {
                true;
            }

            width: parent.width; height: 20;
            y: searcher.height;

            color: Theme.panel2Background;

            Row {
                width: parent.width;
                spacing: 2;

                ToolbarButton {
                    id: addData;

                    onClicked: {
                        listedDataList.currentIndex = -1;
                        siteField.visible = true; loginField.visible = true; passwordField.visible = true;
                        addButton.visible = true;
                    }

                    Image {
                        id: addicon

                        width: parent.width - 5; height: width;

                        anchors.verticalCenter: parent.verticalCenter;
                        anchors.horizontalCenter: parent.horizontalCenter;
                        sourceSize.width: width; sourceSize.height: height;

                        source: Icons.add;

                        layer.enabled: true;
                        layer.effect: MultiEffect {
                            colorization: 1.0;
                            brightness: 1.0;
                            colorizationColor: Theme.lightText;
                        }
                    }
                }

                ToolbarButton {
                    id: deleteData;

                    property int selectedId;

                    visible: if (listedDataList.currentIndex == -1) {
                        false;
                    } else {
                        true;
                    }

                    onClicked: {
                        listedDataList.currentIndex = -1;
                        deleteWarning.visible = true;
                        deleteButton.visible = true;
                        deleteButton.selectedId = selectedId;
                    }

                    Image {
                        id: binicon

                        width: parent.width - 5; height: width;

                        anchors.verticalCenter: parent.verticalCenter;
                        anchors.horizontalCenter: parent.horizontalCenter;
                        sourceSize.width: width; sourceSize.height: height;

                        source: Icons.bin;

                        layer.enabled: true;
                        layer.effect: MultiEffect {
                            colorization: 1.0;
                            brightness: 1.0;
                            colorizationColor: Theme.lightText;
                        }
                    }
                }

                ToolbarButton {
                    id: editData;

                    property int selectedId;

                    visible: if (listedDataList.currentIndex == -1) {
                        false;
                    } else {
                        true;
                    }

                    onClicked: {
                        listedDataList.currentIndex = -1;
                        siteField.visible = true; loginField.visible = true; passwordField.visible = true;
                        editButton.visible = true;
                        editButton.selectedId = selectedId;
                    }

                    Image {
                        id: editicon

                        width: parent.width - 5; height: width;

                        anchors.verticalCenter: parent.verticalCenter;
                        anchors.horizontalCenter: parent.horizontalCenter;
                        sourceSize.width: width; sourceSize.height: height;

                        source: Icons.edit;

                        layer.enabled: true;
                        layer.effect: MultiEffect {
                            colorization: 1.0;
                            brightness: 1.0;
                            colorizationColor: Theme.lightText;
                        }
                    }
                }
            }
        }

        TextArea {
            id: siteText;

            x: 20; y: searcher.height + toolbar.height + 20; 
            width: parent.width - 65; height: 35;
            readOnly: true;
            visible: if (listedDataList.currentIndex == -1) {
                false;
            } else {
                true;
            }

            text: "Empty";
            color: Theme.lightText;

            background: Rectangle {
                radius: 8;
                width: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }
        }

        Image {
            id: copySiteButt;

            x: siteText.width + 35; y: siteText.y + siteText.height / 4;
            width: 18; height: width;

            visible: siteText.visible;

            source: Icons.copy
            sourceSize.width: width; sourceSize.height: height;

            signal clicked();
            onClicked: bridge.CopyToClipboard(siteText.text);

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                brightness: 1.0;
                colorizationColor: copySiteArea.pressed ? Theme.selectedText : Theme.lightText;
            }

            MouseArea {
                id: copySiteArea;

                anchors.fill: parent;
                hoverEnabled: true;

                onClicked: parent.clicked();
            }
        }

        TextArea {
            id: loginText;

            x: 20; y: searcher.height + toolbar.height + 40 + height; 
            width: parent.width - 65; height: 35;
            readOnly: true;
            visible: if (listedDataList.currentIndex == -1) {
                false;
            } else {
                true;
            }

            text: "Empty";
            color: Theme.lightText;

            background: Rectangle {
                radius: 8;
                width: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }
        }

        Image {
            id: copyLoginButt;

            x: loginText.width + 35; y: loginText.y + loginText.height / 4;
            width: 18; height: width;

            visible: loginText.visible;

            source: Icons.copy
            sourceSize.width: width; sourceSize.height: height;

            signal clicked();
            onClicked: bridge.CopyToClipboard(loginText.text);

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                brightness: 1.0;
                colorizationColor: copyLoginArea.pressed ? Theme.selectedText : Theme.lightText;
            }

            MouseArea {
                id: copyLoginArea;

                anchors.fill: parent;
                hoverEnabled: true;

                onClicked: parent.clicked();
            }
        }

        TextArea {
            id: passwordText;

            property string value;

            x: 20; y: searcher.height + toolbar.height + 60 + height * 2; 
            width: parent.width - 95; height: 35;
            readOnly: true;
            visible: if (listedDataList.currentIndex == -1) {
                false;
            } else {
                true;
            }

            text: if (areaEcho.selected) {
                value;
            } else {
                "••••••••••••••••";
            }
            color: Theme.lightText;

            background: Rectangle {
                radius: 8;
                width: parent.width + 30;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }

            EchoButton {
                id: areaEcho;
                width: 18; height: width;
                x: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
            }
        }

        Image {
            id: copyPasswordButt;

            x: passwordText.width + 65; y: passwordText.y + passwordText.height / 4;
            width: 18; height: width;

            visible: passwordText.visible;

            source: Icons.copy;
            sourceSize.width: width; sourceSize.height: height;

            signal clicked();
            onClicked: bridge.CopyToClipboard(passwordText.value);

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                brightness: 1.0;
                colorizationColor: copyPassArea.pressed ? Theme.selectedText : Theme.lightText;
            }

            MouseArea {
                id: copyPassArea;

                anchors.fill: parent;
                hoverEnabled: true;

                onClicked: parent.clicked();
            }
        }

        TextField {
            id: siteField;

            y: searcher.height + toolbar.height + 20; 
            width: parent.width - 40; height: 35;
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            selectByMouse: true;
            placeholderText: qsTr("Site");

            Keys.onReturnPressed: {
                siteField.activeFocus = false;
                loginField.activeFocus = true;
            }

            color: Theme.lightText;

            background: Rectangle {
                radius: 8;
                width: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }
        }

        TextField {
            id: loginField;

            y: searcher.height + toolbar.height + 40 + height; 
            width: parent.width - 40; height: 35;
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            selectByMouse: true;
            placeholderText: qsTr("Login");

            Keys.onReturnPressed: {
                loginField.activeFocus = false;
                passwordField.activeFocus = true;
            }

            color: Theme.lightText;

            background: Rectangle {
                radius: 8;
                width: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }
        }

        TextField {
            id: passwordField;

            x: 20; y: searcher.height + toolbar.height + 60 + height * 2; 
            width: parent.width - 95; height: 35;
            visible: false;

            echoMode: if (fieldEcho.selected) {
                TextInput.Normal;
            } else {
                TextInput.Password;
            }
            passwordCharacter: "•";
            selectByMouse: true;
            placeholderText: qsTr("Password");
            color: Theme.lightText;

            Keys.onReturnPressed: {
                passwordField.activeFocus = false;
                if (addButton.visible) {
                    addButton.clicked();
                } else if (editButton.visible) {
                    editButton.clicked();
                }
            }

            background: Rectangle {
                radius: 8;
                width: parent.width + 30;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: Theme.containerBorder;
            }

            EchoButton {
                id: fieldEcho;
                width: 18; height: width;
                x: parent.width;
                anchors.verticalCenter: parent.verticalCenter;
            }
        }

        Image {
            id: genPasswordButt;

            x: passwordField.width + 65; y: passwordField.y + passwordField.height / 4;
            width: 18; height: width;

            visible: passwordField.visible;

            source: Icons.key
            sourceSize.width: width; sourceSize.height: height;

            signal clicked();
            onClicked: passwordField.text = bridge.GeneratePassword();

            layer.enabled: true;
            layer.effect: MultiEffect {
                colorization: 1.0;
                brightness: 1.0;
                colorizationColor: Theme.lightText;
            }

            MouseArea {
                anchors.fill: parent;
                hoverEnabled: true;

                onClicked: parent.clicked();
            }
        }

        Text {
            id: deleteWarning;
            y: searcher.height + toolbar.height + 20; 
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            text: "Warning: Deleting login data is IRREVERSIBLE!"

            color: '#f13d64';
        }

        Button {
            id: addButton;
            y: searcher.height + toolbar.height + 80 + passwordField.height * 3; 
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            text: "Add";

            onClicked: {
                if (siteField.text == "" || loginField.text == "" || passwordField.text == "") {
                    return;
                } else {
                    siteField.visible = false; loginField.visible = false; passwordField.visible = false;
                    addButton.visible = false;
                    bridge.InsertData(siteField.text, loginField.text, passwordField.text);
                    siteField.text = ""; loginField.text = ""; passwordField.text = "";
                    bridge.SelectList();
                }
            }

            background: Rectangle {
                radius: 8;
                width: 64; height: 28;
                anchors.horizontalCenter: parent.horizontalCenter;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: parent.pressed ? Theme.selectedBorder : Theme.containerBorder;
            }
        }

        Button {
            id: deleteButton;
            y: searcher.height + toolbar.height + 60; 
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            property int selectedId;
            
            text: "Delete";

            onClicked: {
                deleteWarning.visible = false;
                deleteButton.visible = false;
                bridge.DeleteData(selectedId);
                bridge.SelectList();
            }

            background: Rectangle {
                radius: 8;
                width: 64; height: 28;
                anchors.horizontalCenter: parent.horizontalCenter;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: parent.pressed ? Theme.selectedBorder : Theme.containerBorder;
            }
        }

        Button {
            id: editButton;
            y: searcher.height + toolbar.height + 80 + passwordField.height * 3; 
            anchors.horizontalCenter: parent.horizontalCenter;
            visible: false;

            property int selectedId;
            
            text: "Edit";

            onClicked: {
                if (siteField.text == "" || loginField.text == "" || passwordField.text == "") {
                    return;
                } else {
                    siteField.visible = false; loginField.visible = false; passwordField.visible = false; 
                    editButton.visible = false;
                    bridge.UpdateData(selectedId, siteField.text, loginField.text, passwordField.text);
                    siteField.text = ""; loginField.text = ""; passwordField.text = "";
                    bridge.SelectList();
                }
            }

            background: Rectangle {
                radius: 8;
                width: 64; height: 28;
                anchors.horizontalCenter: parent.horizontalCenter;
                anchors.verticalCenter: parent.verticalCenter;
                color: Theme.buttonBackground;
                border.width: 0.5; border.color: parent.pressed ? Theme.selectedBorder : Theme.containerBorder;
            }
        }
    }

    // Listed Data
    Rectangle {
        id: listedData;
        
        visible: root.currentPage === "passwords";

        width: root.width - (sidebarBackground.width + selectedData.width); height: root.height;
        x: sidebarBackground.width;

        color: Theme.defBackground;

        ListView {
            id: listedDataList
            y: searcher.height;
            width: parent.width; height: parent.height - searcher.height - footer.height;
            clip: true;
            model: bridge.list;
            currentIndex: -1; // Nothing selected by default

            ScrollBar.vertical: ScrollBar { }

            delegate: Rectangle {
                required property int index;
                required property int selectedId;
                required property string site;
                required property string login;

                width: listedDataList.width;
                height: 40;
                color: ListView.isCurrentItem        ? Theme.defSelectedBackground
                     : listedDataMouse.containsMouse ? Theme.defHoveredBackground
                     :                                 Theme.defBackground

                Text {
                    text: parent.site + " | " + parent.login;
                    color: Theme.lightText;
                    anchors.verticalCenter: parent.verticalCenter;
                    leftPadding: 12;
                }

                MouseArea {
                    id: listedDataMouse;
                    anchors.fill: parent;
                    hoverEnabled: true;
                    onClicked: {
                        siteField.visible = false; loginField.visible = false; passwordField.visible = false;
                        addButton.visible = false; editButton.visible = false; deleteButton.visible = false;
                        deleteWarning.visible = false;
                        listedDataList.currentIndex = parent.index;
                        bridge.SelectPassword(parent.selectedId);
                        editData.selectedId = parent.selectedId;
                        deleteData.selectedId = parent.selectedId;
                        siteText.text = bridge.site;
                        loginText.text = bridge.login;
                        passwordText.value = bridge.password;
                    }
                }
            }
        }
    }

    // Settings page
    Rectangle {
        id: settings;

        width: root.width - (sidebarBackground.width + selectedData.width); height: root.height;
        x: sidebarBackground.width;

        color: Theme.defBackground;

        visible: root.currentPage === "settings";

        ListView {
            id: settingsList
            y: searcher.height;
            width: parent.width; height: parent.height - searcher.height - footer.height;
            clip: true;
            model: ListModel {
                ListElement {
                    index: 0;
                    name: "General";
                }
                ListElement {
                    index: 1;
                    name: "Appearance";
                }
                ListElement {
                    index: 2;
                    name: "Synchronisation";
                }
            }
            currentIndex: -1; // Nothing selected by default

            ScrollBar.vertical: ScrollBar { }

            delegate: Rectangle {
                required property int index;
                required property string name;

                width: settingsList.width;
                height: 40;
                color: ListView.isCurrentItem        ? Theme.defSelectedBackground
                     : settingsListMouse.containsMouse ? Theme.defHoveredBackground
                     :                                 Theme.defBackground

                Text {
                    text: name;
                    color: Theme.lightText;
                    anchors.verticalCenter: parent.verticalCenter;
                    leftPadding: 12;
                }

                MouseArea {
                    id: settingsListMouse;
                    anchors.fill: parent;
                    hoverEnabled: true;
                    onClicked: {
                        settingsList.currentIndex = index
                    }
                }
            }
        }
    }

    // General Settings
    Text {
        id: clearClipText;

        x: selectedData.x + 20; y: searcher.height + 20; z: 3;

        text: "Clear clipboard after (seconds)"
        color: Theme.lightText;

        visible: settingsList.currentIndex == 0;

        SpinBox {
            x: selectedData.width - 40 - width;

            from: 8; to: 512;
            stepSize: 1;
            editable: true;
            
            value: settingsBridge.copySeconds;
            onValueModified: settingsBridge.copySeconds = value;
        }
    }

    Text {
        id: genPassText;

        x: selectedData.x + 20; y: 40 + clearClipText.y; z: 3;

        text: "Generated Password Length"
        color: Theme.lightText;

        visible: settingsList.currentIndex == 0;

        SpinBox {
            x: selectedData.width - 40 - width;

            from: 8; to: 256;
            stepSize: 1;
            editable: true;
            
            value: settingsBridge.genPassLength;
            onValueModified: settingsBridge.genPassLength = value;
        }
    }

    // Appearance
    Text {
        id: themeText;

        x: selectedData.x + 20; y: searcher.height + 20; z: 3;

        text: "Theme"
        color: Theme.lightText;

        visible: settingsList.currentIndex == 1;

        ComboBox {
            id: themeBox

            x: selectedData.width - 40 - width;

            model: ["Reim Pass", "Black Pass", "White Pass", "Violet", "Navy"]

            onActivated: {
                switch (currentIndex) {
                    case 1:
                        settingsBridge.theme = "black-pass";
                        Theme.setTheme(currentIndex);
                        break;
                    case 2:
                        settingsBridge.theme = "white-pass";
                        Theme.setTheme(currentIndex);
                        break;
                    case 3:
                        settingsBridge.theme = "violet";
                        Theme.setTheme(currentIndex);
                        break;
                    case 4:
                        settingsBridge.theme = "navy";
                        Theme.setTheme(currentIndex);
                        break;
                    default:
                        settingsBridge.theme = "reim-pass";
                        Theme.setTheme(currentIndex);
                        break;
                }
            }
            
            currentIndex: switch (settingsBridge.theme) {
                case "black-pass":
                    return 1;
                case "white-pass":
                    return 2;
                case "violet":
                    return 3;
                case "navy":
                    return 4;
                default:
                    return 0;
            }
        }
    }


    // Synchronisation
    Text {
        id: syncText;

        x: selectedData.x + 20; y: searcher.height + 20; z: 3;

        text: "Synchronisation"
        color: Theme.lightText;

        visible: settingsList.currentIndex == 2;

        Switch {
            x: selectedData.width - 40 - width;

            checked: settingsBridge.sync;
            onClicked: settingsBridge.sync = checked;
        }
    }

    Text {
        id: e2eText;

        x: selectedData.x + 20; y: 20 + syncText.y; z: 3; 

        text: "E2E encryption phrase"
        color: Theme.lightText;

        visible: settingsList.currentIndex == 2;
    }

    TextField {
        id: e2EField;

        x: selectedData.x + 20; y: e2eText.y + 30; z: 3; 
        width: selectedData.width - 95; height: 35;
        visible: e2eText.visible;

        echoMode: if (e2eEcho.selected) {
            TextInput.Normal;
        } else {
            TextInput.Password;
        }
        passwordCharacter: "•";
        selectByMouse: true;
        placeholderText: qsTr("End to End Encryption");
        text: settingsBridge.e2ePass;

        background: Rectangle {
            radius: 8;
            width: parent.width + 30;
            anchors.verticalCenter: parent.verticalCenter;
            color: Theme.buttonBackground;
            border.width: 0.5; border.color: Theme.containerBorder;
        }

        EchoButton {
            id: e2eEcho;
            width: 18; height: width;
            x: parent.width;
            anchors.verticalCenter: parent.verticalCenter;
        }

        onTextEdited: settingsBridge.e2ePass = text;
    }

    Image {
        id: genE2EButt;

        x: e2EField.x + e2EField.width + 45; y: e2EField.y + e2EField.height / 4; z: 3;
        width: 18; height: width;

        visible: e2EField.visible;

        source: Icons.key
        sourceSize.width: width; sourceSize.height: height;

        signal clicked();
        onClicked: settingsBridge.e2ePass = bridge.GeneratePassword();

        layer.enabled: true;
        layer.effect: MultiEffect {
            colorization: 1.0;
            brightness: 1.0;
            colorizationColor: Theme.lightText;
        }

        MouseArea {
            anchors.fill: parent;
            hoverEnabled: true;
            onClicked: parent.clicked();
        }
    }

    // Merging
    Rectangle {
        id: syncBox

        z: 100;

        width: root.width; height: root.height;
        color: root.color;

        visible: false;

        Text {
            anchors.horizontalCenter: parent.horizontalCenter;
            anchors.verticalCenter: parent.verticalCenter;
            color: Theme.lightText;

            text: "Synchronising...";
        }
    }
}
