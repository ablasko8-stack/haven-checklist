// Views/RootView.swift
// Decides what to show: onboarding (no kids) vs main tab interface.

import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: FamilyStore
    @State private var showAddFirstKid = false

    var body: some View {
        Group {
            if store.kids.isEmpty {
                WelcomeView()
            } else {
                MainTabView()
            }
        }
        .animation(.easeInOut, value: store.kids.isEmpty)
    }
}
