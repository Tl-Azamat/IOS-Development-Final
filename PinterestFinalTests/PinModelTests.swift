//
//  PinModelTests.swift
//  PinterestFinalTests
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import XCTest
@testable import PinterestFinal

class PinModelTests: XCTestCase {
    
    func testPinModelInitialization() {
        // Given
        let id = "test_id"
        let imageURL = "https://example.com/image.jpg"
        let title = "Test Title"
        let description = "Test Description"
        let author = "test_author"
        let width = 400
        let height = 600
        let likes = 100
        
        // When
        let pin = PinModel(
            id: id,
            imageURL: imageURL,
            title: title,
            description: description,
            author: author,
            width: width,
            height: height,
            likes: likes
        )
        
        // Then
        XCTAssertEqual(pin.id, id)
        XCTAssertEqual(pin.imageURL, imageURL)
        XCTAssertEqual(pin.title, title)
        XCTAssertEqual(pin.description, description)
        XCTAssertEqual(pin.author, author)
        XCTAssertEqual(pin.width, width)
        XCTAssertEqual(pin.height, height)
        XCTAssertEqual(pin.likes, likes)
    }
    
    func testPinModelWithNilDescription() {
        // Given
        let pin = PinModel(
            id: "test_id",
            imageURL: "https://example.com/image.jpg",
            title: "Test Title",
            description: nil,
            author: "test_author",
            width: 400,
            height: 600,
            likes: 100
        )
        
        // Then
        XCTAssertNil(pin.description)
    }
}

