# Установка Firebase

## Шаг 1: Создание проекта в Firebase Console

1. Перейдите на [Firebase Console](https://console.firebase.google.com/)
2. Нажмите "Add project" или выберите существующий проект
3. Следуйте инструкциям для создания проекта
4. Включите **Authentication** в левом меню
5. На вкладке "Sign-in method" включите **Email/Password**
6. Включите **Firestore Database** в левом меню
7. Создайте базу данных в режиме **Test mode** (для разработки)

## Шаг 2: Добавление iOS приложения

1. В Firebase Console нажмите на иконку iOS
2. Введите Bundle ID вашего приложения (можно найти в Xcode: Target → General → Bundle Identifier)
3. Скачайте файл `GoogleService-Info.plist`
4. Перетащите `GoogleService-Info.plist` в корень проекта `PinterestFinal` в Xcode
5. Убедитесь, что файл добавлен в Target `PinterestFinal`

## Шаг 3: Установка Firebase SDK через Swift Package Manager

1. Откройте проект в Xcode
2. **File** → **Add Package Dependencies...**
3. Вставьте URL: `https://github.com/firebase/firebase-ios-sdk.git`
4. Нажмите **"Add Package"**
5. Выберите версию: **"Up to Next Major Version"** с версией `10.0.0` или выше
6. Выберите следующие продукты:
   - ✅ **FirebaseAuth**
   - ✅ **FirebaseCore**
   - ✅ **FirebaseFirestore**
7. Убедитесь, что они добавлены в Target `PinterestFinal`
8. Нажмите **"Add Package"**

## Шаг 4: Проверка установки

После установки проект должен компилироваться без ошибок. Firebase автоматически:
- Инициализируется при запуске приложения
- Управляет авторизацией пользователей
- Сохраняет сессию пользователя

## Использование

### Регистрация нового пользователя
1. Откройте приложение
2. Нажмите "Sign Up"
3. Введите username, email и password
4. Нажмите "Sign Up"

### Вход в систему
1. Нажмите "Log In"
2. Введите email и password
3. Нажмите "Log In"

### Выход из системы
1. Перейдите на вкладку "Profile"
2. Нажмите "Log Out" в правом верхнем углу

### База данных Firestore
- **Созданные пины** сохраняются в `users/{userId}/createdPins`
- **Сохраненные пины** сохраняются в `users/{userId}/savedPins`
- Все данные привязаны к конкретному пользователю
- Данные синхронизируются между устройствами

## Важные замечания

- ✅ Убедитесь, что `GoogleService-Info.plist` добавлен в проект
- ✅ Проверьте, что Email/Password включен в Firebase Console
- ✅ Bundle ID в Firebase должен совпадать с Bundle ID в Xcode
- ✅ После первого запуска приложение покажет экран логина

## Troubleshooting

### Ошибка "FirebaseApp not configured"
- Убедитесь, что `GoogleService-Info.plist` добавлен в проект
- Проверьте, что `FirebaseApp.configure()` вызывается в `AppDelegate`

### Ошибка "No such module 'FirebaseAuth'"
- Убедитесь, что Firebase SDK установлен через SPM
- Проверьте, что `FirebaseAuth` добавлен в Target

### Пользователь не может зарегистрироваться
- Проверьте, что Email/Password включен в Firebase Console
- Убедитесь, что email валидный и password минимум 6 символов

