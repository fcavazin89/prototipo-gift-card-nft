# 🚀 Guia Rápido - GiftyCard Mobile App

## ✅ O QUE FOI CRIADO

### 📱 **Aplicativo Mobile Completo para iOS e Android**

**Tecnologia:** React Native + Expo  
**Plataformas:** iOS & Android  
**Navegação:** Expo Router (file-based)  
**State Management:** Redux Toolkit  
**Blockchain:** ethers.js  

---

## 🎯 FEATURES IMPLEMENTADAS

### ✅ **5 Telas Principais**

1. **📊 Dashboard** (Home)
   - Welcome header
   - Stats cards (Gift Cards, Sales, Customers, Revenue)
   - Quick actions (Create, Scan, Send, Redeem)
   - Recent activity feed
   - Pull-to-refresh

2. **🎁 Gift Cards**
   - Lista de todos os gift cards
   - Criar novo gift card (modal)
   - QR Code para cada card
   - Status indicators
   - Balance display

3. **💰 Wallet**
   - Total balance
   - Wallet address
   - Transaction history
   - Quick actions (Add, Send, Swap)
   - Copy address

4. **👥 CRM**
   - Customer list
   - Search functionality
   - Customer avatars
   - Quick stats
   - Customer details

5. **👤 Profile**
   - User profile
   - Settings
   - Notifications toggle
   - Biometric auth
   - Logout

### ✅ **Authentication System**
- Login com email/senha
- Guest access
- Forgot password
- Token management
- Secure storage

### ✅ **Backend Integration**
- API client com axios
- Auto token attachment
- Error handling
- Request interceptors
- Offline support ready

---

## 🚀 COMO RODAR AGORA

### Passo 1: Instalar Dependências

```bash
cd mobile
npm install
```

### Passo 2: Iniciar o App

```bash
# Opção 1: Development mode
npm start

# Depois escolha:
# - i para iOS simulator
# - a para Android emulator
# - Scan QR code com Expo Go no celular
```

### Passo 3: Testar no Celular

1. Instale **Expo Go** no seu celular:
   - **iOS**: App Store → "Expo Go"
   - **Android**: Play Store → "Expo Go"

2. No terminal, escaneie o QR code

3. **App abre automaticamente!**

---

## 📱 BUILD PARA PRODUÇÃO

### Android (APK)

```bash
# Install EAS CLI
npm install -g eas-cli

# Login
eas login

# Build
npm run build:android

# OU
eas build --platform android --profile production
```

### iOS (IPA)

```bash
# Build
npm run build:ios

# OU
eas build --platform ios --profile production

# Submit to App Store
eas submit --platform ios
```

---

## 📂 ESTRUTURA DO APP

```
mobile/
├── app/                     # Rotas (Expo Router)
│   ├── index.tsx            # Root
│   ├── (auth)/              # Login, Register
│   └── (tabs)/              # Dashboard, GiftCards, Wallet, CRM, Profile
│
├── src/
│   ├── services/api.ts      # Backend API client
│   ├── store/               # Redux store
│   │   ├── slices/          # Redux slices
│   │   └── index.ts
│   ├── hooks/useAuth.ts     # Auth hook
│   └── theme/               # Colors & dark mode
│
├── app.json                 # Expo config
├── eas.json                 # Build config
└── package.json
```

---

## 🎨 TELAS DO APP

### Dashboard
```
┌─────────────────────────┐
│  Welcome back, User  🔔 │
│                         │
│  ┌──────┐  ┌──────┐    │
│  │ 🎁12 │  │📈$1K│    │
│  └──────┘  └──────┘    │
│  ┌──────┐  ┌──────┐    │
│  │👥 150│  │💰$5K│    │
│  └──────┘  └──────┘    │
│                         │
│  Quick Actions          │
│  ➕ 📷 📤 📥           │
│                         │
│  Recent Activity        │
│  🎁 Card Created        │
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
└─────────────────────────┘
```

---

## 🔧 CONFIGURAÇÃO

### Backend URL

Edite `src/services/api.ts`:

```typescript
const API_BASE_URL = __DEV__
  ? 'http://localhost:3001'        // Development
  : 'https://api.giftycard.com';   // Production
```

