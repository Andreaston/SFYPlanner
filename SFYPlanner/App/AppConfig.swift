//
//  AppConfig.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

enum AppConfig {
    static var todoistToken: String {
        Bundle.main.object(forInfoDictionaryKey: "TodoistToken") as? String ?? ""
    }
}
