import { configureStore } from '@reduxjs/toolkit';
import authReducer from './slices/authSlice';
import giftCardReducer from './slices/giftCardSlice';
import customerReducer from './slices/customerSlice';

export const store = configureStore({
  reducer: {
    auth: authReducer,
    giftCards: giftCardReducer,
    customers: customerReducer,
  },
});

export type RootState = ReturnType<typeof store.getState>;
export type AppDispatch = typeof store.dispatch;
