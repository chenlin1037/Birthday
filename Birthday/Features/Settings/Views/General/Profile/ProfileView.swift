//
// ProfileView.swift
// Birthday
// Created by luckly on 2025/8/23.
//

import SwiftUI

struct ProfileView: View {
    @State private var pickerYear = Calendar.current.component(.year, from: Date())
    @State private var pickerMonth = Calendar.current.component(.month, from: Date())
    @State private var pickerDay = Calendar.current.component(.day, from: Date())
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager

    @AppStorage("profileName") private var profileName: String = ""
    @AppStorage("profileBirthdayDate") private var profileBirthdayTimestamp: Double = Date().timeIntervalSince1970

    private var profile: ProfileModel {
        get {
            ProfileModel(name: profileName, birthdayDate: Date(timeIntervalSince1970: profileBirthdayTimestamp))
        }
        set {
            profileName = newValue.name
            profileBirthdayTimestamp = newValue.birthdayDate.timeIntervalSince1970
        }
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: adaptiveManager.spacing(20)) {
                    headerPreviewSection

                    editingForm
                }
                .padding(.horizontal, adaptiveManager.spacing(16))
                .padding(.top, adaptiveManager.spacing(20))
            }
            .background(Color(.systemBackground))
            .toolbar(.hidden, for: .tabBar)
        }
    }

    // MARK: - Section

    @ViewBuilder
    var headerPreviewSection: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            // 预览头像
            ZStack {
                // 主头像背景
                Circle()
                    .fill(.blue.opacity(0.2))
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.height(80))

                Text(String(profile.name.isEmpty ? "X" : profile.name.prefix(1)).uppercased())
                    .font(.system(size: adaptiveManager.fontSize(32), weight: .bold, design: .rounded))
                    .foregroundStyle(.blue)
            }
        }
    }

    @ViewBuilder
    var editingForm: some View {
        VStack(spacing: adaptiveManager.spacing(20)) {
            // 姓名编辑
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
                HStack {
                    Image(systemName: "person")
                        .font(.system(size: adaptiveManager.fontSize(16)))
                        .foregroundStyle(.blue)

                    Text("姓名")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                        .foregroundStyle(.primary)

                    Spacer()
                }

                TextField("请输入姓名", text: $profileName)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: adaptiveManager.fontSize(16)))
            }
            //圆角矩形
            .cornerRadius(adaptiveManager.spacing(12))
            .padding(adaptiveManager.spacing(20))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                    .fill(Color(.systemGray6))
            )

            // 生日日期编辑
            DateselectView(
                selectedDate: Binding(
                    get: { Date(timeIntervalSince1970: profileBirthdayTimestamp) },
                    set: { profileBirthdayTimestamp = $0.timeIntervalSince1970 }
                ),
                pickerYear: $pickerYear,
                pickerMonth: $pickerMonth,
                pickerDay: $pickerDay
            )
            .padding(adaptiveManager.spacing(20))
            .background(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                    .fill(Color(.systemGray6))
                    )
        }
        .padding(.bottom, adaptiveManager.spacing(30))
    }
}
