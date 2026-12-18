import QtQuick
import org.kde.kirigami 2 as Kirigami

Rectangle {
    id: root
    color: "#12101c"

    property int stage

    onStageChanged: {
        if (stage == 2) {
            introAnimation.running = true;
        }
    }

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            id: logo
            readonly property real size: Math.min(root.width, root.height) * 0.32
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -Kirigami.Units.gridUnit * 2
            asynchronous: true
            source: "images/heveros-logo.png"
            sourceSize.width: size
            sourceSize.height: size
            fillMode: Image.PreserveAspectFit
        }

        Image {
            id: busyIndicator
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: Kirigami.Units.gridUnit * 2
            asynchronous: true
            source: "images/throbber.png"
            sourceSize.width: Kirigami.Units.gridUnit * 3
            sourceSize.height: Kirigami.Units.gridUnit * 3
            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 1600
                loops: Animation.Infinite
                running: Kirigami.Units.longDuration > 1
            }
        }

        Column {
            anchors {
                bottom: parent.bottom
                horizontalCenter: parent.horizontalCenter
                bottomMargin: Kirigami.Units.gridUnit * 2
            }
            spacing: Kirigami.Units.smallSpacing
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#ff9a4a"
                font.pixelSize: Math.round(Kirigami.Units.gridUnit * 1.4)
                font.bold: true
                text: "heverOS 0.2 «hever»"
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#d8d4e8"
                font.pixelSize: Math.round(Kirigami.Units.gridUnit * 0.85)
                text: "Загрузка рабочего стола…"
            }
        }
    }

    OpacityAnimator {
        id: introAnimation
        running: false
        target: content
        from: 0
        to: 1
        duration: Kirigami.Units.veryLongDuration * 2
        easing.type: Easing.InOutQuad
    }
}
