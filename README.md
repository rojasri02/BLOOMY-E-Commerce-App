# BLOOMY – Flutter E-Commerce Shopping App

\<p align="center">   \<img src="[https://img.shields.io/badge/Flutter-3.50.2-blue?logo=flutter](https://img.shields.io/badge/Flutter-3.50.2-blue?logo=flutter)" />   \<img src="[https://img.shields.io/badge/Language-Dart-blue?logo=dart](https://img.shields.io/badge/Language-Dart-blue?logo=dart)" />   \<img src="[https://img.shields.io/badge/Platform-Android-green?logo=android](https://img.shields.io/badge/Platform-Android-green?logo=android)" />   \<img src="[https://img.shields.io/badge/API-DummyJSON-orange](https://img.shields.io/badge/API-DummyJSON-orange)" />   \<img src="[https://img.shields.io/badge/Status-Developed-success](https://img.shields.io/badge/Status-Developed-success)" /> \</p>

## 📌 Project Overview

**BLOOMY** is a Flutter-based e-commerce shopping application designed to provide users with a simple and convenient mobile shopping experience.

The application features a cute and aesthetic pastel-inspired interface with product browsing, category-based navigation, product details, search, wishlist, shopping cart, and checkout functionality.

BLOOMY integrates the DummyJSON REST API to retrieve product information and uses local product data as a fallback. It also provides local data persistence for cart items, wishlist products, and orders.

The application was developed using Flutter and Dart to gain practical experience in mobile application development, REST API integration, state management, local storage, and responsive UI design.

## ✨ Key Features

- **Splash Screen:** Introduces the BLOOMY shopping application.
- **Home Screen:** Displays shopping categories, featured products, and product collections.
- **Product Categories:** Browse products across eight shopping categories.
- **Product Listing:** View products with images, prices, ratings, and product information.
- **Product Details:** View detailed product information and available product images.
- **Search Products:** Search for products using keywords.
- **Product Filtering:** Browse and narrow down product selections.
- **Wishlist:** Add and manage favourite products.
- **Shopping Cart:** Add products, remove products, and manage quantities.
- **Checkout:** Review cart items and place Cash on Delivery (COD) orders.
- **Order Management:** Save and view locally stored orders.
- **Profile:** Access profile-related settings and application options.
- **Dark Mode:** Switch between light and dark themes.
- **Local Data Persistence:** Retain cart, wishlist, and order information using SharedPreferences.

## 🛍️ Product Categories

BLOOMY supports the following shopping categories:

| Category           | Products                                         |
| ------------------ | ------------------------------------------------ |
| Beauty & Makeup    | Beauty products, skincare, and cosmetics         |
| Fashion & Clothing | Dresses, clothing, and fashion products          |
| Electronics        | Smartphones, laptops, tablets, and accessories   |
| Bags & Accessories | Handbags, bags, and accessories                  |
| Footwear           | Shoes and footwear                               |
| Jewellery          | Jewellery and related products                   |
| Home & Living      | Furniture, home decoration, and kitchen products |
| Grocery & Food     | Grocery and food products                        |

## 🛠️ Technologies Used

| Technology / Package | Purpose                                          |
| -------------------- | ------------------------------------------------ |
| Flutter              | Cross-platform mobile application development    |
| Dart                 | Application programming language                 |
| Android Studio       | Development environment                          |
| DummyJSON REST API   | Fetching product information                     |
| http                 | Sending HTTP requests and handling API responses |
| Provider             | State management                                 |
| shared_preferences   | Local storage for cart, wishlist, and orders     |
| cached_network_image | Loading and caching network product images       |
| google_fonts         | Typography and font styling                      |
| Material Design      | UI components and application layout             |

## 🎨 UI Theme – Cute & Aesthetic

BLOOMY follows a soft, cute, and modern shopping interface with a pastel colour palette.

**Colour Palette**

| Colour           | Hex Code  |
| ---------------- | --------- |
| Primary Pink     | `#E89AB5` |
| Light Pink       | `#F6DCE8` |
| Lavender         | `#B9A5D8` |
| Cream Background | `#FFF7F5` |
| Warm Brown       | `#51452F` |

The design uses soft backgrounds, rounded UI elements, product cards, consistent typography, and simple navigation to create a comfortable shopping experience.

## ⚙️ Application Working Approach

### 1. Product Data Integration

- The application retrieves product information from the DummyJSON REST API.
- Product information is converted into application product models.
- Products are organised and displayed based on their categories.
- Local product data is also used as a fallback when API data is unavailable.

### 2. Product Browsing

- Users can explore products from the home screen.
- Users can select a category to browse related products.
- Product cards display available product images, names, prices, and ratings.
- Selecting a product opens its product details screen.

### 3. Wishlist Management

- Users can add products to their wishlist.
- Users can remove products from the wishlist.
- Wishlist information is stored locally using SharedPreferences.

### 4. Shopping Cart

- Users can add products to the cart.
- Users can increase or decrease product quantities.
- Users can remove products from the cart.
- Cart information is maintained using local storage.

### 5. Checkout and Orders

- Users can review their selected products in the cart.
- The application calculates the order total.
- Users can place an order using Cash on Delivery (COD).
- Order information is saved locally.

**Note:** Online payment gateway integration is not currently implemented.

### 6. Dark Mode

- Users can switch between light mode and dark mode.
- Theme preferences are managed through Provider.

## 🔄 Application Workflow

