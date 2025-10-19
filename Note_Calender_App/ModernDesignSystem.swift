//
//  ModernDesignSystem.swift
//  Note_Calender_App
//
//  Modern design system with colors, gradients, and styling utilities
//

import SwiftUI

// MARK: - Modern Color Palette

struct ModernColors {
    // Dark theme background gradients
    static let backgroundDark = Color(hex: "#1a1a1a")
    static let backgroundDarkSecondary = Color(hex: "#252525")
    static let backgroundDarkTertiary = Color(hex: "#2d2d2d")
    
    // Accent colors
    static let primaryBlue = Color(hex: "#4A9EFF")
    static let primaryPurple = Color(hex: "#8B5CF6")
    static let primaryGreen = Color(hex: "#10B981")
    static let primaryOrange = Color(hex: "#FB923C")
    static let primaryRed = Color(hex: "#EF4444")
    static let primaryYellow = Color(hex: "#F59E0B")
    
    // Glassmorphism colors
    static let glassDark = Color.white.opacity(0.05)
    static let glassLight = Color.white.opacity(0.1)
    static let glassBorder = Color.white.opacity(0.15)
    
    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.7)
    static let textTertiary = Color.white.opacity(0.5)
    
    // Shadow colors
    static let shadowLight = Color.black.opacity(0.1)
    static let shadowMedium = Color.black.opacity(0.2)
    static let shadowHeavy = Color.black.opacity(0.3)
}

// MARK: - Design Constants

struct DesignConstants {
    // Corner Radius
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 12
    static let cornerRadiusLarge: CGFloat = 16
    static let cornerRadiusXL: CGFloat = 20
    static let cornerRadiusRound: CGFloat = 50
    
    // Spacing
    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 12
    static let spacingL: CGFloat = 16
    static let spacingXL: CGFloat = 20
    static let spacingXXL: CGFloat = 24
    
    // Shadow
    static let shadowRadius: CGFloat = 8
    static let shadowOffset: CGFloat = 2
    
    // Animation
    static let animationDuration: Double = 0.3
    static let springAnimation = Animation.spring(response: 0.3, dampingFraction: 0.7)
    static let easeInOutAnimation = Animation.easeInOut(duration: 0.3)
}

// MARK: - Gradient Definitions

struct ModernGradients {
    static let backgroundGradient = LinearGradient(
        gradient: Gradient(colors: [ModernColors.backgroundDark, ModernColors.backgroundDarkSecondary]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let cardGradient = LinearGradient(
        gradient: Gradient(colors: [ModernColors.glassDark, ModernColors.glassLight]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let blueGradient = LinearGradient(
        gradient: Gradient(colors: [ModernColors.primaryBlue, ModernColors.primaryBlue.opacity(0.7)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let purpleGradient = LinearGradient(
        gradient: Gradient(colors: [ModernColors.primaryPurple, ModernColors.primaryPurple.opacity(0.7)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let greenGradient = LinearGradient(
        gradient: Gradient(colors: [ModernColors.primaryGreen, ModernColors.primaryGreen.opacity(0.7)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Custom View Modifiers

struct GlassmorphicCard: ViewModifier {
    var cornerRadius: CGFloat = DesignConstants.cornerRadiusMedium
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(ModernGradients.cardGradient)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(ModernColors.glassBorder, lineWidth: 1)
                    )
            )
            .shadow(color: ModernColors.shadowMedium, radius: DesignConstants.shadowRadius, x: 0, y: DesignConstants.shadowOffset)
    }
}

struct ModernButton: ViewModifier {
    var gradient: LinearGradient = ModernGradients.blueGradient
    var cornerRadius: CGFloat = DesignConstants.cornerRadiusMedium
    
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, DesignConstants.spacingL)
            .padding(.vertical, DesignConstants.spacingM)
            .background(gradient)
            .foregroundColor(.white)
            .cornerRadius(cornerRadius)
            .shadow(color: ModernColors.shadowLight, radius: 4, x: 0, y: 2)
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(DesignConstants.springAnimation, value: configuration.isPressed)
    }
}

struct HoverScaleEffect: ViewModifier {
    @State private var isHovered = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isHovered ? 1.05 : 1.0)
            .animation(DesignConstants.springAnimation, value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
    }
}

// MARK: - View Extensions

extension View {
    func glassmorphicCard(cornerRadius: CGFloat = DesignConstants.cornerRadiusMedium) -> some View {
        self.modifier(GlassmorphicCard(cornerRadius: cornerRadius))
    }
    
    func modernButton(gradient: LinearGradient = ModernGradients.blueGradient, cornerRadius: CGFloat = DesignConstants.cornerRadiusMedium) -> some View {
        self.modifier(ModernButton(gradient: gradient, cornerRadius: cornerRadius))
    }
    
    func hoverScale() -> some View {
        self.modifier(HoverScaleEffect())
    }
    
    func cardShadow() -> some View {
        self.shadow(color: ModernColors.shadowMedium, radius: DesignConstants.shadowRadius, x: 0, y: DesignConstants.shadowOffset)
    }
}

