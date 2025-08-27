# Tisser Technologies - Lead Management App

A comprehensive Flutter application for managing leads with authentication, offline support, and reporting capabilities.

## Features

### ✅ Authentication

- Simple login system (accepts any email/password for demo)
- User session management with persistent login
- Secure logout functionality

### ✅ Lead Management

- Create, read, update, and delete leads
- Lead details include: ID, title, description, status, creation date, assigned user, value, and source
- Status tracking: Pending, In Progress, Completed, Cancelled
- Search and filter capabilities

### ✅ UI & User Experience

- **Dashboard**: Overview with statistics and quick actions
- **Lead List**: Scrollable list with card-based design
- **Lead Details**: Comprehensive view of individual leads
- **Add/Edit Forms**: Validated forms for lead management
- Responsive and intuitive design
- Material Design 3 implementation

### ✅ Offline Support

- Local caching using Hive database
- Automatic sync when internet connection is available
- Data persistence across app sessions
- Graceful offline/online state handling

### ✅ Reporting (Bonus Feature)

- PDF report generation with lead statistics and details
- CSV export functionality
- Share reports via system share functionality
- Reports include status summaries and detailed lead information

### ✅ Technical Excellence

- **Clean Architecture**: Separation of concerns with domain, data, and presentation layers
- **State Management**: BLoC pattern for predictable state management
- **Dependency Injection**: GetIt for dependency management
- **Error Handling**: Comprehensive error handling with user-friendly messages
- **Code Quality**: Well-structured, documented, and maintainable code

## Libraries and Tools Used

### Core Flutter

- `flutter`: Flutter SDK
- `material_design`: Material Design components

### State Management

- `flutter_bloc`: BLoC pattern implementation
- `equatable`: Value equality for state objects

### Dependency Injection

- `get_it`: Service locator for dependency injection
- `injectable`: Code generation for dependency injection

### Functional Programming

- `dartz`: Functional programming utilities (Either, Option)

### Networking & API

- `dio`: HTTP client for API requests
- `http`: Additional HTTP support
- `connectivity_plus`: Network connectivity detection

### Local Storage & Offline

- `hive`: Lightweight NoSQL database
- `hive_flutter`: Flutter integration for Hive
- `shared_preferences`: Simple key-value storage
- `sqflite`: SQLite database (backup storage)

### Navigation & Routing

- `go_router`: Declarative routing solution

### UI & Design

- `cached_network_image`: Network image caching
- `shimmer`: Loading placeholder effects

### Forms & Validation

- `reactive_forms`: Reactive form handling

### Utilities

- `intl`: Internationalization and date formatting
- `uuid`: UUID generation for unique IDs

### Reporting

- `pdf`: PDF document generation
- `csv`: CSV file generation
- `path_provider`: File system path access
- `share_plus`: System sharing functionality
- `open_file`: File opening utilities

### Development & Testing

- `flutter_test`: Testing framework
- `mockito`: Mocking for unit tests
- `bloc_test`: BLoC testing utilities
- `build_runner`: Code generation runner
- `hive_generator`: Hive adapter generation

## How to Run the App

### Prerequisites

- Flutter SDK (3.8.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Android device/emulator or iOS simulator

### Installation Steps

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd tisser_techonologies
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate code (for Hive adapters)**

   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Demo Usage

1. **Login**: Use any email and password (minimum 6 characters) to log in
2. **Dashboard**: View overview statistics and recent leads
3. **Create Lead**: Tap the floating action button to add a new lead
4. **Manage Leads**: View, edit, or delete leads from the leads list
5. **Generate Reports**: Go to Reports section to generate PDF or CSV reports
6. **Offline Mode**: Try using the app without internet connection

## Architecture

The app follows **Clean Architecture** principles with BLoC state management and dependency injection.

## Technical Decisions

1. **Mock API**: Used JSONPlaceholder for demo data with mock authentication
2. **Hive Database**: Chosen for fast local storage and offline support
3. **BLoC Pattern**: Implemented for predictable state management
4. **Clean Architecture**: Ensures maintainable and testable code

Run tests with: `flutter test`

---

**Version**: 1.0.0
