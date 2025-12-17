# Pinterest Clone - iOS Application

**Полнофункциональный клон Pinterest с уникальной системой чатов** - iOS приложение, разработанное на Swift с использованием UIKit и Firebase. Проект включает не только основные функции Pinterest, но и **полноценный мессенджер** для общения между пользователями.

## 🎯 Основные возможности

### 🔐 Authentication & User Management (Firebase)
- **Login/Logout** - Вход и выход из системы через Firebase Authentication
- **Sign Up** - Регистрация новых пользователей с валидацией
- **Автоматический редирект** - Проверка авторизации при запуске приложения
- **Сохранение сессии** - Пользователь остается авторизованным после перезапуска

### 📱 TabBar Navigation (4 основных вкладки)
UITabBarController
├── 🏠 Home - Лента пинов с Pinterest-style Waterfall Layout
├── 💬 Messages - Полноценная система чатов с поиском пользователей
├── ➕ Create - Создание и загрузка собственных пинов
└── 👤 Profile - Личный профиль с настройками и сохраненными пинами

### 📌 Core Pinterest Features
- **Waterfall Layout** - Кастомная каскадная раскладка как в настоящем Pinterest
- **Загрузка изображений** из Unsplash API (или локальные мок-данные)
- **Сохранение пинов** в избранное с локальным и облачным хранением
- **Создание пинов** - Загрузка собственных изображений с описанием
- **Интерактивные действия** - Save, Like, Share для каждого пина

### 💬 Unique Feature: Real-Time Chat System
- **Список диалогов** с непрочитанными сообщениями и временем
- **Мессенджер в реальном времени** через Firebase Firestore
- **Поиск пользователей** по email или username для начала диалога
- **Отправка изображений** внутри чат
- **Статусы прочтения** и время сообщений
- **Push-уведомления** (архитектура подготовлена)

### 🎨 UI Components (100% покрытие требований)
- ✅ `UILabel` - Тексты, названия, описания, метки времени
- ✅ `UIImageView` - Изображения пинов, аватары пользователей
- ✅ `UIButton` - Все интерактивные кнопки с анимациями
- ✅ `UITextField` - Поиск, ввод сообщений, формы ввода
- ✅ `UITextView` - Многострочные описания при создании пинов
- ✅ `UITableView` - Списки чатов и сообщений
- ✅ `UICollectionView` - Лента пинов с кастомным layout
- ✅ `UISegmentedControl` - Переключение между вкладками профиля
- ✅ `UISwitch` - Настройки приватности аккаунта
- ✅ `UISlider` - Настройки отображения контента (в профиле)

### 🏗️ Архитектура и качество кода
- **Чистая архитектура MVC** с разделением ответственности
- **Singleton managers** для Network, Storage, Firebase
- **Programmatic UI** - Весь интерфейс создан кодом (без Storyboards)
- **Auto Layout** - Адаптивный дизайн для всех размеров экрана
- **Unit Tests** - Тестирование моделей и менеджеров

## 📁 Структура проекта (реальная)
PinterestFinal/
├── AppDelegate.swift # Конфигурация Firebase и жизненный цикл
├── SceneDelegate.swift # Управление сценами и навигация
├── ViewController.swift # Базовый контроллер (не используется)
├── Info.plist # Конфигурация приложения
│
├── Auth/ # Аутентификация
│ ├── FirebaseAuthManager.swift # Менеджер Firebase Auth
│ └── LoginViewController.swift # Экран входа/регистрации
│
├── Database/ # Работа с Firebase Firestore
│ ├── FirestoreManager.swift # Основной менеджер Firestore
│ ├── ConversationModel.swift # Модель диалога
│ ├── MessageModel.swift # Модель сообщения
│ ├── UserModel.swift # Модель пользователя
│ └── SearchedUser.swift # Модель для поиска пользователей
│
├── Network/ # Сетевая работа
│ ├── NetworkManager.swift # Запросы к Unsplash API
│ ├── PinModel.swift # Модель пина с Codable
│ └── UnsplashResponse.swift # Модель ответа Unsplash
│
├── Storage/ # Локальное хранилище
│ ├── StorageManager.swift # Работа с UserDefaults
│ └── ImageManager.swift # Управление локальными изображениями
│
├── Layout/ # Кастомные layout
│ └── WaterfallLayout.swift # Pinterest-style каскадная раскладка
│
├── Cells/ # Кастомные ячейки
│ ├── PinCollectionViewCell.swift # Ячейка пина в коллекции
│ ├── ConversationTableViewCell.swift # Ячейка диалога в списке
│ └── MessageTableViewCell.swift # Ячейка сообщения в чате
│
├── ViewControllers/ # Контроллеры экранов
│ ├── MainTabBarController.swift # Главный TabBar контроллер
│ ├── HomeViewController.swift # Лента пинов
│ ├── ChatViewController.swift # Экран чата (полноценный мессенджер)
│ ├── ConversationsViewController.swift # Список диалогов
│ └── ProfileViewController.swift # Профиль пользователя
│
└── Resources/ # Ресурсы приложения
├── Assets.xcassets # Иконки и изображения
├── LaunchScreen.storyboard # Экран загрузки
└── Base.lproj/ # Локализация (если требуется)

## 🚀 Быстрый старт

### 1. Клонирование и открытие проекта
```bash
git clone <repository-url>
cd IOS-Development-Final
open PinterestFinal.xcodeproj
