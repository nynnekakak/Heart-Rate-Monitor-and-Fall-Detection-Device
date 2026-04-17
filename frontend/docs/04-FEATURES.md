# 04 - Creating Features

Hướng dẫn tạo feature mới theo Clean Architecture.

---

## 📋 Quick Checklist

-   [ ] Tạo cấu trúc thư mục feature
-   [ ] Domain Layer: Repository interface + UseCases
-   [ ] Data Layer: DataSource + Repository implementation
-   [ ] Presentation Layer: Cubit + State + Page
-   [ ] Thêm route vào `app_router.dart`
-   [ ] Đánh dấu `@injectable`, `@lazySingleton`, `@RoutePage()`
-   [ ] Run code generation
-   [ ] Test feature

---

## 🏗️ Cấu trúc Feature

```
lib/features/[feature_name]/
├── data/
│   ├── datasources/
│   │   └── [feature]_local_datasource.dart
│   └── repositories/
│       └── [feature]_repository_impl.dart
├── domain/
│   ├── repositories/
│   │   └── [feature]_repository.dart
│   └── usecases/
│       ├── [action1]_usecase.dart
│       └── [action2]_usecase.dart
└── presentation/
    ├── cubit/
    │   ├── [feature]_cubit.dart
    │   └── [feature]_state.dart
    └── pages/
        └── [feature]_page.dart
```

---

## 📝 Step-by-step Guide

### Step 1: Domain Layer

#### 1.1. Repository Interface

`domain/repositories/counter_repository.dart`:

```dart
import 'package:led_banner/core/common/exports.dart';

abstract class CounterRepository {
  Future<Either<Failure, int>> getCounter();
  Future<Either<Failure, void>> saveCounter(int value);
}
```

#### 1.2. UseCases

`domain/usecases/get_counter_usecase.dart`:

```dart
import 'package:led_banner/core/common/exports.dart';
import 'package:injectable/injectable.dart';
import '../repositories/counter_repository.dart';

@injectable
class GetCounterUseCase {
  final CounterRepository _repository;

  GetCounterUseCase(this._repository);

  Future<Either<Failure, int>> call() async {
    return await _repository.getCounter();
  }
}
```

---

### Step 2: Data Layer

#### 2.1. DataSource

`data/datasources/counter_local_datasource.dart`:

```dart
import 'package:injectable/injectable.dart';
import 'package:led_banner/core/storage/local_storage.dart';

abstract class CounterLocalDataSource {
  Future<int> getCounter();
  Future<void> saveCounter(int value);
}

@LazySingleton(as: CounterLocalDataSource)
class CounterLocalDataSourceImpl implements CounterLocalDataSource {
  final LocalStorage _storage;
  static const String _keyCounter = 'counter';

  CounterLocalDataSourceImpl(this._storage);

  @override
  Future<int> getCounter() async {
    return _storage.getInt(_keyCounter) ?? 0;
  }

  @override
  Future<void> saveCounter(int value) async {
    await _storage.setInt(_keyCounter, value);
  }
}
```

#### 2.2. Repository Implementation

`data/repositories/counter_repository_impl.dart`:

```dart
import 'package:led_banner/core/common/exports.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/counter_repository.dart';
import '../datasources/counter_local_datasource.dart';

@LazySingleton(as: CounterRepository)
class CounterRepositoryImpl implements CounterRepository {
  final CounterLocalDataSource _localDataSource;

  CounterRepositoryImpl(this._localDataSource);

  @override
  Future<Either<Failure, int>> getCounter() async {
    try {
      final counter = await _localDataSource.getCounter();
      return Right(counter);
    } catch (e) {
      AppLogger.error('Error getting counter', e);
      return const Left(CacheFailure('Failed to get counter'));
    }
  }

  @override
  Future<Either<Failure, void>> saveCounter(int value) async {
    try {
      await _localDataSource.saveCounter(value);
      return const Right(null);
    } catch (e) {
      AppLogger.error('Error saving counter', e);
      return const Left(CacheFailure('Failed to save counter'));
    }
  }
}
```

---

### Step 3: Presentation Layer

#### 3.1. State

`presentation/cubit/counter_state.dart`:

