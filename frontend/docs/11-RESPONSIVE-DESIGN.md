# 📱 Responsive Design - iPhone & iPad

Hướng dẫn thiết kế responsive cho cả iPhone và iPad trong Flutter.

---

## ✅ **ĐÃ CÓ SẴN**

### 1. **flutter_screenutil**

Package tự động scale UI theo tỷ lệ màn hình.

```dart
// main.dart
ScreenUtilInit(
  designSize: const Size(375, 812), // iPhone X làm chuẩn
  minTextAdapt: true,
  splitScreenMode: true,
  ...
)
```

**Cách dùng:**

```dart
Container(
  width: 100.w,    // 100 logical pixels responsive
  height: 50.h,    // 50 logical pixels responsive
  padding: EdgeInsets.all(16.r), // Radius responsive
  child: Text(
    'Hello',
    style: TextStyle(fontSize: 18.sp), // Font size responsive
  ),
)
```

### 2. **MediaQuery Extensions**

```dart
// extensions.dart
context.screenWidth     // Chiều rộng màn hình
context.screenHeight    // Chiều cao màn hình
context.isSmallScreen   // < 600 (iPhone)
context.isMediumScreen  // 600-900 (iPad portrait)
context.isLargeScreen   // >= 900 (iPad landscape)
```

---

## 🚀 **MỚI THÊM: ResponsiveHelper**

File: `lib/core/utils/responsive_helper.dart`

### **Device Type Detection**

```dart
// Kiểm tra loại thiết bị
if (ResponsiveHelper.isTablet(context)) {
  // Code cho iPad
} else {
  // Code cho iPhone
}

if (ResponsiveHelper.isMobile(context)) {
  // Code cho iPhone
}
```

### **Screen Size Categories**

```dart
final screenSize = ResponsiveHelper.getScreenSize(context);

switch (screenSize) {
  case ScreenSize.small:   // iPhone SE, 8
    // ...
  case ScreenSize.medium:  // iPhone 12, 13, 14
    // ...
  case ScreenSize.large:   // iPhone Plus, Pro Max
    // ...
  case ScreenSize.tablet:  // iPad
    // ...
}
```

### **Value by Device**

```dart
// Trả về giá trị khác nhau cho iPhone vs iPad
final fontSize = ResponsiveHelper.valueByDevice(
  context: context,
  mobile: 16.0,
  tablet: 20.0,
);

final columns = ResponsiveHelper.valueByDevice(
  context: context,
  mobile: 2,
  tablet: 4,
);
```

### **Value by Screen Size**

```dart
final padding = ResponsiveHelper.valueByScreenSize(
  context: context,
  small: 12.0,    // iPhone SE
  medium: 16.0,   // iPhone 14
  large: 20.0,    // iPhone Pro Max
  tablet: 32.0,   // iPad
);
```

### **Responsive Padding**

```dart
// Padding tự động: 16 (iPhone) hoặc 24 (iPad)
Container(
  padding: ResponsiveHelper.getResponsivePadding(context),
  child: ...,
)

// Horizontal padding: 16 (iPhone) hoặc 32 (iPad)
Container(
  padding: ResponsiveHelper.getResponsiveHorizontalPadding(context),
  child: ...,
)
```

### **Grid Columns**

```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: ResponsiveHelper.getGridColumns(context), // 2 (iPhone) hoặc 3 (iPad)
  ),
  itemBuilder: ...,
)
```

### **Max Content Width**

```dart
// Giới hạn chiều rộng trên iPad cho dễ đọc
Center(
  child: Container(
    width: ResponsiveHelper.getMaxContentWidth(context),
    child: ...,
  ),
)
```

---

## 🎨 **Responsive Widgets**

### **ResponsiveBuilder**

```dart
ResponsiveBuilder(
  builder: (context, deviceType) {
    if (deviceType == DeviceType.tablet) {
      return TabletLayout();
    } else {
      return MobileLayout();
    }
  },
)
```

### **ResponsiveValue**

```dart
ResponsiveValue<int>(
  mobile: 2,
  tablet: 4,
  builder: (context, columns) {
    return GridView.count(
      crossAxisCount: columns,
      children: ...,
    );
  },
)
```

---

## 📐 **Breakpoints**

```dart
ResponsiveBreakpoints.iPhoneSE       = 320
ResponsiveBreakpoints.iPhone8        = 375
ResponsiveBreakpoints.iPhone14Pro    = 393
ResponsiveBreakpoints.iPhonePlus     = 414
ResponsiveBreakpoints.iPhone14ProMax = 430

ResponsiveBreakpoints.iPadMini       = 744
ResponsiveBreakpoints.iPadAir        = 820
ResponsiveBreakpoints.iPadPro11      = 834
ResponsiveBreakpoints.iPadPro129     = 1024

ResponsiveBreakpoints.tablet         = 600 // Ngưỡng phân chia
```

---

## 💡 **Ví dụ thực tế**

### **1. Text Size khác nhau**

```dart
Text(
  'Hello World',
  style: TextStyle(
    fontSize: ResponsiveHelper.valueByDevice(
      context: context,
      mobile: 18.sp,
      tablet: 24.sp,
    ),
  ),
)
```

