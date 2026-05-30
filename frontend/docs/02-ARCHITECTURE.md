# 02 - Clean Architecture

Giải thích chi tiết về Clean Architecture và cách áp dụng trong project này.

---

## 🎯 Mục tiêu Clean Architecture

1. **Testable** - Dễ dàng test từng layer riêng biệt
2. **Maintainable** - Dễ maintain và mở rộng
3. **Independent** - Các layer độc lập với nhau
4. **Flexible** - Dễ thay đổi implementation

---

## 📐 Kiến trúc Tổng quan

```
┌─────────────────────────────────────────┐
│         Presentation Layer              │
│     (UI, Cubit, State, Widgets)         │
│                                         │
│  Dependencies:                          │
│  - flutter, flutter_bloc               │
│  - Domain Layer                         │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│          Domain Layer                   │
│  (Repository Interface, UseCases)       │
│                                         │
│  Dependencies:                          │
│  - Pure Dart (dartz, equatable)        │
│  - NO Flutter dependencies             │
└─────────────────────────────────────────┘
                    ↑
┌─────────────────────────────────────────┐
│           Data Layer                    │
│  (DataSource, Repository Impl)          │
│                                         │
│  Dependencies:                          │
│  - Domain Layer (implements)           │
│  - Storage, APIs, etc.                 │
└─────────────────────────────────────────┘
```

---

## 🔄 Data Flow

```
User Action (UI)
    ↓
Cubit gọi UseCase
    ↓
UseCase gọi Repository Interface
    ↓
Repository Implementation xử lý
    ↓
DataSource lấy dữ liệu
    ↓
Repository trả về Either<Failure, Data>
    ↓
UseCase trả về Either<Failure, Data>
    ↓
Cubit emit new State
    ↓
UI rebuild theo State
```

---

## 📦 3 Layers Chi tiết

### 1. Presentation Layer (UI)

**Nhiệm vụ**: Hiển thị UI và xử lý user interaction

**Components**:

-   **Pages**: UI screens
-   **Cubit**: State management logic
-   **State**: Immutable state classes
-   **Widgets**: Reusable UI components

**Dependencies**:

-   ✅ Flutter packages
-   ✅ Domain layer
-   ❌ Không import trực tiếp từ Data layer

**Example**:

```dart
// Cubit
@injectable
class HomeCubit extends Cubit<HomeState> {
  final GetCounterUseCase _getCounterUseCase;

  Future<void> loadCounter() async {
    emit(state.copyWith(isLoading: true));

    final result = await _getCounterUseCase(); // Gọi UseCase

    result.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (counter) => emit(state.copyWith(counter: counter)),
    );
  }
}

// Page
@RoutePage()
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<HomeCubit>()..loadCounter(),
      child: HomeView(),
    );
  }
}
```

---

### 2. Domain Layer (Business Logic)

**Nhiệm vụ**: Chứa business logic, không phụ thuộc vào bất kỳ framework nào

**Components**:

-   **Repository Interface**: Định nghĩa contract
-   **UseCases**: Mỗi UseCase = 1 hành động
-   **Entities**: Business models (nếu cần)

**Dependencies**:

-   ✅ Pure Dart packages (dartz, equatable)
-   ❌ Không có Flutter dependencies
-   ❌ Không có external dependencies (SharedPreferences, HTTP, etc.)

**Example**:

```dart
// Repository Interface
abstract class CounterRepository {
  Future<Either<Failure, int>> getCounter();
  Future<Either<Failure, void>> saveCounter(int value);
}

// UseCase
@injectable
class GetCounterUseCase {
  final CounterRepository _repository;

  GetCounterUseCase(this._repository);

  Future<Either<Failure, int>> call() async {
    return await _repository.getCounter();
  }
}
```

**Tại sao Domain độc lập?**

-   ✅ Có thể test mà không cần Flutter
-   ✅ Có thể reuse cho web, CLI, etc.
-   ✅ Business logic rõ ràng, không bị "nhiễm" UI

---

### 3. Data Layer (Data Management)

**Nhiệm vụ**: Lấy và lưu dữ liệu từ các nguồn khác nhau

**Components**:

-   **DataSource**: Interface với data sources (Local, Remote, etc.)
-   **Repository Implementation**: Implement Domain repository
-   **Models**: Data models (có thể khác với Entities)

**Dependencies**:

-   ✅ Domain layer (implements interface)
-   ✅ External packages (shared_preferences, http, etc.)

**Example**:

