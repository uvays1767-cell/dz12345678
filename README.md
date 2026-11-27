# Shop App — все домашние задания в одном проекте

Clean Architecture + **Riverpod** + **dio** + shared_preferences. Сервер: [dummyjson.com](https://dummyjson.com).

## Запуск

```bash
flutter create . --project-name shop_app
flutter pub get
flutter run
```

Генерация кода не нужна.

**Android:** добавьте в `android/app/src/main/AndroidManifest.xml` (внутри `<manifest>`, до `<application>`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Без этого в release-сборке интернет не работает.

Тестовый вход: `emilys` / `emilyspass` (подставлен в форму).

## Какое ДЗ где реализовано

| ДЗ | Где |
|---|---|
| Сервер dummyjson | `core/constants/api_constants.dart` |
| Пагинация, догрузка при свайпе, старые товары остаются | `ProductsNotifier.loadMore()` + scroll-listener в `products_page.dart` |
| Категории поверх списка, фильтр по выбранной | `CategoryChips`, `ProductsNotifier.selectCategory()` |
| Детальный просмотр в dialog (запрос `/products/{id}`) | `product_detail_dialog.dart`, `productDetailProvider` |
| Clean Architecture + логика авторизации | `features/auth/` (domain / data / presentation) |
| Логин на Riverpod, сохранение токена, автовход | `AuthNotifier`, `AuthGate`, `TokenStorage` |

## Структура

```
lib/
├── main.dart, app.dart          # ProviderScope, AuthGate (выбор экрана)
├── core/
│   ├── base/                    # UseCase<T, P>, BaseModel<E>, RepositoryGuard
│   ├── di/                      # dio, SharedPreferences, TokenStorage (providers)
│   ├── network/                 # apiCall: DioException -> наши исключения
│   ├── error/, result/          # Failure, Result<T> (Ok / Err)
│   ├── extensions/, storage/, ui/
└── features/
    ├── auth/      domain | data | di | presentation
    └── products/  domain | data | di | presentation
```

## Как работает вход

1. При старте `AuthNotifier` проверяет сохранённый токен запросом `GET /auth/me`.
2. Токен действителен — сразу открывается список товаров.
3. Токена нет или он просрочен (401) — экран логина.
4. Нет интернета — пускает по сохранённому пользователю.
5. Кнопка выхода в AppBar удаляет токен и возвращает на логин.

Токен хранится в `shared_preferences`. Для боевого приложения лучше `flutter_secure_storage`.
# dz12345678
