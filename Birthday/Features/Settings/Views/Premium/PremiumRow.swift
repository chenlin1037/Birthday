import SwiftUI

// 实现一个高级会员premiumRow
struct PremiumRow: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.yellow.opacity(0.3), Color.orange.opacity(0.3)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .cornerRadius(adaptiveManager.cornerRadius(10))

            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .adaptiveFont(size: 28, weight: .regular) // .title 大约是 28pt
                    .adaptivePadding(.leading, 16)

                VStack(alignment: .leading) {
                    Text("Premium")
                        .adaptiveFont(size: 17, weight: .bold) // .headline 大约是 17pt
                        .foregroundColor(.primary)
                    Text("Unlock all features")
                        .adaptiveFont(size: 15, weight: .regular) // .subheadline 大约是 15pt
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(Color(.tertiaryLabel))
                    .adaptiveFont(size: 14, weight: .semibold)
                    .adaptivePadding(.horizontal, 16)
            }
            .adaptivePadding(.vertical, 12)
        }
        .adaptivePadding(.horizontal, 16)
    }
}

#Preview {
    PremiumRow()
        .environmentObject(AdaptiveLayoutManager.shared)
}