import { createSlice, createAsyncThunk } from '@reduxjs/toolkit';
import api from '../../services/api';

interface Customer {
  id: string;
  email: string;
  first_name: string;
  last_name: string;
  phone?: string;
  company?: string;
  wallet_address?: string;
  status: string;
  total_purchases?: number;
  total_spent?: number;
  loyalty_points?: number;
}

interface CustomerState {
  customers: Customer[];
  loading: boolean;
  error: string | null;
  selectedCustomer: Customer | null;
  searchQuery: string;
}

const initialState: CustomerState = {
  customers: [],
  loading: false,
  error: null,
  selectedCustomer: null,
  searchQuery: '',
};

export const fetchCustomers = createAsyncThunk(
  'customers/fetchAll',
  async (params?: { search?: string; page?: number; limit?: number }) => {
    const response = await api.get('/crm/customers', { params });
    return response.data.data;
  }
);

export const createCustomer = createAsyncThunk(
  'customers/create',
  async (data: {
    email: string;
    first_name: string;
    last_name: string;
    phone?: string;
    company?: string;
    wallet_address?: string;
  }) => {
    const response = await api.post('/crm/customers', data);
    return response.data.data;
  }
);

const customerSlice = createSlice({
  name: 'customers',
  initialState,
  reducers: {
    setSelectedCustomer: (state, action) => {
      state.selectedCustomer = action.payload;
    },
    setSearchQuery: (state, action) => {
      state.searchQuery = action.payload;
    },
    clearError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(fetchCustomers.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchCustomers.fulfilled, (state, action) => {
        state.loading = false;
        state.customers = action.payload;
      })
      .addCase(fetchCustomers.rejected, (state, action) => {
        state.loading = false;
        state.error = action.error.message || 'Failed to fetch customers';
      })
      .addCase(createCustomer.fulfilled, (state, action) => {
        state.customers.unshift(action.payload);
      });
  },
});

export const { setSelectedCustomer, setSearchQuery, clearError } =
  customerSlice.actions;
export default customerSlice.reducer;
