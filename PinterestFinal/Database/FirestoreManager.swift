//
//  FirestoreManager.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation
import FirebaseFirestore

class FirestoreManager {
    static let shared = FirestoreManager()
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Created Pins
    func saveCreatedPin(_ pin: PinModel, userId: String) {
        let pinData: [String: Any] = [
            "id": pin.id,
            "imageURL": pin.imageURL,
            "title": pin.title,
            "description": pin.description ?? "",
            "author": pin.author,
            "width": pin.width,
            "height": pin.height,
            "likes": pin.likes,
            "createdAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(userId).collection("createdPins").document(pin.id).setData(pinData) { error in
            if let error = error {
                print("Error saving created pin: \(error)")
            } else {
                print("✅ Created pin saved to Firestore")
            }
        }
    }
    
    func getCreatedPins(userId: String, completion: @escaping (Result<[PinModel], Error>) -> Void) {
        db.collection("users").document(userId).collection("createdPins")
            .order(by: "createdAt", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var pins: [PinModel] = []
                for document in documents {
                    let data = document.data()
                    if let pin = self.parsePinFromData(data) {
                        pins.append(pin)
                    }
                }
                
                completion(.success(pins))
            }
    }
    
    // MARK: - Saved Pins
    func savePin(_ pinId: String, userId: String, pin: PinModel) {
        let pinData: [String: Any] = [
            "id": pin.id,
            "imageURL": pin.imageURL,
            "title": pin.title,
            "description": pin.description ?? "",
            "author": pin.author,
            "width": pin.width,
            "height": pin.height,
            "likes": pin.likes,
            "savedAt": Timestamp(date: Date())
        ]
        
        db.collection("users").document(userId).collection("savedPins").document(pinId).setData(pinData) { error in
            if let error = error {
                print("Error saving pin: \(error)")
            } else {
                print("✅ Pin saved to Firestore")
            }
        }
    }
    
    func removeSavedPin(_ pinId: String, userId: String) {
        db.collection("users").document(userId).collection("savedPins").document(pinId).delete { error in
            if let error = error {
                print("Error removing pin: \(error)")
            } else {
                print("✅ Pin removed from Firestore")
            }
        }
    }
    
    func getSavedPins(userId: String, completion: @escaping (Result<[PinModel], Error>) -> Void) {
        db.collection("users").document(userId).collection("savedPins")
            .order(by: "savedAt", descending: true)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var pins: [PinModel] = []
                for document in documents {
                    let data = document.data()
                    if let pin = self.parsePinFromData(data) {
                        pins.append(pin)
                    }
                }
                
                completion(.success(pins))
            }
    }
    
    func isPinSaved(_ pinId: String, userId: String, completion: @escaping (Bool) -> Void) {
        db.collection("users").document(userId).collection("savedPins").document(pinId).getDocument { document, error in
            if let error = error {
                print("Error checking pin: \(error)")
                completion(false)
                return
            }
            
            completion(document?.exists ?? false)
        }
    }
    
    // MARK: - Helper Methods
    private func parsePinFromData(_ data: [String: Any]) -> PinModel? {
        guard let id = data["id"] as? String,
              let imageURL = data["imageURL"] as? String,
              let title = data["title"] as? String,
              let author = data["author"] as? String,
              let width = data["width"] as? Int,
              let height = data["height"] as? Int,
              let likes = data["likes"] as? Int else {
            return nil
        }
        
        let description = data["description"] as? String
        
        return PinModel(
            id: id,
            imageURL: imageURL,
            title: title,
            description: description,
            author: author,
            width: width,
            height: height,
            likes: likes
        )
    }
}

