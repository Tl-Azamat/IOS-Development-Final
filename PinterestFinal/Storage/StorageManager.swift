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
    private let createdPinsKey = "createdPins"
    private let likedPinsKey = "likedPins"
    private let usernameKey = "username"
    private let isPrivateKey = "isPrivate"
    private let themeKey = "theme"
    
    private init() {}
    
    // MARK: - Created Pins
    func saveCreatedPin(_ pin: PinModel) {
        var createdPins = getCreatedPins()
        createdPins.append(pin)
        
        // Сохраняем как JSON
        do {
            let encoded = try JSONEncoder().encode(createdPins)
            UserDefaults.standard.set(encoded, forKey: createdPinsKey)
            print("Pin saved successfully. Total created pins: \(createdPins.count)")
        } catch {
            print("Error encoding pin: \(error)")
        }
    }
    
    func getCreatedPins() -> [PinModel] {
        guard let data = UserDefaults.standard.data(forKey: createdPinsKey) else {
            return []
        }
        
        do {
            let pins = try JSONDecoder().decode([PinModel].self, from: data)
            print("Loaded \(pins.count) created pins")
            return pins
        } catch {
            print("Error decoding pins: \(error)")
            return []
        }
    }
    
    func deleteCreatedPin(_ pinId: String) {
        var createdPins = getCreatedPins()
        createdPins.removeAll { $0.id == pinId }
        
        do {
            let encoded = try JSONEncoder().encode(createdPins)
            UserDefaults.standard.set(encoded, forKey: createdPinsKey)
            print("Pin deleted. Remaining pins: \(createdPins.count)")
        } catch {
            print("Error encoding pins: \(error)")
        }
    }
    
    func isCreatedPin(_ pinId: String) -> Bool {
        return getCreatedPins().contains { $0.id == pinId }
    }
    
    func getAllUserPins() -> [PinModel] {
        // Объединяем созданные и сохраненные пины
        let createdPins = getCreatedPins()
        let savedPinIds = getSavedPins()
        
        // Для сохраненных пинов нужно загрузить из API или использовать созданные
        // Пока возвращаем только созданные
        return createdPins
    }
    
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
    
    // MARK: - Liked Pins
    private let likeCountsKey = "likeCounts"
    
    func toggleLike(_ pinId: String) {
        var likedPins = getLikedPins()
        let wasLiked = likedPins.contains(pinId)
        
        if wasLiked {
            likedPins.removeAll { $0 == pinId }
            decrementLikeCount(pinId)
        } else {
            likedPins.append(pinId)
            incrementLikeCount(pinId)
        }
        UserDefaults.standard.set(likedPins, forKey: likedPinsKey)
    }
    
    private func incrementLikeCount(_ pinId: String) {
        var counts = getLikeCounts()
        counts[pinId] = (counts[pinId] ?? 0) + 1
        UserDefaults.standard.set(counts, forKey: likeCountsKey)
    }
    
    private func decrementLikeCount(_ pinId: String) {
        var counts = getLikeCounts()
        counts[pinId] = max(0, (counts[pinId] ?? 0) - 1)
        UserDefaults.standard.set(counts, forKey: likeCountsKey)
    }
    
    func getLikeCounts() -> [String: Int] {
        return UserDefaults.standard.dictionary(forKey: likeCountsKey) as? [String: Int] ?? [:]
    }
    
    func getLikeCount(_ pinId: String) -> Int {
        return getLikeCounts()[pinId] ?? 0
    }
    
    func getLikedPins() -> [String] {
        return UserDefaults.standard.stringArray(forKey: likedPinsKey) ?? []
    }
    
    func isPinLiked(_ pinId: String) -> Bool {
        return getLikedPins().contains(pinId)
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

