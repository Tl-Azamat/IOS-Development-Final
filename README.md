# Pinterest Clone - iOS Application 📸


**Полнофункциональный клон Pinterest с уникальной системой чатов.**

Это iOS приложение разработано на Swift с использованием **UIKit (Programmatic UI)** и **Firebase**. Проект включает не только основные функции Pinterest (каскадная лента, сохранение пинов), но и **полноценный мессенджер** для общения между пользователями в реальном времени.

## 🎯 Основные возможности

### 🔐 Аутентификация (Firebase Auth)
- **Вход и Регистрация:** Безопасная система с email/паролем.
- **Валидация данных:** Проверка полей в реальном времени.
- **Управление сессией:** Автоматический вход при запуске (Auto-login).
- **Безопасность:** Редирект на экран входа, если сессия истекла.

### 🏠 Функционал Pinterest
- **Waterfall Layout:** Кастомная каскадная раскладка ("водопад") как в оригинальном приложении.
- **Лента пинов:** Загрузка контента (Unsplash API / Mock data).
- **Создание пинов:** Загрузка собственных фото с заголовком и описанием.
- **Интерактивность:** Лайки, сохранение в избранное, шеринг.

### 💬 Уникальная фича: Чат в реальном времени
Полноценный мессенджер на базе Firebase Firestore:
- **Real-time:** Мгновенная доставка сообщений.
- **Поиск людей:** Найти пользователя по Email или имени.
- **Медиа:** Отправка фотографий прямо в чате.
- **Статусы:** Время отправки и индикаторы непрочитанных сообщений.
- **Список диалогов:** Сортировка по последнему сообщению.

### 🎨 Интерфейс (UI)
- **Programmatic UI:** Весь интерфейс написан кодом без Storyboards.
- **Компоненты:** Использование `UICollectionView`, `UITableView`, `UISegmentedControl`, `UISwitch` и других.
- **Анимации:** Плавные переходы и интерактивные кнопки.

---

## 🛠 Технологический стек

### Core
*   **Язык:** Swift 5.0+
*   **Фреймворк:** UIKit
*   **Верстка:** Auto Layout (Programmatically)
*   **Архитектура:** MVC (Model-View-Controller)

### Backend & Network
*   **Firebase Auth:** Регистрация и авторизация.
*   **Firebase Firestore:** База данных для чатов и пользователей.
*   **URLSession:** Сетевые запросы.
*   **Kingfisher:** Загрузка и кэширование изображений.

### Patterns & Managers
*   **Singleton Pattern:** `NetworkManager`, `StorageManager`, `AuthManager`.
*   **Delegate Pattern:** Обработка событий UI и Layout.
*   **Dependency Injection:** (В базовом виде для тестируемости).

---

## 📁 Структура проекта

```text
PinterestFinal/
├── AppDelegate.swift         # Конфигурация Firebase
├── SceneDelegate.swift       # Навигация (Window/RootVC)
│
├── Auth/                     # Модуль авторизации
│   ├── FirebaseAuthManager.swift
│   └── LoginViewController.swift
│
├── Database/                 # Работа с Firestore (Chat)
│   ├── FirestoreManager.swift
│   ├── ConversationModel.swift
│   ├── MessageModel.swift
│   └── UserModel.swift
│
├── Network/                  # Работа с API (Unsplash)
│   ├── NetworkManager.swift
│   └── PinModel.swift
│
├── Layout/                   # UI Layouts
│   └── WaterfallLayout.swift # Кастомная раскладка "Водопад"
│
├── Cells/                    # UI ячейки
│   ├── PinCollectionViewCell.swift
│   ├── ConversationTableViewCell.swift
│   └── MessageTableViewCell.swift
│
└── ViewControllers/          # Экраны приложения
    ├── MainTabBarController.swift
    ├── HomeViewController.swift
    ├── ChatViewController.swift
    ├── ConversationsViewController.swift
    └── ProfileViewController.swift
