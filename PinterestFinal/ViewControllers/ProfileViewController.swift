//
//  ProfileViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class ProfileViewController: UIViewController {
    
    // MARK: - UI Components
    private let profileImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 50
        iv.backgroundColor = .systemGray5
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let segmentedControl: UISegmentedControl = {
        let items = ["Created", "Saved"]
        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private var collectionView: UICollectionView!
    private let layout = WaterfallLayout()
    
    // MARK: - Properties
    private var createdPins: [PinModel] = []
    private var savedPins: [PinModel] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        loadSavedPins()
        
        // Подписка на уведомление о создании пина
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(pinCreated),
            name: NSNotification.Name("PinCreated"),
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func pinCreated() {
        loadSavedPins()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Profile"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(profileImageView)
        view.addSubview(usernameLabel)
        view.addSubview(segmentedControl)
        
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        
        usernameLabel.text = StorageManager.shared.getUsername()
        
        NSLayoutConstraint.activate([
            profileImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),
            
            usernameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            usernameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            segmentedControl.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 24),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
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
            collectionView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }
    
    private func loadSavedPins() {
        // Загружаем созданные пины пользователя (локально, сразу)
        createdPins = StorageManager.shared.getCreatedPins()
        collectionView.reloadData()
        
        // Загружаем сохраненные пины (из API)
        let savedPinIds = StorageManager.shared.getSavedPins()
        if !savedPinIds.isEmpty {
            // Загружаем все пины и фильтруем по сохраненным ID
            NetworkManager.shared.fetchPins(page: 1, perPage: 100) { [weak self] result in
                guard let self = self else { return }
                DispatchQueue.main.async {
                    switch result {
                    case .success(let pins):
                        // Фильтруем только те пины, которые сохранены пользователем
                        self.savedPins = pins.filter { savedPinIds.contains($0.id) }
                        // Обновляем только если сейчас выбран сегмент "Saved"
                        if self.segmentedControl.selectedSegmentIndex == 1 {
                            self.collectionView.reloadData()
                        }
                    case .failure(let error):
                        print("Error loading saved pins: \(error)")
                        self.savedPins = []
                        if self.segmentedControl.selectedSegmentIndex == 1 {
                            self.collectionView.reloadData()
                        }
                    }
                }
            }
        } else {
            savedPins = []
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Обновляем пины при возвращении на экран
        loadSavedPins()
    }
    
    @objc private func segmentedControlChanged() {
        // Переключение между Created и Saved
        collectionView.reloadData()
    }
}

// MARK: - UICollectionViewDataSource
extension ProfileViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if segmentedControl.selectedSegmentIndex == 0 {
            return createdPins.count // Created pins
        } else {
            return savedPins.count // Saved pins
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
        
        if segmentedControl.selectedSegmentIndex == 0 {
            // Created pins
            let pin = createdPins[indexPath.item]
            cell.configure(with: pin, isSaved: false)
        } else {
            // Saved pins
            let pin = savedPins[indexPath.item]
            cell.configure(with: pin, isSaved: true)
        }
        
        return cell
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

