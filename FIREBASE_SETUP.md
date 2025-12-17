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
   - ✅ **FirebaseAuth** (для аутентификации)
   - ✅ **FirebaseCore** (основной модуль)
   - ✅ **FirebaseFirestore** (для системы чатов и хранения данных)
7. Убедитесь, что они добавлены в Target `PinterestFinal`
8. Нажмите **"Add Package"**

## Шаг 4: Настройка правил безопасности Firestore (ВАЖНО!)

Для работы системы чатов добавьте эти правила в Firestore Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Правила для пользовательских данных
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Правила для чатов и сообщений
    match /conversations/{conversationId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in get(/databases/$(database)/documents/conversations/$(conversationId)).data.participantIds;
      
      // Подколлекция сообщений
      match /messages/{messageId} {
        allow read, write: if request.auth != null;
      }
    }
  }
}
