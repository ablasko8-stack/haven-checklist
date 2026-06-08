// Models/Models.swift
// All data models for the app. Codable so they persist via UserDefaults/JSON.

import Foundation
import SwiftUI

// MARK: - ChecklistItem

struct ChecklistItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var subtitle: String
    var emoji: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, subtitle: String, emoji: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.emoji = emoji
        self.isCompleted = isCompleted
    }
}

// MARK: - Section

struct ChecklistSection: Identifiable, Codable {
    let id: UUID
    var title: String
    var badge: String
    var items: [ChecklistItem]

    init(id: UUID = UUID(), title: String, badge: String, items: [ChecklistItem]) {
        self.id = id
        self.title = title
        self.badge = badge
        self.items = items
    }

    var completedCount: Int { items.filter(\.isCompleted).count }
    var isComplete: Bool { items.allSatisfy(\.isCompleted) }
}

// MARK: - KidProfile

struct KidProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var avatarEmoji: String
    var colorHex: String          // stored as hex string for Codable
    var sections: [ChecklistSection]
    var lastResetDate: Date

    init(id: UUID = UUID(),
         name: String,
         avatarEmoji: String = "⭐️",
         colorHex: String = "#8FAF8A") {
        self.id = id
        self.name = name
        self.avatarEmoji = avatarEmoji
        self.colorHex = colorHex
        self.sections = KidProfile.defaultSections()
        self.lastResetDate = Calendar.current.startOfDay(for: Date())
    }

    // Total items across all sections
    var totalItems: Int { sections.reduce(0) { $0 + $1.items.count } }
    var completedItems: Int { sections.reduce(0) { $0 + $1.completedCount } }
    var isFullyUnlocked: Bool { sections.allSatisfy(\.isComplete) }
    var progress: Double {
        guard totalItems > 0 else { return 0 }
        return Double(completedItems) / Double(totalItems)
    }

    // MARK: Default checklist content
    static func defaultSections() -> [ChecklistSection] {
        [
            ChecklistSection(
                title: "☀️ The Morning Five",
                badge: "Do these first",
                items: [
                    ChecklistItem(title: "Make the bed",          subtitle: "Pillows straight, blankets smooth",     emoji: "🛏️"),
                    ChecklistItem(title: "Brush teeth & wash up", subtitle: "Face washed, hair sorted",              emoji: "🪥"),
                    ChecklistItem(title: "Get dressed for the day",subtitle: "Real clothes — not pajamas!",          emoji: "👕"),
                    ChecklistItem(title: "Tidy the bedroom",      subtitle: "Floor clear, things put away",          emoji: "✨"),
                    ChecklistItem(title: "Eat breakfast at the table", subtitle: "Seated, no screens while eating",  emoji: "🥣"),
                ]
            ),
            ChecklistSection(
                title: "🔓 Unlock the Gate",
                badge: "All 4 required",
                items: [
                    ChecklistItem(title: "30 minutes of reading",          subtitle: "A real book — your choice",                     emoji: "📚"),
                    ChecklistItem(title: "30 minutes of sport or hobby",   subtitle: "Move your body, do something you love",         emoji: "⚽"),
                    ChecklistItem(title: "Ask: \"How can I help today?\"", subtitle: "Find Mom or Dad and actually ask",              emoji: "🤝"),
                    ChecklistItem(title: "Outside time",                   subtitle: "Real outside — fresh air, feet on the ground",  emoji: "🌿"),
                ]
            )
        ]
    }
}

// MARK: - Avatar options (used in profile creation)

struct AvatarOption: Identifiable {
    let id = UUID()
    let emoji: String
}

struct ColorOption: Identifiable {
    let id = UUID()
    let hex: String
    let label: String
}

enum AppConstants {
    static let avatarOptions: [AvatarOption] = [
        "⭐️","🌟","🦁","🐻","🐼","🦊","🐸","🦋","🌸","🚀","⚽","🎸"
    ].map { AvatarOption(emoji: $0) }

    static let colorOptions: [ColorOption] = [
        ColorOption(hex: "#8FAF8A", label: "Sage"),
        ColorOption(hex: "#A8C8E8", label: "Sky"),
        ColorOption(hex: "#E8A87C", label: "Peach"),
        ColorOption(hex: "#C4956A", label: "Tan"),
        ColorOption(hex: "#B5A0D0", label: "Lavender"),
        ColorOption(hex: "#F0C060", label: "Gold"),
        ColorOption(hex: "#E89090", label: "Rose"),
        ColorOption(hex: "#90C8C0", label: "Teal"),
    ]

    // Parent PIN — stored in UserDefaults, default is "1234"
    static let defaultPIN = "1234"
    static let pinKey     = "parentPIN"
}
