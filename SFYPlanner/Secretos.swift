//
//  Secretos.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation


enum Secretos {
    static var tokenTodoist: String {
        Bundle.main.object(forInfoDictionaryKey: "TodoistToken") as? String ?? ""
    }
}
