pragma ComponentBehavior: Bound
import QtQuick
import qs.configs

Item {
  id: root

  property real screenWidth: 1920
  property real screenHeight: 1080
  property string iconRole: "hero"
  property int iconSizePx: UserInterface.iconSize(screenWidth, screenHeight, iconRole)
  property color iconColor: Theme.text
  property real iconScale: 1.0

  implicitWidth: Math.max(16, iconSizePx)
  implicitHeight: Math.max(16, iconSizePx)
  width: implicitWidth
  height: implicitHeight
  scale: iconScale

  Behavior on scale {
    NumberAnimation {
      duration: Motion.durationShort
      easing.type: Easing.Bezier
      easing.bezierCurve: Motion.expressiveSpatial
    }
  }

  onIconColorChanged: canvas.requestPaint()
  onWidthChanged: canvas.requestPaint()
  onHeightChanged: canvas.requestPaint()

  Canvas {
    id: canvas
    anchors.fill: parent
    renderTarget: Canvas.Image
    antialiasing: true

    function drawStream(ctx, w, h, startX, startY, midBottomX, botTipX, topReturnX) {
      ctx.beginPath();
      ctx.moveTo(w * startX, h * startY);
      ctx.bezierCurveTo(w * (startX + 0.06), h * 0.48, w * (midBottomX - 0.11), h * 0.78, w * midBottomX, h * 0.86);
      ctx.bezierCurveTo(w * (midBottomX + 0.04), h * 0.89, w * (botTipX + 0.02), h * 0.86, w * botTipX, h * 0.80);
      ctx.bezierCurveTo(w * (botTipX - 0.05), h * 0.65, w * (topReturnX + 0.04), h * 0.42, w * topReturnX, h * 0.22);
      ctx.bezierCurveTo(w * (topReturnX - 0.02), h * 0.17, w * (startX + 0.02), h * 0.17, w * startX, h * startY);
      ctx.closePath();
      ctx.fill();
    }

    onPaint: {
      const ctx = getContext("2d");
      ctx.reset();

      const w = width;
      const h = height;
      if (w <= 0 || h <= 0)
        return;

      ctx.fillStyle = root.iconColor.toString();

      drawStream(ctx, w, h, 0.12, 0.22, 0.36, 0.42, 0.26);
      drawStream(ctx, w, h, 0.40, 0.16, 0.54, 0.60, 0.54);

      ctx.save();
      ctx.translate(w, 0);
      ctx.scale(-1, 1);
      drawStream(ctx, w, h, 0.12, 0.22, 0.36, 0.42, 0.26);
      ctx.restore();
    }

    Connections {
      target: Theme
      function onTextChanged() {
        canvas.requestPaint();
      }
      function onActiveSchemeChanged() {
        canvas.requestPaint();
      }
    }
  }
}
