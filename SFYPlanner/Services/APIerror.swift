//
//  APIerror.swift
//  SFYPlanner
//
//  Created by André on 03/12/2026.
//

import Foundation

enum APIError: Error {
    case missingToken
    case invalidResponse
    case http(Int)
}
