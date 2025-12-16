# Установка Kingfisher

Kingfisher используется для быстрой загрузки и кэширования изображений.

## Установка через Swift Package Manager (SPM)

### Способ 1: Через Xcode (Рекомендуется)

1. Откройте проект в Xcode
2. Выберите проект в навигаторе (самый верхний элемент)
3. Выберите Target `PinterestFinal`
4. Перейдите на вкладку **"Package Dependencies"**
5. Нажмите кнопку **"+"** (Add Package)
6. Вставьте URL: `https://github.com/onevcat/Kingfisher.git`
7. Нажмите **"Add Package"**
8. Выберите версию: **"Up to Next Major Version"** с версией `7.0.0` или выше
9. Нажмите **"Add Package"**
10. Убедитесь, что `Kingfisher` добавлен в Target `PinterestFinal`
11. Нажмите **"Add Package"**

### Способ 2: Через File → Add Package Dependencies

1. В Xcode: **File** → **Add Package Dependencies...**
2. Вставьте URL: `https://github.com/onevcat/Kingfisher.git`
3. Нажмите **"Add Package"**
4. Выберите версию и Target
5. Нажмите **"Add Package"**

## Проверка установки

После установки проект должен компилироваться без ошибок. Kingfisher автоматически:
- Кэширует изображения на диске
- Загружает изображения асинхронно
- Показывает placeholder во время загрузки
- Применяет fade-in анимацию

## Использование в коде

Kingfisher уже интегрирован в:
- `PinCollectionViewCell` - для изображений в коллекции
- `PinDetailViewController` - для детального просмотра изображений

Пример использования:
```swift
import Kingfisher

imageView.kf.setImage(
    with: url,
    placeholder: UIImage(systemName: "photo"),
    options: [
        .transition(.fade(0.3)),
        .cacheOriginalImage
    ]
)
```

## Преимущества Kingfisher

✅ Автоматическое кэширование изображений  
✅ Асинхронная загрузка  
✅ Отмена загрузки при переиспользовании ячеек  
✅ Плавные анимации  
✅ Placeholder изображения  
✅ Оптимизация памяти  

