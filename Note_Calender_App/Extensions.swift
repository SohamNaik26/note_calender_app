//
//  Extensions.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 16/10/25.
//

import SwiftUI

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif

// MARK: - Color Extension

extension Color {
    /// Initializes a Color from a hex string
    /// - Parameter hex: Hex color string (e.g., "#007AFF" or "007AFF")
    /// - Returns: SwiftUI Color from hex, defaults to blue if invalid
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            // Invalid hex, default to blue
            (a, r, g, b) = (255, 0, 122, 255)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// Converts Color to hex string
    /// - Returns: Hex string representation (e.g., "#007AFF")
    func toHex() -> String? {
        #if os(iOS)
        guard let components = UIColor(self).cgColor.components else { return nil }
        #elseif os(macOS)
        guard let components = NSColor(self).cgColor.components else { return nil }
        #endif
        
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        
        return String(format: "#%02lX%02lX%02lX",
                     lroundf(r * 255),
                     lroundf(g * 255),
                     lroundf(b * 255))
    }
    
    // MARK: - Predefined App Colors (Legacy)
    
    static let appBlue = Color(hex: "#007AFF")
    static let appRed = Color(hex: "#FF3B30")
    static let appGreen = Color(hex: "#34C759")
    static let appOrange = Color(hex: "#FF9500")
    static let appPurple = Color(hex: "#AF52DE")
    static let appPink = Color(hex: "#FF2D55")
    static let appYellow = Color(hex: "#FFCC00")
    static let appTeal = Color(hex: "#5AC8FA")
    static let appIndigo = Color(hex: "#5856D6")
    
    // MARK: - Modern App Colors
    
    static let modernBlue = Color(hex: "#4A9EFF")
    static let modernPurple = Color(hex: "#8B5CF6")
    static let modernGreen = Color(hex: "#10B981")
    static let modernOrange = Color(hex: "#FB923C")
    static let modernRed = Color(hex: "#EF4444")
    static let modernYellow = Color(hex: "#F59E0B")
    static let modernTeal = Color(hex: "#14B8A6")
    static let modernPink = Color(hex: "#EC4899")
    static let modernIndigo = Color(hex: "#6366F1")
    
    /// Predefined event colors for color picker
    static let eventColors: [Color] = [
        .modernBlue, .modernPurple, .modernGreen, .modernOrange, 
        .modernRed, .modernYellow, .modernTeal, .modernPink, .modernIndigo
    ]
    
    static let eventColorHexes: [String] = [
        "#4A9EFF", "#8B5CF6", "#10B981", "#FB923C",
        "#EF4444", "#F59E0B", "#14B8A6", "#EC4899", "#6366F1"
    ]
}

// MARK: - Date Extension

extension Date {
    /// Returns a relative time string (e.g., "2 hours ago", "in 3 days")
    var relativeTimeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Checks if the date is overdue
    var isOverdue: Bool {
        return self < Date()
    }
    
    /// Returns date at start of day
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// Returns date at end of day
    var endOfDay: Date {
        let startOfNextDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        return Calendar.current.date(byAdding: .second, value: -1, to: startOfNextDay)!
    }
}

// MARK: - String Extension

extension String {
    /// Trims whitespace and newlines from both ends
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Checks if string is empty or only whitespace
    var isBlank: Bool {
        return self.trimmed.isEmpty
    }
}

// MARK: - View Extension

extension View {
    /// Applies a conditional modifier
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// Hides the view conditionally
    @ViewBuilder
    func hidden(_ shouldHide: Bool) -> some View {
        if shouldHide {
            self.hidden()
        } else {
            self
        }
    }
    
    /// Adds a subtle glow effect
    func glowEffect(color: Color = .blue, radius: CGFloat = 8) -> some View {
        self
            .shadow(color: color.opacity(0.6), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: radius * 1.5, x: 0, y: 0)
    }
    
    /// Adds smooth fade-in animation
    func fadeIn(duration: Double = 0.5, delay: Double = 0) -> some View {
        self
            .opacity(0)
            .animation(.easeIn(duration: duration).delay(delay), value: true)
            .onAppear {
                withAnimation(.easeIn(duration: duration).delay(delay)) {
                    // Trigger animation
                }
            }
    }
}

// MARK: - Custom Text Field Style

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(systemGray6Color)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(systemGray4Color, lineWidth: 1)
            )
    }
    
    private var systemGray6Color: Color {
        #if os(iOS)
        return Color(UIColor.systemGray6)
        #elseif os(macOS)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color.gray.opacity(0.1)
        #endif
    }
    
    private var systemGray4Color: Color {
        #if os(iOS)
        return Color(UIColor.systemGray4)
        #elseif os(macOS)
        return Color(NSColor.separatorColor)
        #else
        return Color.gray.opacity(0.3)
        #endif
    }
}

