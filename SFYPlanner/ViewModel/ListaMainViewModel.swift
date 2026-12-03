//
//  ListaMainViewModel.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation
import Observation

@MainActor
@Observable
final class ListaMainViewModel {
    enum ViewState: Equatable {
        case idle, loading, loaded, empty
        case error(String)
    }

    static let todayQuery = "today"

    private(set) var tasks: [TodoTask] = []
    private(set) var state: ViewState = .idle
    private(set) var isLoadingMore = false
    private var nextCursor: String?

    private let service: any TodoistServicing
    private let pageSize: Int

    init(service: any TodoistServicing, pageSize: Int = 50) {
        self.service = service
        self.pageSize = pageSize
    }

    var hasMore: Bool { nextCursor != nil }

    func loadIfNeeded() async {
        guard state == .idle else { return }
        await reload()
    }

    func reload() async {
        guard state != .loading else { return }
        state = .loading
        do {
            let page = try await service.tasks(matching: Self.todayQuery, cursor: nil, limit: pageSize)
            tasks = page.tasks
            nextCursor = page.nextCursor
            state = tasks.isEmpty ? .empty : .loaded
        } catch {
            if isCancellation(error) { state = .idle; return }
            state = .error(Self.message(for: error))
        }
    }

    func loadMore() async {
        guard let cursor = nextCursor, !isLoadingMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let page = try await service.tasks(matching: Self.todayQuery, cursor: cursor, limit: pageSize)
            let existing = Set(tasks.map(\.id))
            tasks.append(contentsOf: page.tasks.filter { !existing.contains($0.id) })
            nextCursor = page.nextCursor
        } catch {
            if isCancellation(error) { return }
            state = .error(Self.message(for: error))
        }
    }

    private func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }

    private static func message(for error: Error) -> String {
        switch error {
        case APIError.missingToken:
            return "Falta configurar el token. Revisa el README."
        case APIError.http(let code) where code == 401 || code == 403:
            return "El token no es válido o no tiene permiso."
        case is URLError:
            return "No hay conexión o el servidor no responde."
        default:
            return "No se pudieron cargar las tareas."
        }
    }
}
