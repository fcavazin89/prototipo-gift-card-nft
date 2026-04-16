import { useSelector, useDispatch } from 'react-redux';
import { RootState, AppDispatch } from '../store';
import { login, logout, fetchProfile, updateUser } from '../store/slices/authSlice';
import { useState, useEffect } from 'react';
import AsyncStorage from '@react-native-async-storage/async-storage';

export const useAuth = () => {
  const dispatch = useDispatch<AppDispatch>();
  const { user, token, isAuthenticated, loading, error } = useSelector(
    (state: RootState) => state.auth
  );
  const [initialized, setInitialized] = useState(false);

  useEffect(() => {
    initializeAuth();
  }, []);

  const initializeAuth = async () => {
    try {
      const storedToken = await AsyncStorage.getItem('authToken');
      const storedUser = await AsyncStorage.getItem('user');

      if (storedToken && storedUser) {
        await dispatch(fetchProfile());
      }
    } catch (error) {
      console.error('Auth initialization error:', error);
    } finally {
      setInitialized(true);
    }
  };

  const handleLogin = async (email: string, password: string) => {
    return dispatch(login({ email, password }));
  };

  const handleLogout = () => {
    dispatch(logout());
  };

  const handleUpdateProfile = async (data: any) => {
    return dispatch(updateUser(data));
  };

  return {
    user,
    token,
    isAuthenticated,
    loading,
    error,
    initialized,
    login: handleLogin,
    logout: handleLogout,
    updateProfile: handleUpdateProfile,
  };
};
