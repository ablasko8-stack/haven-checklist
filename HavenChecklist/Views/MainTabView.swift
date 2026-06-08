// Views/MainTabView.swift
// Bottom tab bar: one tab per kid + a Settings tab (PIN-protected).

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var store: FamilyStore
    @State private var showPINGate = false
    @State private var pendingSettingsOpen = false
    @State private var settingsUnlocked = false

    var body: some View {
        TabView {
            // One tab per kid
            ForEach(store.kids) { kid in
                KidChecklistView(kidID: kid.id)
                    .tabItem {
                        Label {
                            Text(kid.name)
                        } icon: {
                            Text(kid.avatarEmoji)
                        }
                    }
                    .tag(kid.id)
            }

            // Settings tab — PIN protected
            SettingsGateView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .accentColor(Color(hex: "#5A7A55"))
    }
}
