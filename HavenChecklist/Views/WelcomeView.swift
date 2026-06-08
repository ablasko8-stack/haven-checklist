// Views/WelcomeView.swift
// First-launch screen shown when no profiles exist yet.

import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var store: FamilyStore
    @State private var showAdd = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 12) {
                    Text("🌅")
                        .font(.system(size: 72))

                    Text("Daily Check-In")
                        .font(AppTheme.titleFont(size: 34))
                        .foregroundColor(AppTheme.deepBrown)

                    Text("Complete everything.\nUnlock screens.")
                        .font(AppTheme.bodyFont(size: 17))
                        .foregroundColor(AppTheme.lightText)
                        .multilineTextAlignment(.center)
                }

                Spacer()

                VStack(spacing: 16) {
                    Button {
                        showAdd = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add your first kid")
                        }
                        .font(AppTheme.bodyFont(size: 18).weight(.bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color(hex: "#5A7A55"))
                        .cornerRadius(16)
                    }
                    .padding(.horizontal, 32)

                    Text("You can add more kids later in Settings")
                        .font(AppTheme.bodyFont(size: 13))
                        .foregroundColor(AppTheme.lightText)
                }

                Spacer()
            }
            .padding(.horizontal, 24)
        }
        .sheet(isPresented: $showAdd) {
            AddKidView()
        }
    }
}
