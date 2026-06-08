// Views/AddKidView.swift + EditKidView.swift
// Sheets for creating and editing kid profiles.

import SwiftUI

// MARK: - Add Kid

struct AddKidView: View {
    @EnvironmentObject var store: FamilyStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var selectedEmoji = AppConstants.avatarOptions[0].emoji
    @State private var selectedColor = AppConstants.colorOptions[0].hex

    var body: some View {
        NavigationView {
            KidFormView(
                name: $name,
                selectedEmoji: $selectedEmoji,
                selectedColor: $selectedColor
            )
            .navigationTitle("Add a Kid")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let kid = KidProfile(name: name.isEmpty ? "Kid" : name,
                                            avatarEmoji: selectedEmoji,
                                            colorHex: selectedColor)
                        store.addKid(kid)
                        dismiss()
                    }
                    .font(.body.weight(.bold))
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Kid

struct EditKidView: View {
    let kidID: UUID
    @EnvironmentObject var store: FamilyStore
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var selectedEmoji = ""
    @State private var selectedColor = ""
    @State private var loaded = false

    var body: some View {
        KidFormView(
            name: $name,
            selectedEmoji: $selectedEmoji,
            selectedColor: $selectedColor
        )
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if var kid = store.kids.first(where: { $0.id == kidID }) {
                        kid.name = name.isEmpty ? "Kid" : name
                        kid.avatarEmoji = selectedEmoji
                        kid.colorHex = selectedColor
                        store.updateKid(kid)
                    }
                    dismiss()
                }
                .font(.body.weight(.bold))
            }
        }
        .onAppear {
            guard !loaded, let kid = store.kids.first(where: { $0.id == kidID }) else { return }
            name = kid.name
            selectedEmoji = kid.avatarEmoji
            selectedColor = kid.colorHex
            loaded = true
        }
    }
}

// MARK: - Shared Form

struct KidFormView: View {
    @Binding var name: String
    @Binding var selectedEmoji: String
    @Binding var selectedColor: String

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            Form {
                // Preview
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: selectedColor).opacity(0.25))
                                    .frame(width: 72, height: 72)
                                Text(selectedEmoji)
                                    .font(.system(size: 40))
                            }
                            Text(name.isEmpty ? "Name" : name)
                                .font(AppTheme.bodyFont(size: 15).weight(.semibold))
                                .foregroundColor(AppTheme.lightText)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }

                // Name
                Section("Name") {
                    TextField("e.g. Kaden", text: $name)
                        .font(AppTheme.bodyFont(size: 16))
                }

                // Emoji
                Section("Avatar") {
                    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 6), spacing: 12) {
                        ForEach(AppConstants.avatarOptions) { option in
                            Button {
                                selectedEmoji = option.emoji
                            } label: {
                                Text(option.emoji)
                                    .font(.system(size: 28))
                                    .padding(6)
                                    .background(selectedEmoji == option.emoji
                                                ? Color(hex: "#5A7A55").opacity(0.2)
                                                : Color.clear)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Color
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 8), spacing: 10) {
                        ForEach(AppConstants.colorOptions) { option in
                            Button {
                                selectedColor = option.hex
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color(hex: option.hex))
                                        .frame(width: 34, height: 34)
                                    if selectedColor == option.hex {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
        }
    }
}
