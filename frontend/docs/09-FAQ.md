# 09 - FAQ (Câu hỏi thường gặp)

Tổng hợp các câu hỏi thường gặp về Clean Architecture trong project này.

---

## 🏗️ Architecture Questions

### 1. Tại sao Repository Interface nằm ở Domain Layer thay vì Presentation?

**Lý do**:

Domain layer định nghĩa **"Cần gì"**, không quan tâm **"Lấy từ đâu"**.

```
✅ ĐÚNG (Dependency Inversion):
Domain (Repository Interface) ← Data (Repository Implementation)

❌ SAI:
Domain → Data (Domain phụ thuộc vào Data)
```

**Lợi ích**:

-   ✅ Domain độc lập, không phụ thuộc vào Data
-   ✅ Thay đổi Data layer (Local → Remote) không ảnh hưởng Domain
-   ✅ Dễ test: Mock interface thay vì mock implementation
-   ✅ Dễ swap implementation qua DI

**Ví dụ**:

```dart
// Domain - Định nghĩa "contract"
abstract class CounterRepository {
  Future<Either<Failure, int>> getCounter();
}

// Data - Thực hiện contract
@LazySingleton(as: CounterRepository)
class CounterRepositoryImpl implements CounterRepository {
  // Implementation chi tiết
}
```

---

### 2. Tại sao Presentation Layer không được import trực tiếp từ Data Layer?

**Quy tắc**: `Presentation → Domain ← Data`

**Lý do**:

```dart
// ❌ SAI - Import từ Data
import '../../data/repositories/home_repository_impl.dart';

class HomeCubit {
  final HomeRepositoryImpl _repo;  // Biết chi tiết implementation
}

// ✅ ĐÚNG - Chỉ import từ Domain
import '../../domain/repositories/home_repository.dart';

class HomeCubit {
  final HomeRepository _repo;  // Chỉ biết interface
}
```

**Lợi ích**:

-   ✅ Loose coupling
-   ✅ Thay đổi Data không ảnh hưởng Presentation
-   ✅ DI tự động inject implementation
-   ✅ Dễ test với mock

---

### 3. Tại sao mỗi UseCase chỉ làm 1 hành động?

**Single Responsibility Principle**: Mỗi class chỉ có 1 lý do để thay đổi.

```dart
// ❌ SAI - 1 UseCase làm nhiều việc
class CounterUseCase {
  Future<int> getCounter() async { }
  Future<void> saveCounter(int value) async { }
  Future<void> deleteCounter() async { }
}

// ✅ ĐÚNG - Tách thành 3 UseCases
@injectable
class GetCounterUseCase {
  Future<Either<Failure, int>> call() async {
    return await _repository.getCounter();
  }
}

@injectable
class SaveCounterUseCase {
  Future<Either<Failure, void>> call(int value) async {
    // Có thể thêm validation riêng
    if (value < 0) return Left(ValidationFailure('Invalid'));
    return await _repository.saveCounter(value);
  }
}
```

**Lợi ích**:

-   ✅ Mỗi class 1 trách nhiệm
-   ✅ Dễ thêm business logic riêng
-   ✅ Test độc lập từng UseCase
-   ✅ Inject chỉ những gì cần thiết
-   ✅ Reuse linh hoạt

---

### 4. Tại sao gọi qua UseCase thay vì gọi Repository trực tiếp?

**Lý do chính**: Tách biệt business logic khỏi Presentation.

```dart
// ❌ SAI - Business logic trong Cubit
class HomeCubit {
  final HomeRepository _repository;

  Future<void> saveCounter(int value) async {
    // ❌ Validation trong Cubit
    if (value < 0 || value > 9999) {
      emit(error);
      return;
    }
    await _repository.saveCounter(value);
  }
}

// ✅ ĐÚNG - Business logic trong UseCase
@injectable
class SaveCounterUseCase {
  Future<Either<Failure, void>> call(int value) async {
    // ✅ Validation ở Domain layer
    if (value < 0 || value > 9999) {
      return Left(ValidationFailure('Invalid value'));
    }
    return await _repository.saveCounter(value);
  }
}

class HomeCubit {
  final SaveCounterUseCase _saveCounter;

  Future<void> saveCounter(int value) async {
    // ✅ Cubit chỉ gọi UseCase
    final result = await _saveCounter(value);
    result.fold(
      (failure) => emit(error),
      (_) => emit(success),
    );
  }
}
```

