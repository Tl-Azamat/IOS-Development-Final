//
//  PinDetailViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit
import Kingfisher

class PinDetailViewController: UIViewController {
    
    var pin: PinModel?
    private var isSaved: Bool = false
    private var isLiked: Bool = false
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let sv = UIScrollView()
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray6
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionTextView: UITextView = {
        let tv = UITextView()
        tv.font = UIFont.systemFont(ofSize: 16)
        tv.textColor = .secondaryLabel
        tv.isEditable = false
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Bottom Action Bar
    private let actionBarView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Save", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemRed
        button.layer.cornerRadius = 24
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let likeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "heart", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 24
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let shareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "paperplane", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 24
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let moreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "ellipsis", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 24
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
        configure()
        checkSavedStatus()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(scrollView)
        view.addSubview(actionBarView)
        
        scrollView.addSubview(contentView)
        contentView.addSubview(imageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(authorLabel)
        contentView.addSubview(descriptionTextView)
        
        actionBarView.addSubview(separatorView)
        actionBarView.addSubview(saveButton)
        actionBarView.addSubview(likeButton)
        actionBarView.addSubview(shareButton)
        actionBarView.addSubview(moreButton)
        
        NSLayoutConstraint.activate([
            // Action Bar
            actionBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            actionBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            actionBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            actionBarView.heightAnchor.constraint(equalToConstant: 70),
            
            separatorView.topAnchor.constraint(equalTo: actionBarView.topAnchor),
            separatorView.leadingAnchor.constraint(equalTo: actionBarView.leadingAnchor),
            separatorView.trailingAnchor.constraint(equalTo: actionBarView.trailingAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5),
            
            // Buttons in action bar
            moreButton.leadingAnchor.constraint(equalTo: actionBarView.leadingAnchor, constant: 16),
            moreButton.centerYAnchor.constraint(equalTo: actionBarView.centerYAnchor),
            moreButton.widthAnchor.constraint(equalToConstant: 48),
            moreButton.heightAnchor.constraint(equalToConstant: 48),
            
            shareButton.leadingAnchor.constraint(equalTo: moreButton.trailingAnchor, constant: 12),
            shareButton.centerYAnchor.constraint(equalTo: actionBarView.centerYAnchor),
            shareButton.widthAnchor.constraint(equalToConstant: 48),
            shareButton.heightAnchor.constraint(equalToConstant: 48),
            
            likeButton.leadingAnchor.constraint(equalTo: shareButton.trailingAnchor, constant: 12),
            likeButton.centerYAnchor.constraint(equalTo: actionBarView.centerYAnchor),
            likeButton.widthAnchor.constraint(equalToConstant: 48),
            likeButton.heightAnchor.constraint(equalToConstant: 48),
            
            saveButton.trailingAnchor.constraint(equalTo: actionBarView.trailingAnchor, constant: -16),
            saveButton.centerYAnchor.constraint(equalTo: actionBarView.centerYAnchor),
            saveButton.widthAnchor.constraint(equalToConstant: 100),
            saveButton.heightAnchor.constraint(equalToConstant: 48),
            
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: actionBarView.topAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalToConstant: 400),
            
            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            authorLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            authorLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            authorLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            descriptionTextView.topAnchor.constraint(equalTo: authorLabel.bottomAnchor, constant: 16),
            descriptionTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            descriptionTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            descriptionTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupActions() {
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        likeButton.addTarget(self, action: #selector(likeButtonTapped), for: .touchUpInside)
        shareButton.addTarget(self, action: #selector(shareButtonTapped), for: .touchUpInside)
        moreButton.addTarget(self, action: #selector(moreButtonTapped), for: .touchUpInside)
    }
    
    private func configure() {
        guard let pin = pin else { return }
        
        titleLabel.text = pin.title
        authorLabel.text = "By: \(pin.author)"
        descriptionTextView.text = pin.description ?? "No description available"
        
        // Загрузка изображения
        if pin.imageURL.hasPrefix("http://") || pin.imageURL.hasPrefix("https://") {
            if let url = URL(string: pin.imageURL) {
                imageView.kf.setImage(
                    with: url,
                    placeholder: UIImage(systemName: "photo"),
                    options: [
                        .transition(.fade(0.3)),
                        .cacheOriginalImage
                    ]
                )
            }
        } else {
            if let image = ImageManager.shared.loadImage(from: pin.imageURL) {
                imageView.image = image
            } else {
                imageView.image = UIImage(systemName: "photo")
            }
        }
    }
    
    private func checkSavedStatus() {
        guard let pin = pin else { return }
        isSaved = StorageManager.shared.isPinSaved(pin.id)
        updateSaveButton()
    }
    
    private func updateSaveButton() {
        if isSaved {
            saveButton.setTitle("Saved", for: .normal)
            saveButton.backgroundColor = .black
        } else {
            saveButton.setTitle("Save", for: .normal)
            saveButton.backgroundColor = .systemRed
        }
    }
    
    private func updateLikeButton() {
        if isLiked {
            likeButton.setImage(UIImage(systemName: "heart.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
            likeButton.tintColor = .systemRed
        } else {
            likeButton.setImage(UIImage(systemName: "heart", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24)), for: .normal)
            likeButton.tintColor = .label
        }
    }
    
    // MARK: - Actions
    @objc private func saveButtonTapped() {
        guard let pin = pin else { return }
        guard let userId = FirebaseAuthManager.shared.currentUser?.uid else {
            showAlert(message: "Please log in to save pins")
            return
        }
        
        // Анимация
        UIView.animate(withDuration: 0.1, animations: {
            self.saveButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.saveButton.transform = .identity
            }
        }
        
        isSaved.toggle()
        
        if isSaved {
            StorageManager.shared.savePin(pin.id)
            FirestoreManager.shared.savePin(pin.id, userId: userId, pin: pin)
        } else {
            StorageManager.shared.removePin(pin.id)
            FirestoreManager.shared.removeSavedPin(pin.id, userId: userId)
        }
        
        updateSaveButton()
    }
    
    @objc private func likeButtonTapped() {
        // Анимация
        UIView.animate(withDuration: 0.1, animations: {
            self.likeButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.likeButton.transform = .identity
            }
        }
        
        isLiked.toggle()
        updateLikeButton()
    }
    
    @objc private func shareButtonTapped() {
        guard let pin = pin else { return }
        
        let alertController = UIAlertController(title: "Share", message: nil, preferredStyle: .actionSheet)
        
        // Отправить в чат
        alertController.addAction(UIAlertAction(title: "Send to Chat", style: .default) { [weak self] _ in
            self?.showShareToChat(pin: pin)
        })
        
        // Системный share
        alertController.addAction(UIAlertAction(title: "Share via...", style: .default) { [weak self] _ in
            let activityVC = UIActivityViewController(activityItems: [pin.title, pin.imageURL], applicationActivities: nil)
            self?.present(activityVC, animated: true)
        })
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alertController, animated: true)
    }
    
    private func showShareToChat(pin: PinModel) {
        let shareToChatVC = ShareToChatViewController()
        shareToChatVC.pin = pin
        shareToChatVC.delegate = self
        let navController = UINavigationController(rootViewController: shareToChatVC)
        present(navController, animated: true)
    }
    
    @objc private func moreButtonTapped() {
        guard let pin = pin else { return }
        
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "Download Image", style: .default) { [weak self] _ in
            self?.downloadImage()
        })
        
        alertController.addAction(UIAlertAction(title: "Copy Link", style: .default) { _ in
            UIPasteboard.general.string = pin.imageURL
        })
        
        alertController.addAction(UIAlertAction(title: "Report", style: .destructive) { [weak self] _ in
            self?.showAlert(message: "Thank you for your report")
        })
        
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alertController, animated: true)
    }
    
    private func downloadImage() {
        guard let image = imageView.image else { return }
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }
    
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            showAlert(message: "Error saving image: \(error.localizedDescription)")
        } else {
            showAlert(message: "Image saved to Photos!", title: "Success")
        }
    }
    
    private func showAlert(message: String, title: String = "Info") {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - ShareToChatDelegate
extension PinDetailViewController: ShareToChatDelegate {
    func didShareToChat(conversation: ConversationModel) {
        let alert = UIAlertController(title: "Sent!", message: "Pin shared successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