### **2. Layout khác nhau**

```dart
ResponsiveBuilder(
  builder: (context, deviceType) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: deviceType == DeviceType.tablet
          ? Row(
              children: [
                // Sidebar trên iPad
                SizedBox(
                  width: 250,
                  child: NavigationRail(...),
                ),
                Expanded(child: ContentArea()),
              ],
            )
          : ContentArea(), // Full screen trên iPhone
    );
  },
)
```

### **3. Grid responsive**

```dart
GridView.builder(
  padding: ResponsiveHelper.getResponsivePadding(context),
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: ResponsiveHelper.getGridColumns(context), // 2 hoặc 3
    mainAxisSpacing: 16.w,
    crossAxisSpacing: 16.w,
  ),
  itemBuilder: (context, index) => ItemCard(),
)
```

### **4. Bottom Navigation**

```dart
BottomNavigationBar(
  selectedFontSize: ResponsiveHelper.valueByDevice(
    context: context,
    mobile: 12.sp,
    tablet: 14.sp,
  ),
  iconSize: ResponsiveHelper.valueByDevice(
    context: context,
    mobile: 24.sp,
    tablet: 28.sp,
  ),
  items: ...,
)
```

### **5. Dialog/Modal**

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Confirm'),
    content: SizedBox(
      width: ResponsiveHelper.isTablet(context)
          ? 500
          : double.infinity,
      child: const Text('Are you sure?'),
    ),
    actions: ...,
  ),
)
```

---

## 🎯 **Best Practices**

### ✅ **Nên làm:**

1. **Dùng `.w`, `.h`, `.sp` cho mọi size:**

    ```dart
    // ✅ Good
    Container(width: 100.w, height: 50.h)
    Text('Hi', style: TextStyle(fontSize: 16.sp))

    // ❌ Bad
    Container(width: 100, height: 50)
    Text('Hi', style: TextStyle(fontSize: 16))
    ```

2. **Kiểm tra device type cho layout phức tạp:**

    ```dart
    if (ResponsiveHelper.isTablet(context)) {
      return TwoColumnLayout();
    } else {
      return SingleColumnLayout();
    }
    ```

3. **Dùng responsive padding:**

    ```dart
    Container(
      padding: ResponsiveHelper.getResponsivePadding(context),
      child: ...,
    )
    ```

4. **Giới hạn content width trên iPad:**
    ```dart
    Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ResponsiveHelper.getMaxContentWidth(context),
        ),
        child: ...,
      ),
    )
    ```

### ❌ **Không nên:**

1. **Hard-code size:**

    ```dart
    // ❌ Bad
    Container(width: 100, height: 50)

    // ✅ Good
    Container(width: 100.w, height: 50.h)
    ```

2. **Không check device type cho UI phức tạp:**

    ```dart
    // ❌ Bad - Same UI cho iPhone và iPad
    return Scaffold(body: ContentList());

    // ✅ Good - Khác biệt cho iPad
    return ResponsiveBuilder(
      builder: (context, type) {
        if (type == DeviceType.tablet) {
          return Scaffold(
            body: Row([Sidebar(), ContentList()]),
          );
        }
        return Scaffold(body: ContentList());
      },
    );
    ```

3. **Quên test trên nhiều device size:**
    - Test trên iPhone SE, 14, Pro Max
    - Test trên iPad Mini, Air, Pro

---

## 🧪 **Testing Responsive**

### **Trong code:**

```dart
// Test với nhiều size
void main() {
  testWidgets('Widget responsive test', (tester) async {
    // iPhone SE
    tester.binding.window.physicalSizeTestValue = Size(320, 568);

    // iPhone 14
    tester.binding.window.physicalSizeTestValue = Size(393, 852);

    // iPad Pro
    tester.binding.window.physicalSizeTestValue = Size(834, 1194);
  });
}
```

### **Trong simulator:**

-   Run app trên nhiều simulator khác nhau
-   iOS Simulator → Window → Physical Size

---

## 📝 **Checklist khi làm UI mới**

-   [ ] Dùng `.w`, `.h`, `.sp` cho tất cả size
-   [ ] Check layout trên iPhone SE, 14, Pro Max
-   [ ] Check layout trên iPad (portrait & landscape)
-   [ ] Dùng `ResponsiveHelper` cho padding/spacing
-   [ ] Test font size có đọc được không
-   [ ] Test grid columns có hợp lý không
-   [ ] Giới hạn content width trên iPad nếu cần

---

## 🎉 **Tóm tắt**

| Tính năng         | iPhone         | iPad                |
| ----------------- | -------------- | ------------------- |
| ScreenUtil        | ✅ `.w .h .sp` | ✅ `.w .h .sp`     |
| Padding           | 16             | 24-32               |
| Grid columns      | 2              | 3-4                 |
| Font size         | Normal         | Lớn hơn 20-30%      |
| Layout            | Single column  | Two columns/Sidebar |
| Max content width | Full width     | 70% width           |

**Import:**

```dart
import 'package:led_banner/core/common/exports.dart';
// Đã có sẵn ResponsiveHelper!
```
