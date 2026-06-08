// Components/CheckRowView.swift
// A single tappable checklist row used in KidChecklistView.

import SwiftUI

struct CheckRowView: View {
    let item: ChecklistItem
    let onTap: () -> Void

    @State private var bouncing = false

    var body: some View {
        Button(action: {
            bouncing = true
            onTap()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { bouncing = false }
        }) {
            HStack(spacing: 14) {

                // Checkbox
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(item.isCompleted ? Color(hex: "#5A7A55") : AppTheme.cream)
                        .frame(width: 28, height: 28)
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(item.isCompleted ? Color(hex: "#5A7A55") : AppTheme.warmTan, lineWidth: 2.5)
                        .frame(width: 28, height: 28)
                    if item.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                            .scaleEffect(bouncing ? 1.3 : 1.0)
                            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: bouncing)
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: item.isCompleted)

                // Emoji
                Text(item.emoji)
                    .font(.system(size: 26))

                // Text
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(AppTheme.bodyFont(size: 15).weight(.bold))
                        .foregroundColor(item.isCompleted ? Color(hex: "#5A7A55") : AppTheme.textColor)
                        .strikethrough(item.isCompleted, color: Color(hex: "#8FAF8A"))
                        .animation(.easeInOut(duration: 0.2), value: item.isCompleted)

                    Text(item.subtitle)
                        .font(AppTheme.bodyFont(size: 12))
                        .foregroundColor(AppTheme.lightText)
                }

                Spacer()
            }
            .padding(14)
            .background(item.isCompleted ? Color(hex: "#F4FAF3") : .white)
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(item.isCompleted ? Color(hex: "#8FAF8A") : Color.clear, lineWidth: 1.5)
            )
            .shadow(color: Color(AppTheme.textColor).opacity(0.06), radius: 4, y: 2)
            .animation(.easeInOut(duration: 0.2), value: item.isCompleted)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Scale press style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
