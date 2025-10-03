//
//  AddEventView.swift
//  Birthday
//
//  Created by luckly on 2025/9/6.
//

import SwiftUI

struct AddEventView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    let store: EventStore
    @Binding var showAddEventView: Bool

    @Binding var selectedDate: Date

    @State private var name = ""

    @State private var note = ""

    //不直接使用selectedDate，而是使用selectedDate的计算属性，以免引起其他视图的变化
    private var birthdayDate: Date {
        get { selectedDate }
        set { selectedDate = newValue }
    }
    

    var body: some View {
        NavigationStack {
            ScrollView {
                // Form content
                VStack(spacing: adaptiveManager.spacing(20)) {
                    nameView
                    birthdayView
                    noteView
                }
                .padding(.horizontal)
            }
            .navigationTitle("添加生日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        showAddEventView = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16)))
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        store.addEvent(name: name, birthdayDate: birthdayDate, note: note)
                        showAddEventView = false
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                    .foregroundColor(name.isEmpty ? .secondary : .accentColor)
                    .disabled(name.isEmpty)
                }
            }
            .background(Color(.systemGroupedBackground))
        }
    }
}

// MARK: - 子视图

private extension AddEventView {
    var nameView: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
            Label {
                Text("姓名")
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .regular))
                    .foregroundColor(.secondary) // 文字颜色
            } icon: {
                Image(systemName: "person.fill")
                    .foregroundColor(.blue) // 图标颜色
            }

            TextField("请输入姓名", text: $name)
                .textFieldStyle(CustomTextFieldStyle(adaptiveManager: adaptiveManager))
                .font(.system(size: adaptiveManager.fontSize(16)))
                .autocapitalization(.words)
                .disableAutocorrection(true)
        }
    }

    var birthdayView: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(12)) {
            Label {
                Text("生日日期")
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .regular))
                    .foregroundColor(.secondary) // 文字颜色
            } icon: {
                Image(systemName: "calendar.badge.plus")
                    .foregroundColor(.blue) // 图标颜色
            }

            DatePicker("", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .font(.system(size: adaptiveManager.fontSize(16)))
                .padding(adaptiveManager.spacing(12))
                .background(Color(.systemBackground))
                .cornerRadius(adaptiveManager.spacing(12))
                .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        }
    }

    var noteView: some View {
        VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
            Label {
                Text("备注")
                    .font(.system(size: adaptiveManager.fontSize(14), weight: .regular))
                    .foregroundColor(.secondary) // 文字颜色
            } icon: {
                Image(systemName: "note.text")
                    .foregroundColor(.blue) // 图标颜色
            }
            TextField("添加备注信息 ", text: $note, axis: .vertical)
                .textFieldStyle(CustomTextFieldStyle(adaptiveManager: adaptiveManager))
                .font(.system(size: adaptiveManager.fontSize(16)))
                .lineLimit(3 ... 6)
                .autocapitalization(.sentences)
        }
    }
}

// MARK: - Custom TextField Style

struct CustomTextFieldStyle: TextFieldStyle {
    let adaptiveManager: AdaptiveLayoutManager

    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(adaptiveManager.spacing(12))
            .background(Color(.systemBackground))
            .cornerRadius(adaptiveManager.spacing(12))
            .overlay(
                RoundedRectangle(cornerRadius: adaptiveManager.spacing(12))
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
