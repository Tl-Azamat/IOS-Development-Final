//
//  MessagesViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import UIKit

class MessagesViewController: UIViewController {
    
    // MARK: - UI Components
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .systemBackground
        tv.separatorStyle = .singleLine
        tv.separatorInset = UIEdgeInsets(top: 0, left: 84, bottom: 0, right: 0)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let emptyImageView: UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(systemName: "bubble.left.and.bubble.right")
        iv.tintColor = .systemGray3
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let emptyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "No Messages Yet"
        label.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        label.textColor = .label
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emptySubtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Start a conversation with someone!"
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .large)
        ai.hidesWhenStopped = true
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    // MARK: - Properties
    private var conversations: [ConversationModel] = []
    private var currentUserId: String {
        return FirebaseAuthManager.shared.currentUser?.uid ?? ""
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupNavigationBar()
        
        // Регистрируем текущего пользователя для поиска другими
        registerCurrentUserForSearch()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadConversations()
    }
    
    /// Регистрирует текущего пользователя в Firestore для поиска
    private func registerCurrentUserForSearch() {
        guard let user = FirebaseAuthManager.shared.currentUser else { return }
        
        let username = user.displayName ?? user.email?.components(separatedBy: "@").first ?? "User"
        let email = user.email ?? ""
        
        FirestoreManager.shared.saveUserForSearch(
            userId: user.uid,
            username: username,
            email: email
        )
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Messages"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(tableView)
        view.addSubview(emptyStateView)
        view.addSubview(activityIndicator)
        
        emptyStateView.addSubview(emptyImageView)
        emptyStateView.addSubview(emptyTitleLabel)
        emptyStateView.addSubview(emptySubtitleLabel)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            emptyImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyImageView.widthAnchor.constraint(equalToConstant: 80),
            emptyImageView.heightAnchor.constraint(equalToConstant: 80),
            
            emptyTitleLabel.topAnchor.constraint(equalTo: emptyImageView.bottomAnchor, constant: 16),
            emptyTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            
            emptySubtitleLabel.topAnchor.constraint(equalTo: emptyTitleLabel.bottomAnchor, constant: 8),
            emptySubtitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptySubtitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptySubtitleLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ConversationTableViewCell.self, forCellReuseIdentifier: ConversationTableViewCell.identifier)
        tableView.rowHeight = 76
        
        // Pull to Refresh
        refreshControl.addTarget(self, action: #selector(refreshConversations), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    @objc private func refreshConversations() {
        loadConversations()
    }
    
    private func setupNavigationBar() {
        let newMessageButton = UIBarButtonItem(
            image: UIImage(systemName: "square.and.pencil"),
            style: .plain,
            target: self,
            action: #selector(newMessageTapped)
        )
        newMessageButton.tintColor = .systemRed
        navigationItem.rightBarButtonItem = newMessageButton
    }
    
    // MARK: - Data Loading
    private func loadConversations() {
        print("🔄 MessagesVC: Loading conversations...")
        print("   Current User ID: \(currentUserId)")
        
        guard !currentUserId.isEmpty else {
            print("⚠️ MessagesVC: User ID is empty!")
            refreshControl.endRefreshing()
            showEmptyState()
            return
        }
        
        if !refreshControl.isRefreshing {
            activityIndicator.startAnimating()
        }
        
        FirestoreManager.shared.getConversations(userId: currentUserId) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                self.refreshControl.endRefreshing()
                
                switch result {
                case .success(let conversations):
                    print("✅ MessagesVC: Loaded \(conversations.count) conversations")
                    self.conversations = conversations
                    self.tableView.reloadData()
                    
                    if conversations.isEmpty {
                        self.showEmptyState()
                    } else {
                        self.hideEmptyState()
                    }
                    
                case .failure(let error):
                    print("❌ MessagesVC: Error - \(error.localizedDescription)")
                    self.showEmptyState()
                }
            }
        }
    }
    
    private func showEmptyState() {
        emptyStateView.isHidden = false
        tableView.isHidden = true
    }
    
    private func hideEmptyState() {
        emptyStateView.isHidden = true
        tableView.isHidden = false
    }
    
    // MARK: - Actions
    @objc private func newMessageTapped() {
        let newChatVC = NewConversationViewController()
        newChatVC.delegate = self
        let navController = UINavigationController(rootViewController: newChatVC)
        present(navController, animated: true)
    }
    
    private func openChat(with conversation: ConversationModel) {
        let chatVC = ChatViewController()
        chatVC.conversation = conversation
        chatVC.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(chatVC, animated: true)
    }
}

// MARK: - UITableViewDataSource
extension MessagesViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return conversations.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ConversationTableViewCell.identifier, for: indexPath) as? ConversationTableViewCell else {
            return UITableViewCell()
        }
        
        let conversation = conversations[indexPath.row]
        cell.configure(with: conversation, currentUserId: currentUserId)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension MessagesViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let conversation = conversations[indexPath.row]
        openChat(with: conversation)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            guard let self = self else { return }
            
            let conversation = self.conversations[indexPath.row]
            
            // Удаляем из Firestore
            FirestoreManager.shared.deleteConversation(conversationId: conversation.id) { error in
                if let error = error {
                    print("Error deleting conversation: \(error)")
                    completion(false)
                } else {
                    DispatchQueue.main.async {
                        self.conversations.remove(at: indexPath.row)
                        tableView.deleteRows(at: [indexPath], with: .automatic)
                        
                        if self.conversations.isEmpty {
                            self.showEmptyState()
                        }
                        completion(true)
                    }
                }
            }
        }
        deleteAction.image = UIImage(systemName: "trash")
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

// MARK: - NewConversationViewControllerDelegate
extension MessagesViewController: NewConversationViewControllerDelegate {
    func didSelectUser(_ user: SearchedUser) {
        // Сначала проверяем в Firestore существует ли уже чат
        FirestoreManager.shared.findExistingConversation(userId1: currentUserId, userId2: user.userId) { [weak self] existingConversation in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let conversation = existingConversation {
                    // Чат уже существует - открываем его
                    print("✅ Opening existing conversation")
                    
                    // Добавляем в локальный список если его там нет
                    if !self.conversations.contains(where: { $0.id == conversation.id }) {
                        self.conversations.insert(conversation, at: 0)
                        self.tableView.reloadData()
                        self.hideEmptyState()
                    }
                    
                    self.openChat(with: conversation)
                } else {
                    // Создаем новый чат
                    self.createNewConversation(with: user)
                }
            }
        }
    }
    
    private func createNewConversation(with user: SearchedUser) {
        guard let currentUser = FirebaseAuthManager.shared.currentUser else { return }
        let currentUserName = currentUser.displayName ?? currentUser.email ?? "User"
        
        let newConversation = ConversationModel(
            participantIds: [currentUserId, user.userId],
            participantNames: [currentUserName, user.username]
        )
        
        FirestoreManager.shared.createConversation(newConversation) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                switch result {
                case .success(let conversation):
                    self.conversations.insert(conversation, at: 0)
                    self.tableView.reloadData()
                    self.hideEmptyState()
                    self.openChat(with: conversation)
                    
                case .failure(let error):
                    print("❌ Error creating conversation: \(error)")
                }
            }
        }
    }
}

