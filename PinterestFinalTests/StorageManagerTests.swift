//
//  StorageManagerTests.swift
//  PinterestFinalTests
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import XCTest
@testable import PinterestFinal

class StorageManagerTests: XCTestCase {
    
    var storageManager: StorageManager!
    
    override func setUp() {
        super.setUp()
        storageManager = StorageManager.shared
        
        // Очистка UserDefaults перед каждым тестом
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "savedPins")
        defaults.removeObject(forKey: "username")
        defaults.removeObject(forKey: "isPrivate")
    }
    
    override func tearDown() {
        storageManager = nil
        super.tearDown()
    }
    
    func testSaveAndGetPin() {
        // Given
        let pinId = "test_pin_123"
        
        // When
        storageManager.savePin(pinId)
        
        // Then
        XCTAssertTrue(storageManager.isPinSaved(pinId))
        let savedPins = storageManager.getSavedPins()
        XCTAssertTrue(savedPins.contains(pinId))
    }
    
    func testRemovePin() {
        // Given
        let pinId = "test_pin_123"
        storageManager.savePin(pinId)
        
        // When
        storageManager.removePin(pinId)
        
        // Then
        XCTAssertFalse(storageManager.isPinSaved(pinId))
    }
    
    func testSaveUsername() {
        // Given
        let username = "test_user"
        
        // When
        storageManager.saveUsername(username)
        
        // Then
        XCTAssertEqual(storageManager.getUsername(), username)
    }
    
    func testPrivateAccountSetting() {
        // Given
        let isPrivate = true
        
        // When
        storageManager.setPrivateAccount(isPrivate)
        
        // Then
        XCTAssertTrue(storageManager.isPrivateAccount())
    }
}

