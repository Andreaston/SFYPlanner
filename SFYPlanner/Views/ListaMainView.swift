//
//  ListaMainView.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import SwiftUI

struct ListaMainView: View {
    @State private var viewModel: ListaMainViewModel

    init(service: any TodoistServicing) {
        _viewModel = State(initialValue: ListaMainViewModel(service: service))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Hoy")
                .task { await viewModel.loadIfNeeded() }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Cargando tareas…")
        case .empty:
            ContentUnavailableView("No hay tareas para hoy",
                                   systemImage: "checkmark.circle",
                                   description: Text("Cuando tengas tareas para hoy aparecerán aquí."))
        case .error(let message):
            ContentUnavailableView {
                Label("No se pudo cargar", systemImage: "exclamationmark.triangle")
            } description: {
                Text(message)
            } actions: {
                Button("Reintentar") { Task { await viewModel.reload() } }
            }
        case .loaded:
            list
        }
    }

    private var list: some View {
        List {
            ForEach(viewModel.tasks) { task in
                TaskRowView(task: task)
            }
            if viewModel.hasMore {
                Button("Cargar más") { Task { await viewModel.loadMore() } }
                    .disabled(viewModel.isLoadingMore)
            }
        }
    }
}

struct TaskRowView: View {
    let task: TodoTask

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .strikethrough(task.isCompleted)
                if let due = task.dueText {
                    Text(due).font(.caption).foregroundStyle(.secondary)
                }
                if task.priority != .normal {
                    Text(task.priority.label).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension TaskPriority {
    var label: String {
        switch self {
        case .normal: return "Prioridad normal"
        case .medium: return "Prioridad media"
        case .high: return "Prioridad alta"
        case .urgent: return "Prioridad urgente"
        }
    }
}
