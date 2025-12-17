//
//  MessageModel.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import Foundation

enum MessageType: String, Codable {
    case text
    case image
    case pin
}

struct MessageModel {
    let id: String
    let senderId: String
    let senderName: String
    let text: String
    let imageURL: String?
    let pinId: String?
    let pinTitle: String?
    let messageType: MessageType
    let timestamp: Date
    let isRead: Bool
    
    // Текстовое сообщение
    init(id: String = UUID().uuidString,
         senderId: String,
         senderName: String,
         text: String,
         timestamp: Date = Date(),
         isRead: Bool = false) {
        self.id = id
        self.senderId = senderId
        self.senderName = senderName
        self.text = text
        self.imageURL = nil
        self.pinId = nil
        self.pinTitle = nil
        self.messageType = .text
        self.timestamp = timestamp
        self.isRead = isRead
    }
    
    // Сообщение с изображением
    init(id: String = UUID().uuidString,
         senderId: String,
         senderName: String,
         imageURL: String,
         timestamp: Date = Date(),
         isRead: Bool = false) {
        self.id = id
        self.senderId = senderId
        self.senderName = senderName
        self.text = ""
        self.imageURL = imageURL
        self.pinId = nil
        self.pinTitle = nil
        self.messageType = .image
        self.timestamp = timestamp
        self.isRead = isRead
    }
    
    // Сообщение с пином
    init(id: String = UUID().uuidString,
         senderId: String,
         senderName: String,
         pin: PinModel,
         timestamp: Date = Date(),
         isRead: Bool = false) {
        self.id = id
        self.senderId = senderId
        self.senderName = senderName
        self.text = pin.title
        self.imageURL = pin.imageURL
        self.pinId = pin.id
        self.pinTitle = pin.title
        self.messageType = .pin
        self.timestamp = timestamp
        self.isRead = isRead
    }
    
    // Создание из Firestore данных
    init?(dictionary: [String: Any]) {
        guard let id = dictionary["id"] as? String,
              let senderId = dictionary["senderId"] as? String,
              let senderName = dictionary["senderName"] as? String else {
            return nil
        }
        
        self.id = id
        self.senderId = senderId
        self.senderName = senderName
        self.text = dictionary["text"] as? String ?? ""
        self.imageURL = dictionary["imageURL"] as? String
        self.pinId = dictionary["pinId"] as? String
        self.pinTitle = dictionary["pinTitle"] as? String
        
        if let typeString = dictionary["messageType"] as? String,
           let type = MessageType(rawValue: typeString) {
            self.messageType = type
        } else {
            self.messageType = .text
        }
        
        if let timestamp = dictionary["timestamp"] as? Double {
            self.timestamp = Date(timeIntervalSince1970: timestamp)
        } else {
            self.timestamp = Date()
        }
        
        self.isRead = dictionary["isRead"] as? Bool ?? false
    }
    
    // Конвертация в словарь для Firestore
    func toDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "id": id,
            "senderId": senderId,
            "senderName": senderName,
            "text": text,
            "messageType": messageType.rawValue,
            "timestamp": timestamp.timeIntervalSince1970,
            "isRead": isRead
        ]
        
        if let imageURL = imageURL {
            dict["imageURL"] = imageURL
        }
        
        if let pinId = pinId {
            dict["pinId"] = pinId
        }
        
        if let pinTitle = pinTitle {
            dict["pinTitle"] = pinTitle
        }
        
        return dict
    }
}
