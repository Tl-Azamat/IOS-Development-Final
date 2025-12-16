//
//  NetworkManager.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    
    private let baseURL = "https://api.unsplash.com"
    private let accessKey = "xLDHRIrGgc9EqGsFnW_6MgWbS2OWx36MLZA0S8Y-Zik"
    
    private init() {}
    
    func fetchPins(page: Int = 1, perPage: Int = 30, query: String? = nil, completion: @escaping (Result<[PinModel], Error>) -> Void) {
        var urlString: String
        
        if let query = query, !query.isEmpty {
            urlString = "\(baseURL)/search/photos?query=\(query)&page=\(page)&per_page=\(perPage)&client_id=\(accessKey)"
        } else {
            urlString = "\(baseURL)/photos?page=\(page)&per_page=\(perPage)&client_id=\(accessKey)"
        }
        
        guard let url = URL(string: urlString) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(NetworkError.noData))
                }
                return
            }
            
            do {
                if query != nil {
                    let response = try JSONDecoder().decode(UnsplashResponse.self, from: data)
                    DispatchQueue.main.async {
                        completion(.success(response.results))
                    }
                } else {
                    let pins = try JSONDecoder().decode([PinModel].self, from: data)
                    DispatchQueue.main.async {
                        completion(.success(pins))
                    }
                }
            } catch {
                print("Decoding error: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(NetworkError.decodingError))
                }
            }
        }.resume()
    }
}

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
}

