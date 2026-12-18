/* heverOS Calamares slideshow */

import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    Timer {
        interval: 12000
        repeat: true
        running: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Image {
            id: slide1bg
            source: "slide1.png"
            width: 467; height: 280
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: slide1bg.horizontalCenter
            anchors.top: slide1bg.bottom
            anchors.topMargin: 10
            text: qsTr("Добро пожаловать в heverOS 0.2 «hever» —<br/>дистрибутив на базе Debian 13 (trixie) с фирменным оформлением.")
            color: "#2e2a44"
            wrapMode: Text.WordWrap
            width: 600
            horizontalAlignment: Text.AlignHCenter
        }
    }

    Slide {
        Image {
            id: slide2bg
            source: "slide2.png"
            width: 467; height: 280
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
        }
        Text {
            anchors.horizontalCenter: slide2bg.horizontalCenter
            anchors.top: slide2bg.bottom
            anchors.topMargin: 10
            text: qsTr("Три рабочих стола: GNOME, KDE Plasma и XFCE.<br/>Firefox ESR, LibreOffice, VLC, Flatpak (Flathub), кодеки и полезные утилиты.")
            color: "#2e2a44"
            wrapMode: Text.WordWrap
            width: 600
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
