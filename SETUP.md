# Инструкция по настройке проекта

## 1. Установка Kingfisher (ОБЯЗАТЕЛЬНО)

Kingfisher необходим для загрузки и кэширования изображений:

1. Откройте проект в Xcode
2. **File** → **Add Package Dependencies...**
3. Вставьте URL: `https://github.com/onevcat/Kingfisher.git`
4. Нажмите **"Add Package"**
5. Выберите версию: **"Up to Next Major Version"** с версией `7.0.0` или выше
6. Убедитесь, что `Kingfisher` добавлен в Target `PinterestFinal`
7. Нажмите **"Add Package"**

Подробная инструкция: см. `KINGFISHER_SETUP.md`

## 2. Установка Firebase SDK (ОБЯЗАТЕЛЬНО для работы чата)

Проект использует Firebase для аутентификации и системы чатов:

1. **File** → **Add Package Dependencies...**
2. Вставьте URL: `https://github.com/firebase/firebase-ios-sdk.git`
3. Нажмите **"Add Package"**
4. Выберите версию: **"Up to Next Major Version"** с версией `10.0.0` или выше
5. Выберите продукты:
   - ✅ **FirebaseAuth**
   - ✅ **FirebaseCore**
   - ✅ **FirebaseFirestore**
6. Убедитесь, что они добавлены в Target `PinterestFinal`
7. Нажмите **"Add Package"**

Подробная инструкция: см. `FIREBASE_SETUP.md`

## 3. Добавление файлов в Xcode

### 3.1. Добавление папок и файлов

1. Правой кнопкой на папку `PinterestFinal` в навигаторе проекта
2. Выберите "Add Files to PinterestFinal..."
3. Добавьте следующие папки и файлы:
Models/
├── PinModel.swift
├── UserModel.swift
├── ConversationModel.swift
├── MessageModel.swift
└── UnsplashResponse.swift

Auth/
├── FirebaseAuthManager.swift
└── LoginViewController.swift

Database/
├── FirestoreManager.swift
└── SearchedUser.swift

Network/
└── NetworkManager.swift

Storage/
├── StorageManager.swift
└── ImageManager.swift

Layout/
└── WaterfallLayout.swift

Cells/
├── PinCollectionViewCell.swift
├── ConversationTableViewCell.swift
└── MessageTableViewCell.swift

ViewControllers/
├── MainTabBarController.swift
├── HomeViewController.swift
├── ChatViewController.swift
├── ConversationsViewController.swift
├── ProfileViewController.swift
└── SceneDelegate.swift

**Важно:** При добавлении выберите:
- ✅ "Copy items if needed" (если файлы не в папке проекта)
- ✅ "Create groups" (не folder references)
- ✅ Target: PinterestFinal

### 3.2. Существующие файлы (уже в проекте)
Следующие файлы уже должны быть в проекте:
- `AppDelegate.swift`
- `ViewController.swift` (не используется, можно удалить)
- `Info.plist`
- `Assets.xcassets`
- `LaunchScreen.storyboard`
- `Base.lproj/Main.storyboard` (будет удален)

### 3.3. Удаление ссылки на Main.storyboard

1. В навигаторе проекта найдите `Main.storyboard` (в папке `Base.lproj`)
2. Правой кнопкой → Delete → **"Move to Trash"** (не Remove Reference)
3. В настройках проекта (Target → Build Settings):
- Найдите `UIMainStoryboardFile` и удалите значение "Main"

### 3.4. Настройка Info.plist

Info.plist уже настроен правильно, но убедитесь что:
- `UISceneStoryboardFile` удален (если есть)
- `UISceneDelegateClassName` = `$(PRODUCT_MODULE_NAME).SceneDelegate`

### 3.5. Настройка Firebase
1. Скачайте `GoogleService-Info.plist` из Firebase Console
2. Перетащите его в корень проекта в Xcode
3. Убедитесь, что файл добавлен в Target `PinterestFinal`

