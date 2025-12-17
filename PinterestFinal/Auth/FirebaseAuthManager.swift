//
//  FirebaseAuthManager.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import Foundation
import FirebaseAuth

class FirebaseAuthManager {
    static let shared = FirebaseAuthManager()
    
    private init() {}
    
    var currentUser: FirebaseAuth.User? {
        return Auth.auth().currentUser
    }
    
    var isAuthenticated: Bool {
        return currentUser != nil
    }
    
    // MARK: - Sign Up
    func signUp(email: String, password: String, username: String, completion: @escaping (Result<FirebaseAuth.User, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(NSError(domain: "FirebaseAuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create user"])))
                return
            }
            
            // Сохраняем username
            StorageManager.shared.saveUsername(username)
            
            // Сохраняем данные пользователя для поиска в сообщениях
            FirestoreManager.shared.saveUserForSearch(userId: user.uid, username: username, email: email)
            
            // Обновляем display name
            let changeRequest = user.createProfileChangeRequest()
            changeRequest.displayName = username
            changeRequest.commitChanges { error in
                if let error = error {
                    print("Error updating display name: \(error)")
                }
            }
            
            completion(.success(user))
        }
    }
    
    // MARK: - Sign In
    func signIn(email: String, password: String, completion: @escaping (Result<FirebaseAuth.User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { result, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let user = result?.user else {
                completion(.failure(NSError(domain: "FirebaseAuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to sign in"])))
                return
            }
            
            // Получаем username - либо displayName, либо часть email до @
            let username = user.displayName ?? email.components(separatedBy: "@").first ?? "User"
            
            // Сохраняем username
            StorageManager.shared.saveUsername(username)
            
            // ВСЕГДА сохраняем/обновляем данные пользователя для поиска в сообщениях
            FirestoreManager.shared.saveUserForSearch(userId: user.uid, username: username, email: email)
            
            completion(.success(user))
        }
    }
    
    // MARK: - Sign Out
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
    // MARK: - Password Reset
    func resetPassword(email: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
}
