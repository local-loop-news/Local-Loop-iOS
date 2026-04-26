//
//  Local_LoopApp.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/14/26.
//

import FirebaseCore
import SwiftUI

@main
struct Local_LoopApp: App {
    @State private var appState = LLAppState()
    
    init() {
        configureFirebase()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(appState)
                .tint(LLColor.accentPrimary)
        }
    }
    
    private func configureFirebase() {
        guard FirebaseApp.app() == nil else { return }
        #if DEBUG
        let plistName = "GoogleService-Info-Debug"
        #else
        let plistName = "GoogleService-Info-Release"
        #endif
        guard let filePath = Bundle.main.path(forResource: plistName, ofType: "plist") else {
            assertionFailure("Missing \(plistName).plist in app bundle.")
            return
        }
        guard let options = FirebaseOptions(contentsOfFile: filePath) else {
            assertionFailure("Invalid Firebase config at path: \(filePath)")
            return
        }
        FirebaseApp.configure(options: options)
    }
}
