//
//  ShareToChatViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import UIKit
import Kingfisher

protocol ShareToChatDelegate: AnyObject {
    func didShareToChat(conversation: ConversationModel)
}

class ShareToChatViewController: UIViewController {
    
    // MARK: - UI Components
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let pinPreviewImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 8
        iv.backgroundColor = .systemGray5
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let pinTitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .label
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let sendToLabel: UILabel = {
        let label = UILabel()
        label.text = "Send to"
        label.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .systemBackground
        tv.separatorStyle = .singleLine
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "No conversations yet.\nStart a chat first!"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    // MARK: - Properties
    var pin: PinModel!
    weak var delegate: ShareToChatDelegate?
    private var conversations: [ConversationModel] = []
    
    private var currentUserId: String {
        return FirebaseAuthManager.shared.currentUser?.uid ?? ""
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        loadConversations()
        configurePinPreview()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Send to"
        
        // Close button
        let closeButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(closeTapped))
        closeButton.tintColor = .systemRed
        navigationItem.leftBarButtonItem = closeButton
        
        view.addSubview(headerView)
        headerView.addSubview(pinPreviewImageView)
        headerView.addSubview(pinTitleLabel)
        headerView.addSubview(sendToLabel)
        headerView.addSubview(separatorView)
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 100),
            
            pinPreviewImageView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            pinPreviewImageView.centerYAnchor.constraint(equalTo: headerView.centerYAnchor, constant: -10),
            pinPreviewImageView.widthAnchor.constraint(equalToConstant: 60),
            pinPreviewImageView.heightAnchor.constraint(equalToConstant: 60),
            
            pinTitleLabel.leadingAnchor.constraint(equalTo: pinPreviewImageView.trailingAnchor, constant: 12),
            pinTitleLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            pinTitleLabel.centerYAnchor.constraint(equalTo: pinPreviewImageView.centerYAnchor),
            
            sendToLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            sendToLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -8),
            
            separatorView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            separatorView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            separatorView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5),
            
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            activityIndicator.centerXAnchor.constraint(equalTo: tableView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: tableView.centerYAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ShareChatCell.self, forCellReuseIdentifier: ShareChatCell.identifier)
        tableView.rowHeight = 64
    }
    
    private func configurePinPreview() {
        pinTitleLabel.text = pin.title
        
        if let url = URL(string: pin.imageURL) {
            pinPreviewImageView.kf.setImage(with: url, placeholder: UIImage(systemName: "photo"))
        }
    }
    
    // MARK: - Data Loading
    private func loadConversations() {
        print("🔄 ShareToChat: Loading conversations...")
        
        guard !currentUserId.isEmpty else {
            print("⚠️ ShareToChat: User ID is empty!")
            showEmptyState()
            return
        }
        
        activityIndicator.startAnimating()
        
        FirestoreManager.shared.getConversations(userId: currentUserId) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let conversations):
                    print("✅ ShareToChat: Loaded \(conversations.count) conversations")
                    self.conversations = conversations
                    self.tableView.reloadData()
                    
                    if conversations.isEmpty {
                        self.showEmptyState()
                    } else {
                        self.hideEmptyState()
                    }
                    
                case .failure(let error):
                    print("❌ ShareToChat: Error - \(error.localizedDescription)")
                    self.showEmptyState()
                }
            }
        }
    }
    
    private func showEmptyState() {
        emptyStateLabel.isHidden = false
        tableView.isHidden = true
    }
    
    private func hideEmptyState() {
        emptyStateLabel.isHidden = true
        tableView.isHidden = false
    }
    
    // MARK: - Actions
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
    
    private func sendPinToChat(_ conversation: ConversationModel) {
        guard let currentUser = FirebaseAuthManager.shared.currentUser else { return }
        let currentUserName = currentUser.displayName ?? currentUser.email ?? "User"
        
        // Создаем сообщение с изображением пина
        let message = MessageModel(
            senderId: currentUserId,
            senderName: currentUserName,
            imageURL: pin.imageURL
        )
        
        // Отправляем сообщение
        FirestoreManager.shared.sendMessage(message, conversationId: conversation.id) { [weak self] error in
            guard let self = self else { return }
            
            if let error = error {
                print("Error sending pin: \(error)")
                DispatchQueue.main.async {
                    self.showAlert(message: "Failed to send")
                }
            } else {
                // Обновляем последнее сообщение
                FirestoreManager.shared.updateConversationLastMessage(
                    conversationId: conversation.id,
                    lastMessage: "📷 \(self.pin.title)",
                    senderId: self.currentUserId
                )
                
                DispatchQueue.main.async {
                    self.dismiss(animated: true) {
                        self.delegate?.didShareToChat(conversation: conversation)
                    }
                }
            }
        }
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension ShareToChatViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return conversations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ShareChatCell.identifier, for: indexPath) as? ShareChatCell else {
            return UITableViewCell()
        }
        
        let conversation = conversations[indexPath.row]
        cell.configure(with: conversation, currentUserId: currentUserId)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ShareToChatViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let conversation = conversations[indexPath.row]
        sendPinToChat(conversation)
    }
}

// MARK: - ShareChatCell
class ShareChatCell: UITableViewCell {
    
    static let identifier = "ShareChatCell"
    
    private let avatarView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemRed
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let avatarLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let sendIcon: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "paperplane.fill")
        iv.tintColor = .systemRed
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(avatarView)
        avatarView.addSubview(avatarLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(sendIcon)
        
        NSLayoutConstraint.activate([
            avatarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            avatarView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 48),
            avatarView.heightAnchor.constraint(equalToConstant: 48),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            
            nameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 12),
            nameLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: sendIcon.leadingAnchor, constant: -12),
            
            sendIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            sendIcon.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            sendIcon.widthAnchor.constraint(equalToConstant: 24),
            sendIcon.heightAnchor.constraint(equalToConstant: 24)
        ])
    }
    
    func configure(with conversation: ConversationModel, currentUserId: String) {
        let otherName = conversation.getOtherParticipantName(currentUserId: currentUserId)
        nameLabel.text = otherName
        avatarLabel.text = String(otherName.prefix(1)).uppercased()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        avatarLabel.text = nil
    }
}