```text
                 Start
                   |
                   v
              Splash Screen
                   |
                   v
               Home Screen
                   |
                   v
          Browse Product Categories
                   |
                   v
             Product Listing
                   |
                   v
            Product Details
                   |
             +-----+-----+
             |           |
             v           v
          Wishlist    Add to Cart
                         |
                         v
                    Shopping Cart
                         |
                         v
                      Checkout
                         |
                         v
                    Place Order
                         |
                         v
                  Order Saved Locally
```

## 📱 Application Screens

| Screen            | Description                                           |
| ----------------- | ----------------------------------------------------- |
| Splash Screen     | Displays the BLOOMY application introduction.         |
| Home Screen       | Displays shopping categories and product collections. |
| Categories Screen | Displays the available shopping categories.           |
| Product Listing   | Displays products under the selected category.        |
| Product Details   | Shows product images and detailed information.        |
| Search Screen     | Allows users to search for products.                  |
| Wishlist Screen   | Displays favourite products.                          |
| Cart Screen       | Displays selected products and quantities.            |
| Checkout Screen   | Allows users to review and place COD orders.          |
| Orders Screen     | Displays saved order information.                     |
| Profile Screen    | Provides profile and application settings.            |
| Dark Mode         | Displays the application using the dark theme.        |

## 📸 Application Screenshots

### 1. Splash Screen
![Splash Screen](screenshots/splash.png)

### 2. Home Screen
![Home Screen](screenshots/home.png)

### 3. Categories Screen
![Categories Screen](screenshots/categories.png)

### 4. Product Details Screen
![Product Details](screenshots/product_details.png)

### 5. Search Screen
![Search Screen](screenshots/search.png)

### 6. Wishlist Screen
![Wishlist Screen](screenshots/wishlist.png)

### 7. Shopping Cart Screen
![Shopping Cart](screenshots/cart.png)

### 8. Checkout Screen
![Checkout Screen](screenshots/checkout.png)

### 9. Profile Screen
![Profile Screen](screenshots/profile.png)

### 10. Dark Mode Screen
![Dark Mode](screenshots/dark_mode.png)



## 📂 Project Structure

```text
ecommerce/
│
├── android/
│
├── assets/
│
├── lib/
│   ├── main.dart
│   │
│   ├── models/
│   │   └── product_model.dart
│   │
│   ├── providers/
│   │   └── product_provider.dart
│   │
│   ├── services/
│   │   └── product_service.dart
│   │
│   ├── data/
│   │   └── local_product_data.dart
│   │
│   ├── screens/
│   │   ├── home/
│   │   ├── product/
│   │   ├── cart/
│   │   ├── wishlist/
│   │   ├── checkout/
│   │   └── profile/
│   │
│   └── theme/
│
├── screenshots/
│   ├── splash.png
│   ├── home.png
│   ├── categories.png
│   ├── product_details.png
│   ├── search.png
│   ├── wishlist.png
│   ├── cart.png
│   ├── checkout.png
│   ├── profile.png
│   └── dark_mode.png
│
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

*Note: The folder structure above shows the main project organisation. Add or adjust individual file names to match the actual project.*

## 🚀 Installation and Setup

### Prerequisites

Install the following tools before running the application:

- Flutter SDK
- Dart SDK
- Android Studio
- Android Emulator or Android Device
- Git

### Step 1: Clone the Repository

```bash
git clone https://github.com/rojasri02/BLOOMY-E-Commerce-App.git
```

### Step 2: Navigate to the Project Directory

```bash
cd BLOOMY-E-Commerce-App
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Check Flutter Setup

```bash
flutter doctor
```

### Step 5: Run the Application

Connect an Android device or start an emulator, then execute:

```bash
flutter run
```

**Internet Connection:** An active internet connection is required to retrieve product information and network images from the DummyJSON API.

## 📖 How to Use

1. Launch the BLOOMY application.
2. Explore products and categories from the home screen.
3. Select a category to view its products.
4. Tap a product to view its details.
5. Use the wishlist option to save favourite products.
6. Add products to the shopping cart.
7. Open the cart to manage selected products and quantities.
8. Proceed to checkout.
9. Review the order details and place a Cash on Delivery order.
10. View saved orders from the application.
11. Open profile settings to explore application preferences.
12. Switch between light and dark mode when required.

## 🧪 Testing

The following application functionalities should be tested on an Android emulator or physical device:

- Application launch and navigation.
- Product API connectivity.
- Product category navigation.
- Product listing and image loading.
- Product details display.
- Product search and filtering.
- Adding and removing wishlist products.
- Adding and removing cart products.
- Cart quantity updates.
- Checkout and COD order placement.
- Local order persistence.
- Light and dark theme switching.

## 📦 Build APK

To generate a release APK, execute:

```bash
flutter build apk --release
```

**APK Output Location**

```text
build/app/outputs/flutter-apk/app-release.apk
```

The generated APK can be transferred to a compatible Android device for installation.

## 🎯 Project Objectives

- To develop an e-commerce mobile application using Flutter and Dart.
- To understand REST API integration.
- To implement product browsing and category-based navigation.
- To understand state management using Provider.
- To implement shopping cart and wishlist functionality.
- To store application data locally using SharedPreferences.
- To develop a responsive and user-friendly shopping interface.
- To gain practical experience in Android application development.

## 🔮 Future Enhancements

The following features can be considered for future versions:

- Online payment gateway integration.
- User authentication and account management.
- Cloud-based database integration.
- Real-time order tracking.
- Product reviews and ratings.
- Push notifications.
- Advanced product filtering and sorting.
- Admin dashboard and product management.

## 👩‍💻 Developed By

**Rojasri K**

B.Tech – Information Technology

GitHub: [rojasri02](https://github.com/rojasri02)

## ⭐ Support

If you find this project useful, consider giving the repository a star on GitHub!
