# DapurLink KUO - Student Kitchen Booking System

A modern Flutter application for booking kitchen facilities at Dapur Siswa Madani KUO (university).

## 🎯 Features

### ✅ Completed Features

#### 1. **Authentication System**
- Email/password registration with full name
- Email/password login
- Automatic profile creation
- Session management with persistent login

#### 2. **Booking Management**
- Create new bookings with date/time selection
- View personal booking history
- Cancel bookings (changes status to 'cancelled')
- View all bookings with filters by status
- Booking statuses: Pending, Confirmed, Cancelled

#### 3. **User Interface**
- Modern, organized, and beautiful design
- Bottom navigation with 4 main sections:
  - **Home**: Dashboard with facility information
  - **Buat Tempahan**: Create new bookings
  - **Tempahan Saya**: View your bookings
  - **Profil**: User profile and settings
- Responsive layout for mobile and web
- Gradient headers and modern card designs

#### 4. **Design & Styling**
- Poppins font throughout the app
- Consistent blue color scheme (professional)
- Rounded corners and modern spacing
- Status indicators with color coding:
  - 🟢 Green: Confirmed
  - 🟠 Orange: Pending
  - 🔴 Red: Cancelled

## 📋 Setup Instructions

### Prerequisites
- Flutter SDK (^3.11.4)
- Dart SDK
- Supabase project setup

### 1. Database Setup

Execute the SQL commands from `SQL_SETUP.sql` in your Supabase SQL Editor:

```sql
-- Copy all SQL from SQL_SETUP.sql and run in Supabase
```

This will create:
- `bookings` table with all required fields
- Indexes for performance optimization
- Row Level Security (RLS) policies
- Foreign key relationship with auth users

### 2. Flutter Setup

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run -d chrome        # Web
flutter run -d ios          # iOS
flutter run -d android      # Android
```

### 3. Supabase Configuration

The app uses `lib/config/supabase_config.dart` for Supabase connection. Ensure your Supabase URL and anon key are set correctly.

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── config/
│   └── supabase_config.dart    # Supabase initialization
├── core/
│   └── theme/
│       └── app_theme.dart      # Global theme configuration
├── models/
│   ├── user_model.dart         # User data model
│   └── booking_model.dart      # Booking data model
├── controllers/
│   ├── auth_controller.dart    # Authentication logic
│   └── booking_controller.dart # Booking CRUD operations
├── services/
│   └── supabase_service.dart   # Supabase database operations
├── views/
│   ├── login_page.dart         # Login screen
│   ├── register_page.dart      # Registration screen
│   ├── home_page.dart          # Main navigation hub
│   ├── bookings_page.dart      # Create booking form
│   ├── my_bookings_page.dart   # View user's bookings
│   └── profile_page.dart       # User profile
└── widgets/
    ├── primary_button.dart     # Reusable button
    ├── booking_card.dart       # Booking display card
    ├── app_header.dart         # Section header
    └── info_card.dart          # Information display
```

## 🏗️ Architecture

### MVC (Model-View-Controller)

- **Models**: Data structures (User, Booking)
- **Views**: UI screens and pages
- **Controllers**: Business logic using ChangeNotifier
- **Services**: Supabase API layer
- **Widgets**: Reusable UI components

### State Management

- **ChangeNotifier**: Built-in Flutter state management
- **Provider Pattern**: Controllers notify listeners of state changes
- **ListenableBuilder**: UI updates when state changes

## 🔐 Security

- Row Level Security (RLS) enabled on all tables
- Users can only access their own bookings
- Email verification required for registration
- Secure password handling via Supabase Auth

## 📱 Booking Flow

1. **User Registration**
   - Enter name, email, password
   - Email verification sent
   - Profile created in database

2. **Create Booking**
   - Select booking date (today onwards)
   - Choose time slot (6 slots: 08:00-20:00)
   - Enter number of people
   - Optional notes
   - Status: 'pending' (awaiting admin approval)

3. **View Bookings**
   - See all your bookings in chronological order
   - View booking details (ID, date, time, people count)
   - View status with color indicator
   - Cancel booking if not confirmed

4. **Admin Approval** (To be implemented)
   - Admin can view all bookings
   - Change status from pending to confirmed
   - Send notifications to users

## 🎨 UI Components

### Booking Card
Displays booking information with:
- Booking ID and date
- Time slot and number of people
- Status badge with color coding
- Optional notes
- View/Cancel action buttons

### Time Slot Picker
- 6 pre-defined time slots
- Chip-based selection
- Visual feedback for selected slot

### Date Picker
- Calendar selection
- Minimum: Today
- Maximum: 90 days ahead

## 🔄 API Endpoints

All operations use Supabase REST API via `supabase_flutter` package:

```
GET    /bookings?user_email=eq.{email}     # Get user bookings
GET    /bookings                            # Get all bookings (admin)
POST   /bookings                            # Create booking
PATCH  /bookings?id=eq.{id}                 # Update booking
DELETE /bookings?id=eq.{id}                 # Delete booking
```

## 🚀 Future Enhancements

1. **Admin Dashboard**
   - View all bookings
   - Approve/reject pending bookings
   - Send notifications

2. **Notifications**
   - Email notifications for status changes
   - Push notifications (Firebase Cloud Messaging)

3. **Payment Integration**
   - Booking fees
   - Online payment processing

4. **Analytics**
   - Booking statistics
   - Peak hour analysis
   - Usage reports

5. **Additional Features**
   - Recurring bookings
   - Booking cancellation policy
   - Facility rating system
   - User reviews

## 🐛 Known Issues

- BuildContext usage warnings in async operations (non-critical)
- Email confirmation rate limiting (Supabase security feature)

## 📝 Error Handling

- Try-catch blocks for all async operations
- User-friendly error messages
- Debug logging with ✓/✗ indicators
- Proper state cleanup on errors

## 📚 Dependencies

- **flutter**: ^3.11.4
- **supabase_flutter**: ^2.14.2
- **google_fonts**: ^8.1.0

## 👤 Author

DapurLink Development Team

## 📄 License

This project is private and intended for Dapur Siswa Madani KUO.

## 🤝 Contributing

For feature requests or bug reports, please contact the development team.

---

**Last Updated**: 2026

**Status**: ✅ Core Features Complete - Ready for Testing
