//
//  ProfileViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class ProfileViewController: UIViewController {
    
    // MARK: - UI Components
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 60
        iv.backgroundColor = .systemRed.withAlphaComponent(0.1)
        iv.image = UIImage(systemName: "person.fill")
        iv.tintColor = .systemRed
        iv.layer.borderWidth = 3
        iv.layer.borderColor = UIColor.systemRed.cgColor
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statsStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private let editProfileButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Edit Profile", for: .normal)
        button.setTitleColor(.label, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let shareProfileButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        button.tintColor = .label
        button.backgroundColor = .systemGray5
        button.layer.cornerRadius = 20
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let segmentedControl: UISegmentedControl = {
        let items = ["Created", "Saved"]
        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0
        sc.selectedSegmentTintColor = .systemRed
        sc.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        sc.setTitleTextAttributes([.foregroundColor: UIColor.label], for: .normal)
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private let settingsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "gearshape.fill"), for: .normal)
        button.tintColor = .label
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private var collectionView: UICollectionView!
    private let layout = WaterfallLayout()
    
    // Stats views
    private var createdCountLabel: UILabel!
    private var savedCountLabel: UILabel!
    private var followersCountLabel: UILabel!
    
    // MARK: - Properties
    private var createdPins: [PinModel] = []
    private var savedPins: [PinModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        loadSavedPins()
        
        // Подписка на уведомления
        NotificationCenter.default.addObserver(self, selector: #selector(pinCreated), name: NSNotification.Name("PinCreated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinSaveUpdated(_:)), name: NSNotification.Name("PinSaveUpdated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinLikeUpdated(_:)), name: NSNotification.Name("PinLikeUpdated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinDeleted(_:)), name: NSNotification.Name("PinDeleted"), object: nil)
    }
    
    @objc private func handlePinDeleted(_ notification: Notification) {
        guard let pinId = notification.userInfo?["pinId"] as? String else { return }
        if let index = createdPins.firstIndex(where: { $0.id == pinId }) {
            createdPins.remove(at: index)
            if segmentedControl.selectedSegmentIndex == 0 {
                collectionView.deleteItems(at: [IndexPath(item: index, section: 0)])
            }
            updateStats()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func pinCreated() {
        loadSavedPins()
    }
    
    @objc private func handlePinSaveUpdated(_ notification: Notification) {
        loadSavedPins()
    }
    
    @objc private func handlePinLikeUpdated(_ notification: Notification) {
        guard let pinId = notification.userInfo?["pinId"] as? String else { return }
        if let index = createdPins.firstIndex(where: { $0.id == pinId }) {
            collectionView.reloadItems(at: [IndexPath(item: index, section: 0)])
        }
        if let index = savedPins.firstIndex(where: { $0.id == pinId }) {
            collectionView.reloadItems(at: [IndexPath(item: index, section: 0)])
        }
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = ""
        
        navigationController?.navigationBar.prefersLargeTitles = false
        
        // Settings button in navigation
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: settingsButton)
        settingsButton.addTarget(self, action: #selector(settingsButtonTapped), for: .touchUpInside)
        
        view.addSubview(headerView)
        headerView.addSubview(profileImageView)
        headerView.addSubview(usernameLabel)
        headerView.addSubview(emailLabel)
        headerView.addSubview(statsStackView)
        headerView.addSubview(editProfileButton)
        headerView.addSubview(shareProfileButton)
        headerView.addSubview(segmentedControl)
        
        // Setup stats
        setupStatsView()
        
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        editProfileButton.addTarget(self, action: #selector(editProfileTapped), for: .touchUpInside)
        shareProfileButton.addTarget(self, action: #selector(shareProfileTapped), for: .touchUpInside)
        
        // Устанавливаем username из Firebase или UserDefaults
        if let firebaseUser = FirebaseAuthManager.shared.currentUser {
            usernameLabel.text = firebaseUser.displayName ?? "User"
            emailLabel.text = firebaseUser.email ?? ""
        } else {
            usernameLabel.text = StorageManager.shared.getUsername()
            emailLabel.text = ""
        }
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            profileImageView.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 20),
            profileImageView.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 120),
            profileImageView.heightAnchor.constraint(equalToConstant: 120),
            
            usernameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            usernameLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            usernameLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            
            emailLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 4),
            emailLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            emailLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            
            statsStackView.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 20),
            statsStackView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 40),
            statsStackView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -40),
            statsStackView.heightAnchor.constraint(equalToConstant: 50),
            
            editProfileButton.topAnchor.constraint(equalTo: statsStackView.bottomAnchor, constant: 20),
            editProfileButton.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            editProfileButton.trailingAnchor.constraint(equalTo: shareProfileButton.leadingAnchor, constant: -12),
            editProfileButton.heightAnchor.constraint(equalToConstant: 40),
            
            shareProfileButton.topAnchor.constraint(equalTo: statsStackView.bottomAnchor, constant: 20),
            shareProfileButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            shareProfileButton.widthAnchor.constraint(equalToConstant: 40),
            shareProfileButton.heightAnchor.constraint(equalToConstant: 40),
            
            segmentedControl.topAnchor.constraint(equalTo: editProfileButton.bottomAnchor, constant: 20),
            segmentedControl.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 20),
            segmentedControl.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -20),
            segmentedControl.heightAnchor.constraint(equalToConstant: 36),
            segmentedControl.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16)
        ])
    }
    
    private func setupStatsView() {
        // Created
        let createdView = createStatView(title: "Created", count: 0)
        createdCountLabel = createdView.viewWithTag(100) as? UILabel
        
        // Saved
        let savedView = createStatView(title: "Saved", count: 0)
        savedCountLabel = savedView.viewWithTag(100) as? UILabel
        
        // Followers
        let followersView = createStatView(title: "Followers", count: 0)
        followersCountLabel = followersView.viewWithTag(100) as? UILabel
        
        statsStackView.addArrangedSubview(createdView)
        statsStackView.addArrangedSubview(savedView)
        statsStackView.addArrangedSubview(followersView)
    }
    
    private func createStatView(title: String, count: Int) -> UIView {
        let container = UIView()
        
        let countLabel = UILabel()
        countLabel.text = "\(count)"
        countLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        countLabel.textAlignment = .center
        countLabel.tag = 100
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 12)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        container.addSubview(countLabel)
        container.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            countLabel.topAnchor.constraint(equalTo: container.topAnchor),
            countLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: countLabel.bottomAnchor, constant: 2),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        
        return container
    }
    
    private func updateStats() {
        createdCountLabel?.text = "\(createdPins.count)"
        savedCountLabel?.text = "\(savedPins.count)"
        followersCountLabel?.text = "0"
    }
    
    private func setupCollectionView() {
        layout.delegate = self
        layout.numberOfColumns = 2
        layout.cellPadding = 6
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PinCollectionViewCell.self, forCellWithReuseIdentifier: "PinCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func loadSavedPins() {
        guard let userId = FirebaseAuthManager.shared.currentUser?.uid else {
            print("User not authenticated")
            return
        }
        
        // Загружаем созданные пины из Firestore
        FirestoreManager.shared.getCreatedPins(userId: userId) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let pins):
                    self.createdPins = pins
                    if self.segmentedControl.selectedSegmentIndex == 0 {
                        self.collectionView.reloadData()
                    }
                    self.updateStats()
                case .failure(let error):
                    print("Error loading created pins: \(error)")
                    self.createdPins = StorageManager.shared.getCreatedPins()
                    if self.segmentedControl.selectedSegmentIndex == 0 {
                        self.collectionView.reloadData()
                    }
                    self.updateStats()
                }
            }
        }
        
        // Загружаем сохраненные пины из Firestore
        FirestoreManager.shared.getSavedPins(userId: userId) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let pins):
                    self.savedPins = pins
                    if self.segmentedControl.selectedSegmentIndex == 1 {
                        self.collectionView.reloadData()
                    }
                    self.updateStats()
                case .failure(let error):
                    print("Error loading saved pins: \(error)")
                    self.savedPins = []
                    if self.segmentedControl.selectedSegmentIndex == 1 {
                        self.collectionView.reloadData()
                    }
                    self.updateStats()
                }
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadSavedPins()
    }
    
    @objc private func segmentedControlChanged() {
        collectionView.reloadData()
    }
    
    @objc private func settingsButtonTapped() {
        let alert = UIAlertController(title: "Settings", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Log Out", style: .destructive) { [weak self] _ in
            self?.confirmLogout()
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func confirmLogout() {
        let alert = UIAlertController(title: "Log Out", message: "Are you sure you want to log out?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Log Out", style: .destructive) { [weak self] _ in
            do {
                try FirebaseAuthManager.shared.signOut()
                self?.showLoginScreen()
            } catch {
                self?.showAlert(message: error.localizedDescription)
            }
        })
        present(alert, animated: true)
    }
    
    @objc private func editProfileTapped() {
        let alert = UIAlertController(title: "Edit Profile", message: "Enter new username", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Username"
            textField.text = self.usernameLabel.text
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self] _ in
            if let newName = alert.textFields?.first?.text, !newName.isEmpty {
                self?.usernameLabel.text = newName
                StorageManager.shared.saveUsername(newName)
            }
        })
        
        present(alert, animated: true)
    }
    
    @objc private func shareProfileTapped() {
        let username = usernameLabel.text ?? "User"
        let activityVC = UIActivityViewController(
            activityItems: ["Check out \(username)'s profile on Pinterest Clone!"],
            applicationActivities: nil
        )
        present(activityVC, animated: true)
    }
    
    private func showLoginScreen() {
        let loginVC = LoginViewController()
        let navController = UINavigationController(rootViewController: loginVC)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = navController
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
        }
    }
    
    private func showAlert(message: String, title: String = "Error") {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDataSource
extension ProfileViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if segmentedControl.selectedSegmentIndex == 0 {
            return createdPins.count
        } else {
            return savedPins.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
        
        let pin: PinModel
        if segmentedControl.selectedSegmentIndex == 0 {
            pin = createdPins[indexPath.item]
        } else {
            pin = savedPins[indexPath.item]
        }
        
        let isSaved = StorageManager.shared.isPinSaved(pin.id)
        let isLiked = StorageManager.shared.isPinLiked(pin.id)
        let likeCount = StorageManager.shared.getLikeCount(pin.id)
        
        cell.configure(with: pin, isSaved: isSaved, isLiked: isLiked, likeCount: likeCount)
        
        cell.onSaveTapped = { [weak self] pinId in
            guard let self = self else { return }
            guard let userId = FirebaseAuthManager.shared.currentUser?.uid else { return }
            
            let isCurrentlySaved = StorageManager.shared.isPinSaved(pinId)
            if isCurrentlySaved {
                StorageManager.shared.removePin(pinId)
                FirestoreManager.shared.removeSavedPin(pinId, userId: userId)
            } else {
                StorageManager.shared.savePin(pinId)
                FirestoreManager.shared.savePin(pinId, userId: userId, pin: pin)
            }
            
            let newSavedStatus = StorageManager.shared.isPinSaved(pinId)
            NotificationCenter.default.post(name: NSNotification.Name("PinSaveUpdated"), object: nil, userInfo: ["pinId": pinId, "isSaved": newSavedStatus])
            
            self.collectionView.reloadItems(at: [indexPath])
        }
        
        cell.onLikeTapped = { [weak self] pinId in
            guard let self = self else { return }
            guard let userId = FirebaseAuthManager.shared.currentUser?.uid else { return }
            
            StorageManager.shared.toggleLike(pinId)
            FirestoreManager.shared.likePin(pinId, userId: userId) { _ in }
            
            let newLikedStatus = StorageManager.shared.isPinLiked(pinId)
            NotificationCenter.default.post(name: NSNotification.Name("PinLikeUpdated"), object: nil, userInfo: ["pinId": pinId, "isLiked": newLikedStatus])
        }
        
        cell.onShareTapped = { [weak self] pinId in
            guard let self = self else { return }
            self.sharePin(pin: pin)
        }
        
        return cell
    }
    
    private func sharePin(pin: PinModel) {
        let alertController = UIAlertController(title: "Share", message: nil, preferredStyle: .actionSheet)
        
        alertController.addAction(UIAlertAction(title: "Send to Chat", style: .default) { [weak self] _ in
            self?.showShareToChat(pin: pin)
        })
        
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
}

// MARK: - UICollectionViewDelegate
extension ProfileViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pin: PinModel
        
        if segmentedControl.selectedSegmentIndex == 0 {
            pin = createdPins[indexPath.item]
        } else {
            pin = savedPins[indexPath.item]
        }
        
        let detailVC = PinDetailViewController()
        detailVC.pin = pin
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - WaterfallLayoutDelegate
extension ProfileViewController: WaterfallLayoutDelegate {
    func collectionView(_ collectionView: UICollectionView, heightForItemAt indexPath: IndexPath) -> CGFloat {
        let pin: PinModel
        
        if segmentedControl.selectedSegmentIndex == 0 {
            pin = createdPins[indexPath.item]
        } else {
            pin = savedPins[indexPath.item]
        }
        
        let width = (collectionView.bounds.width - 18) / 2
        let aspectRatio = CGFloat(pin.height) / CGFloat(pin.width)
        return width * aspectRatio + 80
    }
}

// MARK: - ShareToChatDelegate
extension ProfileViewController: ShareToChatDelegate {
    func didShareToChat(conversation: ConversationModel) {
        let alert = UIAlertController(title: "Sent!", message: "Pin shared successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
