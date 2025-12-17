//
//  ConversationModel.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import Foundation

struct ConversationModel {
    let id: String
    let participantIds: [String]
    let participantNames: [String]
    var lastMessage: String
    var lastMessageTimestamp: Date
    var lastMessageSenderId: String
    var unreadCount: Int
    
    init(id: String = UUID().uuidString,
         participantIds: [String],
         participantNames: [String],
         lastMessage: String = "",
         lastMessageTimestamp: Date = Date(),
         lastMessageSenderId: String = "",
         unreadCount: Int = 0) {
        self.id = id
        self.participantIds = participantIds
        self.participantNames = participantNames
        self.lastMessage = lastMessage
        self.lastMessageTimestamp = lastMessageTimestamp
        self.lastMessageSenderId = lastMessageSenderId
        self.unreadCount = unreadCount
    }
    
    // Получить имя другого участника (для отображения в списке чатов)
    func getOtherParticipantName(currentUserId: String) -> String {
        if let index = participantIds.firstIndex(of: currentUserId) {
            let otherIndex = index == 0 ? 1 : 0
            if otherIndex < participantNames.count {
                return participantNames[otherIndex]
            }
        }
        return participantNames.first ?? "Unknown"
    }
    
    func getOtherParticipantId(currentUserId: String) -> String {
        return participantIds.first { $0 != currentUserId } ?? ""
    }
    
    // Создание из Firestore данных
    init?(dictionary: [String: Any], id: String) {
        guard let participantIds = dictionary["participantIds"] as? [String],
              let participantNames = dictionary["participantNames"] as? [String] else {
            return nil
        }
        
        self.id = id
        self.participantIds = participantIds
        self.participantNames = participantNames
        self.lastMessage = dictionary["lastMessage"] as? String ?? ""
        self.lastMessageSenderId = dictionary["lastMessageSenderId"] as? String ?? ""
        self.unreadCount = dictionary["unreadCount"] as? Int ?? 0
        
        if let timestamp = dictionary["lastMessageTimestamp"] as? Double {
            self.lastMessageTimestamp = Date(timeIntervalSince1970: timestamp)
        } else {
            self.lastMessageTimestamp = Date()
        }
    }
    
    // Конвертация в словарь для Firestore
    func toDictionary() -> [String: Any] {
        return [
            "participantIds": participantIds,
            "participantNames": participantNames,
            "lastMessage": lastMessage,
            "lastMessageTimestamp": lastMessageTimestamp.timeIntervalSince1970,
            "lastMessageSenderId": lastMessageSenderId,
            "unreadCount": unreadCount
        ]
    }
}

