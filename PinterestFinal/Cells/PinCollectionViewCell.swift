//
//  PinCollectionViewCell.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit
import Kingfisher

class PinCollectionViewCell: UICollectionViewCell {
    
    // MARK: - UI Components
    let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = .systemGray5
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Save", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 20
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let likeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "heart"), for: .normal)
        button.tintColor = .systemGray
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let likeCountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = .systemGray
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let shareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        button.tintColor = .systemGray
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let buttonStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    var pinId: String?
    var isLiked: Bool = false
    var likeCount: Int = 0
    var onSaveTapped: ((String) -> Void)?
    var onLikeTapped: ((String) -> Void)?
    var onShareTapped: ((String) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    private func setupUI() {
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(buttonStackView)
        
        // Like container (button + count)
        let likeContainer = UIView()
        likeContainer.translatesAutoresizingMaskIntoConstraints = false
        likeContainer.addSubview(likeButton)
        likeContainer.addSubview(likeCountLabel)
        
        NSLayoutConstraint.activate([
            likeButton.leadingAnchor.constraint(equalTo: likeContainer.leadingAnchor),
            likeButton.centerYAnchor.constraint(equalTo: likeContainer.centerYAnchor),
            likeCountLabel.leadingAnchor.constraint(equalTo: likeButton.trailingAnchor, constant: 2),
            likeCountLabel.centerYAnchor.constraint(equalTo: likeContainer.centerYAnchor),
            likeCountLabel.trailingAnchor.constraint(lessThanOrEqualTo: likeContainer.trailingAnchor)
        ])
        
        buttonStackView.addArrangedSubview(saveButton)
        buttonStackView.addArrangedSubview(likeContainer)
        buttonStackView.addArrangedSubview(shareButton)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            
            buttonStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            buttonStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            buttonStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            buttonStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            buttonStackView.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        likeButton.addTarget(self, action: #selector(likeButtonTapped), for: .touchUpInside)
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
    }
    
    func configure(with pin: PinModel, isSaved: Bool = false, isLiked: Bool = false, likeCount: Int = 0) {
        pinId = pin.id
        titleLabel.text = pin.title
        self.isLiked = isLiked
        self.likeCount = likeCount
        
        // Загрузка изображения
        loadImage(from: pin.imageURL)
        
        // Обновление состояния кнопки Save
        updateSaveButton(isSaved: isSaved)
        
        // Обновление состояния Like
        updateLikeButton(isLiked: isLiked, count: likeCount)
    }
    
    private func updateLikeButton(isLiked: Bool, count: Int) {
        if isLiked {
            likeButton.setImage(UIImage(systemName: "heart.fill"), for: .normal)
            likeButton.tintColor = .systemRed
        } else {
            likeButton.setImage(UIImage(systemName: "heart"), for: .normal)
            likeButton.tintColor = .systemGray
        }
        
        if count > 0 {
            likeCountLabel.text = "\(count)"
        } else {
            likeCountLabel.text = ""
        }
    }
    
    private func loadImage(from urlString: String) {
        // Проверяем, является ли это локальным путем или URL
        if urlString.hasPrefix("http://") || urlString.hasPrefix("https://") {
            // Сетевой URL - используем Kingfisher
            guard let url = URL(string: urlString) else { return }
            imageView.kf.setImage(
                with: url,
                placeholder: UIImage(systemName: "photo"),
                options: [
                    .transition(.fade(0.3)),
                    .cacheOriginalImage
                ]
            )
        } else {
            // Локальный путь - загружаем напрямую
            if let image = ImageManager.shared.loadImage(from: urlString) {
                imageView.image = image
            } else {
                imageView.image = UIImage(systemName: "photo")
            }
        }
    }
    
    private func updateSaveButton(isSaved: Bool) {
        if isSaved {
            saveButton.setTitle("Saved", for: .normal)
            saveButton.backgroundColor = .systemGray
        } else {
            saveButton.setTitle("Save", for: .normal)
            saveButton.backgroundColor = .systemRed
        }
    }
    
    @objc private func saveButtonTapped() {
        guard let pinId = pinId else { return }
        
        // Анимация нажатия
        UIView.animate(withDuration: 0.1, animations: {
            self.saveButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.saveButton.transform = .identity
            }
        }
        
        onSaveTapped?(pinId)
    }
    
    @objc private func likeButtonTapped() {
        guard let pinId = pinId else { return }
        
        // Анимация нажатия
        UIView.animate(withDuration: 0.1, animations: {
            self.likeButton.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.likeButton.transform = .identity
            }
        }
        
        // Вызываем callback - он обновит StorageManager
        onLikeTapped?(pinId)
        
        // Обновляем UI после изменения в StorageManager
        isLiked = StorageManager.shared.isPinLiked(pinId)
        likeCount = StorageManager.shared.getLikeCount(pinId)
        updateLikeButton(isLiked: isLiked, count: likeCount)
    }
    
    @objc private func shareButtonTapped() {
        guard let pinId = pinId else { return }
        onShareTapped?(pinId)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.kf.cancelDownloadTask()
        imageView.image = nil
        titleLabel.text = nil
        pinId = nil
        isLiked = false
        likeCount = 0
        likeCountLabel.text = ""
    }
}