**Lợi ích**:

-   ✅ Business logic tập trung ở Domain
-   ✅ Reuse logic dễ dàng (nhiều Cubits dùng chung UseCase)
-   ✅ Test business logic độc lập
-   ✅ Cubit đơn giản hơn
-   ✅ Dễ thêm analytics, logging trong UseCase

---

### 5. Project này có dùng Entities không? Khác gì nếu có?

**Project này KHÔNG dùng Entities** (đơn giản hóa).

**CÓ Entities (Full Clean Architecture)**:

```
Domain:
├── entities/user.dart        ← Business model với logic
└── repositories/

Data:
├── models/user_model.dart    ← JSON mapping
└── repositories/
```

```dart
// Entity - Business model
class User {
  final String name;

  // ✅ Business logic
  bool get isAdult => age >= 18;
  String get displayName => name.isEmpty ? 'Guest' : name;
}

// Model - Data mapping
class UserModel extends User {
  // ✅ Chỉ JSON mapping
  factory UserModel.fromJson(Map<String, dynamic> json) { }
  Map<String, dynamic> toJson() { }
}
```

**KHÔNG có Entities (Simplified)**:

```
Data:
└── models/user_model.dart    ← Vừa business logic vừa JSON mapping
```

```dart
class UserModel {
  final String name;

  // ❌ Trộn business logic và data mapping
  bool get isAdult => age >= 18;
  factory UserModel.fromJson(Map<String, dynamic> json) { }
}
```

**Khi nào NÊN dùng Entities**:

-   ✅ Business logic phức tạp
-   ✅ Nhiều data sources (API + Database)
-   ✅ Large project

**Khi nào KHÔNG cần**:

-   ✅ Simple CRUD
-   ✅ Single data source
-   ✅ Small project (như LED Banner này)

---

## 🔧 Dependency Injection (DI)

### 6. DI là gì? Tại sao cần DI?

**DI** = Nhận dependencies từ bên ngoài thay vì tự tạo.

```dart
// ❌ KHÔNG dùng DI - Tự tạo dependencies
class HomeCubit {
  HomeCubit() {
    _repository = HomeRepositoryImpl(HomeLocalDataSource());
  }
  late final HomeRepository _repository;
}

// ✅ DÙNG DI - Nhận từ bên ngoài
class HomeCubit {
  final HomeRepository _repository;
  HomeCubit(this._repository);  // ← Inject qua constructor
}
```

**Lợi ích**:

-   ✅ **Loose Coupling**: Không biết chi tiết implementation
-   ✅ **Testability**: Dễ mock dependencies
-   ✅ **Reusability**: Share instances
-   ✅ **Single Responsibility**: Class chỉ lo logic riêng

---

### 7. GetIt và Injectable hoạt động thế nào?

**GetIt** = Container quản lý dependencies.

**Injectable** = Auto-generate DI registration code.

**Flow**:

```
1. Đánh dấu classes:
   @injectable, @lazySingleton

2. Run code generation:
   flutter pub run build_runner build

3. Injectable tự động generate:
   injection.config.dart

4. Init DI trong main:
   await configureDependencies();

5. Sử dụng:
   final cubit = getIt<HomeCubit>();
```

**Annotations**:

```dart
// Factory - Tạo mới mỗi lần gọi
@injectable
class HomeCubit { }

// Singleton - Chỉ 1 instance
@lazySingleton
class LocalStorage { }

// Interface binding
@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository { }
```

**Dependency Graph**:

```
getIt<HomeCubit>()
    └── GetCounterUseCase
            └── HomeRepository (interface)
                    └── HomeRepositoryImpl (auto-injected)
                            └── HomeLocalDataSource
                                    └── LocalStorage
```

