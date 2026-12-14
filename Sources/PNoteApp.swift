import SwiftUI

@main
struct PNoteApp: App {
    @StateObject private var store = PNoteStore()

    var body: some Scene {
        WindowGroup {
            LibraryView()
                .environmentObject(store)
        }
    }
}
