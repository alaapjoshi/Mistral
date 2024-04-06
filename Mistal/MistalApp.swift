//
//  MistalApp.swift
//  Mistal
//
//  Created by Alaap Joshi on 4/6/24.
//

import SwiftUI
import Firebase

@main
struct MistalApp: App {
    init() {
        FirebaseApp.configure()
    }
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
