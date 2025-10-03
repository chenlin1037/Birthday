//
//  PremiumView.swift
//  Birthday
//
//  Created by luckly on 2025/8/22.
//

import SwiftUI

struct PremiumView: View {
    @State private var selectedPlan: SubscriptionPlan = .yearly
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景色适配深浅模式
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 10) {
                            Text("choose_your_plan")
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            Text("unlock_premium_features")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 20)

                        // Subscription Plans
                        VStack(spacing: 16) {
                            ForEach(SubscriptionPlan.allCases, id: \.self) { plan in
                                SubscriptionCard(
                                    plan: plan,
                                    isSelected: selectedPlan == plan,
                                    onTap: { selectedPlan = plan }
                                )
                            }
                        }

                        // Features List
                        FeaturesList()

                        // Subscribe Button
                        Button(action: handleSubscription) {
                            Text("start_subscription")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(16)
                                .shadow(
                                    color: Color.blue.opacity(colorScheme == .dark ? 0.4 : 0.2),
                                    radius: 10,
                                    y: 5
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
                .scrollIndicators(.hidden)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: selectedPlan)
            }
        }
        .toolbar(.hidden, for: .tabBar)
        
        .background(Color(.systemGroupedBackground))
    }

    // 计算属性：主要文字颜色
    // private var primaryTextColor: Color {
    //     colorScheme == .dark ? .white : .primary
    // }

    // 计算属性：次要文字颜色
    private var secondaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.7) : .secondary
    }

    private func handleSubscription() {
        // 这里处理订阅逻辑
        print("订阅计划: \(selectedPlan)")
    }
}

struct SubscriptionCard: View {
    let plan: SubscriptionPlan
    let isSelected: Bool
    let onTap: () -> Void
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(plan.titleKey)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.primary)

                        // 推荐标签
                        if plan.isPopular {
                            Text("recommended")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule()
                                        .fill(Color.orange)
                                )
                        }
                    }

                    Text(plan.subtitleKey)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("currency_symbol")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        Text("\(plan.price)")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.primary)
                    }
                    Text(plan.periodKey)
                        .font(.system(size: 12))
                        .foregroundColor(Color(UIColor.tertiaryLabel))
                }
            }
            .padding(20)
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(strokeColor, lineWidth: isSelected ? 2 : 0)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // 计算属性：主要文字颜色
    private var primaryTextColor: Color {
        colorScheme == .dark ? .white : .primary
    }

    // 计算属性：次要文字颜色
    // private var secondaryTextColor: Color {
    //     colorScheme == .dark ? .white.opacity(0.7) : .secondary
    // }

    // 计算属性：三级文字颜色
    // private var tertiaryTextColor: Color {
    //     colorScheme == .dark ? .white.opacity(0.6) : Color(UIColor.tertiaryLabel)
    // }

    // 计算属性：卡片背景色
    private var cardBackgroundColor: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(
                colorScheme == .dark
                    ? Color.white.opacity(isSelected ? 0.15 : 0.08)
                    : Color.white.opacity(isSelected ? 1.0 : 0.8)
            )
            .shadow(
                color: colorScheme == .dark
                    ? Color.black.opacity(0.3)
                    : Color.black.opacity(0.1),
                radius: isSelected ? 8 : 3,
                y: isSelected ? 4 : 2
            )
    }

    // 计算属性：边框颜色
    private var strokeColor: Color {
        colorScheme == .dark ? Color.blue : Color.blue.opacity(0.8)
    }
}

struct FeaturesList: View {
    @Environment(\.colorScheme) var colorScheme

    let features = [
        ("checkmark.circle.fill", String(localized: "unlimited_storage")),
        ("star.fill", String(localized: "exclusive_analytics")),
        ("cloud.fill", String(localized: "icloud_sync")),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("included_features")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .padding(.bottom, 8)

            ForEach(features, id: \.1) { feature in
                HStack(spacing: 15) {
                    Image(systemName: feature.0)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                        .frame(width: 24)

                    Text(LocalizedStringKey(feature.1))
                        .font(.system(size: 16))
                        .foregroundColor(featureTextColor)

                    Spacer()
                }
            }
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
    }

    // 计算属性：主要文字颜色
    private var primaryTextColor: Color {
        colorScheme == .dark ? .white : .primary
    }

    // 计算属性：图标颜色
    private var iconColor: Color {
        colorScheme == .dark ? Color.green : Color.green.opacity(0.8)
    }

    // 计算属性：功能文字颜色
    private var featureTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.9) : .primary
    }

    // 计算属性：功能背景色
    private var featureBackgroundColor: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(
                colorScheme == .dark
                    ? Color.white.opacity(0.05)
                    : Color.white.opacity(0.7)
            )
            .shadow(
                color: colorScheme == .dark
                    ? Color.black.opacity(0.2)
                    : Color.black.opacity(0.08),
                radius: 5,
                y: 2
            )
    }
}

enum SubscriptionPlan: CaseIterable {
    case monthly
    case yearly
    case lifetime

    var titleKey: LocalizedStringKey {
        switch self {
        case .monthly: return "monthly_membership"
        case .yearly: return "yearly_membership"
        case .lifetime: return "lifetime_membership"
        }
    }

    var subtitleKey: LocalizedStringKey {
        switch self {
        case .monthly: return "billed_monthly"
        case .yearly: return "best_value"
        case .lifetime: return "one_time_payment"
        }
    }

    var price: Int {
        switch self {
        case .monthly: return 5
        case .yearly: return 42
        case .lifetime: return 89
        }
    }

    var periodKey: LocalizedStringKey {
        switch self {
        case .monthly: return "per_month"
        case .yearly: return "per_year"
        case .lifetime: return "one_time"
        }
    }

    var isPopular: Bool {
        return self == .yearly
    }
}

// 预览
struct PremiumView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            PremiumView()
                .preferredColorScheme(.dark)
                .previewDisplayName("深色模式")

            PremiumView()
                .preferredColorScheme(.light)
                .previewDisplayName("浅色模式")
        }
    }
}
