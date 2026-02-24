# eLibrary Hub

A comprehensive Flutter-based library management application with an integrated Smart Wallet + Fine + Reminder System.

## Features

### 📚 Library Management
- Browse and search books by category
- Book borrowing with automatic due date tracking
- Reservation system for unavailable books
- Real-time book availability status

### 💰 Smart Wallet System
- **Security Deposit**: Rs. 50 required for each book borrowing
- **Automatic Fine Calculation**: Rs. 10 per day for overdue books
- **Wallet Balance Management**: Top-up funds and track spending (max Rs. 1000 per transaction)
- **Transaction History**: Complete record of all wallet activities
- **Fine Payment**: Pay outstanding fines directly from wallet

### 🔔 Smart Reminders
- **Due Date Alerts**: Notifications for approaching due dates
- **Overdue Warnings**: Clear messages for books past due date
- **Fine Accumulation**: Real-time fine calculation and display

### 💾 Local Storage
- **Frontend-Only**: No backend required - all data stored locally
- **Persistent Data**: Wallet balance, transactions, and borrowing history saved locally
- **Offline Functionality**: Works without internet connection

## Getting Started

### Prerequisites
- Flutter SDK (3.10.8 or higher)
- Dart SDK (included with Flutter)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd elib
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

## Architecture

### Services
- **WalletService**: Manages wallet balance, fines, and transactions using SharedPreferences
- **LibraryService**: Handles book operations and integrates with WalletService

### Models
- **Book**: Book information and availability
- **Borrowing**: Borrowing records with due dates and status
- **WalletTransaction**: Transaction history with types and amounts
- **Reservation**: Book reservation management

### Screens
- **HomeScreen**: Main navigation and overview
- **CatalogScreen**: Book browsing and search
- **BookDetailScreen**: Individual book information
- **WalletScreen**: Wallet balance, transactions, and fine management
- **MyBorrowingsScreen**: Active borrowings with return functionality
- **MyReservationsScreen**: Reservation management

## Wallet System Details

### Security Deposit
- Amount: Rs. 50 per book
- Deducted when borrowing a book
- Refunded when book is returned on time
- Partial refund if book is returned late (after fine deduction)

### Fine Calculation
- Rate: Rs. 10 per day overdue
- Calculated automatically based on due date
- Accumulated fines can be paid from wallet balance

### Top-up Limits
- Maximum amount per transaction: Rs. 1000
- Minimum amount: Rs. 1
- No daily or monthly limits on number of transactions

### Transaction Types
- `wallet_topup`: Adding funds to wallet
- `deposit_deducted`: Security deposit for borrowing
- `deposit_refunded`: Deposit refund on return
- `fine_deducted`: Fine charged for overdue books
- `fine_paid`: Fine payment from wallet

## Data Storage

All data is stored locally using SharedPreferences:
- Wallet balances and fine amounts
- Transaction history (last 100 transactions)
- Borrowing records
- User preferences

No external database or backend service is required.

## Development

### Running Tests
```bash
flutter test
```

### Building for Production
```bash
flutter build apk  # For Android
flutter build ios  # For iOS
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
