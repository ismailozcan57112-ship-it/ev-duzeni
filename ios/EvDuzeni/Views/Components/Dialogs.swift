import SwiftUI

struct AddEditRoomSheet: View {
    @Environment(\.dismiss) private var dismiss
    var roomToEdit: Room? = nil
    var onSave: (String) -> Void
    var onDelete: (() -> Void)? = nil
    
    @State private var name: String = ""
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(loc("room_name_hint"), text: $name)
                } header: {
                    Text(roomToEdit == nil ? loc("dialog_add_room") : loc("dialog_edit_room"))
                }
                
                if roomToEdit != nil {
                    Section {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            HStack {
                                Spacer()
                                Image(systemName: "trash")
                                Text(loc("btn_delete"))
                                Spacer()
                            }
                            .foregroundColor(AppColors.terracottaOrange)
                        }
                    }
                }
            }
            .navigationTitle(roomToEdit == nil ? loc("dialog_add_room") : loc("dialog_edit_room"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(loc("btn_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc("btn_save")) {
                        onSave(name)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .alert(loc("confirm_delete_title"), isPresented: $showingDeleteAlert) {
                Button(loc("btn_cancel"), role: .cancel) {}
                Button(loc("btn_delete"), role: .destructive) {
                    onDelete?()
                    dismiss()
                }
            } message: {
                Text(loc("confirm_delete_room_desc"))
            }
            .onAppear {
                if let r = roomToEdit {
                    name = r.displayName
                }
            }
        }
    }
}

struct AddEditTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    let rooms: [Room]
    var taskToEdit: ChoreTask? = nil
    var initialRoomId: UUID? = nil
    var onSave: (UUID, String, Int) -> Void
    var onDelete: (() -> Void)? = nil
    
    @State private var title: String = ""
    @State private var selectedRoomId: UUID = UUID()
    @State private var intervalDays: Int = 1
    @State private var customDaysText: String = "1"
    @State private var showingDeleteAlert = false
    
    private let intervals = [1, 2, 3, 7, 14, 30]
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(taskToEdit == nil ? loc("dialog_add_task") : loc("dialog_edit_task"))) {
                    TextField(loc("task_title_hint"), text: $title)
                    
                    if !rooms.isEmpty {
                        Picker(loc("select_room"), selection: $selectedRoomId) {
                            ForEach(rooms) { r in
                                Text(r.displayName).tag(r.id)
                            }
                        }
                    }
                }
                
                Section(header: Text(loc("recurrence_label"))) {
                    ForEach(intervals, id: \.self) { days in
                        HStack {
                            Text(intervalLabel(days))
                            Spacer()
                            if intervalDays == days {
                                Image(systemName: "checkmark")
                                    .foregroundColor(AppColors.sageGreen)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            intervalDays = days
                        }
                    }
                    
                    HStack {
                        Text(loc("custom_days_prompt"))
                        Spacer()
                        TextField("1-365", text: $customDaysText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .onChange(of: customDaysText) { newVal in
                                if let d = Int(newVal), (1...365).contains(d) {
                                    intervalDays = d
                                }
                            }
                    }
                }
                
                if taskToEdit != nil {
                    Section {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            HStack {
                                Spacer()
                                Image(systemName: "trash")
                                Text(loc("btn_delete"))
                                Spacer()
                            }
                            .foregroundColor(AppColors.terracottaOrange)
                        }
                    }
                }
            }
            .navigationTitle(taskToEdit == nil ? loc("dialog_add_task") : loc("dialog_edit_task"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(loc("btn_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(loc("btn_save")) {
                        onSave(selectedRoomId, title, intervalDays)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || rooms.isEmpty)
                }
            }
            .alert(loc("confirm_delete_title"), isPresented: $showingDeleteAlert) {
                Button(loc("btn_cancel"), role: .cancel) {}
                Button(loc("btn_delete"), role: .destructive) {
                    onDelete?()
                    dismiss()
                }
            } message: {
                Text(loc("confirm_delete_task_desc"))
            }
            .onAppear {
                if let t = taskToEdit {
                    title = t.displayTitle
                    selectedRoomId = t.roomId
                    intervalDays = t.intervalDays
                    customDaysText = "\(t.intervalDays)"
                } else if let initId = initialRoomId, rooms.contains(where: { $0.id == initId }) {
                    selectedRoomId = initId
                } else if let first = rooms.first {
                    selectedRoomId = first.id
                }
            }
        }
    }
    
    private func intervalLabel(_ days: Int) -> String {
        switch days {
        case 1: return loc("interval_daily")
        case 2: return loc("interval_2days")
        case 3: return loc("interval_3days")
        case 7: return loc("interval_weekly")
        case 14: return loc("interval_2weeks")
        case 30: return loc("interval_monthly")
        default: return locF("interval_custom", days)
        }
    }
}
