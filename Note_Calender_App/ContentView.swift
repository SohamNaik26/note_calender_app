//
//  ContentView.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 06/10/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @AppStorage("colorSchemePreference") private var colorSchemePreference = 0 // 0 = System, 1 = Light, 2 = Dark
    
    private var colorScheme: ColorScheme? {
        switch colorSchemePreference {
        case 1:
            return .light
        case 2:
            return .dark
        default:
            return nil // System default
        }
    }

    var body: some View {
        MainTabView()
            .environment(\.managedObjectContext, viewContext)
            .preferredColorScheme(colorScheme)
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
