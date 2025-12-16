# Инструкция по настройке проекта

## Шаги для добавления файлов в Xcode

После открытия проекта в Xcode необходимо добавить все созданные файлы:

### 1. Добавление папок и файлов

1. Правой кнопкой на папку `PinterestFinal` в навигаторе проекта
2. Выберите "Add Files to PinterestFinal..."
3. Добавьте следующие папки и файлы:
   - `Models/` (PinModel.swift, UserModel.swift)
   - `Network/` (NetworkManager.swift)
   - `Storage/` (StorageManager.swift)
   - `Layout/` (WaterfallLayout.swift)
   - `Cells/` (PinCollectionViewCell.swift)
   - `ViewControllers/` (все файлы)

**Важно:** При добавлении выберите:
- ✅ "Copy items if needed" (если файлы не в папке проекта)
- ✅ "Create groups" (не folder references)
- ✅ Target: PinterestFinal

### 2. Удаление ссылки на Main.storyboard

1. В навигаторе проекта найдите `Main.storyboard`
2. Правой кнопкой → Delete → "Remove Reference" (не Move to Trash)
3. В настройках проекта (Target → Build Settings):
   - Найдите `UIMainStoryboardFile` и удалите значение "Main"

### 3. Настройка Info.plist

Info.plist уже настроен правильно, но убедитесь что:
- `UISceneStoryboardFile` удален (если есть)
- `UISceneDelegateClassName` = `$(PRODUCT_MODULE_NAME).SceneDelegate`

### 4. Проверка компиляции

1. Выберите симулятор (например, iPhone 14)
2. Нажмите ⌘B для сборки
3. Убедитесь, что нет ошибок компиляции

### 5. Запуск приложения

Нажмите ⌘R для запуска приложения

## Возможные проблемы

### Ошибка "Cannot find type 'X' in scope"
- Убедитесь, что все файлы добавлены в Target
- Проверьте, что файлы находятся в правильных папках

### Ошибка "Use of unresolved identifier"
- Проверьте импорты (должен быть `import UIKit`)
- Убедитесь, что все классы объявлены как `public` или находятся в том же модуле

### Приложение не запускается
- Проверьте SceneDelegate - он должен создавать MainTabBarController
- Убедитесь, что Info.plist настроен правильно

## Структура файлов в Xcode

После добавления структура должна выглядеть так:

```
PinterestFinal
├── AppDelegate.swift
├── SceneDelegate.swift
├── ViewController.swift (можно удалить, не используется)
├── Info.plist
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
└── ViewControllers/
    ├── MainTabBarController.swift
    ├── HomeViewController.swift
    ├── SearchViewController.swift
    ├── CreateViewController.swift
    ├── NotificationsViewController.swift
    ├── ProfileViewController.swift
    └── PinDetailViewController.swift
```

## Тесты

Тесты находятся в папке `PinterestFinalTests`:
- `PinModelTests.swift`
- `StorageManagerTests.swift`

Для запуска тестов: ⌘U

