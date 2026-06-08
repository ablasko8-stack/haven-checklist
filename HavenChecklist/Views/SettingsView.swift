// Views/SettingsView.swift
// Parent settings panel: manage kid profiles, change PIN, manual reset.

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: FamilyStore
    let onLock: () -> Void

    @State private var showAddKid = false
    @State private var showChangePIN = false
    @State private var kidToDelete: KidProfile?
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                List {
                    // KIDS section
                    Section {
                        ForEach(store.kids) { kid in
                            NavigationLink(destination: EditKidView(kidID: kid.id)) {
                                HStack(spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Color(hex: kid.colorHex).opacity(0.25))
                                            .frame(width: 44, height: 44)
                                        Text(kid.avatarEmoji)
                                            .font(.system(size: 24))
                                    }
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(kid.name)
                                            .font(AppTheme.bodyFont(size: 16).weight(.semibold))
                                            .foregroundColor(AppTheme.textColor)
                                        Text("\(kid.completedItems)/\(kid.totalItems) done today")
                                            .font(AppTheme.bodyFont(size: 12))
                                            .foregroundColor(AppTheme.lightText)
                                    }
                                }
                            }
                        }
                        .onDelete { offsets in
                            if let i = offsets.first {
                                kidToDelete = store.kids[i]
                                showDeleteConfirm = true
                            }
                        }

                        Button {
                            showAddKid = true
                        } label: {
                            Label("Add a kid", systemImage: "plus.circle")
                                .foregroundColor(Color(hex: "#5A7A55"))
                                .font(AppTheme.bodyFont(size: 15).weight(.semibold))
                        }
                    } header: {
                        Text("Kids").font(AppTheme.bodyFont(size: 12))
                    }

                    // TOOLS section
                    Section {
                        Button {
                            withAnimation {
                                store.kids.indices.forEach { i in
                                    store.kids[i].sections = KidProfile.defaultSections()
                                    store.kids[i].lastResetDate = Calendar.current.startOfDay(for: Date())
                                }
                                store.save()
                            }
                        } label: {
                            Label("Reset all lists now", systemImage: "arrow.counterclockwise")
                                .foregroundColor(AppTheme.softBrown)
                                .font(AppTheme.bodyFont(size: 15))
                        }

                        Button {
                            showChangePIN = true
                        } label: {
                            Label("Change parent PIN", systemImage: "lock.rotation")
                                .foregroundColor(AppTheme.textColor)
                                .font(AppTheme.bodyFont(size: 15))
                        }
                    } header: {
                        Text("Tools").font(AppTheme.bodyFont(size: 12))
                    }

                    // LOCK section
                    Section {
                        Button {
                            onLock()
                        } label: {
                            Label("Lock settings", systemImage: "lock.fill")
                                .foregroundColor(Color(hex: "#C04030"))
                                .font(AppTheme.bodyFont(size: 15))
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showAddKid) { AddKidView() }
        .sheet(isPresented: $showChangePIN) { ChangePINView() }
        .alert("Delete \(kidToDelete?.name ?? "this kid")?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) {
                if let kid = kidToDelete { store.deleteKid(id: kid.id) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Their checklist progress will be removed. This can't be undone.")
        }
    }
}
