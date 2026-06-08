// ViewModels/FamilyStore.swift
// Central ObservableObject that owns all kid profiles.
// Persists to UserDefaults as JSON and auto-resets checklists each new day.

import Foundation
import Combine

class FamilyStore: ObservableObject {

    // MARK: Published state
    @Published var kids: [KidProfile] = []
    @Published var selectedKidID: UUID?

    // MARK: Private
    private let kidsKey   = "kidsData_v1"
    private var timer: AnyCancellable?

    // MARK: Init
    init() {
        load()
        startMidnightTimer()
    }

    // MARK: - Persistence

    func save() {
        if let data = try? JSONEncoder().encode(kids) {
            UserDefaults.standard.set(data, forKey: kidsKey)
        }
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: kidsKey),
            let decoded = try? JSONDecoder().decode([KidProfile].self, from: data)
        else { return }
        kids = decoded
        resetIfNewDay()
    }

    // MARK: - Daily reset
    // Checks on launch and at midnight whether a new calendar day has started.

    func resetIfNewDay() {
        let today = Calendar.current.startOfDay(for: Date())
        for i in kids.indices {
            if kids[i].lastResetDate < today {
                kids[i].sections = KidProfile.defaultSections()
                kids[i].lastResetDate = today
            }
        }
        save()
    }

    private func startMidnightTimer() {
        // Fire shortly after midnight every day
        let now = Date()
        let tomorrow = Calendar.current.startOfDay(for: now.addingTimeInterval(86400))
        let secondsUntilMidnight = tomorrow.timeIntervalSince(now) + 5

        DispatchQueue.main.asyncAfter(deadline: .now() + secondsUntilMidnight) { [weak self] in
            self?.resetIfNewDay()
            // Re-schedule for the next midnight
            self?.startMidnightTimer()
        }
    }

    // MARK: - Profile management

    func addKid(_ kid: KidProfile) {
        kids.append(kid)
        if kids.count == 1 { selectedKidID = kid.id }
        save()
    }

    func deleteKid(id: UUID) {
        kids.removeAll { $0.id == id }
        if selectedKidID == id { selectedKidID = kids.first?.id }
        save()
    }

    func updateKid(_ kid: KidProfile) {
        if let i = kids.firstIndex(where: { $0.id == kid.id }) {
            kids[i] = kid
            save()
        }
    }

    // MARK: - Checklist actions

    /// Toggle a specific item for a specific kid.
    func toggleItem(kidID: UUID, sectionID: UUID, itemID: UUID) {
        guard
            let ki = kids.firstIndex(where: { $0.id == kidID }),
            let si = kids[ki].sections.firstIndex(where: { $0.id == sectionID }),
            let ii = kids[ki].sections[si].items.firstIndex(where: { $0.id == itemID })
        else { return }

        kids[ki].sections[si].items[ii].isCompleted.toggle()
        save()
    }

    // MARK: - PIN management

    var parentPIN: String {
        get { UserDefaults.standard.string(forKey: AppConstants.pinKey) ?? AppConstants.defaultPIN }
        set { UserDefaults.standard.set(newValue, forKey: AppConstants.pinKey) }
    }

    func verifyPIN(_ input: String) -> Bool {
        input == parentPIN
    }
}