### Environment Variables

Crie `.env`:

```env
EXPO_PUBLIC_API_URL=http://localhost:3001
```

---

## 🎯 COMANDOS PRINCIPAIS

```bash
# Development
npm start           # Start dev server
npm run ios         # iOS simulator
npm run android     # Android emulator
npm run web         # Web browser

# Build
npm run build:android    # Build APK
npm run build:ios        # Build IPA

# Submit
npm run submit:android   # Google Play
npm run submit:ios       # App Store
```

---

## 🔐 AUTHENTICATION FLOW

1. **User opens app** → Login screen
2. **Enter credentials** → API validates
3. **Token received** → Stored in SecureStore
4. **Redirect to Dashboard** → Main tabs
5. **Token auto-attached** → All API requests
6. **Auto-refresh** → Token expiry handling

---

## 📱 FEATURES POR TELA

### Dashboard
- ✅ Real-time stats
- ✅ Quick actions
- ✅ Activity feed
- ✅ Pull-to-refresh

### Gift Cards
- ✅ Create cards
- ✅ Redeem cards
- ✅ QR codes
- ✅ View balance
- ✅ Transaction history

### Wallet
- ✅ View balance
- ✅ Wallet address
- ✅ Copy address
- ✅ Transaction list

### CRM
- ✅ Customer list
- ✅ Search
- ✅ Customer details
- ✅ Quick stats

### Profile
- ✅ User info
- ✅ Settings
- ✅ Notifications
- ✅ Biometric toggle
- ✅ Logout

---

## 🎨 DESIGN SYSTEM

### Colors

**Light Mode:**
- Primary: `#667eea`
- Background: `#f5f7fa`
- Card: `#ffffff`
- Text: `#333333`

**Dark Mode:**
- Primary: `#667eea`
- Background: `#0f0f0f`
- Card: `#1a1a1a`
- Text: `#ffffff`

### Components

- Gradient cards
- Rounded buttons
- Icon buttons
- Modal forms
- QR code display
- Pull-to-refresh
- Loading states
- Error handling

---

## 🔄 STATE MANAGEMENT

### Redux Slices

```typescript
// Auth Slice
- login()
- logout()
- fetchProfile()
- updateUser()

// Gift Card Slice
- fetchGiftCards()
- createGiftCard()
- redeemGiftCard()
- setSelectedCard()

// Customer Slice
- fetchCustomers()
- createCustomer()
- setSelectedCustomer()
- setSearchQuery()
```

---

## 📲 PLATFORM SUPPORT

### iOS
- ✅ iPhone
- ✅ iPad
- ✅ Face ID
- ✅ Haptic feedback
- ✅ Safe areas

### Android
- ✅ Phones
- ✅ Tablets
- ✅ Fingerprint
- ✅ Material Design
- ✅ Adaptive icons

---

## ⚡ PERFORMANCE

- **Lazy loading** de imagens
- **Pagination** em listas
- **Debounced search**
- **Memoized selectors**
- **Optimistic updates**

---

## 🐛 DEBUG

```bash
# Open Expo DevTools
Press 'd' in terminal

# Open React DevTools
Press 'j' in terminal

# Clear cache
expo start -c
```

---

## 📋 PRÓXIMOS PASSOS

1. ✅ **Rodar app**: `npm start`
2. ✅ **Testar no celular**: Scan QR code
3. ✅ **Conectar backend**: Editar API_URL
4. ✅ **Customizar design**: Editar `src/theme/`
5. ✅ **Build produção**: `eas build`

---

## ⚠️ NOTAS IMPORTANTES

### Development
- Backend deve estar rodando
- Use Expo Go para testar
- Hot reload ativado
- Metro bundler automático

### Production
- Mude API_URL para produção
- Configure signing keys
- Ative code push
- Set up Sentry

---

## 📞 SUPORTE

- **Docs**: `mobile/README.md`
- **Issues**: GitHub Issues
- **Email**: support@giftycard.com

---

**Status: ✅ APP MOBILE iOS & ANDROID COMPLETO!**

Pronto para rodar! 🚀📱
