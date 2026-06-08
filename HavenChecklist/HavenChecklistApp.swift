// HavenChecklistApp.swift
// Entry point for the Haven Daily Checklist app.

import SwiftUI

@main
struct HavenChecklistApp: App {

    @StateObject private var store = FamilyStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
