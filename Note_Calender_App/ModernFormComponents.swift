import SwiftUI

// MARK: - Shared Modern Form Components

struct ModernFormSection<Content: View>: View {
    let title: String
    let icon: String
    let gradientColors: [Color]
    let content: () -> Content

    init(title: String, icon: String, gradientColors: [Color] = [Color(hex: "#F59E0B"), Color(hex: "#FB923C")], @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.icon = icon
        self.gradientColors = gradientColors
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 32, height: 32)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(8)

                Text(title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()
            }

            content()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

struct ModernTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            TextField(placeholder, text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
        }
    }
}

struct ModernTextEditor: View {
    let title: String
    @Binding var text: String
    let placeholder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }

                TextEditor(text: $text)
                    .foregroundColor(.white)
                    .background(Color.clear)
                    .scrollContentBackground(.hidden)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .frame(minHeight: 100)
        }
    }
}

struct ModernToggle: View {
    let title: String
    @Binding var isOn: Bool
    let icon: String
    let tintColor: Color

    init(title: String, isOn: Binding<Bool>, icon: String, tintColor: Color = Color(hex: "#F59E0B")) {
        self.title = title
        self._isOn = isOn
        self.icon = icon
        self.tintColor = tintColor
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 24)

            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            Toggle("", isOn: $isOn)
                .tint(tintColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct ModernDatePicker: View {
    let title: String
    @Binding var selection: Date
    let icon: String
    let tintColor: Color

    init(title: String, selection: Binding<Date>, icon: String, tintColor: Color = Color(hex: "#F59E0B")) {
        self.title = title
        self._selection = selection
        self.icon = icon
        self.tintColor = tintColor
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 24)

            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            Spacer()

            DatePicker("", selection: $selection, displayedComponents: [.date, .hourAndMinute])
                .datePickerStyle(.compact)
                .tint(tintColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct ModernCategoryPicker: View {
    let title: String
    @Binding var selection: String
    let categories: [String]
    let tintColor: Color

    init(title: String, selection: Binding<String>, categories: [String], tintColor: Color = Color(hex: "#F59E0B")) {
        self.title = title
        self._selection = selection
        self.categories = categories
        self.tintColor = tintColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            HStack {
                Picker("Category", selection: $selection) {
                    ForEach(categories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .tint(tintColor)

                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct ModernRecurrencePicker: View {
    let title: String
    @Binding var selection: RecurrencePattern
    let tintColor: Color

    init(title: String, selection: Binding<RecurrencePattern>, tintColor: Color = Color(hex: "#F59E0B")) {
        self.title = title
        self._selection = selection
        self.tintColor = tintColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            HStack {
                Picker("Repeat", selection: $selection) {
                    ForEach(RecurrencePattern.allCases, id: \.self) { pattern in
                        Text(pattern.displayName).tag(pattern)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .tint(tintColor)

                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct ModernRecurrenceEndDate: View {
    let title: String
    @Binding var endDate: Date?
    let startDate: Date
    let tintColor: Color

    init(title: String, endDate: Binding<Date?>, startDate: Date, tintColor: Color = Color(hex: "#F59E0B")) {
        self.title = title
        self._endDate = endDate
        self.startDate = startDate
        self.tintColor = tintColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)

            HStack {
                if let endDate = endDate {
                    Text("Until \(endDate, style: .date)")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                } else {
                    Text("No end date")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.5))
                }

                Spacer()

                Button(endDate == nil ? "Set" : "Change") {
                    if endDate == nil {
                        endDate = Calendar.current.date(byAdding: .month, value: 1, to: startDate)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                .foregroundColor(tintColor)

                if endDate != nil {
                    Button("Clear") {
                        endDate = nil
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .foregroundColor(.modernRed)
                }
            }

            if endDate != nil {
                DatePicker("", selection: Binding(
                    get: { endDate ?? Date() },
                    set: { endDate = $0 }
                ), displayedComponents: .date)
                .datePickerStyle(CompactDatePickerStyle())
                .tint(tintColor)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}


