// Views/KidChecklistView.swift
// The main daily checklist screen for one kid profile.

import SwiftUI

struct KidChecklistView: View {
    let kidID: UUID
    @EnvironmentObject var store: FamilyStore

    // Grab the live kid from store (nil-safe)
    private var kid: KidProfile? { store.kids.first(where: { $0.id == kidID }) }

    @State private var showCelebration = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            if let kid = kid {
                ScrollView {
                    VStack(spacing: 20) {

                        // Header
                        HeaderView(kid: kid)

                        // Lock banner
                        LockBannerView(kid: kid)
                            .padding(.horizontal, 16)

                        // Progress bar
                        ProgressBarView(progress: kid.progress)
                            .padding(.horizontal, 16)

                        // Sections
                        ForEach(kid.sections.indices, id: \.self) { si in
                            let section = kid.sections[si]

                            VStack(alignment: .leading, spacing: 10) {
                                // Section header
                                HStack(spacing: 8) {
                                    Text(section.title)
                                        .font(AppTheme.titleFont(size: 17))
                                        .foregroundColor(AppTheme.deepBrown)
                                    Text(section.badge)
                                        .font(AppTheme.bodyFont(size: 11).weight(.bold))
                                        .foregroundColor(AppTheme.softBrown)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 3)
                                        .background(AppTheme.warmTan)
                                        .cornerRadius(20)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)

                                // Items
                                ForEach(section.items) { item in
                                    CheckRowView(item: item) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                            store.toggleItem(kidID: kidID, sectionID: section.id, itemID: item.id)
                                        }
                                        // Check if just fully completed
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                            if let k = store.kids.first(where: { $0.id == kidID }), k.isFullyUnlocked {
                                                triggerCelebration()
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                            }

                            // Divider between sections
                            if si < kid.sections.count - 1 {
                                SectionDivider()
                                    .padding(.horizontal, 16)
                            }
                        }

                        Spacer(minLength: 40)
                    }
                    .padding(.top, 8)
                }
            }

            // Celebration overlay
            if showCelebration {
                CelebrationOverlay(kidName: kid?.name ?? "")
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(10)
                    .onTapGesture { showCelebration = false }
            }
        }
        .navigationBarHidden(true)
    }

    private func triggerCelebration() {
        guard !showCelebration else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            showCelebration = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation { showCelebration = false }
        }
    }
}

// MARK: - Header

private struct HeaderView: View {
    let kid: KidProfile
    var body: some View {
        VStack(spacing: 4) {
            Text(kid.avatarEmoji)
                .font(.system(size: 48))
            Text(kid.name + "'s Day")
                .font(AppTheme.titleFont(size: 26))
                .foregroundColor(AppTheme.deepBrown)
            Text("Complete everything → unlock screens")
                .font(AppTheme.bodyFont(size: 14))
                .foregroundColor(AppTheme.lightText)
        }
        .padding(.top, 16)
    }
}

// MARK: - Lock Banner

private struct LockBannerView: View {
    let kid: KidProfile

    var body: some View {
        HStack(spacing: 12) {
            Text(kid.isFullyUnlocked ? "🔓" : "🔒")
                .font(.system(size: 28))

            VStack(alignment: .leading, spacing: 2) {
                Text(kid.isFullyUnlocked ? "Screens are unlocked! ✅" : "Screens are locked")
                    .font(AppTheme.bodyFont(size: 16).weight(.bold))
                    .foregroundColor(.white)

                Text(kid.isFullyUnlocked
                     ? "You earned it. Great work today."
                     : itemsLeftText(kid))
                    .font(AppTheme.bodyFont(size: 13))
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
        }
        .padding(16)
        .background(
            kid.isFullyUnlocked
                ? LinearGradient(colors: [Color(hex: "#5A7A55"), Color(hex: "#3A6A35")], startPoint: .leading, endPoint: .trailing)
                : LinearGradient(colors: [Color(hex: "#E07050"), Color(hex: "#C04030")], startPoint: .leading, endPoint: .trailing)
        )
        .cornerRadius(16)
        .shadow(color: (kid.isFullyUnlocked ? Color(hex: "#5A7A55") : Color(hex: "#C04030")).opacity(0.3), radius: 8, y: 4)
        .animation(.easeInOut(duration: 0.4), value: kid.isFullyUnlocked)
    }

    private func itemsLeftText(_ kid: KidProfile) -> String {
        let left = kid.totalItems - kid.completedItems
        if left == kid.totalItems { return "Finish your list to unlock after noon" }
        return "\(left) item\(left == 1 ? "" : "s") left to go!"
    }
}

// MARK: - Progress Bar

private struct ProgressBarView: View {
    let progress: Double
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 50)
                    .fill(AppTheme.warmTan)
                    .frame(height: 12)

                RoundedRectangle(cornerRadius: 50)
                    .fill(
                        LinearGradient(colors: [Color(hex: "#8FAF8A"), Color(hex: "#5A7A55")],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: geo.size.width * CGFloat(progress), height: 12)
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progress)
            }
        }
        .frame(height: 12)
    }
}

// MARK: - Section Divider

private struct SectionDivider: View {
    var body: some View {
        HStack {
            Rectangle().fill(AppTheme.warmTan).frame(height: 1)
            Text("then, before noon")
                .font(AppTheme.bodyFont(size: 11).weight(.bold))
                .foregroundColor(AppTheme.softBrown)
                .fixedSize()
                .textCase(.uppercase)
                .tracking(0.5)
            Rectangle().fill(AppTheme.warmTan).frame(height: 1)
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Celebration Overlay

private struct CelebrationOverlay: View {
    let kidName: String
    var body: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()

            VStack(spacing: 8) {
                Text("🎉")
                    .font(.system(size: 64))
                Text("Screens unlocked!")
                    .font(AppTheme.titleFont(size: 28))
                    .foregroundColor(.white)
                Text("\(kidName), you earned it!")
                    .font(AppTheme.bodyFont(size: 16))
                    .foregroundColor(.white.opacity(0.85))
                Text("Tap anywhere to close")
                    .font(AppTheme.bodyFont(size: 13))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.top, 8)
            }
            .padding(36)
            .background(
                LinearGradient(colors: [Color(hex: "#5A7A55"), Color(hex: "#3A6A35")],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(28)
            .shadow(radius: 24)
            .padding(40)
        }
    }
}
