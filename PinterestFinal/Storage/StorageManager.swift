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
            print("✅ Pin saved successfully. Total created pins: \(createdPins.count)")
        } catch {
            print("❌ Error encoding pin: \(error)")
        }
    }
    
    func getCreatedPins() -> [PinModel] {
        guard let data = UserDefaults.standard.data(forKey: createdPinsKey) else {
            return []
        }
        
        do {
            let pins = try JSONDecoder().decode([PinModel].self, from: data)
            print("✅ Loaded \(pins.count) created pins")
            return pins
        } catch {
            print("❌ Error decoding pins: \(error)")
            return []
        }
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

