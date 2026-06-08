// Views/ChangePINView.swift
// Lets parents set a new 4-digit PIN.

import SwiftUI

struct ChangePINView: View {
    @EnvironmentObject var store: FamilyStore
    @Environment(\.dismiss) var dismiss

    @State private var step: Step = .enterCurrent
    @State private var current = ""
    @State private var newPIN = ""
    @State private var confirmPIN = ""
    @State private var shakeCount = 0
    @State private var errorMessage = ""

    enum Step { case enterCurrent, enterNew, confirm }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    VStack(spacing: 8) {
                        Text("🔐")
                            .font(.system(size: 48))
                        Text(stepTitle)
                            .font(AppTheme.titleFont(size: 22))
                            .foregroundColor(AppTheme.deepBrown)
                    }

                    // Dots
                    HStack(spacing: 16) {
                        ForEach(0..<4, id: \.self) { i in
                            Circle()
                                .fill(i < currentField.count ? Color(hex: "#5A7A55") : AppTheme.warmTan)
                                .frame(width: 18, height: 18)
                        }
                    }
                    .modifier(ShakeEffect(animatableData: CGFloat(shakeCount)))
                    .animation(.spring(response: 0.2), value: currentField.count)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(AppTheme.bodyFont(size: 14).weight(.semibold))
                            .foregroundColor(Color(hex: "#C04030"))
                    }

                    NumpadView(pin: currentFieldBinding, maxLength: 4, onSubmit: advance)
                        .padding(.horizontal, 60)

                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            .navigationTitle("Change PIN")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var stepTitle: String {
        switch step {
        case .enterCurrent: return "Enter current PIN"
        case .enterNew:     return "Enter new PIN"
        case .confirm:      return "Confirm new PIN"
        }
    }

    private var currentField: String {
        switch step {
        case .enterCurrent: return current
        case .enterNew:     return newPIN
        case .confirm:      return confirmPIN
        }
    }

    private var currentFieldBinding: Binding<String> {
        switch step {
        case .enterCurrent: return $current
        case .enterNew:     return $newPIN
        case .confirm:      return $confirmPIN
        }
    }

    private func advance() {
        switch step {
        case .enterCurrent:
            if store.verifyPIN(current) {
                step = .enterNew
                errorMessage = ""
            } else {
                errorMessage = "Incorrect PIN"
                shakeCount += 1
                current = ""
            }
        case .enterNew:
            if newPIN.count == 4 {
                step = .confirm
                errorMessage = ""
            }
        case .confirm:
            if confirmPIN == newPIN {
                store.parentPIN = newPIN
                dismiss()
            } else {
                errorMessage = "PINs don't match — try again"
                shakeCount += 1
                confirmPIN = ""
                newPIN = ""
                step = .enterNew
            }
        }
    }
}
