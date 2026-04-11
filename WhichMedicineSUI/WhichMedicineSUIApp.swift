//
//  WhichMedicineSUIApp.swift
//  WhichMedicineSUI
//
//  Created by Mevlüt Akküyün on 2.11.2025.
//

import SwiftUI
import FirebaseCore 
class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_: UIApplication,
                   didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    
    FirebaseApp.configure()
    return true
  }
}

@main
struct WhichMedicineSUIApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
