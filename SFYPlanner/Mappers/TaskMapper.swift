//
//  TaskMapper.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

enum TaskMapper {
    static func toModel(_ dto: TaskDTO) -> TodoTask {
        TodoTask(
            id: dto.id,
            title: dto.content,
            details: (dto.description?.isEmpty == false) ? dto.description : nil,
            isCompleted: dto.checked ?? false,
            priority: TaskPriority(rawValue: dto.priority ?? 1) ?? .normal,
            dueText: dto.due?.string
        )
    }

    static func toPage(_ dto: TaskPageDTO) -> TaskPage {
        TaskPage(tasks: dto.results.map { toModel($0) }, nextCursor: dto.nextCursor)
    }
}