GetIt tự động resolve toàn bộ dependency tree!

---

## 📦 Components

### 8. Công dụng các thành phần trong Clean Architecture?

#### **Presentation Layer**:

| Component | Công dụng                      | Ví dụ                           |
| --------- | ------------------------------ | ------------------------------- |
| **Page**  | Entry point, setup provider    | `@RoutePage()` + `BlocProvider` |
| **View**  | UI thực sự                     | `Scaffold`, `Column`, widgets   |
| **Cubit** | State management, gọi UseCases | `emit(state.copyWith(...))`     |
| **State** | Immutable state class          | `copyWith()`, `Equatable`       |

#### **Domain Layer**:

| Component                | Công dụng                  | Ví dụ                                     |
| ------------------------ | -------------------------- | ----------------------------------------- |
| **Repository Interface** | Định nghĩa contract        | `abstract class HomeRepository`           |
| **UseCase**              | 1 business action          | `GetCounterUseCase`, `SaveCounterUseCase` |
| **Entities**             | Business models (optional) | `class Order` với business logic          |

#### **Data Layer**:

| Component           | Công dụng                          | Ví dụ                                         |
| ------------------- | ---------------------------------- | --------------------------------------------- |
| **DataSource**      | Giao tiếp với data source          | `HomeLocalDataSource`, `UserRemoteDataSource` |
| **Repository Impl** | Implement interface, handle errors | `HomeRepositoryImpl`                          |
| **Models**          | JSON/DB mapping                    | `fromJson()`, `toJson()`                      |

#### **Core**:

| Component      | Công dụng                  |
| -------------- | -------------------------- |
| **DI**         | Dependency Injection setup |
| **Router**     | Navigation management      |
| **Storage**    | SharedPreferences wrapper  |
| **Theme**      | App theme                  |
| **Extensions** | Extension methods          |
| **Constants**  | App-wide constants         |
| **Error**      | Failures & Exceptions      |

---

## 🔄 Data Flow

```
1. User tap button
   ↓
2. View gọi Cubit method
   ↓
3. Cubit gọi UseCase
   ↓
4. UseCase gọi Repository Interface (Domain)
   ↓
5. DI inject Repository Implementation (Data)
   ↓
6. Repository gọi DataSource
   ↓
7. DataSource lấy data (API/DB/Storage)
   ↓
8. DataSource throw Exception nếu lỗi
   ↓
9. Repository catch Exception → Either<Failure, Data>
   ↓
10. UseCase nhận Either, có thể add logic
    ↓
11. Cubit nhận Either, fold() xử lý
    ↓
12. Cubit emit new State
    ↓
13. BlocBuilder rebuild UI
```

---

## 🎯 Quick Reference

### Quy tắc vàng:

```
✅ Presentation → Domain ← Data
✅ 1 UseCase = 1 Action
✅ Cubit chỉ gọi UseCases, không gọi Repository trực tiếp
✅ Repository Interface ở Domain, Implementation ở Data
✅ Presentation KHÔNG import từ Data
✅ Domain KHÔNG phụ thuộc ai (Pure Dart)
✅ Error handling: Either<Failure, Data>
✅ DI: Inject qua constructor
```

### Annotations:

```dart
// DI
@injectable          // Factory
@lazySingleton       // Singleton
@LazySingleton(as: Interface)  // Interface binding
@preResolve          // Async init

// Router
@RoutePage()         // Đánh dấu Page

// State
extends Equatable    // So sánh states
copyWith()           // Immutable state updates
```

---

## ➡️ Tài liệu khác

-   📖 [01-GETTING-STARTED.md](01-GETTING-STARTED.md) - Setup project
-   📖 [02-ARCHITECTURE.md](02-ARCHITECTURE.md) - Chi tiết kiến trúc
-   📖 [03-PROJECT-STRUCTURE.md](03-PROJECT-STRUCTURE.md) - Cấu trúc project
-   📖 [04-FEATURES.md](04-FEATURES.md) - Tạo feature mới
-   📖 [08-BEST-PRACTICES.md](08-BEST-PRACTICES.md) - Best practices
