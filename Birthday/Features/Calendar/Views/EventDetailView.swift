import SwiftUI
import Foundation

struct EventDetailView: View {
    let event: BirthdayEventModel
    
    // Callback for saving changes
    let onSave: ((BirthdayEventModel) -> Void)?
    let onDelete: ((BirthdayEventModel) -> Void)?
    
    // Use shared EventStore from environment
    @EnvironmentObject var eventStore: EventStore
    
    init(
        event: BirthdayEventModel,
        onSave: ((BirthdayEventModel) -> Void)? = nil,
        onDelete: ((BirthdayEventModel) -> Void)? = nil
    ) {
        self.event = event
        self.onSave = onSave
        self.onDelete = onDelete
    }
    
    var body: some View {
        BirthdayDetailView(
            event: event,
            store: eventStore,
            onDelete: onDelete,
            onSave: onSave
        )
        // .sheet(isPresented: $navigateToEditView) {
        //     if let onSave = onSave {
        //         BirthdayEditView(
        //             event: event,
        //             onSave: onSave
        //         )
        //         .presentationDetents([.fraction(0.75)])
        //     }
        // }
    }
}

// MARK: - Preview
#Preview {
    EventDetailView(event: testBirthdayEventModel)
        .environmentObject(AdaptiveLayoutManager.shared)
}
