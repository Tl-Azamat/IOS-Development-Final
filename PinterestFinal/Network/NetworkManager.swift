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
    private let accessKey = "YOUR_ACCESS_KEY" // Замените на свой ключ Unsplash API
    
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
        
        // Для демонстрации используем mock данные
        // В продакшене раскомментируйте код ниже и добавьте свой API ключ
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            completion(.success(self.generateMockPins()))
        }
        
        /*
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            do {
                if query != nil {
                    let response = try JSONDecoder().decode(UnsplashResponse.self, from: data)
                    completion(.success(response.results))
                } else {
                    let pins = try JSONDecoder().decode([PinModel].self, from: data)
                    completion(.success(pins))
                }
            } catch {
                // Fallback: создаем mock данные если API не работает
                completion(.success(self.generateMockPins()))
            }
        }.resume()
        */
    }
    
    // Mock данные для демонстрации
    private func generateMockPins() -> [PinModel] {
        let mockImages = [
            "https://images.unsplash.com/photo-1506905925346-21bda4d32df4",
            "https://images.unsplash.com/photo-1518837695005-2083093ee35b",
            "https://images.unsplash.com/photo-1501594907352-04cda38ebc29",
            "https://images.unsplash.com/photo-1493246507139-91e8fad9978e",
            "https://images.unsplash.com/photo-1519681393784-d120267933ba",
            "https://images.unsplash.com/photo-1518837695005-2083093ee35b",
            "https://images.unsplash.com/photo-1506905925346-21bda4d32df4",
            "https://images.unsplash.com/photo-1518837695005-2083093ee35b"
        ]
        
        return (0..<20).map { index in
            PinModel(
                id: "pin_\(index)",
                imageURL: mockImages[index % mockImages.count],
                title: "Beautiful Image \(index + 1)",
                description: "This is a beautiful image description",
                author: "photographer_\(index)",
                width: 400,
                height: 600 + (index % 3) * 100,
                likes: Int.random(in: 10...1000)
            )
        }
    }
}

enum NetworkError: Error {
    case invalidURL
    case noData
    case decodingError
}

