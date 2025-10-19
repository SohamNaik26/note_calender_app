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
            List {
                // Calendar Settings
                Section("Calendar") {
                    Picker("First Day of Week", selection: $firstDayOfWeek) {
                        Text("Sunday").tag(1)
                        Text("Monday").tag(2)
                    }
                    .pickerStyle(.menu)
                    
                    Picker("Default View", selection: $defaultCalendarView) {
                        Text("Month").tag(0)
                        Text("Week").tag(1)
                        Text("Day").tag(2)
                    }
                    .pickerStyle(.menu)
                }
                
                // Notifications
                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $notificationsEnabled)
                }
                
                // Appearance
                Section("Appearance") {
                    Picker("Theme", selection: $colorSchemePreference) {
                        Text("System").tag(0)
                        Text("Light").tag(1)
                        Text("Dark").tag(2)
                    }
                    .pickerStyle(.menu)
                }
                
                // Data Management
                Section("Data") {
                    NavigationLink("Export Data") {
                        DataExportView()
                    }
                    
                    NavigationLink("Import Data") {
                        DataImportView()
                    }
                    
                    Button("Reset All Data") {
                        // TODO: Implement reset functionality
                    }
                    .foregroundColor(.red)
                }
                
                // About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    NavigationLink("Privacy Policy") {
                        PrivacyPolicyView()
                    }
                    
                    NavigationLink("Terms of Service") {
                        TermsOfServiceView()
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - Placeholder Views

struct DataExportView: View {
    var body: some View {
        Text("Data Export")
            .navigationTitle("Export Data")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
    }
}

struct DataImportView: View {
    var body: some View {
        Text("Data Import")
            .navigationTitle("Import Data")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
    }
}

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            Text("Privacy Policy content goes here...")
                .padding()
        }
        .navigationTitle("Privacy Policy")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

struct TermsOfServiceView: View {
    var body: some View {
        ScrollView {
            Text("Terms of Service content goes here...")
                .padding()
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
