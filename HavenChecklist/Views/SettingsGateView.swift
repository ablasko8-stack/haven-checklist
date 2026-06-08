// Views/SettingsGateView.swift
// PIN entry screen that guards the settings panel.
// The PIN defaults to "1234" and can be changed inside settings.

import SwiftUI

struct SettingsGateView: View {
    @EnvironmentObject var store: FamilyStore
    @State private var isUnlocked = false
    @State private var pin = ""
    @State private var shakeCount = 0
    @State private var showError = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            if isUnlocked {
                SettingsView(onLock: { isUnlocked = false })
            } else {
                PINEntryView(
                    pin: $pin,
                    shakeCount: shakeCount,
                    showError: showError,
                    onSubmit: verifyPIN
                )
            }
        }
    }

    private func verifyPIN() {
        if store.verifyPIN(pin) {
            isUnlocked = true
            pin = ""
            showError = false
        } else {
            pin = ""
            showError = true
            shakeCount += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { showError = false }
        }
    }
}

// MARK: - PIN Entry UI

struct PINEntryView: View {
    @Binding var pin: String
    let shakeCount: Int
    let showError: Bool
    let onSubmit: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 8) {
                Text("⚙️")
                    .font(.system(size: 52))
                Text("Parent Settings")
                    .font(AppTheme.titleFont(size: 26))
                    .foregroundColor(AppTheme.deepBrown)
                Text("Enter your PIN to continue")
                    .font(AppTheme.bodyFont(size: 15))
                    .foregroundColor(AppTheme.lightText)
            }

            // PIN dots
            HStack(spacing: 16) {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(i < pin.count ? Color(hex: "#5A7A55") : AppTheme.warmTan)
                        .frame(width: 18, height: 18)
                        .animation(.spring(response: 0.2), value: pin.count)
                }
            }
            .modifier(ShakeEffect(animatableData: CGFloat(shakeCount)))

            if showError {
                Text("Incorrect PIN. Try again.")
                    .font(AppTheme.bodyFont(size: 14).weight(.semibold))
                    .foregroundColor(Color(hex: "#C04030"))
                    .transition(.opacity)
            }

            // Numpad
            NumpadView(pin: $pin, maxLength: 4, onSubmit: onSubmit)
                .padding(.horizontal, 60)

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Numpad

struct NumpadView: View {
    @Binding var pin: String
    let maxLength: Int
    let onSubmit: () -> Void

    private let keys: [[String] ] = [
        ["1","2","3"],
        ["4","5","6"],
        ["7","8","9"],
        ["⌫","0","✓"]
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            handleKey(key)
                        } label: {
                            Text(key)
                                .font(AppTheme.bodyFont(size: 22).weight(.semibold))
                                .foregroundColor(key == "✓" ? .white : AppTheme.deepBrown)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(
                                    key == "✓"
                                        ? Color(hex: "#5A7A55")
                                        : key == "⌫"
                                            ? AppTheme.warmTan
                                            : .white
                                )
                                .cornerRadius(12)
                                .shadow(color: AppTheme.textColor.opacity(0.07), radius: 3, y: 2)
                        }
                    }
                }
            }
        }
    }

    private func handleKey(_ key: String) {
        switch key {
        case "⌫":
            if !pin.isEmpty { pin.removeLast() }
        case "✓":
            onSubmit()
        default:
            if pin.count < maxLength { pin += key }
            if pin.count == maxLength { onSubmit() }
        }
    }
}

// MARK: - Shake modifier

struct ShakeEffect: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        let angle = sin(animatableData * .pi * 6) * 8
        return ProjectionTransform(CGAffineTransform(translationX: angle, y: 0))
    }
}
