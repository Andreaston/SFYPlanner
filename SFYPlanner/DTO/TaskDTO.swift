//
//  TaskDTO.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

struct TaskDTO: Decodable {
    let id: String
    let content: String
    let description: String?
    let priority: Int?
    let checked: Bool?
    let projectId: String?
    let due: DueDTO?

    struct DueDTO: Decodable {
        let date: String?
        let string: String?
        let isRecurring: Bool?
    }
}

struct TaskPageDTO: Decodable {
    let results: [TaskDTO]
    let nextCursor: String?
}
