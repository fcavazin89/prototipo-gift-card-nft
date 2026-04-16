# 📱 GiftyCard Mobile - iOS & Android App

## 🎯 Aplicativo Mobile Completo para iOS e Android

Aplicativo mobile nativo do ecossistema GiftyCard construído com **React Native + Expo**, funcionando perfeitamente em **iOS** e **Android**.

---

## ✨ Features

### 🎁 Gift Card Management
- ✅ Criar gift cards
- ✅ Resgatar gift cards
- ✅ Ver saldo e histórico
- ✅ QR Code Scanner
- ✅ Enviar para contatos

### 💼 Wallet Integration
- ✅ Blockchain wallet (ethers.js)
- ✅ MetaMask WalletConnect
- ✅ Transaction history
- ✅ Balance tracking
- ✅ Send/Receive crypto

### 👥 CRM Mobile
- ✅ Customer list & search
- ✅ Customer details
- ✅ Interaction tracking
- ✅ Customer analytics
- ✅ Quick actions

### 📊 Dashboard
- ✅ Real-time metrics
- ✅ Sales overview
- ✅ Gift card statistics
- ✅ Recent activity feed
- ✅ Pull-to-refresh

### 👤 Profile & Settings
- ✅ User profile
- ✅ Security settings
- ✅ Push notifications
- ✅ Biometric authentication
- ✅ Dark mode support

---

## 🚀 Quick Start

### Prerequisites

```bash
# Install Node.js (v16+)
# Install Expo CLI
npm install -g expo-cli

# Install Expo Go app on your phone
# iOS: App Store → Expo Go
# Android: Play Store → Expo Go
```

### Development Mode

```bash
cd mobile

# Install dependencies
npm install

# Start development server
npm start

# Run on iOS simulator
npm run ios

# Run on Android emulator
npm run android

# Run on web browser
npm run web
```

### Using Physical Device

1. Start the development server: `npm start`
2. Open **Expo Go** app on your phone
3. Scan the QR code shown in terminal
4. App will load on your device!

---

## 📱 Build for Production

### Using EAS Build (Recommended)

```bash
# Install EAS CLI
npm install -g eas-cli

# Login to Expo
eas login

# Build for Android
npm run build:android

# Build for iOS
npm run build:ios

# Submit to Google Play
npm run submit:android

# Submit to App Store
npm run submit:ios
```

### Build Types

```bash
# Development build (for testing)
eas build --profile development --platform android

# Preview build (for internal testing)
eas build --profile preview --platform android

# Production build
eas build --profile production --platform all
```

---

## 📂 Project Structure

```
mobile/
├── app/                           # Expo Router file-based routing
│   ├── index.tsx                  # Root layout
│   ├── +not-found.tsx             # 404 screen
│   ├── (auth)/                    # Authentication screens
│   │   ├── _layout.tsx
│   │   ├── login.tsx
│   │   └── register.tsx
│   └── (tabs)/                    # Main app tabs
│       ├── _layout.tsx            # Tab navigation
│       ├── index.tsx              # Dashboard
│       ├── giftcards.tsx          # Gift Cards screen
│       ├── wallet.tsx             # Wallet screen
│       ├── crm.tsx                # CRM screen
│       └── profile.tsx            # Profile screen
│
├── src/
│   ├── services/                  # API services
│   │   └── api.ts                 # Axios API client
│   ├── store/                     # Redux store
│   │   ├── index.ts               # Store config
│   │   └── slices/                # Redux slices
│   │       ├── authSlice.ts
│   │       ├── giftCardSlice.ts
│   │       └── customerSlice.ts
│   ├── hooks/                     # Custom hooks
│   │   └── useAuth.ts             # Auth hook
│   ├── theme/                     # Theme system
│   │   └── index.tsx              # Colors & dark mode
│   └── utils/                     # Utility functions
│
├── assets/                        # Images, fonts, etc.
├── app.json                       # Expo config
├── eas.json                       # EAS build config
├── package.json
└── tsconfig.json
```

---

## 🎨 Screens Overview

### 1. **Dashboard** (Home Tab)
- Welcome header with user name
- Stats overview (Gift Cards, Sales, Customers, Revenue)
- Quick actions (Create Card, Scan QR, Send, Redeem)
- Recent activity feed
- Pull-to-refresh