```dart
part of 'counter_cubit.dart';

class CounterState extends Equatable {
  final bool isLoading;
  final bool hasError;
  final String errorMessage;
  final int counter;

  const CounterState({
    this.isLoading = false,
    this.hasError = false,
    this.errorMessage = '',
    this.counter = 0,
  });

  CounterState copyWith({
    bool? isLoading,
    bool? hasError,
    String? errorMessage,
    int? counter,
  }) {
    return CounterState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      errorMessage: errorMessage ?? this.errorMessage,
      counter: counter ?? this.counter,
    );
  }

  @override
  List<Object?> get props => [isLoading, hasError, errorMessage, counter];
}
```

#### 3.2. Cubit

`presentation/cubit/counter_cubit.dart`:

```dart
import 'package:led_banner/core/common/exports.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_counter_usecase.dart';
import '../../domain/usecases/save_counter_usecase.dart';

part 'counter_state.dart';

@injectable
class CounterCubit extends Cubit<CounterState> {
  final GetCounterUseCase _getCounterUseCase;
  final SaveCounterUseCase _saveCounterUseCase;

  CounterCubit(
    this._getCounterUseCase,
    this._saveCounterUseCase,
  ) : super(const CounterState());

  Future<void> loadCounter() async {
    emit(state.copyWith(isLoading: true));

    final result = await _getCounterUseCase();

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        hasError: true,
        errorMessage: failure.message,
      )),
      (counter) => emit(state.copyWith(
        isLoading: false,
        counter: counter,
      )),
    );
  }

  Future<void> increment() async {
    final newCounter = state.counter + 1;
    emit(state.copyWith(counter: newCounter));

    final result = await _saveCounterUseCase(newCounter);
    result.fold(
      (failure) => AppLogger.error('Failed to save', failure.message),
      (_) => AppLogger.info('Counter saved: $newCounter'),
    );
  }
}
```

#### 3.3. Page

`presentation/pages/counter_page.dart`:

```dart
import 'package:led_banner/core/common/exports.dart';
import 'package:led_banner/shared/widgets/skeleton_loader.dart';
import '../cubit/counter_cubit.dart';

@RoutePage()
class CounterPage extends StatelessWidget {
  const CounterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<CounterCubit>()..loadCounter(),
      child: const CounterView(),
    );
  }
}

class CounterView extends StatelessWidget {
  const CounterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: BlocBuilder<CounterCubit, CounterState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Center(
              child: SkeletonLoader(width: 100.w, height: 100.h),
            );
          }

          if (state.hasError) {
            return Center(child: Text(state.errorMessage));
          }

          return Center(
            child: Text(
              '${state.counter}',
              style: TextStyle(fontSize: 48.sp),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<CounterCubit>().increment(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

### Step 4: Add Route

Edit `lib/core/router/app_router.dart`:

```dart
@override
List<AutoRoute> get routes => [
  AutoRoute(page: HomeRoute.page, initial: true, path: '/'),
  AutoRoute(page: CounterRoute.page, path: '/counter'),  // ← Add this
];
```

---

### Step 5: Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

---

### Step 6: Navigate

```dart
// Push
context.router.push(const CounterRoute());

// Replace
context.router.replace(const CounterRoute());
```

---

## 💡 Tips

1. **Domain first**: Luôn bắt đầu từ Domain layer
2. **One UseCase = One action**: Không làm UseCase quá lớn
3. **DataSource chỉ lấy data**: Không có business logic
4. **Repository handle errors**: Convert exceptions → Failures
5. **Cubit emit states**: UI chỉ rebuild theo state
6. **Tách UI thành widgets nhỏ**: \_LoadingView, \_ErrorView, \_ContentView

---

## ➡️ Tham khảo

Xem **Home feature** trong `lib/features/home/` để có ví dụ đầy đủ.

---

## ➡️ Tiếp theo

-   📖 [05-ASSETS-COLORS.md](05-ASSETS-COLORS.md) - Thêm assets
-   📖 [06-CODE-GENERATION.md](06-CODE-GENERATION.md) - Code generation
-   📖 [08-BEST-PRACTICES.md](08-BEST-PRACTICES.md) - Best practices
