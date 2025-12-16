# Pinterest Clone - iOS Application

Полнофункциональное iOS приложение-клон Pinterest с архитектурой, соответствующей всем требованиям курса.

## 📱 Основные возможности

### 1. Authentication (Firebase)
- **Login** - Вход в систему
- **Sign Up** - Регистрация нового пользователя
- **Log Out** - Выход из системы
- Автоматическая проверка авторизации при запуске

### 2. TabBar Navigation (5 вкладок)
- **Home** - Лента пинов с Waterfall Layout
- **Search** - Поиск пинов и категории
- **Create** - Создание новых пинов
- **Notifications** - Уведомления пользователя
- **Profile** - Профиль с настройками и выходом

### 2. UI Components (100% покрытие)
- ✅ `UILabel` - Названия пинов, username, описания
- ✅ `UIImageView` - Изображения пинов
- ✅ `UIButton` - Save, Like, Share кнопки
- ✅ `UITextField` - Поиск пинов
- ✅ `UITextView` - Описание пина
- ✅ `UISegmentedControl` - Переключение Boards/Pins в профиле
- ✅ `UISwitch` - Настройка Private Account
- ✅ `UISlider` - Настройка размера контента

### 3. Auto Layout + Storyboards
- Все экраны используют Auto Layout
- Constraints: leading, trailing, top, bottom
- Aspect Ratio для изображений
- UIStackView для группировки элементов

### 4. UICollectionView с Waterfall Layout
- Кастомный `WaterfallLayout` для Pinterest-стиля
- Кастомная ячейка `PinCollectionViewCell`
- Разные высоты изображений (как в настоящем Pinterest)

### 5. Multi-Module Architecture
```
UITabBarController
 ├── Home (UINavigationController)
 ├── Search (UINavigationController)
 ├── Create (UINavigationController)
 ├── Notifications (UINavigationController)
 └── Profile (UINavigationController)
```

### 6. Networking
- `URLSession` для загрузки данных
- Поддержка Unsplash API
- Error handling
- **Kingfisher** для быстрой загрузки и кэширования изображений

### 7. Local Data Storage
- `UserDefaults` для сохранения:
  - Сохранённые пины
  - Username
  - Настройки приватности
  - Тема приложения

### 8. Дополнительные фичи
- ✅ **Pull to Refresh** - Обновление ленты
- ✅ **Loading Indicator** - UIActivityIndicatorView
- ✅ **Search** - Поиск по названию пинов
- ✅ **Pagination** - Подгрузка при скролле

### 9. UX + Анимации
- Анимация нажатия кнопок (scale transform)
- Fade-in для изображений
- Push/Pop transitions между экранами
- Плавные анимации загрузки

### 10. Code Quality
- Чистая архитектура с разделением на модули
- Модели данных (`PinModel`, `UserModel`)
- Менеджеры (`NetworkManager`, `StorageManager`)
- Тесты (XCTest)

## 📁 Структура проекта

```
PinterestFinal/
├── Models/
│   ├── PinModel.swift
│   └── UserModel.swift
├── Network/
│   └── NetworkManager.swift
├── Storage/
│   └── StorageManager.swift
├── Layout/
│   └── WaterfallLayout.swift
├── Cells/
│   └── PinCollectionViewCell.swift
├── ViewControllers/
│   ├── MainTabBarController.swift
│   ├── HomeViewController.swift
│   ├── SearchViewController.swift
│   ├── CreateViewController.swift
│   ├── NotificationsViewController.swift
│   ├── ProfileViewController.swift
│   └── PinDetailViewController.swift
└── Tests/
    ├── PinModelTests.swift
    └── StorageManagerTests.swift
```

## 🚀 Запуск проекта

1. Откройте `PinterestFinal.xcodeproj` в Xcode
2. **Установите Kingfisher** (см. `KINGFISHER_SETUP.md`):
   - File → Add Package Dependencies
   - URL: `https://github.com/onevcat/Kingfisher.git`
3. **Установите Firebase** (см. `FIREBASE_SETUP.md`):
   - Создайте проект в Firebase Console
   - Добавьте `GoogleService-Info.plist` в проект
   - Установите Firebase SDK через SPM
4. Выберите симулятор или устройство
5. Нажмите Run (⌘R)

## 🔧 Настройка Unsplash API (опционально)

Для использования реального API Unsplash:

1. Получите API ключ на [Unsplash Developers](https://unsplash.com/developers)
2. Откройте `NetworkManager.swift`
3. Замените `YOUR_ACCESS_KEY` на ваш ключ
4. Раскомментируйте код в методе `fetchPins`

## 📚 Используемые технологии

- **UIKit** - UI Framework
- **URLSession** - Networking
- **UserDefaults** - Local Storage
- **Auto Layout** - Layout System
- **UICollectionView** - Collection Views
- **XCTest** - Unit Testing
- **Kingfisher** - Загрузка и кэширование изображений
- **Firebase Authentication** - Авторизация пользователей
- **Firebase Firestore** - База данных для хранения пинов пользователей

## ✨ Особенности реализации

### Waterfall Layout
Кастомный layout для создания Pinterest-стиля с разными высотами изображений.

### Kingfisher
Используется для быстрой загрузки и кэширования изображений. Автоматически кэширует изображения на диске, что значительно ускоряет работу приложения.

### Сохранение пинов
Пины сохраняются локально через UserDefaults и отображаются в профиле.

### Анимации
Все интерактивные элементы имеют плавные анимации для улучшения UX.

## 📝 Требования

- iOS 13.0+
- Xcode 12.0+
- Swift 5.0+

## 👨‍💻 Автор

Азамат Тлетай

## 📄 Лицензия

Этот проект создан в образовательных целях.

# IOS-Development-Final
