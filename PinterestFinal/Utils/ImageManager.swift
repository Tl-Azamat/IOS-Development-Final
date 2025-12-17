//
//  ImageManager.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class ImageManager {
    static let shared = ImageManager()
    
    private var documentsPath: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private init() {}
    
    // Сохраняет изображение и возвращает только имя файла (не полный путь)
    func saveImage(_ image: UIImage, withName name: String) -> String? {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else { return nil }
        
        let fileName = "\(name).jpg"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        do {
            try imageData.write(to: fileURL)
            return fileName // Возвращаем только имя файла
        } catch {
            print("Error saving image: \(error)")
            return nil
        }
    }
    
    // Загружает изображение по имени файла или полному пути
    func loadImage(from pathOrName: String) -> UIImage? {
        // Если это полный путь, пробуем загрузить напрямую
        if pathOrName.hasPrefix("/") {
            if let image = UIImage(contentsOfFile: pathOrName) {
                return image
            }
        }
        
        // Пробуем как имя файла в Documents
        let fileName = (pathOrName as NSString).lastPathComponent
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        if let image = UIImage(contentsOfFile: fileURL.path) {
            return image
        }
        
        // Пробуем добавить .jpg если нет расширения
        if !fileName.contains(".") {
            let jpgURL = documentsPath.appendingPathComponent("\(fileName).jpg")
            return UIImage(contentsOfFile: jpgURL.path)
        }
        
        return nil
    }
    
    func deleteImage(at pathOrName: String) {
        let fileName = (pathOrName as NSString).lastPathComponent
        let fileURL = documentsPath.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    // Получает полный путь к файлу
    func getFullPath(for fileName: String) -> String {
        return documentsPath.appendingPathComponent(fileName).path
    }
}

