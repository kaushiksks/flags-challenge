import SwiftUI

struct OptionRow: View {
    let country: Country
    let isSelected: Bool
    let isCorrect: Bool
    let isWrongSelection: Bool

    var body: some View {
        HStack {
            Text(country.country_name)
                .foregroundColor(.primary)
            Spacer()
        }
        .padding()
        .background(backgroundColor)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(borderColor, lineWidth: 2)
        )
        .padding(.horizontal)
    }

    private var backgroundColor: Color {
        if isCorrect {
            return Color.green.opacity(0.3)
        } else if isWrongSelection {
            return Color.red.opacity(0.3)
        } else if isSelected {
            return Color.blue.opacity(0.3)
        } else {
            return Color.clear
        }
    }

    private var borderColor: Color {
        if isCorrect {
            return .green
        } else if isWrongSelection {
            return .red
        } else if isSelected {
            return .blue
        } else {
            return .gray.opacity(0.3)
        }
    }
}

