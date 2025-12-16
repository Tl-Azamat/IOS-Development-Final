//
//  UserModel.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation

struct UserModel {
    let username: String
    let email: String
    let profileImageURL: String?
    var savedPins: [String] // IDs of saved pins
    var isPrivate: Bool
    
    init(username: String, email: String, profileImageURL: String? = nil, savedPins: [String] = [], isPrivate: Bool = false) {
        self.username = username
        self.email = email
        self.profileImageURL = profileImageURL
        self.savedPins = savedPins
        self.isPrivate = isPrivate
    }
}

