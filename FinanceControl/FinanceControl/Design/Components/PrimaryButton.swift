import SwiftUI

struct PrimaryButton: View {
    let title: String
    var tint: Color = .white
    var label: Color = Color.bgBase
    let action: () -> Void

    var body: some View {
        Button(action: { Haptics.medium(); action() }) {
            Text(title)
                .font(.appBody.bold())
                .foregroundStyle(label)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(tint)
                .clipShape(RoundedRectangle(cornerRadius: .r16))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
