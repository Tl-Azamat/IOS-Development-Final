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
                print("Created pin saved to Firestore")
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
    
    func deleteCreatedPin(_ pinId: String, userId: String) {
        db.collection("users").document(userId).collection("createdPins").document(pinId).delete { error in
            if let error = error {
                print("Error deleting created pin: \(error)")
            } else {
                print("Created pin deleted from Firestore")
            }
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
                print("Pin saved to Firestore")
            }
        }
    }
    
    func removeSavedPin(_ pinId: String, userId: String) {
        db.collection("users").document(userId).collection("savedPins").document(pinId).delete { error in
            if let error = error {
                print("Error removing pin: \(error)")
            } else {
                print("Pin removed from Firestore")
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
    
    // MARK: - Likes
    func likePin(_ pinId: String, userId: String, completion: @escaping (Result<Int, Error>) -> Void) {
        let likeRef = db.collection("pins").document(pinId).collection("likes").document(userId)
        let pinRef = db.collection("pins").document(pinId)
        
        likeRef.getDocument { [weak self] document, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            if document?.exists == true {
                // Unlike
                likeRef.delete { error in
                    if let error = error {
                        completion(.failure(error))
                        return
                    }
                    self?.updateLikeCount(pinId: pinId, increment: -1, completion: completion)
                }
            } else {
                // Like
                likeRef.setData(["timestamp": Date()]) { error in
                    if let error = error {
                        completion(.failure(error))
                        return
                    }
                    self?.updateLikeCount(pinId: pinId, increment: 1, completion: completion)
                }
            }
        }
    }
    
    private func updateLikeCount(pinId: String, increment: Int, completion: @escaping (Result<Int, Error>) -> Void) {
        let pinRef = db.collection("pins").document(pinId)
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let pinDocument: DocumentSnapshot
            do {
                try pinDocument = transaction.getDocument(pinRef)
            } catch let fetchError as NSError {
                errorPointer?.pointee = fetchError
                return nil
            }
            
            let currentLikes = pinDocument.data()?["likeCount"] as? Int ?? 0
            let newLikes = max(0, currentLikes + increment)
            
            transaction.setData(["likeCount": newLikes], forDocument: pinRef, merge: true)
            return newLikes
        }) { (result, error) in
            if let error = error {
                completion(.failure(error))
            } else if let newCount = result as? Int {
                completion(.success(newCount))
            } else {
                completion(.success(0))
            }
        }
    }
    
    func isPinLiked(_ pinId: String, userId: String, completion: @escaping (Bool) -> Void) {
        db.collection("pins").document(pinId).collection("likes").document(userId).getDocument { document, error in
            completion(document?.exists ?? false)
        }
    }
    
    func getLikeCount(_ pinId: String, completion: @escaping (Int) -> Void) {
        db.collection("pins").document(pinId).getDocument { document, error in
            let count = document?.data()?["likeCount"] as? Int ?? 0
            completion(count)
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
    
    // MARK: - Messages & Conversations
    
    /// Проверяет существует ли чат между двумя пользователями
    func findExistingConversation(userId1: String, userId2: String, completion: @escaping (ConversationModel?) -> Void) {
        print("Looking for existing conversation between \(userId1) and \(userId2)")
        
        db.collection("conversations")
            .whereField("participantIds", arrayContains: userId1)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error finding conversation: \(error.localizedDescription)")
                    completion(nil)
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("⚠️ No conversations found")
                    completion(nil)
                    return
                }
                
                // Ищем чат где есть оба пользователя
                for document in documents {
                    if let conversation = ConversationModel(dictionary: document.data(), id: document.documentID) {
                        if conversation.participantIds.contains(userId2) {
                            print("Found existing conversation: \(conversation.id)")
                            completion(conversation)
                            return
                        }
                    }
                }
                
                print(" No existing conversation found")
                completion(nil)
            }
    }
    
    /// Создает новую беседу
    func createConversation(_ conversation: ConversationModel, completion: @escaping (Result<ConversationModel, Error>) -> Void) {
        print("   Creating conversation: \(conversation.id)")
        print("   Participants: \(conversation.participantIds)")
        print("   Names: \(conversation.participantNames)")
        
        let conversationRef = db.collection("conversations").document(conversation.id)
        let data = conversation.toDictionary()
        
        print("   Data to save: \(data)")
        
        conversationRef.setData(data) { error in
            if let error = error {
                print("Error creating conversation: \(error.localizedDescription)")
                completion(.failure(error))
            } else {
                print("Conversation created successfully!")
                completion(.success(conversation))
            }
        }
    }
    
    /// Получает все беседы пользователя
    func getConversations(userId: String, completion: @escaping (Result<[ConversationModel], Error>) -> Void) {
        print("Loading conversations for user: \(userId)")
        
        db.collection("conversations")
            .whereField("participantIds", arrayContains: userId)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error loading conversations: \(error.localizedDescription)")
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    print("No documents found")
                    completion(.success([]))
                    return
                }
                
                print("Found \(documents.count) conversation documents")
                
                var conversations: [ConversationModel] = []
                for document in documents {
                    if let conversation = ConversationModel(dictionary: document.data(), id: document.documentID) {
                        conversations.append(conversation)
                        print("Parsed conversation: \(conversation.id)")
                    } else {
                        print("Failed to parse document: \(document.documentID)")
                    }
                }
                
                // Сортируем на клиенте по времени последнего сообщения
                conversations.sort { $0.lastMessageTimestamp > $1.lastMessageTimestamp }
                
                print("Total conversations loaded: \(conversations.count)")
                completion(.success(conversations))
            }
    }
    
    /// Удаляет беседу
    func deleteConversation(conversationId: String, completion: @escaping (Error?) -> Void) {
        // Удаляем все сообщения в беседе
        db.collection("conversations").document(conversationId).collection("messages").getDocuments { [weak self] snapshot, error in
            if let error = error {
                completion(error)
                return
            }
            
            let batch = self?.db.batch()
            snapshot?.documents.forEach { document in
                batch?.deleteDocument(document.reference)
            }
            
            // Удаляем саму беседу
            if let conversationRef = self?.db.collection("conversations").document(conversationId) {
                batch?.deleteDocument(conversationRef)
            }
            
            batch?.commit { error in
                if let error = error {
                    completion(error)
                } else {
                    print("Conversation deleted")
                    completion(nil)
                }
            }
        }
    }
    
    /// Отправляет сообщение
    func sendMessage(_ message: MessageModel, conversationId: String, completion: @escaping (Error?) -> Void) {
        let messageRef = db.collection("conversations").document(conversationId).collection("messages").document(message.id)
        
        messageRef.setData(message.toDictionary()) { error in
            if let error = error {
                completion(error)
            } else {
                print("Message sent")
                completion(nil)
            }
        }
    }
    
    /// Получает сообщения беседы
    func getMessages(conversationId: String, completion: @escaping (Result<[MessageModel], Error>) -> Void) {
        db.collection("conversations").document(conversationId).collection("messages")
            .order(by: "timestamp", descending: false)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var messages: [MessageModel] = []
                for document in documents {
                    if let message = MessageModel(dictionary: document.data()) {
                        messages.append(message)
                    }
                }
                
                completion(.success(messages))
            }
    }
    
    /// Слушает новые сообщения в реальном времени
    func listenToMessages(conversationId: String, completion: @escaping (Result<[MessageModel], Error>) -> Void) -> ListenerRegistration {
        return db.collection("conversations").document(conversationId).collection("messages")
            .order(by: "timestamp", descending: false)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var messages: [MessageModel] = []
                for document in documents {
                    if let message = MessageModel(dictionary: document.data()) {
                        messages.append(message)
                    }
                }
                
                completion(.success(messages))
            }
    }
    
    /// Обновляет последнее сообщение беседы
    func updateConversationLastMessage(conversationId: String, lastMessage: String, senderId: String) {
        let conversationRef = db.collection("conversations").document(conversationId)
        
        conversationRef.updateData([
            "lastMessage": lastMessage,
            "lastMessageTimestamp": Date().timeIntervalSince1970,
            "lastMessageSenderId": senderId
        ]) { error in
            if let error = error {
                print("Error updating conversation: \(error)")
            }
        }
    }
    
    /// Отмечает сообщение как прочитанное
    func markMessageAsRead(conversationId: String, messageId: String) {
        let messageRef = db.collection("conversations").document(conversationId).collection("messages").document(messageId)
        
        messageRef.updateData(["isRead": true]) { error in
            if let error = error {
                print("Error marking message as read: \(error)")
            }
        }
    }
    
    // MARK: - User Search
    
    /// Сохраняет данные пользователя для поиска
    func saveUserForSearch(userId: String, username: String, email: String) {
        let userData: [String: Any] = [
            "userId": userId,
            "username": username,
            "usernameLowercased": username.lowercased(),
            "email": email.lowercased(),
            "searchableEmail": email.lowercased(),
            "createdAt": Date().timeIntervalSince1970
        ]
        
        db.collection("users").document(userId).setData(userData, merge: true) { error in
            if let error = error {
                print("Error saving user data: \(error)")
            } else {
                print("User data saved for search")
            }
        }
    }
    
    /// Поиск пользователей по email или username
    func searchUsers(query: String, completion: @escaping (Result<[SearchedUser], Error>) -> Void) {
        let lowercasedQuery = query.lowercased()
        
        // Если запрос пустой - получаем всех пользователей
        if lowercasedQuery.isEmpty {
            getAllUsers(completion: completion)
            return
        }
        
        // Сначала ищем по email
        db.collection("users")
            .whereField("searchableEmail", isGreaterThanOrEqualTo: lowercasedQuery)
            .whereField("searchableEmail", isLessThan: lowercasedQuery + "\u{f8ff}")
            .limit(to: 20)
            .getDocuments { [weak self] snapshot, error in
                if let error = error {
                    print("Search error: \(error)")
                    // При ошибке пробуем получить всех пользователей
                    self?.getAllUsers(completion: completion)
                    return
                }
                
                var users: [SearchedUser] = []
                
                if let documents = snapshot?.documents {
                    for document in documents {
                        let data = document.data()
                        if let userId = data["userId"] as? String,
                           let username = data["username"] as? String,
                           let email = data["email"] as? String {
                            let user = SearchedUser(userId: userId, username: username, email: email)
                            users.append(user)
                        }
                    }
                }
                
                // Если по email ничего не нашли, ищем по username
                if users.isEmpty {
                    self?.searchByUsername(query: lowercasedQuery, completion: completion)
                } else {
                    completion(.success(users))
                }
            }
    }
    
    /// Поиск по username
    private func searchByUsername(query: String, completion: @escaping (Result<[SearchedUser], Error>) -> Void) {
        db.collection("users")
            .whereField("usernameLowercased", isGreaterThanOrEqualTo: query)
            .whereField("usernameLowercased", isLessThan: query + "\u{f8ff}")
            .limit(to: 20)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var users: [SearchedUser] = []
                for document in documents {
                    let data = document.data()
                    if let userId = data["userId"] as? String,
                       let username = data["username"] as? String,
                       let email = data["email"] as? String {
                        let user = SearchedUser(userId: userId, username: username, email: email)
                        users.append(user)
                    }
                }
                
                completion(.success(users))
            }
    }
    
    /// Получить всех пользователей (для отображения когда поиск пустой)
    func getAllUsers(completion: @escaping (Result<[SearchedUser], Error>) -> Void) {
        db.collection("users")
            .limit(to: 50)
            .getDocuments { snapshot, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    completion(.success([]))
                    return
                }
                
                var users: [SearchedUser] = []
                for document in documents {
                    let data = document.data()
                    if let userId = data["userId"] as? String,
                       let username = data["username"] as? String,
                       let email = data["email"] as? String {
                        let user = SearchedUser(userId: userId, username: username, email: email)
                        users.append(user)
                    }
                }
                
                completion(.success(users))
            }
    }
}

