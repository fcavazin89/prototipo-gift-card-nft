import { createSlice, createAsyncThunk } from '@reduxjs/toolkit';
import api from '../../services/api';

interface GiftCard {
  id: string;
  card_number: string;
  initial_balance: number;
  current_balance: number;
  currency: string;
  status: string;
  issued_date: string;
  expiry_date?: string;
}

interface GiftCardState {
  cards: GiftCard[];
  loading: boolean;
  error: string | null;
  selectedCard: GiftCard | null;
}

const initialState: GiftCardState = {
  cards: [],
  loading: false,
  error: null,
  selectedCard: null,
};

export const fetchGiftCards = createAsyncThunk('giftCards/fetchAll', async () => {
  const response = await api.get('/giftcards');
  return response.data.data;
});

export const createGiftCard = createAsyncThunk(
  'giftCards/create',
  async (data: {
    initial_balance: number;
    customer_email?: string;
    message?: string;
  }) => {
    const response = await api.post('/giftcards', data);
    return response.data.data;
  }
);

export const redeemGiftCard = createAsyncThunk(
  'giftCards/redeem',
  async ({ cardId, amount }: { cardId: string; amount: number }) => {
    const response = await api.post(`/giftcards/${cardId}/redeem`, { amount });
    return response.data.data;
  }
);

const giftCardSlice = createSlice({
  name: 'giftCards',
  initialState,
  reducers: {
    setSelectedCard: (state, action) => {
      state.selectedCard = action.payload;
    },
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(fetchGiftCards.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchGiftCards.fulfilled, (state, action) => {
        state.loading = false;
        state.cards = action.payload;
      })
      .addCase(fetchGiftCards.rejected, (state, action) => {
        state.loading = false;
        state.error = action.error.message || 'Failed to fetch gift cards';
      })
      .addCase(createGiftCard.fulfilled, (state, action) => {
        state.cards.unshift(action.payload);
      })
      .addCase(redeemGiftCard.fulfilled, (state, action) => {
        const index = state.cards.findIndex(
          (card) => card.id === action.payload.gift_card_id
        );
        if (index !== -1) {
          state.cards[index] = {
            ...state.cards[index],
            current_balance: action.payload.remaining_balance,
            status: action.payload.status,
          };
        }
      });
  },
});

export const { setSelectedCard, clearError } = giftCardSlice.actions;
export default giftCardSlice.reducer;
