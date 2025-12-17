//
//  ChatViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 17.12.2025.
//

import UIKit
import Kingfisher

class ChatViewController: UIViewController {
    
    // MARK: - UI Components
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.backgroundColor = .systemBackground
        tv.separatorStyle = .none
        tv.keyboardDismissMode = .interactive
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let inputContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let inputTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Message..."
        tf.font = UIFont.systemFont(ofSize: 16)
        tf.backgroundColor = .systemGray6
        tf.layer.cornerRadius = 20
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        tf.leftViewMode = .always
        tf.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 0))
        tf.rightViewMode = .always
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let sendButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "arrow.up.circle.fill"), for: .normal)
        button.tintColor = .systemRed
        button.contentVerticalAlignment = .fill
        button.contentHorizontalAlignment = .fill
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .medium)
        ai.hidesWhenStopped = true
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Properties
    var conversation: ConversationModel!
    private var messages: [MessageModel] = []
    private var inputContainerBottomConstraint: NSLayoutConstraint!
    
    private var currentUserId: String {
        return FirebaseAuthManager.shared.currentUser?.uid ?? ""
    }
    
    private var currentUserName: String {
        if let user = FirebaseAuthManager.shared.currentUser {
            return user.displayName ?? user.email ?? "User"
        }
        return "User"
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupKeyboardObservers()
        loadMessages()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Название чата - имя собеседника
        title = conversation.getOtherParticipantName(currentUserId: currentUserId)
        
        navigationController?.navigationBar.prefersLargeTitles = false
        
        view.addSubview(tableView)
        view.addSubview(inputContainerView)
        inputContainerView.addSubview(separatorView)
        inputContainerView.addSubview(inputTextField)
        inputContainerView.addSubview(sendButton)
        view.addSubview(activityIndicator)
        
        inputContainerBottomConstraint = inputContainerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputContainerView.topAnchor),
            
            inputContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputContainerBottomConstraint,
            inputContainerView.heightAnchor.constraint(equalToConstant: 60),
            
            separatorView.topAnchor.constraint(equalTo: inputContainerView.topAnchor),
            separatorView.leadingAnchor.constraint(equalTo: inputContainerView.leadingAnchor),
            separatorView.trailingAnchor.constraint(equalTo: inputContainerView.trailingAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: 0.5),
            
            inputTextField.centerYAnchor.constraint(equalTo: inputContainerView.centerYAnchor),
            inputTextField.leadingAnchor.constraint(equalTo: inputContainerView.leadingAnchor, constant: 16),
            inputTextField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -8),
            inputTextField.heightAnchor.constraint(equalToConstant: 40),
            
            sendButton.centerYAnchor.constraint(equalTo: inputContainerView.centerYAnchor),
            sendButton.trailingAnchor.constraint(equalTo: inputContainerView.trailingAnchor, constant: -16),
            sendButton.widthAnchor.constraint(equalToConstant: 36),
            sendButton.heightAnchor.constraint(equalToConstant: 36),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        sendButton.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        inputTextField.delegate = self
        
        // Жест для скрытия клавиатуры
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        tableView.addGestureRecognizer(tapGesture)
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(MessageTableViewCell.self, forCellReuseIdentifier: MessageTableViewCell.identifier)
        tableView.estimatedRowHeight = 60
        tableView.rowHeight = UITableView.automaticDimension
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - Data Loading
    private func loadMessages() {
        activityIndicator.startAnimating()
        
        FirestoreManager.shared.getMessages(conversationId: conversation.id) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let messages):
                    self.messages = messages
                    self.tableView.reloadData()
                    self.scrollToBottom(animated: false)
                    
                    // Отмечаем сообщения как прочитанные
                    self.markMessagesAsRead()
                    
                case .failure(let error):
                    print("Error loading messages: \(error)")
                }
            }
        }
    }
    
    private func markMessagesAsRead() {
        // Отмечаем непрочитанные сообщения от другого пользователя как прочитанные
        let unreadMessages = messages.filter { !$0.isRead && $0.senderId != currentUserId }
        for message in unreadMessages {
            FirestoreManager.shared.markMessageAsRead(conversationId: conversation.id, messageId: message.id)
        }
    }
    
    private func scrollToBottom(animated: Bool) {
        guard !messages.isEmpty else { return }
        let indexPath = IndexPath(row: messages.count - 1, section: 0)
        tableView.scrollToRow(at: indexPath, at: .bottom, animated: animated)
    }
    
    // MARK: - Actions
    @objc private func sendButtonTapped() {
        sendTextMessage()
    }
    
    private func sendTextMessage() {
        guard let text = inputTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty else { return }
        
        let message = MessageModel(
            senderId: currentUserId,
            senderName: currentUserName,
            text: text
        )
        
        // Очищаем поле ввода
        inputTextField.text = ""
        
        // Добавляем сообщение локально для мгновенного отображения
        messages.append(message)
        let indexPath = IndexPath(row: messages.count - 1, section: 0)
        tableView.insertRows(at: [indexPath], with: .automatic)
        scrollToBottom(animated: true)
        
        // Отправляем в Firestore
        FirestoreManager.shared.sendMessage(message, conversationId: conversation.id) { [weak self] error in
            if let error = error {
                print("Error sending message: \(error)")
            } else {
                self?.updateConversationLastMessage(text: text)
            }
        }
    }
    
    private func updateConversationLastMessage(text: String) {
        FirestoreManager.shared.updateConversationLastMessage(
            conversationId: conversation.id,
            lastMessage: text,
            senderId: currentUserId
        )
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Keyboard Handling
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        let keyboardHeight = keyboardFrame.height - view.safeAreaInsets.bottom
        
        UIView.animate(withDuration: duration) {
            self.inputContainerBottomConstraint.constant = -keyboardHeight
            self.view.layoutIfNeeded()
        }
        
        scrollToBottom(animated: true)
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else { return }
        
        UIView.animate(withDuration: duration) {
            self.inputContainerBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        }
    }
}

