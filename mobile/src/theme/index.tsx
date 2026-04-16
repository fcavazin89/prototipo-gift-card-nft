import { createContext, useContext, ReactNode } from 'react';
import { useColorScheme } from 'react-native';

export const themes = {
  light: {
    primary: '#667eea',
    secondary: '#764ba2',
    background: '#f5f7fa',
    card: '#ffffff',
    text: '#333333',
    subtitle: '#666666',
    border: '#e0e0e0',
    gray: '#999999',
    success: '#4ade80',
    warning: '#ffc107',
    error: '#ff4757',
    info: '#4facfe',
  },
  dark: {
    primary: '#667eea',
    secondary: '#764ba2',
    background: '#0f0f0f',
    card: '#1a1a1a',
    text: '#ffffff',
    subtitle: '#a0a0a0',
    border: '#2a2a2a',
    gray: '#666666',
    success: '#4ade80',
    warning: '#ffc107',
    error: '#ff4757',
    info: '#4facfe',
  },
};

export type ThemeType = typeof themes.light;

interface ThemeContextType {
  theme: 'light' | 'dark';
  colors: ThemeType;
  toggleTheme: () => void;
}

const ThemeContext = createContext<ThemeContextType | undefined>(undefined);

export const ThemeProvider = ({ children }: { children: ReactNode }) => {
  const colorScheme = useColorScheme();
  const theme = colorScheme || 'light';

  const colors = themes[theme];

  const toggleTheme = () => {
    // In a real app, you'd use AsyncStorage to persist theme
    // For now, we'll use system theme
  };

  return (
    <ThemeContext.Provider value={{ theme: theme as 'light' | 'dark', colors, toggleTheme }}>
      {children}
    </ThemeContext.Provider>
  );
};

export const useTheme = (): ThemeContextType => {
  const context = useContext(ThemeContext);
  if (!context) {
    throw new Error('useTheme must be used within a ThemeProvider');
  }
  return context;
};
