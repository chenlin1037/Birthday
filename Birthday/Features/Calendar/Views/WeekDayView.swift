//
// WeekDayView.swift
// Birthday
//
// 2025/08/23 by luckly
//

import SwiftUI

struct WeekDayView: View {
    @AppStorage("startWithMonday") private var startWithMonday = false
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    
    private var weekdaySymbols: [String] {
        let symbols = Calendar.current.shortWeekdaySymbols
        if startWithMonday {
            // 将周一到周六移到前面，周日移到最后：[周一, 周二, ..., 周六, 周日]
            return Array(symbols[1...]) + [symbols[0]]
        } else {
            // 保持原始顺序：[周日, 周一, 周二, ...]
            return symbols
        }
    }
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<7) { index in
                Text(weekdaySymbols[index])
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .semibold))
                    .foregroundStyle(isWeekend(index) ? .red.opacity(0.8) : .secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: adaptiveManager.height(36))
                    .background(
                        RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(6))
                            .fill(Color(.systemGroupedBackground).opacity(0.3))
                    )
            }
        }
        .padding(.horizontal, adaptiveManager.spacing(12))
        .padding(.vertical, adaptiveManager.spacing(4))
        .background(
            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                .fill(
                    LinearGradient(
                        colors: [
                            Color(.systemGroupedBackground).opacity(0.8),
                            Color(.systemGroupedBackground).opacity(0.4)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        )
    }
    
    // MARK: - Helper Methods
    
    private func isWeekend(_ index: Int) -> Bool {
        if startWithMonday {
            // 周一开始：索引5=周六，索引6=周日
            return index == 5 || index == 6
        } else {
            // 周日开始：索引0=周日，索引6=周六
            return index == 0 || index == 6
        }
    }
}

#Preview {
    WeekDayView()
}
