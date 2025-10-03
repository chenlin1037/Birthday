import SwiftUI
import Foundation

struct BirthdayEditView: View {
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @Environment(\.dismiss) private var dismiss
    
    let event: BirthdayEventModel
    let onSave: (BirthdayEventModel) -> Void
    
    // Edit mode states
    @State private var editedName: String
    @State private var editedBirthdayDate: Date
    @State private var editedNote: String
    @State private var showingSaveError = false
    @State private var saveErrorMessage = ""
    
    init(event: BirthdayEventModel, onSave: @escaping (BirthdayEventModel) -> Void) {
        self.event = event
        self.onSave = onSave
        self._editedName = State(initialValue: event.name)
        self._editedBirthdayDate = State(initialValue: event.birthdayDate)
        self._editedNote = State(initialValue: event.note)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: adaptiveManager.spacing(24)) {
                    // 头像预览区域
                    headerPreviewSection
                    
                    // 编辑表单
                    editingForm
                    

                }
                .padding(.horizontal)
                .padding(.top, 0)
            }
            .background(Color(.systemGroupedBackground))
            .alert("error.save_failed", isPresented: $showingSaveError) {
                Button("common.ok", role: .cancel) { }
            } message: {
                Text(saveErrorMessage)
            }
            .navigationTitle("编辑生日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("common.cancel") {
                        cancelEditing()
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("common.save") {
                        saveChanges()
                    }
                    .font(.system(size: adaptiveManager.fontSize(16), weight: .semibold))
                    .disabled(!isValidInput)
                }
            }
        }
        .toolbar(.hidden, for: .tabBar)
    }
}

// MARK: - View Components
private extension BirthdayEditView {
    
    @ViewBuilder
    var headerPreviewSection: some View {
        VStack(spacing: adaptiveManager.spacing(16)) {
            // 预览头像
            ZStack {
                Circle()
                    .fill(.blue.opacity(0.2))
                    .frame(width: adaptiveManager.width(80), height: adaptiveManager.height(80))
                
                Text(String(editedName.isEmpty ? "?" : editedName.prefix(1)).uppercased())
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
                
                TextField("请输入姓名", text: $editedName)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: adaptiveManager.fontSize(16)))
            }
            .padding(adaptiveManager.spacing(20))
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
            
            // 生日日期编辑
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: adaptiveManager.fontSize(16)))
                        .foregroundStyle(.blue)
                    
                    Text("生日日期")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                        .foregroundStyle(.primary)
                    
                    Spacer()
                }
                
                DatePicker(
                    "",
                    selection: $editedBirthdayDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.compact)
                .font(.system(size: adaptiveManager.fontSize(16)))
            }
            .padding(adaptiveManager.spacing(20))
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
            
            
            
            // 备注编辑
            VStack(alignment: .leading, spacing: adaptiveManager.spacing(8)) {
                HStack {
                    Image(systemName: "note.text")
                        .font(.system(size: adaptiveManager.fontSize(16)))
                        .foregroundStyle(.blue)
                    
                    Text("备注")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                        .foregroundStyle(.primary)
                    
                    Spacer()
                }
                
                TextField("添加备注信息", text: $editedNote, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: adaptiveManager.fontSize(16)))
                    .lineLimit(3...6)
            }
            .padding(adaptiveManager.spacing(20))
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(16)))
        }
    }
    
  
}

// MARK: - Computed Properties
private extension BirthdayEditView {
    
    var isValidInput: Bool {
        let trimmedName = editedName.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty && trimmedName.count <= 50
    }
    
    var hasChanges: Bool {
        return editedName != event.name ||
               editedBirthdayDate != event.birthdayDate ||
               editedNote != event.note
    }
}

// MARK: - Actions
private extension BirthdayEditView {
    
    func cancelEditing() {
        // 添加触觉反馈
        // 添加触觉反馈
        // let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        // impactFeedback.impactOccurred()
        
        dismiss()
    }
    
    func saveChanges() {
        // 验证输入
        guard isValidInput else {
            saveErrorMessage = "姓名不能为空且不能超过50个字符"
            showingSaveError = true
            return
        }
        
        // 检查是否有更改
        guard hasChanges else {
            // 没有更改，直接关闭
            dismiss()
            return
        }
        
        // 创建更新后的事件模型
        let updatedEvent = BirthdayEventModel(
            id: event.id,
            name: editedName.trimmingCharacters(in: .whitespacesAndNewlines),
            birthdayDate: editedBirthdayDate,
            note: editedNote.trimmingCharacters(in: .whitespacesAndNewlines),
        )
        
        // 调用保存回调
        onSave(updatedEvent)
        
        // 成功保存后关闭视图
        dismiss()
    }
}

// MARK: - Preview
#Preview {
    BirthdayEditView(
        event: testBirthdayEventModel,
        onSave: { _ in }
    )
    .environmentObject(AdaptiveLayoutManager.shared)
}
