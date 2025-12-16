//
//  StorageManager.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation

class StorageManager {
    static let shared = StorageManager()
    
    private let savedPinsKey = "savedPins"
    private let usernameKey = "username"
    private let isPrivateKey = "isPrivate"
    private let themeKey = "theme"
    
    private init() {}
    
    // MARK: - Saved Pins
    func savePin(_ pinId: String) {
        var savedPins = getSavedPins()
        if !savedPins.contains(pinId) {
            savedPins.append(pinId)
            UserDefaults.standard.set(savedPins, forKey: savedPinsKey)
        }
    }
    
    func removePin(_ pinId: String) {
        var savedPins = getSavedPins()
        savedPins.removeAll { $0 == pinId }
        UserDefaults.standard.set(savedPins, forKey: savedPinsKey)
    }
    
    func getSavedPins() -> [String] {
        return UserDefaults.standard.stringArray(forKey: savedPinsKey) ?? []
    }
    
    func isPinSaved(_ pinId: String) -> Bool {
        return getSavedPins().contains(pinId)
    }
    
    // MARK: - User Settings
    func saveUsername(_ username: String) {
        UserDefaults.standard.set(username, forKey: usernameKey)
    }
    
    func getUsername() -> String {
        return UserDefaults.standard.string(forKey: usernameKey) ?? "User"
    }
    
    func setPrivateAccount(_ isPrivate: Bool) {
        UserDefaults.standard.set(isPrivate, forKey: isPrivateKey)
    }
    
    func isPrivateAccount() -> Bool {
        return UserDefaults.standard.bool(forKey: isPrivateKey)
    }
    
    func setTheme(_ theme: String) {
        UserDefaults.standard.set(theme, forKey: themeKey)
    }
    
    func getTheme() -> String {
        return UserDefaults.standard.string(forKey: themeKey) ?? "light"
    }
}