```dart
// DataSource
@lazySingleton
class CounterLocalDataSource {
  final LocalStorage _storage;

  Future<int> getCounter() async {
    return _storage.getInt('counter') ?? 0;
  }

  Future<void> saveCounter(int value) async {
    await _storage.setInt('counter', value);
  }
}

// Repository Implementation
@LazySingleton(as: CounterRepository)
class CounterRepositoryImpl implements CounterRepository {
  final CounterLocalDataSource _dataSource;

  @override
  Future<Either<Failure, int>> getCounter() async {
    try {
      final counter = await _dataSource.getCounter();
      return Right(counter);
    } catch (e) {
      return Left(CacheFailure('Failed to get counter'));
    }
  }

  @override
  Future<Either<Failure, void>> saveCounter(int value) async {
    try {
      await _dataSource.saveCounter(value);
      return Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save counter'));
    }
  }
}
```

---

## 🎨 Simplified Clean Architecture

Project này sử dụng **Clean Architecture đơn giản hóa**:

### Đã loại bỏ:

-   ❌ **Entity** layer riêng biệt (dùng trực tiếp models)
-   ❌ **Mapper** phức tạp (chỉ dùng khi thực sự cần)
-   ❌ **Multiple data sources** cho cùng 1 repository (đơn giản hóa)

### Giữ lại:

-   ✅ **3 layers rõ ràng**: Data - Domain - Presentation
-   ✅ **Dependency rule**: Chỉ phụ thuộc vào trong
-   ✅ **Repository pattern**: Interface ở Domain, Implement ở Data
-   ✅ **UseCase**: Mỗi action = 1 UseCase
-   ✅ **Error handling**: Either<Failure, Data>

---

## 💡 Nguyên tắc quan trọng

### 1. Dependency Rule

```
Presentation → Domain ← Data
```

-   Presentation phụ thuộc Domain
-   Data phụ thuộc Domain
-   Domain **KHÔNG** phụ thuộc ai

### 2. Interface trong Domain, Implementation trong Data

```dart
// Domain
abstract class UserRepository {
  Future<Either<Failure, User>> getUser();
}

// Data
class UserRepositoryImpl implements UserRepository {
  @override
  Future<Either<Failure, User>> getUser() async {
    // Implementation
  }
}
```

### 3. Mỗi UseCase = 1 hành động

```dart
class GetUserUseCase { }
class SaveUserUseCase { }
class DeleteUserUseCase { }
```

**KHÔNG** làm:

```dart
class UserUseCase {
  getUser() { }
  saveUser() { }
  deleteUser() { }
}
```

### 4. Cubit chỉ gọi UseCases

```dart
// ✅ Đúng
class HomeCubit extends Cubit<HomeState> {
  final GetDataUseCase _getDataUseCase;

  void loadData() async {
    final result = await _getDataUseCase();
  }
}

// ❌ Sai - Không gọi trực tiếp repository
class HomeCubit extends Cubit<HomeState> {
  final DataRepository _repository;

  void loadData() async {
    final result = await _repository.getData();
  }
}
```

### 5. Error Handling với Either

```dart
// Luôn trả về Either<Failure, Data>
Future<Either<Failure, User>> getUser() async {
  try {
    final user = await dataSource.getUser();
    return Right(user);
  } catch (e) {
    return Left(CacheFailure('Error message'));
  }
}

// Sử dụng
final result = await getUser();
result.fold(
  (failure) => print('Error: ${failure.message}'),
  (user) => print('Success: ${user.name}'),
);
```

---

## 🎯 Ví dụ Hoàn chỉnh

Xem **Home feature** trong project để thấy implementation đầy đủ:

-   `lib/features/home/domain/` - Repository interface & UseCases
-   `lib/features/home/data/` - Repository implementation & DataSource
-   `lib/features/home/presentation/` - Cubit, State, Pages

---

## ✅ Benefits

1. **Testability**: Test từng layer độc lập
2. **Maintainability**: Dễ maintain khi project lớn
3. **Scalability**: Dễ scale và thêm features
4. **Team work**: Nhiều người có thể làm parallel
5. **Clear separation**: Mỗi layer có trách nhiệm rõ ràng

---

## ➡️ Tiếp theo

-   📖 [03-PROJECT-STRUCTURE.md](03-PROJECT-STRUCTURE.md) - Cấu trúc chi tiết
-   📖 [04-FEATURES.md](04-FEATURES.md) - Tạo feature mới theo Clean Architecture
