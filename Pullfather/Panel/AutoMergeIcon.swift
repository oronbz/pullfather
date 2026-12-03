import SwiftUI

struct AutoMergeIcon: View {
    var body: some View {
        Image(systemName: "arrow.triangle.merge")
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(Palette.brass)
            .frame(width: 14, height: 14)
            .help("Auto-merge is on")
            .accessibilityElement()
            .accessibilityLabel("Auto-merge is on")
    }
}

#if DEBUG
#Preview("Auto-merge") {
    BothAppearances {
        HStack(spacing: 12) {
            AutoMergeIcon()
            ChecksIcon(checks: .passing)
        }
        .padding(12)
        .background(Palette.surface)
    }
}
#endif
