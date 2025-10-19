//
//  ErrorHandling.swift
//  Note_Calender_App
//
//  Created by Soham Mahesh Naik on 16/10/25.
//

import Foundation
import SwiftUI

// MARK: - App Errors

enum AppError: LocalizedError {
    case saveFailure(String)
    case fetchFailure(String)
    case deleteFailure(String)
    case invalidData(String)
    case importFailure(String)
    case exportFailure(String)
    case notificationPermissionDenied
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .saveFailure(let message):
            return "Failed to save: \(message)"
        case .fetchFailure(let message):
            return "Failed to fetch data: \(message)"
        case .deleteFailure(let message):
            return "Failed to delete: \(message)"
        case .invalidData(let message):
            return "Invalid data: \(message)"
        case .importFailure(let message):
            return "Import failed: \(message)"
        case .exportFailure(let message):
            return "Export failed: \(message)"
        case .notificationPermissionDenied:
            return "Notification permissions are required. Please enable them in Settings."
        case .unknown(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .saveFailure:
            return "Please try again. If the problem persists, restart the app."
        case .fetchFailure:
            return "Please try refreshing the view."
        case .deleteFailure:
            return "Please try again."
        case .invalidData:
            return "Please check your input and try again."
        case .importFailure:
            return "Please check the file format and try again."
        case .exportFailure:
            return "Please check available storage and permissions."
        case .notificationPermissionDenied:
            return "Go to Settings > Notifications to enable."
        case .unknown:
            return "Please try again or contact support if the issue persists."
        }
    }
}

// MARK: - Error Alert Item

struct ErrorAlertItem: Identifiable {
    let id = UUID()
    let error: AppError
    
    var title: String {
        "Error"
    }
    
    var message: String {
        error.errorDescription ?? "An unknown error occurred."
    }
    
    var recoverySuggestion: String {
        error.recoverySuggestion ?? "Please try again."
    }
}

// MARK: - View Extension for Error Handling

extension View {
    func errorAlert(errorItem: Binding<ErrorAlertItem?>) -> some View {
        self.alert(item: errorItem) { item in
            Alert(
                title: Text(item.title),
                message: Text("\(item.message)\n\n\(item.recoverySuggestion)"),
                dismissButton: .default(Text("OK"))
            )
        }
    }
}

