import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects

Window {
    width: 800
    height: 440
    visible: true
    color: "black"
    title: "Speedometer + Tachometer"

    property int speed: 0
    property int gear: 1
    property int increment: 1
    property int rpm: 1000
    property int previousGear: 1

    Timer {
        id: speedTimer
        interval: 100
        running: true
        repeat: true
        onTriggered: {
            let newGear = 1
            if (speed < 20) newGear = 1
            else if (speed < 40) newGear = 2
            else if (speed < 70) newGear = 3
            else if (speed < 110) newGear = 4
            else if (speed < 170) newGear = 5
            else newGear = 6

            if (newGear !== gear) {
                gear = newGear
                increment = 0
                gearLagTimer.restart()
            }

            speed = (speed + increment) % 241

            // Simulate RPM based on speed and gear
            rpm = Math.min(8000, Math.max(800, Math.round((speed / (gear * 0.4)) * 50)))

            speedNeedle.requestPaint()
            rpmNeedle.requestPaint()
        }
    }

    Timer {
        id: gearLagTimer
        interval: 500
        repeat: false
        onTriggered: {
            increment = 1
        }
    }

    function mapSpeedToAngle(s) {
        return -120 + (s / 240.0) * 240;
    }

    function mapRpmToAngle(r) {
        return -120 + (r / 8000.0) * 240;
    }

    Row {
        anchors.centerIn: parent
        spacing: 60

        // SPEEDOMETER
        Rectangle {
            id: speedGauge
            width: 300
            height: 300
            radius: width / 2
            color: "#111"
            border.color: "gray"
            border.width: 4

            Canvas {
                id: speedNeedle
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);
                    const cx = width / 2;
                    const cy = height / 2;
                    const needleLength = height * 0.45;
                    const hiddenBackLength = height * 0.25;
                    const baseHalfWidth = 4;
                    const angle = mapSpeedToAngle(speed) * Math.PI / 180;

                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(angle);
                    ctx.fillStyle = "red";
                    ctx.beginPath();
                    ctx.moveTo(-baseHalfWidth, -hiddenBackLength);
                    ctx.lineTo(baseHalfWidth, -hiddenBackLength);
                    ctx.lineTo(0, -needleLength);
                    ctx.closePath();
                    ctx.fill();
                    ctx.restore();
                }
            }

            // Speed Numbers
            Repeater {
                model: 13
                delegate: Item {
                    width: 30
                    height: 30
                    property int value: index * 20
                    property real angleDeg: -210 + (value / 240.0) * 240
                    property real angleRad: angleDeg * Math.PI / 180
                    property real r: speedGauge.width * 0.42
                    property real cx: speedGauge.width / 2
                    property real cy: speedGauge.height / 2
                    x: cx + r * Math.cos(angleRad) - width / 2
                    y: cy + r * Math.sin(angleRad) - height / 2

                    Text {
                        anchors.centerIn: parent
                        text: value.toString()
                        font.pixelSize: 18
                        font.bold: true
                        color: "cyan"
                        layer.enabled: true
                        layer.effect: DropShadow {
                            color: "#0ff"
                            radius: 4
                            samples: 16
                        }
                    }
                }
            }

            Text {
                text: speed + " km/h"
                anchors.centerIn: parent
                font.pixelSize: 24
                font.bold: true
                color: "white"
            }

            Text {
                text: "Speed"
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                font.pixelSize: 16
                color: "gray"
            }
        }

        // TACHOMETER
        Rectangle {
            id: rpmGauge
            width: 300
            height: 300
            radius: width / 2
            color: "#111"
            border.color: "gray"
            border.width: 4

            Canvas {
                id: rpmNeedle
                anchors.fill: parent
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);
                    const cx = width / 2;
                    const cy = height / 2;
                    const needleLength = height * 0.45;
                    const hiddenBackLength = height * 0.25;
                    const baseHalfWidth = 4;
                    const angle = mapRpmToAngle(rpm) * Math.PI / 180;

                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(angle);
                    ctx.fillStyle = "lime";
                    ctx.beginPath();
                    ctx.moveTo(-baseHalfWidth, -hiddenBackLength);
                    ctx.lineTo(baseHalfWidth, -hiddenBackLength);
                    ctx.lineTo(0, -needleLength);
                    ctx.closePath();
                    ctx.fill();
                    ctx.restore();
                }
            }

            // RPM Numbers
            Repeater {
                model: 9
                delegate: Item {
                    width: 30
                    height: 30
                    property int value: index * 1000
                    property real angleDeg: -210 + (value / 8000.0) * 240
                    property real angleRad: angleDeg * Math.PI / 180
                    property real r: rpmGauge.width * 0.42
                    property real cx: rpmGauge.width / 2
                    property real cy: rpmGauge.height / 2
                    x: cx + r * Math.cos(angleRad) - width / 2
                    y: cy + r * Math.sin(angleRad) - height / 2

                    Text {
                        anchors.centerIn: parent
                        text: value === 0 ? "0" : (value / 1000).toString()
                        font.pixelSize: 18
                        font.bold: true
                        color: "lime"
                        layer.enabled: true
                        layer.effect: DropShadow {
                            color: "#0f0"
                            radius: 4
                            samples: 16
                        }
                    }
                }
            }

            Text {
                text: rpm + " RPM"
                anchors.centerIn: parent
                font.pixelSize: 24
                font.bold: true
                color: "white"
            }

            Text {
                text: "Tachometer"
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 8
                font.pixelSize: 16
                color: "gray"
            }
        }
    }

    Text {
        id: gearDisplay
        text: "Gear: " + gear
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 10
        font.pixelSize: 20
        font.bold: true
        color: "orange"
    }
}
