//
//  TaskPriority.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

enum TaskPriority: Int {
    case normal = 1, medium, high, urgent
}

struct TodoTask: Identifiable, Equatable {
    let id: String
    let title: String
    let details: String?
    let isCompleted: Bool
    let priority: TaskPriority
    let dueText: String?
}

struct TaskPage {
    let tasks: [TodoTask]
    let nextCursor: String?
}
