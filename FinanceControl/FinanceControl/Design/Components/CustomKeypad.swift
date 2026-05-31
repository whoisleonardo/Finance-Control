import SwiftUI

struct CustomKeypad: View {
    @Binding var display: String

    private let rows: [[String]] = [
        ["1","2","3"],
        ["4","5","6"],
        ["7","8","9"],
        [",","0","⌫"]
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        KeypadKey(label: key) { handleKey(key) }
                    }
                }
            }
        }
    }

    private func handleKey(_ key: String) {
        Haptics.light()
        switch key {
        case "⌫":
            guard !display.isEmpty else { return }
            display.removeLast()
            if display.isEmpty { display = "0" }
        case ",":
            if !display.contains(",") { display += "," }
        default:
            if display == "0" { display = key } else { display += key }
        }
    }
}

private struct KeypadKey: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if label == "⌫" {
                    Image(systemName: "delete.left")
                        .font(.system(size: 20, weight: .medium))
                } else {
                    Text(label).font(.system(size: 24, weight: .regular))
                }
            }
            .foregroundStyle(Color.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.bgElevated)
            .clipShape(RoundedRectangle(cornerRadius: .r12))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
