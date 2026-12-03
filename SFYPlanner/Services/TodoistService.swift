//
//  TodoistService.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

struct TodoistService: TodoistServicing {
    private let baseURL = URL(string: "https://api.todoist.com/api/v1")!
    private let token: String
    private let session: URLSession

    init(token: String = AppConfig.todoistToken, session: URLSession = .shared) {
        self.token = token
        self.session = session
    }

    func tasks(matching query: String, cursor: String?, limit: Int) async throws -> TaskPage {
        var items = [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "lang", value: "en"),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let cursor { items.append(URLQueryItem(name: "cursor", value: cursor)) }

        let request = try makeRequest(path: "tasks/filter", queryItems: items)
        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.http(http.statusCode) }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return TaskMapper.toPage(try decoder.decode(TaskPageDTO.self, from: data))
    }

    private func makeRequest(path: String,
                             method: String = "GET",
                             queryItems: [URLQueryItem] = []) throws -> URLRequest {
        guard !token.isEmpty else { throw APIError.missingToken }

        var components = URLComponents(url: baseURL.appending(path: path),
                                       resolvingAgainstBaseURL: false)!
        if !queryItems.isEmpty {
            var allowed = CharacterSet.urlQueryAllowed
            allowed.remove(charactersIn: "&+=;")
            components.percentEncodedQueryItems = queryItems.map {
                URLQueryItem(name: $0.name,
                             value: $0.value?.addingPercentEncoding(withAllowedCharacters: allowed))
            }
        }

        var request = URLRequest(url: components.url!)
        request.httpMethod = method
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }
}