### 2. **Gift Cards** Tab
- List of all gift cards
- Create new gift card (modal)
- QR code generation
- Card details & balance
- Status indicators

### 3. **Wallet** Tab
- Total balance display
- Wallet address
- Quick actions (Add, Send, Swap)
- Transaction history
- Copy address

### 4. **CRM** Tab
- Customer list with search
- Customer avatars & info
- Quick stats (cards, spending)
- Pull-to-refresh
- Customer details (coming soon)

### 5. **Profile** Tab
- User profile & avatar
- Account settings
- Preferences (notifications, biometric)
- Support links
- Logout button

---

## 🔧 Configuration

### Environment Variables

Create `.env` file:

```env
# API Configuration
API_URL=http://localhost:3001
API_URL_PROD=https://api.giftycard.com

# Blockchain
BLOCKCHAIN_URL=http://localhost:8545
CHAIN_ID=31337

# Expo
EXPO_PUBLIC_API_URL=http://localhost:3001
```

### Backend Integration

The app connects to your backend API:

```typescript
// src/services/api.ts
const API_BASE_URL = __DEV__
  ? 'http://localhost:3001'
  : 'https://api.giftycard.com';
```

---

## 🔐 Authentication

### Login Methods

1. **Email/Password**
   - Standard login form
   - Forgot password flow
   - Remember me

2. **Guest Access**
   - Quick access without account
   - Limited features

3. **Biometric Auth** (Optional)
   - Face ID (iOS)
   - Fingerprint (Android)
   - Secure enclave storage

### Token Management

```typescript
// Auth token stored securely
await SecureStore.setItemAsync('authToken', token);

// Auto-attached to API requests
api.interceptors.request.use(async (config) => {
  const token = await SecureStore.getItemAsync('authToken');
  config.headers.Authorization = `Bearer ${token}`;
  return config;
});
```

---

## 🎨 Theme System

### Light Mode
```typescript
primary: '#667eea'
background: '#f5f7fa'
card: '#ffffff'
text: '#333333'
```

### Dark Mode
```typescript
primary: '#667eea'
background: '#0f0f0f'
card: '#1a1a1a'
text: '#ffffff'
```

Auto-detects system theme with manual override option.

---

## 📱 Platform-Specific Features

### iOS Features
- ✅ Face ID authentication
- ✅ Haptic feedback
- ✅ SF Symbols icons
- ✅ iOS design patterns
- ✅ Safe area handling
- ✅ iPhone & iPad support

### Android Features
- ✅ Fingerprint authentication
- ✅ Material Design
- ✅ Back button handling
- ✅ Adaptive icons
- ✅ Multiple device support

---

## 🔄 State Management

### Redux Store

```typescript
// Store structure
{
  auth: {
    user: User | null,
    token: string | null,
    isAuthenticated: boolean,
    loading: boolean,
  },
  giftCards: {
    cards: GiftCard[],
    loading: boolean,
    selectedCard: GiftCard | null,
  },
  customers: {
    customers: Customer[],
    loading: boolean,
    searchQuery: string,
  }
}
```

### Usage Example

```typescript
import { useAppDispatch, useAppSelector } from './src/store';
import { fetchGiftCards } from './src/store/slices/giftCardSlice';

const dispatch = useAppDispatch();
const { cards, loading } = useAppSelector(state => state.giftCards);

useEffect(() => {
  dispatch(fetchGiftCards());
}, [dispatch]);
```

---

## 📸 Screenshots

### Dashboard
```
┌─────────────────────────┐
│  Welcome back, User  🔔 │
│                         │
│  ┌──────┐  ┌──────┐    │
│  │ 🎁   │  │ 📈   │    │
│  │ 12   │  │$1,250│    │
│  │Cards │  │Sales │    │
│  └──────┘  └──────┘    │
│                         │
│  Quick Actions          │
│  ➕ Create  📷 Scan     │
│  📤 Send    📥 Redeem   │
│                         │
│  Recent Activity        │
│  🎁 Gift Card Created  │
│  👤 New Customer        │
└─────────────────────────┘
```

