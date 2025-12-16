//
//  ProfileViewController.swift
//  PinterestFinal
//
//  Created by Азамат Тлетай on 16.12.2025.
//

import UIKit

class ProfileViewController: UIViewController {
    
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
        let items = ["Boards", "Pins"]
        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private let privateAccountSwitch: UISwitch = {
        let sw = UISwitch()
        sw.translatesAutoresizingMaskIntoConstraints = false
        return sw
    }()
    
    private let privateAccountLabel: UILabel = {
        let label = UILabel()
        label.text = "Private Account"
        label.font = UIFont.systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let contentSizeSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0.5
        slider.maximumValue = 2.0
        slider.value = 1.0
        slider.translatesAutoresizingMaskIntoConstraints = false
        return slider
    }()
    
    private let contentSizeLabel: UILabel = {
        let label = UILabel()
        label.text = "Content Size"
        label.font = UIFont.systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var collectionView: UICollectionView!
    private let layout = WaterfallLayout()
    
    // MARK: - Properties
    private var savedPins: [PinModel] = []
    private var boards: [String] = ["My Board 1", "My Board 2", "Travel", "Food"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupCollectionView()
        loadSavedPins()
        configureSettings()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Profile"
        
        navigationController?.navigationBar.prefersLargeTitles = true
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(profileImageView)
        contentView.addSubview(usernameLabel)
        contentView.addSubview(segmentedControl)
        contentView.addSubview(privateAccountLabel)
        contentView.addSubview(privateAccountSwitch)
        contentView.addSubview(contentSizeLabel)
        contentView.addSubview(contentSizeSlider)
        
        segmentedControl.addTarget(self, action: #selector(segmentedControlChanged), for: .valueChanged)
        privateAccountSwitch.addTarget(self, action: #selector(privateAccountToggled), for: .valueChanged)
        contentSizeSlider.addTarget(self, action: #selector(contentSizeChanged), for: .valueChanged)
        
        usernameLabel.text = StorageManager.shared.getUsername()
        privateAccountSwitch.isOn = StorageManager.shared.isPrivateAccount()
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            profileImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            profileImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),
            
            usernameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 16),
            usernameLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            segmentedControl.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 24),
            segmentedControl.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            privateAccountLabel.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 24),
            privateAccountLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            privateAccountSwitch.centerYAnchor.constraint(equalTo: privateAccountLabel.centerYAnchor),
            privateAccountSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            contentSizeLabel.topAnchor.constraint(equalTo: privateAccountLabel.bottomAnchor, constant: 24),
            contentSizeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            contentSizeSlider.centerYAnchor.constraint(equalTo: contentSizeLabel.centerYAnchor),
            contentSizeSlider.leadingAnchor.constraint(equalTo: contentSizeLabel.trailingAnchor, constant: 16),
            contentSizeSlider.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentSizeSlider.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func setupCollectionView() {
        layout.delegate = self
        layout.numberOfColumns = 2
        layout.cellPadding = 6
        
        let collectionViewFrame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 300)
        collectionView = UICollectionView(frame: collectionViewFrame, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PinCollectionViewCell.self, forCellWithReuseIdentifier: "PinCell")
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            collectionView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            collectionView.heightAnchor.constraint(equalToConstant: 400),
            collectionView.bottomAnchor.constraint(equalTo: privateAccountLabel.topAnchor, constant: -16)
        ])
    }
    
    private func loadSavedPins() {
        let savedPinIds = StorageManager.shared.getSavedPins()
        // В реальном приложении здесь бы загружались пины по ID
        // Для демонстрации загружаем новые пины
        NetworkManager.shared.fetchPins(page: 1, perPage: 10) { [weak self] result in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch result {
                case .success(let pins):
                    self.savedPins = pins.filter { savedPinIds.contains($0.id) }
                    if self.savedPins.isEmpty {
                        self.savedPins = Array(pins.prefix(6)) // Для демонстрации
                    }
                    self.collectionView.reloadData()
                case .failure:
                    break
                }
            }
        }
    }
    
    private func configureSettings() {
        // Загрузка настроек из UserDefaults
        privateAccountSwitch.isOn = StorageManager.shared.isPrivateAccount()
    }
    
    @objc private func segmentedControlChanged() {
        // Переключение между Boards и Pins
        collectionView.reloadData()
    }
    
    @objc private func privateAccountToggled() {
        StorageManager.shared.setPrivateAccount(privateAccountSwitch.isOn)
    }
    
    @objc private func contentSizeChanged() {
        // Изменение размера контента (пример использования UISlider)
        let scale = CGFloat(contentSizeSlider.value)
        collectionView.transform = CGAffineTransform(scaleX: scale, y: scale)
    }
}

// MARK: - UICollectionViewDataSource
extension ProfileViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if segmentedControl.selectedSegmentIndex == 0 {
            return boards.count // Boards
        } else {
            return savedPins.count // Pins
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if segmentedControl.selectedSegmentIndex == 0 {
            // Boards view - можно создать отдельную ячейку для boards
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
            // Для демонстрации используем пустой пин
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PinCell", for: indexPath) as! PinCollectionViewCell
            let pin = savedPins[indexPath.item]
            cell.configure(with: pin, isSaved: true)
            return cell
        }
    }
}

// MARK: - UICollectionViewDelegate
extension ProfileViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if segmentedControl.selectedSegmentIndex == 1 {
            let pin = savedPins[indexPath.item]
            let detailVC = PinDetailViewController()
            detailVC.pin = pin
            navigationController?.pushViewController(detailVC, animated: true)
        }
    }
}

// MARK: - WaterfallLayoutDelegate
extension ProfileViewController: WaterfallLayoutDelegate {
    func collectionView(_ collectionView: UICollectionView, heightForItemAt indexPath: IndexPath) -> CGFloat {
        if segmentedControl.selectedSegmentIndex == 0 {
            return 100 // Boards height
        } else {
            let pin = savedPins[indexPath.item]
            let width = (collectionView.bounds.width - 18) / 2
            let aspectRatio = CGFloat(pin.height) / CGFloat(pin.width)
            return width * aspectRatio + 80
        }
    }
}

