# spring_fall_mobile

# SpringFall Mobile - Clean Architecture with BLoC

A Flutter application built with Clean Architecture principles, featuring BLoC for state management, GetIt for dependency injection, and Mockito for testing.

## Architecture Overview

This project follows Clean Architecture with Domain Driven Design (DDD) and a feature-first approach:

```
lib/
├── core/                     # Core functionality shared across features
│   ├── constants/           # Application constants
│   ├── di/                  # Dependency injection setup
│   ├── error/               # Error handling (failures & exceptions)
│   ├── network/             # Network-related utilities
│   ├── usecases/            # Base use case classes
│   └── utils/               # Utility functions
├── features/                # Feature modules (feature-first approach)
│   └── authentication/      # Authentication feature
│       ├── data/            # Data layer
│       │   ├── datasources/ # Remote & local data sources
│       │   ├── models/      # Data models with JSON serialization
│       │   └── repositories/ # Repository implementations
│       ├── domain/          # Domain layer (business logic)
│       │   ├── entities/    # Domain entities
│       │   ├── repositories/ # Repository interfaces
│       │   └── usecases/    # Business use cases
│       └── presentation/    # Presentation layer
│           ├── bloc/        # BLoC state management
│           ├── pages/       # UI pages
│           └── widgets/     # Reusable widgets
└── shared/                  # Shared UI components
    ├── theme/               # App theming
    └── widgets/             # Common widgets
```

## Key Features

### Architecture Patterns
- **Clean Architecture**: Separation of concerns with Domain, Data, and Presentation layers
- **Domain Driven Design (DDD)**: Feature-first approach with bounded contexts
- **BLoC Pattern**: Reactive state management with flutter_bloc
- **Dependency Injection**: Using GetIt and Injectable for dependency management

### State Management
- **BLoC (flutter_bloc)**: For complex state management
- **Equatable**: For value equality in BLoC states and events

### Networking & Data
- **Dio**: HTTP client for API calls with interceptors
- **JSON Serialization**: Using json_annotation and json_serializable
- **Error Handling**: Custom failure classes with proper error propagation

### Testing
- **Unit Tests**: For business logic (use cases, repositories)
- **BLoC Tests**: Using bloc_test for testing BLoC components
- **Mock Testing**: Mockito for creating test doubles
- **Integration Tests**: End-to-end testing with integration_test

### Utilities
- **Connectivity**: Network status checking
- **Shared Preferences**: Local storage
- **Input Validation**: Form validation utilities
- **Logger**: Centralized logging

## Project Setup

### Prerequisites
- Flutter SDK (>=3.8.1)
- Dart SDK
- VS Code or Android Studio

### Installation

1. **Clone and install dependencies:**
   ```bash
   git clone <repository-url>
   cd spring_fall_mobile
   flutter pub get
   ```

2. **Generate code (mocks, JSON serialization, dependency injection):**
   ```bash
   flutter packages pub run build_runner build --delete-conflicting-outputs
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Testing

**Run unit tests:**
```bash
flutter test
```

**Run integration tests:**
```bash
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart
```

**Generate test coverage:**
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Development Workflow

### Adding a New Feature

1. **Create feature directory structure:**
   ```
   lib/features/your_feature/
   ├── data/
   │   ├── datasources/
   │   ├── models/
   │   └── repositories/
   ├── domain/
   │   ├── entities/
   │   ├── repositories/
   │   └── usecases/
   └── presentation/
       ├── bloc/
       ├── pages/
       └── widgets/
   ```

2. **Follow the dependency rule:** Dependencies point inward (Presentation → Domain ← Data)

3. **Implement layers in order:**
   - Domain entities and repository interfaces
   - Use cases
   - Data models and repository implementations
   - BLoC for state management
   - UI pages and widgets

4. **Write tests:**
   - Unit tests for use cases
   - Repository tests with mocks
   - BLoC tests
   - Widget tests for UI components

### Code Generation

This project uses code generation for:
- **Dependency Injection**: Injectable generates registration code
- **JSON Serialization**: json_serializable generates toJson/fromJson methods
- **Mocks**: Mockito generates mock classes for testing

Run code generation:
```bash
flutter packages pub run build_runner build
```

Watch for changes during development:
```bash
flutter packages pub run build_runner watch
```

## Dependencies

### Core Dependencies
- `flutter_bloc`: State management
- `get_it` & `injectable`: Dependency injection
- `equatable`: Value equality
- `dio`: HTTP client
- `connectivity_plus`: Network status
- `shared_preferences`: Local storage

### Development Dependencies
- `mockito`: Mocking for tests
- `bloc_test`: BLoC testing utilities
- `build_runner`: Code generation
- `json_serializable`: JSON serialization
- `injectable_generator`: DI code generation

## Login Credentials (Demo)
- Email: `user@example.com`
- Password: `password`

## Project Structure Best Practices

### Naming Conventions
- Files: `snake_case.dart`
- Classes: `PascalCase`
- Variables/Functions: `camelCase`
- Constants: `SCREAMING_SNAKE_CASE`

### Import Organization
1. Dart core libraries
2. External packages
3. Internal project imports (relative paths for same layer)

### Error Handling
- Use custom `Failure` classes for business logic errors
- Use `Exception` classes for technical errors
- Proper error propagation through layers

### Testing Guidelines
- Mock external dependencies
- Test business logic thoroughly
- Use descriptive test names
- Follow AAA pattern (Arrange, Act, Assert)

## Contributing

1. Follow the established architecture patterns
2. Write tests for new features
3. Run code generation after changes
4. Ensure code passes linting
5. Update documentation as needed

## License

This project is licensed under the MIT License.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
