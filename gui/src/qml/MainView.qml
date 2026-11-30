import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import org.streetpea.chiaking

Pane {
    padding: 0
    id: consolePane
    function selectRemoteConsole() {
        if (!Chiaki.settings.psnAuthToken) {
            root.showPSNTokenDialog(false, false);
            return;
        }
        const remoteIndex = Chiaki.hosts.findIndex(host => host.display && host.duid && !host.discovered);
        if (remoteIndex >= 0) {
            hostsView.currentIndex = remoteIndex;
            hostsView.positionViewAtIndex(remoteIndex, ListView.Contain);
            hostsView.forceActiveFocus(Qt.TabFocusReason);
            return;
        }
        Chiaki.refreshPsnToken();
        root.showInfoDialog(qsTr("Conexão remota"), qsTr("A lista de consoles da PSN está sendo atualizada. Se o console estiver na mesma rede, use a conexão local ou teste a conexão externa em outra rede."));
    }

    StackView.onActivated: forceActiveFocus(Qt.TabFocusReason)
    Keys.onUpPressed: {
        if(hostsView.currentItem && hostsView.currentItem.visible)
        {
            hostsView.decrementCurrentIndex()
            while(!hostsView.currentItem.visible)
                hostsView.decrementCurrentIndex()
        }
    }
    Keys.onDownPressed: {
        if(hostsView.currentItem && hostsView.currentItem.visible)
        {
            hostsView.incrementCurrentIndex()
            while(!hostsView.currentItem.visible)
                 hostsView.incrementCurrentIndex()
        }
    }
    Keys.onMenuPressed: settingsButton.clicked()
    Keys.onReturnPressed: if (hostsView.currentItem) hostsView.currentItem.connectToHost()
    Keys.onYesPressed: if (hostsView.currentItem) hostsView.currentItem.wakeUpHost()
    Keys.onNoPressed: if (hostsView.currentItem) hostsView.currentItem.deleteHost()
    Keys.onEscapePressed: root.showConfirmDialog(qsTr("Sair"), qsTr("Quer sair do Bokka Play?"), () => Qt.quit())
    Keys.onPressed: (event) => {
        if (event.modifiers)
            return;
        switch (event.key) {
        case Qt.Key_PageUp:
            if (hostsView.currentItem) hostsView.currentItem.setConsolePin();
            event.accepted = true;
            break;
        case Qt.Key_PageDown:
            if (Chiaki.settings.psnAuthToken) Chiaki.refreshPsnToken();
            event.accepted = true;
            break;
        case Qt.Key_F1:
            if (typeof Chiaki.createSteamShortcut === "function") root.showSteamShortcutDialog(false);
            event.accepted = true;
            break;
        case Qt.Key_F2:
            root.showManualHostDialog();
            event.accepted = true;
            break;
        }
    }

    background: Rectangle { color: "#101010" }

    Rectangle {
        id: sidebar
        width: Math.min(246, consolePane.width * 0.24)
        anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
        color: "#131313"

        ColumnLayout {
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
            spacing: 6

            Image {
                Layout.fillWidth: true
                Layout.preferredHeight: 166
                Layout.bottomMargin: 8
                source: "qrc:/bokka-play-logo.png"
                fillMode: Image.PreserveAspectFit
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Início")
                highlighted: true
                onClicked: consolePane.forceActiveFocus(Qt.TabFocusReason)
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Consoles")
                onClicked: hostsView.forceActiveFocus(Qt.TabFocusReason)
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Conexão remota")
                onClicked: consolePane.selectRemoteConsole()
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Controles")
                onClicked: root.showSettingsDialog("controllers")
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Qualidade de vídeo")
                onClicked: root.showDisplaySettingsDialog()
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Perfis")
                onClicked: root.showProfileDialog()
            }
            Button {
                Layout.fillWidth: true
                text: qsTr("Configurações")
                onClicked: root.showSettingsDialog()
            }
        }
    }

    ToolBar {
        id: toolBar
        anchors {
            top: parent.top
            left: sidebar.right
            right: parent.right
        }
        height: 80

        background: Rectangle {
            color: toolBar.Material.primary

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 2
                color: toolBar.Material.accent
            }
        }

        RowLayout {
            anchors {
                fill: parent
                leftMargin: 10
                rightMargin: 10
            }

            Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 100
                flat: true
                text: "×"
                font.pixelSize: 60
                focusPolicy: Qt.NoFocus
                onClicked: Qt.quit()
                Material.roundedScale: Material.SmallScale
            }

            Label {
                Layout.fillWidth: true
                text: qsTr("Uso remoto · PS4 / PS5")
                font.bold: true
                elide: Text.ElideRight
            }

            Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 195
                flat: true
                text: "Criar atalho da Steam"
                focusPolicy: Qt.NoFocus
                onClicked: root.showSteamShortcutDialog(false)
                Material.roundedScale: Material.SmallScale
                visible: typeof Chiaki.createSteamShortcut === "function"
                Image {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: 12
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/l3.svg"
                }
            }

            Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 210
                flat: true
                text: qsTr("Atualizar consoles PSN")
                icon.source: "qrc:/icons/r1.svg"
                focusPolicy: Qt.NoFocus
                onClicked: Chiaki.refreshPsnToken();
                Material.roundedScale: Material.SmallScale
                visible: Chiaki.settings.psnAuthToken
            }

            Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 210
                flat: true
                focusPolicy: Qt.NoFocus
                Material.roundedScale: Material.SmallScale
                visible: !Chiaki.settings.psnAuthToken
            }

            Button {
                Layout.fillHeight: true
                Layout.preferredWidth: 175
                flat: true
                text: "Adicionar console"
                focusPolicy: Qt.NoFocus
                onClicked: root.showManualHostDialog()
                Material.roundedScale: Material.SmallScale
                Image {
                    anchors {
                        left: parent.left
                        verticalCenter: parent.verticalCenter
                        leftMargin: 12
                    }
                    width: 28
                    height: 28
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/icons/r3.svg"
                }
            }

            Button {
                id: settingsButton
                Layout.fillHeight: true
                Layout.preferredWidth: 100
                flat: true
                icon.source: "qrc:/icons/settings-20px.svg";
                icon.width: 50
                icon.height: 50
                focusPolicy: Qt.NoFocus
                onClicked: root.showSettingsDialog()
                Material.roundedScale: Material.SmallScale
            }
        }
    }

    ListView {
        id: hostsView
        keyNavigationWraps: true
        anchors {
            top: toolBar.bottom
            left: sidebar.right
            right: parent.right
            bottom: playActions.top
            margins: 20
        }
        spacing: 12
        clip: true
        model: Chiaki.hosts
        onCountChanged: {
            if(!hostsView.currentItem)
                hostsView.incrementCurrentIndex();
            if(!hostsView.currentItem)
                return;
            if(!hostsView.currentItem.visible)
            {
                for(var i = 0; i < hostsView.count; i++)
                {
                    hostsView.incrementCurrentIndex()
                    if(hostsView.currentItem.visible)
                    {
                        break;
                    }
                }
            }
        }
        delegate: ItemDelegate {
            visible: modelData.display
            id: delegate
            width: parent ? parent.width : 0
            height: modelData.display ? 180 : 0
            highlighted: ListView.isCurrentItem
            readonly property bool canWake: !modelData.discovered && !modelData.duid
            background: Rectangle {
                radius: 16
                color: delegate.highlighted ? "#241b13" : "#181818"
                border.color: delegate.highlighted ? "#ff8a24" : "#343434"
            }
            onClicked: {
                hostsView.currentIndex = index;
                connectToHost();
            }

            function connectToHost() {
                if(modelData.discovered)
                    Chiaki.connectToHost(index, modelData.name);
                else
                    Chiaki.connectToHost(index);
            }

            function wakeUpHost() {
                if (canWake)
                    Chiaki.wakeUpHost(index);
            }

            function deleteHost() {
                if (modelData.manual)
                    root.showConfirmDialog(qsTr("Delete Console"), qsTr("Are you sure you want to delete this console?"), () => {Chiaki.deleteHost(index)});
                        
                else if (modelData.discovered && !modelData.registered)
                    root.showConfirmDialog(qsTr("Hide Console"), qsTr("Are you sure you want to hide this console?") + "\n\n" + qsTr("Note: You can unhide from the Consoles section of the Settings under Hidden Consoles"), () => Chiaki.hideHost(modelData.mac, modelData.name));

            }

            function setConsolePin() {
                root.showConsolePinDialog(index);
            }

            RowLayout {
                anchors {
                    fill: parent
                    leftMargin: 30
                    rightMargin: 10
                    topMargin: 10
                    bottomMargin: 10
                }
                spacing: 50

                Image {
                    Layout.fillHeight: true
                    Layout.preferredWidth: 150
                    fillMode: Image.PreserveAspectFit
                    source: "image://svg/console-ps" + (modelData.ps5 ? "5" : "4") + (modelData.state == "standby" ? "#light_standby" : "#light_on")
                    sourceSize: Qt.size(width, height)
                }

                Label {
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                    text: {
                        let t = "";
                        if (modelData.name)
                            t += modelData.name + "\n";
                        if (modelData.address)
                            t += qsTr("Endereço: %1").arg(Chiaki.settings.streamerMode ? "hidden" : modelData.address);
                        if (modelData.mac)
                            t += "\n" + qsTr("ID: %1 (%2)").arg(Chiaki.settings.streamerMode ? "hidden" : modelData.mac).arg(modelData.registered ? qsTr("registrado") : qsTr("sem registro"));
                        if (modelData.duid)
                        {
                            if(modelData.discovered)
                                t += "\n" + qsTr("Automatic Registration Available");
                            else
                                t += "\n" + qsTr("Remote Connection via PSN");
                        } 
                        else
                        {
                            t += "\n";
                            if(modelData.discovered)
                            {
                                if(modelData.manual)
                                    t += qsTr("discovered + manual")
                                else
                                    t += qsTr("discovered");
                            }
                            else
                                t += qsTr("manual");
                        }
                        return t;
                    }
                }

                Label {
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                    text: {
                        let t = "";
                        if(modelData.duid)
                            return t;
                        t += qsTr("Estado: %1").arg(modelData.state);
                        if(!modelData.discovered)
                            return t;
                        if (modelData.app)
                            t += "\n" + qsTr("App: %1").arg(modelData.app);
                        if (modelData.titleId)
                            t += "\n" + qsTr("Title ID: %1").arg(modelData.titleId);
                        return t;
                    }
                }

                Label {
                Layout.fillWidth: true
                text: qsTr("Uso remoto · PS4 / PS5")
                font.bold: true
                elide: Text.ElideRight
            }

                ColumnLayout {
                    Layout.fillHeight: true
                    spacing: 0

                    Button {
                        Layout.alignment: Qt.AlignCenter
                        text: modelData.manual ? qsTr("Delete") : qsTr("Hide")
                        flat: true
                        padding: 20
                        leftPadding: delegate.highlighted ? 50 : undefined
                        focusPolicy: Qt.NoFocus
                        visible: modelData.manual || (modelData.discovered && !modelData.registered)
                        onClicked: delegate.deleteHost()
                        Material.roundedScale: Material.SmallScale

                        Image {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                                leftMargin: 12
                            }
                            width: 28
                            height: 28
                            sourceSize: Qt.size(width, height)
                            source: root.controllerButton("box")
                            visible: delegate.highlighted
                        }
                    }

                    Button {
                        Layout.alignment: Qt.AlignCenter
                        text: qsTr("Ligar")
                        flat: true
                        padding: 20
                        leftPadding: delegate.highlighted ? 50 : undefined
                        visible: modelData.registered && !modelData.duid && !modelData.discovered
                        focusPolicy: Qt.NoFocus
                        onClicked: delegate.wakeUpHost()
                        Material.roundedScale: Material.SmallScale

                        Image {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                                leftMargin: 12
                            }
                            width: 28
                            height: 28
                            sourceSize: Qt.size(width, height)
                            source: root.controllerButton("pyramid")
                            visible: delegate.highlighted
                        }
                    }

                    Button {
                        Layout.alignment: Qt.AlignCenter
                        text: qsTr("Alterar PIN do console")
                        flat: true
                        padding: 20
                        leftPadding: delegate.highlighted ? 50 : undefined
                        visible: modelData.registered
                        focusPolicy: Qt.NoFocus
                        onClicked: delegate.setConsolePin()
                        Material.roundedScale: Material.SmallScale

                        Image {
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                                leftMargin: 12
                            }
                            width: 28
                            height: 28
                            sourceSize: Qt.size(width, height)
                            source: "qrc:/icons/l1.svg"
                            visible: delegate.highlighted
                        }
                    }
                } 
            } 
        }
    }     

    RowLayout {
        id: playActions
        anchors {
            left: sidebar.right
            right: parent.right
            bottom: parent.bottom
            margins: 20
        }
        spacing: 12

        Button {
            Layout.fillWidth: true
            text: qsTr("Jogar agora")
            highlighted: true
            enabled: hostsView.currentItem && hostsView.currentItem.visible
            onClicked: hostsView.currentItem.connectToHost()
        }
        Button {
            text: qsTr("Ligar console")
            enabled: hostsView.currentItem && hostsView.currentItem.canWake
            onClicked: hostsView.currentItem.wakeUpHost()
        }
        Label {
            text: qsTr("Controles conectados: %1").arg(Chiaki.controllers.length)
        }
        Button {
            text: Chiaki.discoveryEnabled ? qsTr("Busca ativa") : qsTr("Busca pausada")
            onClicked: Chiaki.discoveryEnabled = !Chiaki.discoveryEnabled
        }
    }

}
