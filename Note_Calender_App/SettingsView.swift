//
//  SettingsView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI

/// Settings view with app preferences and options
struct SettingsView: View {
    @AppStorage("firstDayOfWeek") private var firstDayOfWeek = 1 // 1 = Sunday, 2 = Monday
    @AppStorage("defaultCalendarView") private var defaultCalendarView = 0 // 0 = Month, 1 = Week, 2 = Day
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("colorSchemePreference") private var colorSchemePreference = 0 // 0 = System, 1 = Light, 2 = Dark
    
    var body: some View {
        NavigationView {
            ZStack {
                // Modern gradient background
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Calendar Settings Card
                        modernSettingsCard(
                            icon: "calendar.circle.fill",
                            iconColor: .modernBlue,
                            title: "Calendar"
                        ) {
                            VStack(spacing: 16) {
                                settingsRow(label: "First Day of Week") {
                                    Picker("", selection: $firstDayOfWeek) {
                                        Text("Sunday").tag(1)
                                        Text("Monday").tag(2)
                                    }
                                    .pickerStyle(.menu)
                                    .tint(.modernBlue)
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                
                                settingsRow(label: "Default View") {
                                    Picker("", selection: $defaultCalendarView) {
                                        Text("Month").tag(0)
                                        Text("Week").tag(1)
                                        Text("Day").tag(2)
                                    }
                                    .pickerStyle(.menu)
                                    .tint(.modernBlue)
                                }
                            }
                        }
                        
                        // Notifications Card
                        modernSettingsCard(
                            icon: "bell.circle.fill",
                            iconColor: .modernOrange,
                            title: "Notifications"
                        ) {
                            settingsRow(label: "Enable Notifications") {
                                Toggle("", isOn: $notificationsEnabled)
                                    .tint(.modernOrange)
                            }
                        }
                        
                        // Appearance Card
                        modernSettingsCard(
                            icon: "paintbrush.fill",
                            iconColor: .modernPurple,
                            title: "Appearance"
                        ) {
                            settingsRow(label: "Theme") {
                                Picker("", selection: $colorSchemePreference) {
                                    Text("System").tag(0)
                                    Text("Light").tag(1)
                                    Text("Dark").tag(2)
                                }
                                .pickerStyle(.menu)
                                .tint(.modernPurple)
                            }
                        }
                        
                        // Data Management Card
                        modernSettingsCard(
                            icon: "externaldrive.fill",
                            iconColor: .modernGreen,
                            title: "Data"
                        ) {
                            VStack(spacing: 16) {
                                NavigationLink {
                                    DataExportView()
                                } label: {
                                    settingsRowButton(
                                        icon: "square.and.arrow.up",
                                        label: "Export Data",
                                        color: .modernGreen
                                    )
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                
                                NavigationLink {
                                    DataImportView()
                                } label: {
                                    settingsRowButton(
                                        icon: "square.and.arrow.down",
                                        label: "Import Data",
                                        color: .modernBlue
                                    )
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                
                                Button {
                                    // TODO: Implement reset functionality
                                } label: {
                                    settingsRowButton(
                                        icon: "trash.fill",
                                        label: "Reset All Data",
                                        color: .modernRed
                                    )
                                }
                            }
                        }
                        
                        // About Card
                        modernSettingsCard(
                            icon: "info.circle.fill",
                            iconColor: .modernBlue,
                            title: "About"
                        ) {
                            VStack(spacing: 16) {
                                HStack {
                                    Text("Version")
                                        .foregroundColor(.white.opacity(0.7))
                                    Spacer()
                                    Text("1.0.0")
                                        .foregroundColor(.white.opacity(0.9))
                                        .fontWeight(.medium)
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                
                                NavigationLink {
                                    PrivacyPolicyView()
                                } label: {
                                    settingsRowButton(
                                        icon: "hand.raised.fill",
                                        label: "Privacy Policy",
                                        color: .modernBlue
                                    )
                                }
                                
                                Divider()
                                    .background(Color.white.opacity(0.1))
                                
                                NavigationLink {
                                    TermsOfServiceView()
                                } label: {
                                    settingsRowButton(
                                        icon: "doc.text.fill",
                                        label: "Terms of Service",
                                        color: .modernBlue
                                    )
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Settings")
        }
    }
    
    @ViewBuilder
    private func modernSettingsCard<Content: View>(
        icon: String,
        iconColor: Color,
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Card Header
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [iconColor, iconColor.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 36, height: 36)
                    .background(iconColor.opacity(0.15))
                    .cornerRadius(10)
                
                Text(title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            // Card Content
            content()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.08), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 2)
    }
    
    @ViewBuilder
    private func settingsRow<Content: View>(
        label: String,
        @ViewBuilder control: () -> Content
    ) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.white.opacity(0.9))
            Spacer()
            control()
        }
    }
    
    @ViewBuilder
    private func settingsRowButton(
        icon: String,
        label: String,
        color: Color
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(label)
                .foregroundColor(.white.opacity(0.9))
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.white.opacity(0.3))
        }
    }
}

// MARK: - Placeholder Views

struct DataExportView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Text("Data Export")
                .foregroundColor(.white)
                .font(.title2)
        }
        .navigationTitle("Export Data")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

struct DataImportView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Text("Data Import")
                .foregroundColor(.white)
                .font(.title2)
        }
        .navigationTitle("Import Data")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                Text("Privacy Policy content goes here...")
                    .foregroundColor(.white.opacity(0.8))
                    .padding()
            }
        }
        .navigationTitle("Privacy Policy")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

struct TermsOfServiceView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "#1a1a1a"), Color(hex: "#252525")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                Text("Terms of Service content goes here...")
                    .foregroundColor(.white.opacity(0.8))
                    .padding()
            }
        }
        .navigationTitle("Terms of Service")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

#Preview {
    SettingsView()
}
