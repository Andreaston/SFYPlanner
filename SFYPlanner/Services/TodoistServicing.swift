//
//  TodoistServicing.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

protocol TodoistServicing {
    func tasks(matching query: String, cursor: String?, limit: Int) async throws -> TaskPage
}
