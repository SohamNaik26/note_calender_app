//
//  MainTabView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

/// Main tab view containing all the primary app sections
/// Provides navigation between Calendar, Notes, Tasks, and Settings
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Calendar Tab
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: selectedTab == 0 ? "calendar.circle.fill" : "calendar")
                }
                .tag(0)
            
            // Events Tab
            EventsListView()
                .tabItem {
                    Label("Events", systemImage: selectedTab == 1 ? "calendar.badge.plus" : "calendar.badge.plus")
                }
                .tag(1)
            
            // Notes Tab
            NotesListView()
                .tabItem {
                    Label("Notes", systemImage: selectedTab == 2 ? "note.text" : "note.text")
                }
                .tag(2)
            
            // Tasks Tab
            TasksListView()
                .tabItem {
                    Label("Tasks", systemImage: selectedTab == 3 ? "checkmark.circle.fill" : "checkmark.circle")
                }
                .tag(3)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: selectedTab == 4 ? "gear.circle.fill" : "gear")
                }
                .tag(4)
        }
        .accentColor(.modernBlue)
        .animation(.easeInOut(duration: 0.3), value: selectedTab)
        .onAppear {
            // Customize tab bar appearance
            #if os(iOS)
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Color(hex: "#1a1a1a"))
            
            // Selected item
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.modernBlue)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.modernBlue)]
            
            // Normal item
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.systemGray]
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
            #endif
        }
    }
}

#Preview {
    MainTabView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
