//
//  NetworkService.swift
//  GithubStreak
//
//  Created by SOURAV LAYEK on 21/09/25.
//

import Foundation

class NetworkService: ObservableObject {
    private let session = URLSession.shared
    private var baseURL: String {
        UserDefaults.standard.string(forKey: "server_url") ?? "http://localhost:3000"
    }
    
    // MARK: - Authentication
    
    func validateToken(_ token: String) async throws -> Bool {
        let url = URL(string: "\(baseURL)/api/auth/validate")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["token": token]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        if httpResponse.statusCode == 200 {
            let result = try JSONDecoder().decode(ValidationResponse.self, from: data)
            return result.valid
        } else {
            return false
        }
    }
    
    // MARK: - GitHub Data
    
    func getProfile(token: String) async throws -> GitHubProfile {
        let url = URL(string: "\(baseURL)/api/github/profile")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
        
        return try JSONDecoder().decode(GitHubProfile.self, from: data)
    }
    
    func getContributions(username: String, token: String, from: Date? = nil, to: Date? = nil) async throws -> ContributionData {
        var urlComponents = URLComponents(string: "\(baseURL)/api/github/contributions")!
        
        var queryItems = [URLQueryItem(name: "username", value: username)]
        
        if let from = from {
            queryItems.append(URLQueryItem(name: "from", value: ISO8601DateFormatter().string(from: from)))
        }
        
        if let to = to {
            queryItems.append(URLQueryItem(name: "to", value: ISO8601DateFormatter().string(from: to)))
        }
        
        urlComponents.queryItems = queryItems
        
        guard let url = urlComponents.url else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
        
        return try JSONDecoder().decode(ContributionData.self, from: data)
    }
    
    func getStreakData(username: String, token: String) async throws -> StreakData {
        let url = URL(string: "\(baseURL)/api/github/streak?username=\(username)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
        
        return try JSONDecoder().decode(StreakData.self, from: data)
    }
    
    // MARK: - Health Check
    
    func checkServerHealth() async throws -> Bool {
        let url = URL(string: "\(baseURL)/health")!
        
        let (_, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            return false
        }
        
        return httpResponse.statusCode == 200
    }
}

// MARK: - Network Errors

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case noData
    case decodingError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let code):
            return "Server error: \(code)"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}

// MARK: - Response Models

struct ValidationResponse: Codable {
    let valid: Bool
    let message: String
}

struct GitHubProfile: Codable {
    let login: String
    let name: String?
    let email: String?
    let avatarUrl: String?
    let bio: String?
    let company: String?
    let location: String?
    let websiteUrl: String?
    let createdAt: String
}

struct ContributionData: Codable {
    let username: String
    let name: String?
    let avatarUrl: String?
    let totalContributions: Int
    let days: [ContributionDay]
}

struct ContributionDay: Codable {
    let date: String
    let count: Int
    let weekday: Int
}

struct StreakData: Codable {
    let username: String
    let currentStreak: Int
    let longestStreak: Int
    let totalContributions: Int
    let lastContributionDate: String?
    let lastUpdated: String
}
