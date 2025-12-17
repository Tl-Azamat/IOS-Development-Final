//
//  HomeViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class HomeViewController: UIViewController {
    
    // MARK: - UI Components
    private var collectionView: UICollectionView!
    private let refreshControl = UIRefreshControl()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    // MARK: - Properties
    private var pins: [PinModel] = []
    private var currentPage = 1
    private var isLoading = false
    private let layout = WaterfallLayout()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        loadPins()
        setupNotifications()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinLikeUpdated(_:)), name: NSNotification.Name("PinLikeUpdated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinSaveUpdated(_:)), name: NSNotification.Name("PinSaveUpdated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinCreated), name: NSNotification.Name("PinCreated"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePinDeleted(_:)), name: NSNotification.Name("PinDeleted"), object: nil)
    }
    
    @objc private func handlePinDeleted(_ notification: Notification) {
        guard let pinId = notification.userInfo?["pinId"] as? String else { return }
        if let index = pins.firstIndex(where: { $0.id == pinId }) {
            pins.remove(at: index)
            collectionView.deleteItems(at: [IndexPath(item: index, section: 0)])
        }
    }
    
    @objc private func handlePinCreated() {
        // Добавляем созданные пины в начало списка
        let createdPins = StorageManager.shared.getCreatedPins()
        if let lastCreated = createdPins.last {
            // Проверяем, что пин еще не добавлен
            if !pins.contains(where: { $0.id == lastCreated.id }) {
                pins.insert(lastCreated, at: 0)
                collectionView.reloadData()
            }
        }
    }
    
    @objc private func handlePinLikeUpdated(_ notification: Notification) {
        guard let pinId = notification.userInfo?["pinId"] as? String else { return }
        if let index = pins.firstIndex(where: { $0.id == pinId }) {
            collectionView.reloadItems(at: [IndexPath(item: index, section: 0)])
        }
    }
    
    @objc private func handlePinSaveUpdated(_ notification: Notification) {
        guard let pinId = notification.userInfo?["pinId"] as? String else { return }
        if let index = pins.firstIndex(where: { $0.id == pinId }) {
            collectionView.reloadItems(at: [IndexPath(item: index, section: 0)])
        }
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Home"
        
        // Navigation bar
        navigationController?.navigationBar.prefersLargeTitles = true
        
        // Activity Indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupCollectionView() {
        layout.delegate = self
        layout.numberOfColumns = 2
        layout.cellPadding = 6
        
        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PinCollectionViewCell.self, forCellWithReuseIdentifier: "PinCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.alpha = 0 // Начальная прозрачность для fade-in
        
        // Pull to Refresh
        refreshControl.addTarget(self, action: #selector(refreshPins), for: .valueChanged)
        collectionView.refreshControl = refreshControl
        
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func loadPins(page: Int = 1, append: Bool = false) {
        guard !isLoading else { return }
        isLoading = true
        
        if !append {
            activityIndicator.startAnimating()
        }
        
        NetworkManager.shared.fetchPins(page: page, perPage: 30) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                self.activityIndicator.stopAnimating()
                self.refreshControl.endRefreshing()
                
                switch result {
                case .success(let newPins):
                    if append {
                        self.pins.append(contentsOf: newPins)
                    } else {
                        // Добавляем созданные пины в начало
                        let createdPins = StorageManager.shared.getCreatedPins()
                        self.pins = createdPins + newPins
                    }
                    self.collectionView.reloadData()
                    
                    // Fade-in анимация
                    UIView.animate(withDuration: 0.3) {
                        self.collectionView.alpha = 1.0
                    }
                    
                case .failure(let error):
                    print("Error loading pins: \(error)")
                }
            }
        }
    }
    
    @objc private func refreshPins() {
        currentPage = 1
        loadPins(page: currentPage, append: false)
    }
}

