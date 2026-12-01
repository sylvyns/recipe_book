# 🍲 Книга рецептов

Учебный проект на **Flutter + Firebase Authentication** по курсу Stepik «iOS, Android или кроссплатформенность? Основы Dart.».

## Что умеет приложение

- **Регистрация.** Имя, email, пароль с индикатором надёжности, повтор пароля, согласие с правилами. Каждое поле проверяется.
- **Вход и выход** через Firebase. Есть восстановление пароля по email.
- **Список рецептов:** 11 встроенных рецептов (сырники, борщ, плов, бешбармак, баурсаки и другие).
- **Поиск** по названию и по ингредиентам («творог», «курица»…).
- **Фильтр по категориям** и **сортировка** по названию или времени приготовления.
- **Страница рецепта.** Количество ингредиентов пересчитывается под нужное число порций, выполненные шаги можно отмечать галочками.
- **Избранное.** У каждого пользователя своё.
- **Добавление своего рецепта** через форму. Удалить можно только свой рецепт.
- **Профиль:** имя и почта из Firebase, дата регистрации, статистика, свои рецепты, смена пароля, выход.
- **Фото:** у каждого рецепта своё фото. Экраны входа и регистрации стоят на фоне фото кухни, у профиля есть фото-шапка.

## Как запустить

Понадобятся Flutter SDK, Android Studio (или VS Code) с эмулятором, Node.js (для Firebase CLI) и аккаунт Google.

### 1. Создать проект и добавить пакеты

```bash
flutter create recipe_book
cd recipe_book
flutter pub add firebase_core firebase_auth
```

> Проект нужно назвать именно `recipe_book`: это имя используют тесты.

### 2. Скопировать код и фото

В `pubspec.yaml`, в разделе `flutter:`, под строкой `uses-material-design: true` добавьте (отступы важны: 2 и 4 пробела):

```yaml
  assets:
    - assets/images/
```

1. Замените папку `lib` в проекте папкой `lib` из архива и скопируйте папку `assets`.
2. Скопируйте `test/logic_test.dart` в папку `test`.
3. **Удалите** `test/widget_test.dart`: он ссылается на стандартный `MyApp`, которого больше нет.

### 3. Настроить Firebase

1. Откройте https://console.firebase.google.com и нажмите **«Создать проект»**.
2. Откройте **Authentication → Начать → Sign-in method** и включите **«Электронная почта/пароль»**.
3. В терминале, в папке проекта, выполните:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

`flutterfire configure` попросит выбрать ваш проект и платформы (Android, iOS). Он создаст настоящий `lib/firebase_options.dart` вместо заглушки из архива. На вопрос о перезаписи файла ответьте «yes».

### 4. Запуск

```bash
flutter run
```

### Частые проблемы

| Ошибка | Решение |
|---|---|
| `flutterfire: command not found` | Добавьте в PATH папку `~/.pub-cache/bin` (на Windows это `%LOCALAPPDATA%\Pub\Cache\bin`) и перезапустите терминал |
| `Firebase ещё не настроен` | Не выполнен `flutterfire configure` (шаг 3) |
| «Вход по email не включён в консоли Firebase» | Не включён способ «Электронная почта/пароль» (шаг 3.2) |
| Сборка Android ругается на `minSdk` | В `android/app/build.gradle.kts` (или `build.gradle`) поставьте `minSdk = 23` |
| iOS | Собирается только на Mac с Xcode |

### Тесты

```bash
flutter test
```

Тесты проверяют разбор ингредиентов, пересчёт порций, поиск, фильтры, сортировку и валидаторы формы.

## Структура проекта

```
assets/images/                   // фото блюд и оформления
lib/
├── main.dart                    // запуск, инициализация Firebase, тема
├── firebase_options.dart        // заглушка → заменяется командой flutterfire configure
├── models/
│   ├── recipe.dart              // класс Recipe, enum Difficulty
│   ├── ingredient.dart          // класс Ingredient, разбор строки, пересчёт порций
│   └── recipe_category.dart     // enum категорий
├── data/
│   ├── sample_recipes.dart      // встроенные рецепты
│   └── recipe_repository.dart   // хранилище: загрузка, поиск, фильтр, избранное
├── services/
│   └── auth_service.dart        // работа с Firebase Auth, ошибки на русском
├── utils/
│   ├── app_images.dart          // пути к картинкам
│   ├── validators.dart          // проверки полей форм, надёжность пароля
│   ├── text_utils.dart          // форматирование времени, дат, строк
│   └── ui.dart                  // SnackBar, общий стиль полей
├── widgets/
│   ├── recipe_card.dart         // карточка рецепта с фото
│   ├── recipe_image.dart        // фото рецепта (или эмодзи, если фото нет)
│   ├── auth_background.dart     // фон экранов входа и регистрации
│   └── empty_state.dart         // заглушка пустого списка
└── screens/
    ├── auth_gate.dart           // выбор экрана: вход или главный
    ├── login_screen.dart        // вход + восстановление пароля
    ├── register_screen.dart     // форма регистрации
    ├── home_screen.dart         // нижняя навигация
    ├── recipes_tab.dart         // список, поиск, категории, сортировка
    ├── recipe_detail_screen.dart// рецепт, порции, шаги
    ├── add_recipe_screen.dart   // добавление рецепта
    ├── favorites_tab.dart       // избранное
    └── profile_tab.dart         // профиль и выход
```

## Как проект связан с уроками курса

| Урок курса | Где в проекте |
|---|---|
| **Переменные, ветвление, циклы** | `formatMinutes`, `Recipe.difficulty` (if), цикл `for` по шагам и ингредиентам на экране рецепта, `switch`-выражение в `auth_service.dart` |
| **Функциональное программирование** | `filterRecipes`: цепочка `where` → `sort`; функции сравнения хранятся в `Map`; замыкания в `Validators.confirmPassword` и `intInRange`; список функций-проверок в `passwordStrength`; `map(Ingredient.parse)` |
| **ООП** | Классы `Recipe`, `Ingredient`, `AuthService`, `RecipeRepository` (наследование от `ChangeNotifier`); фабричный конструктор `Ingredient.parse`; геттеры; синглтоны; enum с полями; свой класс исключения `AuthException` |
| **Структуры данных** | `List<Recipe>`, `Map<String, Set<String>>` для избранного по пользователям, `Set<int>` для выполненных шагов |
| **Асинхронное программирование** | `async/await` во всех запросах к Firebase, `Future.delayed` в загрузке данных, `Stream` состояния авторизации в `StreamBuilder` |
| **Первое приложение на Flutter** | `MaterialApp`, `Scaffold`, `ListView`, `Card`, `NavigationBar`, `Navigator.push`, `Image.asset`, `Stack`, `SliverAppBar` |
| **Форма регистрации** | `Form` + `GlobalKey<FormState>`, `TextFormField` с валидаторами, показ/скрытие пароля, индикатор надёжности, чекбокс согласия |
| **Авторизация + Firebase** | `Firebase.initializeApp`, `createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `updateDisplayName`, `sendPasswordResetEmail`, `signOut`, `authStateChanges` |

## Ограничения и идеи для развития

- Рецепты, добавленные пользователем, и избранное хранятся **в памяти** и пропадают после перезапуска. Базы данных в курсе не было. Следующий шаг: подключить **Cloud Firestore** и хранить их в облаке.
- Можно дать пользователю загружать свои фото (Firebase Storage), добавить тёмную тему и вход через Google.
