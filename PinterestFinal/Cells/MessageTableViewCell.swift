//
//  MessageTableViewCell.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import UIKit
import Kingfisher

class MessageTableViewCell: UITableViewCell {
    
    static let identifier = "MessageTableViewCell"
    
    // MARK: - UI Components
    private let bubbleView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 18
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let messageImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 12
        iv.backgroundColor = .systemGray5
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.isHidden = true
        return iv
    }()
    
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 11)
        label.textColor = .tertiaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let readIndicator: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "checkmark")
        iv.tintColor = .systemBlue
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        iv.isHidden = true
        return iv
    }()
    
    // MARK: - Constraints
    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!
    private var imageWidthConstraint: NSLayoutConstraint!
    private var imageHeightConstraint: NSLayoutConstraint!
    private var timeLabelLeadingConstraint: NSLayoutConstraint!
    private var timeLabelTrailingConstraint: NSLayoutConstraint!
    
    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup
    private func setupUI() {
        backgroundColor = .clear
        selectionStyle = .none
        
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
        bubbleView.addSubview(messageImageView)
        contentView.addSubview(timeLabel)
        contentView.addSubview(readIndicator)
        
        leadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16)
        trailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        imageWidthConstraint = messageImageView.widthAnchor.constraint(equalToConstant: 200)
        imageHeightConstraint = messageImageView.heightAnchor.constraint(equalToConstant: 200)
        timeLabelLeadingConstraint = timeLabel.leadingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: 8)
        timeLabelTrailingConstraint = timeLabel.trailingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: -8)
        
        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.75),
            
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 10),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 14),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -14),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -10),
            
            messageImageView.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 4),
            messageImageView.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 4),
            messageImageView.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -4),
            messageImageView.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -4),
            
            timeLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -2),
            
            readIndicator.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            readIndicator.trailingAnchor.constraint(equalTo: timeLabel.leadingAnchor, constant: -4),
            readIndicator.widthAnchor.constraint(equalToConstant: 12),
            readIndicator.heightAnchor.constraint(equalToConstant: 12)
        ])
    }
    
    // MARK: - Configure
    func configure(with message: MessageModel, isFromCurrentUser: Bool) {
        timeLabel.text = formatTime(message.timestamp)
        
        // Сбрасываем constraints
        leadingConstraint.isActive = false
        trailingConstraint.isActive = false
        timeLabelLeadingConstraint.isActive = false
        timeLabelTrailingConstraint.isActive = false
        imageWidthConstraint.isActive = false
        imageHeightConstraint.isActive = false
        
        // Настраиваем тип сообщения
        if (message.messageType == .image || message.messageType == .pin), let imageURL = message.imageURL {
            // Сообщение с изображением или пином
            messageLabel.isHidden = true
            messageImageView.isHidden = false
            
            imageWidthConstraint.isActive = true
            imageHeightConstraint.isActive = true
            
            // Загружаем изображение
            if imageURL.hasPrefix("http") {
                if let url = URL(string: imageURL) {
                    messageImageView.kf.setImage(
                        with: url,
                        placeholder: UIImage(systemName: "photo"),
                        options: [.transition(.fade(0.3))]
                    )
                }
            } else {
                // Локальный путь
                if let image = ImageManager.shared.loadImage(from: imageURL) {
                    messageImageView.image = image
                }
            }
        } else {
            // Текстовое сообщение
            messageLabel.isHidden = false
            messageImageView.isHidden = true
            messageLabel.text = message.text
        }
        
        if isFromCurrentUser {
            // Сообщение справа (отправленное)
            trailingConstraint.isActive = true
            timeLabelTrailingConstraint.isActive = true
            
            if message.messageType == .image || message.messageType == .pin {
                bubbleView.backgroundColor = .clear
            } else {
                bubbleView.backgroundColor = .systemRed
                messageLabel.textColor = .white
            }
            
            // Read indicator
            readIndicator.isHidden = !message.isRead
        } else {
            // Сообщение слева (полученное)
            leadingConstraint.isActive = true
            timeLabelLeadingConstraint.isActive = true
            
            if message.messageType == .image || message.messageType == .pin {
                bubbleView.backgroundColor = .clear
            } else {
                bubbleView.backgroundColor = .systemGray5
                messageLabel.textColor = .label
            }
            
            readIndicator.isHidden = true
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        messageLabel.text = nil
        messageLabel.isHidden = false
        messageImageView.image = nil
        messageImageView.isHidden = true
        messageImageView.kf.cancelDownloadTask()
        timeLabel.text = nil
        leadingConstraint.isActive = false
        trailingConstraint.isActive = false
        timeLabelLeadingConstraint.isActive = false
        timeLabelTrailingConstraint.isActive = false
        imageWidthConstraint.isActive = false
        imageHeightConstraint.isActive = false
        readIndicator.isHidden = true
    }
}
