//
//  SearchViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class SearchViewController: UIViewController {
    
    // MARK: - UI Components
    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Search pins..."
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private var collectionView: UICollectionView!
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    private let categoriesStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    // MARK: - Properties
    private var pins: [PinModel] = []
    private var currentQuery: String = ""
    private let categories = ["Nature", "Architecture", "Food", "Travel", "Art"]
    private let layout = WaterfallLayout()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        setupCategories()
        loadPins()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Search"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(searchTextField)
        view.addSubview(categoriesStackView)
        view.addSubview(activityIndicator)
        
        searchTextField.delegate = self
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            searchTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            searchTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchTextField.heightAnchor.constraint(equalToConstant: 44),
            
            categoriesStackView.topAnchor.constraint(equalTo: searchTextField.bottomAnchor, constant: 16),
            categoriesStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoriesStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoriesStackView.heightAnchor.constraint(equalToConstant: 40),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupCategories() {
        for category in categories {
            let button = UIButton(type: .system)
            button.setTitle(category, for: .normal)
            button.backgroundColor = .systemGray6
            button.layer.cornerRadius = 8
            button.addTarget(self, action: #selector(categoryTapped(_:)), for: .touchUpInside)
            categoriesStackView.addArrangedSubview(button)
        }
    }
    
    private func setupCollectionView() {
        layout.delegate = self
        layout.numberOfColumns = 2
        layout.cellPadding = 6
        
        let collectionViewFrame = CGRect(x: 0, y: 0, width: view.bounds.width, height: view.bounds.height)
        collectionView = UICollectionView(frame: collectionViewFrame, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PinCollectionViewCell.self, forCellWithReuseIdentifier: "PinCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: categoriesStackView.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func loadPins(query: String? = nil) {
        activityIndicator.startAnimating()
        
        NetworkManager.shared.fetchPins(page: 1, perPage: 30, query: query) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.activityIndicator.stopAnimating()
                
                switch result {
                case .success(let newPins):
                    // Фильтруем созданные пины по запросу
                    let createdPins = StorageManager.shared.getCreatedPins()
                    let searchQuery = query ?? ""
                    let filteredCreated = searchQuery.isEmpty ? createdPins : createdPins.filter {
                        $0.title.lowercased().contains(searchQuery.lowercased()) ||
                        ($0.description?.lowercased().contains(searchQuery.lowercased()) ?? false)
                    }
                    self.pins = filteredCreated + newPins
                    self.collectionView.reloadData()
                case .failure(let error):
                    print("Error loading pins: \(error)")
                    // При ошибке показываем только созданные пины
                    let createdPins = StorageManager.shared.getCreatedPins()
                    let searchQuery = query ?? ""
                    let filteredCreated = searchQuery.isEmpty ? createdPins : createdPins.filter {
                        $0.title.lowercased().contains(searchQuery.lowercased()) ||
                        ($0.description?.lowercased().contains(searchQuery.lowercased()) ?? false)
                    }
                    self.pins = filteredCreated
                    self.collectionView.reloadData()
                }
            }
        }
    }
    
    @objc private func searchTextChanged() {
        guard let text = searchTextField.text, !text.isEmpty else {
            loadPins()
            return
        }
        
        // Debounce поиска
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(performSearch), object: nil)
        perform(#selector(performSearch), with: nil, afterDelay: 0.5)
    }
    
    @objc private func performSearch() {
        currentQuery = searchTextField.text ?? ""
        loadPins(query: currentQuery)
    }
    
    @objc private func categoryTapped(_ sender: UIButton) {
        guard let category = sender.titleLabel?.text else { return }
        searchTextField.text = category
        currentQuery = category
        loadPins(query: category)
    }
}

// MARK: - UITextFieldDelegate
extension SearchViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        performSearch()
        return true
    }
}

// MARK: - UICollectionViewDataSource
extension SearchViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return pins.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
        let pin = pins[indexPath.item]
        let isSaved = StorageManager.shared.isPinSaved(pin.id)
        let isLiked = StorageManager.shared.isPinLiked(pin.id)
        let likeCount = StorageManager.shared.getLikeCount(pin.id)
        
        cell.configure(with: pin, isSaved: isSaved, isLiked: isLiked, likeCount: likeCount)
        
        cell.onLikeTapped = { [weak self] pinId in
            guard let self = self else { return }
            guard let userId = FirebaseAuthManager.shared.currentUser?.uid else { return }
            
            StorageManager.shared.toggleLike(pinId)
            FirestoreManager.shared.likePin(pinId, userId: userId) { _ in }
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
        }
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate
extension SearchViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pin = pins[indexPath.item]
        let detailVC = PinDetailViewController()
        detailVC.pin = pin
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - WaterfallLayoutDelegate
extension SearchViewController: WaterfallLayoutDelegate {
    func collectionView(_ collectionView: UICollectionView, heightForItemAt indexPath: IndexPath) -> CGFloat {
        let pin = pins[indexPath.item]
        let width = (collectionView.bounds.width - 18) / 2
        let aspectRatio = CGFloat(pin.height) / CGFloat(pin.width)
        return width * aspectRatio + 80
    }
}

