import SwiftUI

struct SegmentedPicker: View {
    @Binding var selection: TransactionKind

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TransactionKind.allCases, id: \.self) { kind in
                Button {
                    Haptics.light()
                    selection = kind
                } label: {
                    Text(kind.label)
                        .font(.appFootnote)
                        .foregroundStyle(selection == kind ? Color.bgBase : Color.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(selection == kind ? Color.white : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.bgElevated)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }
}