## 4. Проверка компиляции

1. Выберите симулятор (например, iPhone 14, iOS 15.0+)
2. Нажмите ⌘B для сборки
3. Убедитесь, что нет ошибок компиляции

## 5. Настройка Firebase в консоли

**ВАЖНО для работы системы чатов:**

1. Откройте [Firebase Console](https://console.firebase.google.com/)
2. Включите **Authentication** → **Sign-in method** → **Email/Password**
3. Включите **Firestore Database** → Создайте базу данных
4. Установите правила безопасности (см. FIREBASE_SETUP.md)

## 6. Запуск приложения

1. Нажмите ⌘R для запуска приложения
2. Должен появиться экран входа/регистрации
3. Зарегистрируйте нового пользователя
4. Проверьте все функции:
- Лента пинов с Waterfall Layout
- Система чатов (вкладка Messages)
- Создание пинов
- Профиль пользователя

## Возможные проблемы

### Ошибка "Cannot find type 'X' in scope"
- Убедитесь, что все файлы добавлены в Target `PinterestFinal`
- Проверьте импорты в каждом файле
- Убедитесь, что нет циклических зависимостей

### Ошибка "No such module 'FirebaseFirestore'"
- Проверьте, что Firebase SDK установлен через SPM
- Очистите проект: Product → Clean Build Folder (⇧⌘K)
- Перезапустите Xcode

### Ошибка "FirebaseApp not configured"
- Убедитесь, что `GoogleService-Info.plist` добавлен в проект
- Проверьте, что `FirebaseApp.configure()` вызывается в `AppDelegate.swift`

### Приложение не запускается (черный экран)
- Проверьте `SceneDelegate.swift` - он должен создавать `MainTabBarController`
- Убедитесь, что `Info.plist` настроен правильно
- Проверьте, что `Main.storyboard` удален из проекта

### Система чатов не работает
- Проверьте интернет-соединение
- Убедитесь, что Firebase настроен (аутентификация + firestore)
- Проверьте правила безопасности Firestore
- Убедитесь, что зарегистрировано минимум 2 пользователя для тестирования чата

## Структура файлов в Xcode после настройки

После добавления всех файлов структура должна выглядеть так:
PinterestFinal
├── AppDelegate.swift
├── SceneDelegate.swift
├── ViewController.swift (можно удалить)
├── Info.plist
├── GoogleService-Info.plist
├── Assets.xcassets
├── LaunchScreen.storyboard
│
├── Auth/
│ ├── FirebaseAuthManager.swift
│ └── LoginViewController.swift
│
├── Database/
│ ├── FirestoreManager.swift
│ └── SearchedUser.swift
│
├── Models/
│ ├── PinModel.swift
│ ├── UserModel.swift
│ ├── ConversationModel.swift
│ ├── MessageModel.swift
│ └── UnsplashResponse.swift
│
├── Network/
│ └── NetworkManager.swift
│
├── Storage/
│ ├── StorageManager.swift
│ └── ImageManager.swift
│
├── Layout/
│ └── WaterfallLayout.swift
│
├── Cells/
│ ├── PinCollectionViewCell.swift
│ ├── ConversationTableViewCell.swift
│ └── MessageTableViewCell.swift
│
└── ViewControllers/
├── MainTabBarController.swift
├── HomeViewController.swift
├── ChatViewController.swift
├── ConversationsViewController.swift
├── ProfileViewController.swift
└── LoginViewController.swift (дублируется из Auth/, можно оставить ссылку)

## Тестирование

Для запуска тестов нажмите ⌘U. Проект включает базовые тесты моделей.

## Готово!

После выполнения всех шагов приложение должно:
1. Запускаться без ошибок
2. Показывать экран входа/регистрации
3. После входа показывать 4 вкладки с полным функционалом
4. **Работать система чатов в реальном времени**

При возникновении проблем сверьтесь с `FIREBASE_SETUP.md` и `KINGFISHER_SETUP.md`.
