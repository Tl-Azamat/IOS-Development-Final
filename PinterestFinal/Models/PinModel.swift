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
    
    enum CodingKeys: String, CodingKey {
        case id
        case imageURL = "urls"
        case title = "alt_description"
        case description
        case author = "user"
        case width
        case height
        case likes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        
        // Unsplash API structure
        let urls = try container.nestedContainer(keyedBy: URLKeys.self, forKey: .imageURL)
        imageURL = try urls.decode(String.self, forKey: .regular)
        
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Untitled"
        description = try container.decodeIfPresent(String.self, forKey: .description)
        
        let user = try container.nestedContainer(keyedBy: UserKeys.self, forKey: .author)
        author = try user.decode(String.self, forKey: .username)
        
        width = try container.decode(Int.self, forKey: .width)
        height = try container.decode(Int.self, forKey: .height)
        likes = try container.decodeIfPresent(Int.self, forKey: .likes) ?? 0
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

