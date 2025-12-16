//
//  PinModel.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation

struct PinModel: Codable {
    let id: String
    let imageURL: String
    let title: String
    let description: String?
    let author: String
    let width: Int
    let height: Int
    let likes: Int
    
    // CodingKeys для Unsplash API
    enum UnsplashCodingKeys: String, CodingKey {
        case id
        case urls
        case alt_description
        case description
        case user
        case width
        case height
        case likes
    }
    
    // CodingKeys для нашего формата (простая структура)
    enum StorageCodingKeys: String, CodingKey {
        case id
        case imageURL
        case title
        case description
        case author
        case width
        case height
        case likes
    }
    
    init(from decoder: Decoder) throws {
        // Пробуем сначала наш формат (простая структура)
        if let storageContainer = try? decoder.container(keyedBy: StorageCodingKeys.self),
           storageContainer.contains(.imageURL) {
            // Наш формат (простая структура для сохраненных пинов)
            id = try storageContainer.decode(String.self, forKey: .id)
            imageURL = try storageContainer.decode(String.self, forKey: .imageURL)
            title = try storageContainer.decode(String.self, forKey: .title)
            description = try storageContainer.decodeIfPresent(String.self, forKey: .description)
            author = try storageContainer.decode(String.self, forKey: .author)
            width = try storageContainer.decode(Int.self, forKey: .width)
            height = try storageContainer.decode(Int.self, forKey: .height)
            likes = try storageContainer.decode(Int.self, forKey: .likes)
        } else {
            // Unsplash API structure
            let container = try decoder.container(keyedBy: UnsplashCodingKeys.self)
            id = try container.decode(String.self, forKey: .id)
            
            let urls = try container.nestedContainer(keyedBy: URLKeys.self, forKey: .urls)
            imageURL = try urls.decode(String.self, forKey: .regular)
            
            title = try container.decodeIfPresent(String.self, forKey: .alt_description) ?? "Untitled"
            description = try container.decodeIfPresent(String.self, forKey: .description)
            
            let user = try container.nestedContainer(keyedBy: UserKeys.self, forKey: .user)
            author = try user.decode(String.self, forKey: .username)
            
            width = try container.decode(Int.self, forKey: .width)
            height = try container.decode(Int.self, forKey: .height)
            likes = try container.decodeIfPresent(Int.self, forKey: .likes) ?? 0
        }
    }
    
    func encode(to encoder: Encoder) throws {
        // Используем простые ключи для сохранения
        var container = encoder.container(keyedBy: StorageCodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(imageURL, forKey: .imageURL)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(description, forKey: .description)
        try container.encode(author, forKey: .author)
        try container.encode(width, forKey: .width)
        try container.encode(height, forKey: .height)
        try container.encode(likes, forKey: .likes)
    }
    
    private enum URLKeys: String, CodingKey {
        case regular
    }
    
    private enum UserKeys: String, CodingKey {
        case username
    }
    
    // Manual init for mock data
    init(id: String, imageURL: String, title: String, description: String?, author: String, width: Int, height: Int, likes: Int) {
        self.id = id
        self.imageURL = imageURL
        self.title = title
        self.description = description
        self.author = author
        self.width = width
        self.height = height
        self.likes = likes
    }
}

struct UnsplashResponse: Codable {
    let results: [PinModel]
}
