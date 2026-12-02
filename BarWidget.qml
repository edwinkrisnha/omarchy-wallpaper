import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "edwin.wallhaven"

  readonly property var panel: panelLoader.item
  readonly property bool busy: panel ? panel.busy === true : false
  readonly property bool autoOn: panel ? panel.autoEnabled === true : true

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("anchorItem" in target) target.anchorItem = button
    if ("host" in target) target.host = root
  }

  function open() { if (panel && panel.open) panel.open() }
  function close() { if (panel && panel.close) panel.close() }
  function toggle() { if (panel && panel.toggle) panel.toggle() }
  function next() { if (panel && panel.next) panel.next() }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()

  // Always loaded: the panel also owns the rotation timer.
  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  // omarchy-shell edwin.wallhaven toggle|open|close|next
  ShellIpc {
    target: "edwin.wallhaven"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function toggle(): void { root.toggle() }
    function next(): void { root.next() }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰸉"
    useActiveColor: false
    opacity: root.autoOn ? 1 : 0.55
    tooltipText: root.panel ? root.panel.statusText : strings.t("title")
    onPressed: root.toggle()
  }
}