// MARK: - UICollectionViewDataSource
extension HomeViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return pins.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
        let pin = pins[indexPath.item]
        
        // Проверяем сохранен ли пин (из UserDefaults для быстрой проверки)
        let isSaved = StorageManager.shared.isPinSaved(pin.id)
        
        // Получаем данные о лайках
        let isLiked = StorageManager.shared.isPinLiked(pin.id)
        let likeCount = StorageManager.shared.getLikeCount(pin.id)
        
        cell.configure(with: pin, isSaved: isSaved, isLiked: isLiked, likeCount: likeCount)
        
        cell.onLikeTapped = { [weak self] pinId in
            guard let self = self else { return }
            guard let userId = FirebaseAuthManager.shared.currentUser?.uid else {
                print("User not authenticated")
                return
            }
            
            // Сохраняем локально
            StorageManager.shared.toggleLike(pinId)
            
            // Сохраняем в Firestore
            FirestoreManager.shared.likePin(pinId, userId: userId) { result in
                switch result {
                case .success(let newCount):
                    print("Like updated, new count: \(newCount)")
                case .failure(let error):
                    print("Error updating like: \(error)")
                }
            }
            
            // Уведомляем другие экраны
            let isLiked = StorageManager.shared.isPinLiked(pinId)
            NotificationCenter.default.post(name: NSNotification.Name("PinLikeUpdated"), object: nil, userInfo: ["pinId": pinId, "isLiked": isLiked])
        }
        
        cell.onSaveTapped = { [weak self] pinId in
            guard let self = self else { return }
            guard let userId = FirebaseAuthManager.shared.currentUser?.uid else {
                print("User not authenticated")
                return
            }
            
            let isCurrentlySaved = StorageManager.shared.isPinSaved(pinId)
            if isCurrentlySaved {
                // Удаляем из Firestore и UserDefaults
                StorageManager.shared.removePin(pinId)
                FirestoreManager.shared.removeSavedPin(pinId, userId: userId)
            } else {
                // Сохраняем в Firestore и UserDefaults
                StorageManager.shared.savePin(pinId)
                FirestoreManager.shared.savePin(pinId, userId: userId, pin: pin)
            }
            self.collectionView.reloadItems(at: [indexPath])
            
            // Уведомляем другие экраны
            let isSaved = StorageManager.shared.isPinSaved(pinId)
            NotificationCenter.default.post(name: NSNotification.Name("PinSaveUpdated"), object: nil, userInfo: ["pinId": pinId, "isSaved": isSaved])
        }
        
        cell.onShareTapped = { [weak self] pinId in
            guard let self = self else { return }
            self.sharePin(pinId: pinId)
        }
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension HomeViewController: UICollectionViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let height = scrollView.frame.size.height
        
        // Pagination
        if offsetY > contentHeight - height * 2 && !isLoading {
            currentPage += 1
            loadPins(page: currentPage, append: true)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pin = pins[indexPath.item]
        showPinDetail(pin: pin)
    }
    
    private func sharePin(pinId: String) {
        guard let pin = pins.first(where: { $0.id == pinId }) else { return }
        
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
    
    private func showPinDetail(pin: PinModel) {
        let detailVC = PinDetailViewController()
        detailVC.pin = pin
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - WaterfallLayoutDelegate
extension HomeViewController: WaterfallLayoutDelegate {
    func collectionView(_ collectionView: UICollectionView, heightForItemAt indexPath: IndexPath) -> CGFloat {
        let pin = pins[indexPath.item]
        let width = (collectionView.bounds.width - 18) / 2 // 2 columns with padding
        let aspectRatio = CGFloat(pin.height) / CGFloat(pin.width)
        return width * aspectRatio + 80 // +80 for title and buttons
    }
}

// MARK: - ShareToChatDelegate
extension HomeViewController: ShareToChatDelegate {
    func didShareToChat(conversation: ConversationModel) {
        // Показываем уведомление об успешной отправке
        let alert = UIAlertController(title: "Sent!", message: "Pin shared successfully", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