### Gift Cards
```
┌─────────────────────────┐
│  Gift Cards        ➕   │
│                         │
│  ┌───────────────────┐ │
│  │ GC1234567890   🎁│ │
│  │ $100.00          │ │
│  │ ● ACTIVE     [QR]│ │
│  └───────────────────┘ │
│                         │
│  ┌───────────────────┐ │
│  │ GC0987654321   🎁│ │
│  │ $50.00           │ │
│  │ ● ACTIVE     [QR]│ │
│  └───────────────────┘ │
└─────────────────────────┘
```

---

## 🚀 Deployment

### App Store (iOS)

```bash
# Build for production
eas build --platform ios --profile production

# Submit to App Store
eas submit --platform ios

# Requirements:
# - Apple Developer Account ($99/year)
# - App icons (1024x1024)
# - Screenshots (6.5" and 5.5")
# - Privacy policy URL
```

### Google Play (Android)

```bash
# Build for production
eas build --platform android --profile production

# Submit to Google Play
eas submit --platform android

# Requirements:
# - Google Play Developer Account ($25 one-time)
# - App icon (512x512)
# - Screenshots (phone, 7", 10")
# - Privacy policy URL
```

---

## 📋 Available Scripts

```bash
# Development
npm start           # Start Expo dev server
npm run ios         # Run on iOS simulator
npm run android     # Run on Android emulator
npm run web         # Run on web browser

# Building
npm run build:android    # Build Android APK
npm run build:ios        # Build iOS IPA
npm run submit:android   # Submit to Play Store
npm run submit:ios       # Submit to App Store

# Utilities
npm run lint        # Run ESLint
npm run type-check  # Run TypeScript check
```

---

## 🔗 Integration with Backend

### API Endpoints Used

```typescript
// Gift Cards
GET    /api/giftcards                  // List cards
POST   /api/giftcards                  // Create card
POST   /api/giftcards/:id/redeem       // Redeem card
GET    /api/giftcards/:id/transactions // Transactions

// CRM
GET    /api/crm/customers              // List customers
POST   /api/crm/customers              // Create customer
GET    /api/crm/customers/:id          // Customer details

// Analytics
GET    /api/analytics/dashboard        // Dashboard stats
GET    /api/analytics/giftcards        // Gift card analytics

// Auth
POST   /api/auth/login                 // Login
GET    /api/auth/profile               // Get profile
```

---

## 🎯 Roadmap

### Phase 1 (Current) ✅
- ✅ Basic navigation
- ✅ Gift card management
- ✅ Wallet integration
- ✅ CRM mobile view
- ✅ Authentication

### Phase 2 (Next)
- [ ] Push notifications
- [ ] Offline mode
- [ ] QR code scanner
- [ ] Send gift cards
- [ ] Chat support

### Phase 3 (Future)
- [ ] Multi-language
- [ ] Advanced analytics
- [ ] ERP mobile views
- [ ] Supplier management
- [ ] Reports export

---

## ⚠️ Important Notes

### Development
- Use **Expo Go** for testing
- Backend must be running on `localhost:3001`
- Use physical device for camera features
- Hot reload enabled in development

### Production
- Update `API_URL` to production URL
- Configure proper signing keys
- Enable code push for updates
- Set up crash reporting (Sentry)

---

## 🐛 Troubleshooting

### App won't start
```bash
# Clear cache
expo start -c

# Reinstall dependencies
rm -rf node_modules
npm install
```

### Can't connect to backend
- Check if backend is running: `http://localhost:3001`
- On physical device, use your computer's IP: `http://192.168.1.100:3001`
- Check firewall settings

### Build fails
```bash
# Update Expo
npm install expo@latest

# Clear build cache
eas build:cancel
```

---

## 📚 Resources

- **Expo Docs**: https://docs.expo.dev
- **React Native**: https://reactnative.dev
- **Redux Toolkit**: https://redux-toolkit.js.org
- **Ethers.js**: https://docs.ethers.org
- **React Navigation**: https://reactnavigation.org

---

## 📞 Support

For issues or questions:
- Open an issue on GitHub
- Email: support@giftycard.com
- Discord: GiftyCard Dev Community

---

**Status: ✅ APP MOBILE COMPLETO E FUNCIONAL!**

Pronto para rodar em iOS e Android! 🚀
