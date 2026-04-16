import React from 'react';
import { View, Text, StyleSheet, ScrollView, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { useTheme } from '../../src/theme';
import { useAuth } from '../../src/hooks/useAuth';

export default function WalletScreen() {
  const { colors } = useTheme();
  const { user } = useAuth();

  return (
    <ScrollView style={[styles.container, { backgroundColor: colors.background }]}>
      <View style={styles.header}>
        <Text style={[styles.headerTitle, { color: colors.text }]}>Wallet</Text>
      </View>

      {/* Wallet Balance Card */}
      <View style={[styles.balanceCard, { backgroundColor: colors.card }]}>
        <Text style={[styles.balanceLabel, { color: colors.subtitle }]}>
          Total Balance
        </Text>
        <Text style={[styles.balanceValue, { color: colors.text }]}>$1,250.00</Text>
        <View style={styles.walletActions}>
          <TouchableOpacity style={styles.walletActionButton}>
            <Ionicons name="add-circle" size={24} color="#667eea" />
            <Text style={styles.walletActionText}>Add Funds</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.walletActionButton}>
            <Ionicons name="send" size={24} color="#667eea" />
            <Text style={styles.walletActionText}>Send</Text>
          </TouchableOpacity>
          <TouchableOpacity style={styles.walletActionButton}>
            <Ionicons name="swap-horizontal" size={24} color="#667eea" />
            <Text style={styles.walletActionText}>Swap</Text>
          </TouchableOpacity>
        </View>
      </View>

      {/* Wallet Address */}
      <View style={[styles.addressCard, { backgroundColor: colors.card }]}>
        <Text style={[styles.addressLabel, { color: colors.subtitle }]}>
          Wallet Address
        </Text>
        <View style={styles.addressRow}>
          <Text style={[styles.addressValue, { color: colors.text }]} numberOfLines={1}>
            {user?.wallet_address || '0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266'}
          </Text>
          <TouchableOpacity>
            <Ionicons name="copy-outline" size={20} color="#667eea" />
          </TouchableOpacity>
        </View>
      </View>

      {/* Transaction History */}
      <View style={styles.transactionsSection}>
        <Text style={[styles.sectionTitle, { color: colors.text }]}>
          Recent Transactions
        </Text>
        {[1, 2, 3, 4, 5].map((item) => (
          <View key={item} style={[styles.transactionCard, { backgroundColor: colors.card }]}>
            <View style={styles.transactionIcon}>
              <Ionicons
                name={item % 2 === 0 ? 'arrow-down' : 'arrow-up'}
                size={24}
                color={item % 2 === 0 ? '#4ade80' : '#ff4757'}
              />
            </View>
            <View style={styles.transactionContent}>
              <Text style={[styles.transactionTitle, { color: colors.text }]}>
                {item % 2 === 0 ? 'Received' : 'Sent'}
              </Text>
              <Text style={[styles.transactionDate, { color: colors.subtitle }]}>
                2024-01-{10 + item}
              </Text>
            </View>
            <Text
              style={[
                styles.transactionAmount,
                { color: item % 2 === 0 ? '#4ade80' : '#ff4757' },
              ]}>
              {item % 2 === 0 ? '+' : '-'}${(item * 50).toFixed(2)}
            </Text>
          </View>
        ))}
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    padding: 20,
    paddingTop: 60,
  },
  headerTitle: {
    fontSize: 28,
    fontWeight: 'bold',
  },
  balanceCard: {
    margin: 20,
    padding: 20,
    borderRadius: 15,
    alignItems: 'center',
  },
  balanceLabel: {
    fontSize: 14,
    marginBottom: 8,
  },
  balanceValue: {
    fontSize: 36,
    fontWeight: 'bold',
    marginBottom: 20,
  },
  walletActions: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    width: '100%',
    marginTop: 20,
  },
  walletActionButton: {
    alignItems: 'center',
  },
  walletActionText: {
    marginTop: 8,
    fontSize: 12,
    color: '#667eea',
    fontWeight: '600',
  },
  addressCard: {
    marginHorizontal: 20,
    marginBottom: 20,
    padding: 20,
    borderRadius: 15,
  },
  addressLabel: {
    fontSize: 14,
    marginBottom: 10,
  },
  addressRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  addressValue: {
    flex: 1,
    fontSize: 12,
    fontFamily: 'monospace',
    marginRight: 10,
  },
  transactionsSection: {
    padding: 20,
  },
  sectionTitle: {
    fontSize: 18,
    fontWeight: 'bold',
    marginBottom: 15,
  },
  transactionCard: {
    flexDirection: 'row',
    alignItems: 'center',
    padding: 15,
    borderRadius: 12,
    marginBottom: 10,
  },
  transactionIcon: {
    width: 50,
    height: 50,
    borderRadius: 25,
    backgroundColor: 'rgba(102, 126, 234, 0.1)',
    justifyContent: 'center',
    alignItems: 'center',
    marginRight: 15,
  },
  transactionContent: {
    flex: 1,
  },
  transactionTitle: {
    fontSize: 16,
    fontWeight: '600',
    marginBottom: 4,
  },
  transactionDate: {
    fontSize: 12,
  },
  transactionAmount: {
    fontSize: 16,
    fontWeight: 'bold',
  },
});
