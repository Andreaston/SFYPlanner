//
//  SFYPlannerApp.swift
//  SFYPlanner
//
//  Created by André on 02/12/2026.
//

import SwiftUI

@main
struct SFYPlannerApp: App {
    var body: some Scene {
        WindowGroup {
            ListaMainView(service: TodoistService())
        }
    }
}
