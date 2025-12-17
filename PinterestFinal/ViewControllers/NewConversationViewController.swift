//
//  NewConversationViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import UIKit

// Модель для поиска пользователей
struct SearchedUser {
    let userId: String
    let username: String
    let email: String
}

protocol NewConversationViewControllerDelegate: AnyObject {
    func didSelectUser(_ user: SearchedUser)
}

class NewConversationViewController: UIViewController {
    
    // MARK: - UI Components
    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Search users by email..."
        sb.searchBarStyle = .minimal
        sb.translatesAutoresizingMaskIntoConstraints = false
        return sb
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .systemBackground
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let emptyStateLabel: UILabel = {
        let label = UILabel()
        label.text = "Search for users to start a conversation"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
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
    weak var delegate: NewConversationViewControllerDelegate?
    private var searchResults: [SearchedUser] = []
    private var searchTimer: Timer?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupNavigationBar()
        
        // Загружаем всех пользователей при открытии
        loadAllUsers()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Не фокусируемся на поиске сразу, чтобы пользователь видел список
    }
    
    private func loadAllUsers() {
        activityIndicator.startAnimating()
        emptyStateLabel.isHidden = true
        tableView.isHidden = true
        
        FirestoreManager.shared.getAllUsers { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let users):
                    // Фильтруем текущего пользователя
                    let currentUserId = FirebaseAuthManager.shared.currentUser?.uid ?? ""
                    self.searchResults = users.filter { $0.userId != currentUserId }
                    self.tableView.reloadData()
                    
                    if self.searchResults.isEmpty {
                        self.tableView.isHidden = true
                        self.emptyStateLabel.text = "No other users found.\n\nTo test messaging:\n1. Log out\n2. Create a new account\n3. Log back in to your first account\n4. Find the new user here"
                        self.emptyStateLabel.isHidden = false
                    } else {
                        self.tableView.isHidden = false
                        self.emptyStateLabel.isHidden = true
                    }
                    
                case .failure(let error):
                    print("Error loading users: \(error)")
                    self.emptyStateLabel.text = "Error loading users.\nCheck your internet connection."
                    self.emptyStateLabel.isHidden = false
                    self.tableView.isHidden = true
                }
            }
        }
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "New Message"
        
        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(emptyStateLabel)
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 20)
        ])
        
        searchBar.delegate = self
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UserSearchCell.self, forCellReuseIdentifier: UserSearchCell.identifier)
        tableView.rowHeight = 60
        tableView.isHidden = true
    }
    
    private func setupNavigationBar() {
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelTapped))
        cancelButton.tintColor = .systemRed
        navigationItem.leftBarButtonItem = cancelButton
    }
    
    // MARK: - Actions
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    private func searchUsers(query: String) {
        // Если запрос пустой - загружаем всех пользователей
        guard !query.isEmpty else {
            loadAllUsers()
            return
        }
        
        activityIndicator.startAnimating()
        emptyStateLabel.isHidden = true
        
        FirestoreManager.shared.searchUsers(query: query) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let users):
                    // Фильтруем текущего пользователя
                    let currentUserId = FirebaseAuthManager.shared.currentUser?.uid ?? ""
                    self.searchResults = users.filter { $0.userId != currentUserId }
                    self.tableView.reloadData()
                    self.tableView.isHidden = self.searchResults.isEmpty
                    
                    if self.searchResults.isEmpty {
                        self.emptyStateLabel.text = "No users found for '\(query)'"
                        self.emptyStateLabel.isHidden = false
                    } else {
                        self.emptyStateLabel.isHidden = true
                    }
                    
                case .failure(let error):
                    print("Error searching users: \(error)")
                    self.emptyStateLabel.text = "Error searching users"
                    self.emptyStateLabel.isHidden = false
                }
            }
        }
    }
}

// MARK: - UISearchBarDelegate
extension NewConversationViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        // Используем таймер для debounce
        searchTimer?.invalidate()
        searchTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: false) { [weak self] _ in
            self?.searchUsers(query: searchText.lowercased())
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        if let query = searchBar.text {
            searchUsers(query: query.lowercased())
        }
    }
}

// MARK: - UITableViewDataSource
extension NewConversationViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return searchResults.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: UserSearchCell.identifier, for: indexPath) as? UserSearchCell else {
            return UITableViewCell()
        }
        
        let user = searchResults[indexPath.row]
        cell.configure(with: user)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension NewConversationViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let user = searchResults[indexPath.row]
        dismiss(animated: true) { [weak self] in
            self?.delegate?.didSelectUser(user)
        }
    }
}

// MARK: - UserSearchCell
class UserSearchCell: UITableViewCell {
    
    static let identifier = "UserSearchCell"
    
    private let avatarView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemRed
        view.layer.cornerRadius = 22
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let avatarLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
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
        contentView.addSubview(usernameLabel)
        contentView.addSubview(emailLabel)
        
        NSLayoutConstraint.activate([
            avatarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            avatarView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 44),
            avatarView.heightAnchor.constraint(equalToConstant: 44),
            
            avatarLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            avatarLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),
            
            usernameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            usernameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 12),
            usernameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            emailLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 2),
            emailLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 12),
            emailLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }
    
    func configure(with user: SearchedUser) {
        usernameLabel.text = user.username
        emailLabel.text = user.email
        avatarLabel.text = String(user.username.prefix(1)).uppercased()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        usernameLabel.text = nil
        emailLabel.text = nil
        avatarLabel.text = nil
    }
}

