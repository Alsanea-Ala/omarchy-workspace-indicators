import QtQuick
import QtQuick.Effects
import qs.Commons

// A frosted-glass pill that flows to the box `box` names. Its two ends move
// at different speeds, so it stretches on the way and then gathers itself up
// again. The box is in this item's coordinates.
Item {
  id: root

  property rect box: Qt.rect(0, 0, 0, 0)
  property bool vertical: false
  // Size across the direction of travel.
  property real thickness: 20
  property color tint: Color.accent
  property color edge: Color.foreground

  // The two ends along the direction of travel.
  property real head: 0
  property real tail: 0
  property int headTime: 0
  property int tailTime: 0
  property bool placed: false

  // Resting geometry of the target.
  property real restLength: 0
  property real crossCenter: 0

  function follow() {
    var item = root.box
    var from = root.vertical ? item.y : item.x
    var length = root.vertical ? item.height : item.width
    if (length <= 0) return
    var to = from + length
    var forward = from + to > root.head + root.tail

    // Durations go first: a Behavior reads them when its value changes.
    // The end in front is quick, the one behind lags.
    root.tailTime = Style.duration(forward ? 380 : 180)
    root.headTime = Style.duration(forward ? 180 : 380)
    root.restLength = length
    root.crossCenter = root.vertical ? item.x + item.width / 2 : item.y + item.height / 2
    root.head = to
    root.tail = from
    root.placed = true
  }

  // Deferred, so a rebuilt row has been laid out before it is measured.
  onBoxChanged: Qt.callLater(root.follow)
  onVerticalChanged: {
    root.placed = false
    Qt.callLater(root.follow)
  }


  // The lagging end overshoots a little, which gives the settling wobble.
  Behavior on head {
    enabled: root.placed
    NumberAnimation {
      duration: root.headTime
      easing.type: root.headTime > root.tailTime ? Easing.OutBack : Easing.OutCubic
      easing.overshoot: 1.2
    }
  }
  Behavior on tail {
    enabled: root.placed
    NumberAnimation {
      duration: root.tailTime
      easing.type: root.tailTime > root.headTime ? Easing.OutBack : Easing.OutCubic
      easing.overshoot: 1.2
    }
  }

  readonly property real span: Math.max(0, root.head - root.tail)
  // Thins as it stretches, up to a fifth.
  readonly property real squash: root.restLength > 0
    ? Math.min(0.2, Math.max(0, root.span - root.restLength) / (root.restLength * 5)) : 0
  readonly property real girth: root.thickness * (1 - root.squash)

  Item {
    id: shape
    visible: root.placed
    x: root.vertical ? root.crossCenter - root.girth / 2 : root.tail
    y: root.vertical ? root.tail : root.crossCenter - root.girth / 2
    width: root.vertical ? root.girth : root.span
    height: root.vertical ? root.span : root.girth

    readonly property real round: Math.min(width, height) / 2

    // Soft glow around the glass.
    Rectangle {
      anchors.fill: parent
      radius: shape.round
      color: Util.alpha(root.tint, 0.12)
      layer.enabled: root.visible
      layer.effect: MultiEffect {
        blurEnabled: true
        blur: 1.0
        blurMax: 12
        autoPaddingEnabled: true
      }
    }

    // The frosted body and its outline.
    Rectangle {
      anchors.fill: parent
      radius: shape.round
      antialiasing: true
      border.width: 1
      border.color: Util.alpha(root.edge, 0.2)
      gradient: Gradient {
        GradientStop { position: 0.0; color: Util.alpha(root.tint, 0.14) }
        GradientStop { position: 0.55; color: Util.alpha(root.tint, 0.06) }
        GradientStop { position: 1.0; color: Util.alpha(root.tint, 0.12) }
      }
    }

    // Light caught on the inside of the bottom rim.
    Rectangle {
      anchors.bottom: parent.bottom
      anchors.bottomMargin: 1
      anchors.horizontalCenter: parent.horizontalCenter
      width: Math.max(0, parent.width - shape.round)
      height: 1
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: "transparent" }
        GradientStop { position: 0.3; color: Util.alpha(root.edge, 0.4) }
        GradientStop { position: 1.0; color: "transparent" }
      }
    }
  }
}
