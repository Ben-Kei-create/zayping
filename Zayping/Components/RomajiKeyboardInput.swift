import AppKit
import SwiftUI

/// Receive key events before an input method converts them into Japanese text.
/// This view deliberately does not implement NSTextInputClient.
struct RomajiKeyboardInput: NSViewRepresentable {
    var isEnabled = true
    var onKey: (Character) -> Void
    var onPause: () -> Void = {}

    func makeNSView(context: Context) -> KeyboardView {
        let view = KeyboardView()
        view.onKey = onKey
        view.onPause = onPause
        view.isEnabled = isEnabled
        view.setAccessibilityElement(true)
        view.setAccessibilityRole(.group)
        view.setAccessibilityLabel("ローマ字入力エリア。英字キーでタイピング")
        return view
    }

    func updateNSView(_ nsView: KeyboardView, context: Context) {
        nsView.onKey = onKey
        nsView.onPause = onPause
        let shouldFocus = !nsView.isEnabled && isEnabled
        nsView.isEnabled = isEnabled
        if shouldFocus { nsView.focusForTyping() }
    }

    final class KeyboardView: NSView {
        var onKey: (Character) -> Void = { _ in }
        var onPause: () -> Void = {}
        var isEnabled = true
        override var acceptsFirstResponder: Bool { true }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            focusForTyping()
        }

        func focusForTyping() {
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.isEnabled else { return }
                self.window?.makeFirstResponder(self)
            }
        }

        override func mouseDown(with event: NSEvent) {
            window?.makeFirstResponder(self)
        }

        override func keyDown(with event: NSEvent) {
            if event.keyCode == 53 && !event.isARepeat { onPause(); return }
            guard isEnabled else { return }
            if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty {
                super.keyDown(with: event)
                return
            }
            guard !event.isARepeat,
                  let text = event.charactersIgnoringModifiers?.lowercased(),
                  text.count == 1, let key = text.first,
                  key.isASCII, (key.isLetter || key == "-" || key == "'") else { return }
            onKey(key)
        }
    }
}