// MARK: - UITableViewDataSource
extension ChatViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MessageTableViewCell.identifier, for: indexPath) as? MessageTableViewCell else {
            return UITableViewCell()
        }
        
        let message = messages[indexPath.row]
        let isFromCurrentUser = message.senderId == currentUserId
        cell.configure(with: message, isFromCurrentUser: isFromCurrentUser)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ChatViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        dismissKeyboard()
        
        let message = messages[indexPath.row]
        
        switch message.messageType {
        case .pin:
            // Открываем PinDetailViewController
            if let pinId = message.pinId, let imageURL = message.imageURL {
                showPinDetail(pinId: pinId, imageURL: imageURL, title: message.pinTitle ?? message.text)
            }
        case .image:
            // Показываем изображение на полный экран
            if let imageURL = message.imageURL {
                showFullScreenImage(imageURL: imageURL)
            }
        case .text:
            break
        }
    }
    
    private func showPinDetail(pinId: String, imageURL: String, title: String) {
        // Создаем PinModel из данных сообщения
        let pin = PinModel(
            id: pinId,
            imageURL: imageURL,
            title: title,
            description: nil,
            author: "",
            width: 400,
            height: 400,
            likes: StorageManager.shared.getLikeCount(pinId)
        )
        
        let detailVC = PinDetailViewController()
        detailVC.pin = pin
        navigationController?.pushViewController(detailVC, animated: true)
    }
    
    private func showFullScreenImage(imageURL: String) {
        let imageVC = FullScreenImageViewController()
        imageVC.imageURL = imageURL
        imageVC.modalPresentationStyle = .fullScreen
        present(imageVC, animated: true)
    }
}

// MARK: - UITextFieldDelegate
extension ChatViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendTextMessage()
        return true
    }
}

// MARK: - Full Screen Image Viewer
class FullScreenImageViewController: UIViewController {
    
    var imageURL: String?
    
    private let imageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.backgroundColor = .black
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        button.tintColor = .white
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let activityIndicator: UIActivityIndicatorView = {
        let ai = UIActivityIndicatorView(style: .large)
        ai.color = .white
        ai.translatesAutoresizingMaskIntoConstraints = false
        return ai
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadImage()
    }
    
    private func setupUI() {
        view.backgroundColor = .black
        
        view.addSubview(imageView)
        view.addSubview(closeButton)
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            closeButton.widthAnchor.constraint(equalToConstant: 44),
            closeButton.heightAnchor.constraint(equalToConstant: 44),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        
        // Жест для закрытия
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(closeTapped))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func loadImage() {
        guard let imageURL = imageURL else { return }
        
        activityIndicator.startAnimating()
        
        if imageURL.hasPrefix("http"), let url = URL(string: imageURL) {
            imageView.kf.setImage(with: url) { [weak self] _ in
                self?.activityIndicator.stopAnimating()
            }
        } else {
            if let image = ImageManager.shared.loadImage(from: imageURL) {
                imageView.image = image
            }
            activityIndicator.stopAnimating()
        }
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}
