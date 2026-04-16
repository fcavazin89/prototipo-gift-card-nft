import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  FlatList,
  TouchableOpacity,
  RefreshControl,
  Modal,
  TextInput,
  Alert,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import QRCode from 'react-native-qrcode-svg';
import { useTheme } from '../../src/theme';
import api from '../../src/services/api';

export default function GiftCardsScreen() {
  const { colors } = useTheme();
  const [giftCards, setGiftCards] = useState<any[]>([]);
  const [refreshing, setRefreshing] = useState(false);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showQRModal, setShowQRModal] = useState(false);
  const [selectedCard, setSelectedCard] = useState<any>(null);
  const [loading, setLoading] = useState(false);
  const [formData, setFormData] = useState({
    amount: '',
    recipient_email: '',
    message: '',
  });

  useEffect(() => {
    fetchGiftCards();
  }, []);

  const fetchGiftCards = async () => {
    try {
      const response = await api.get('/giftcards');
      setGiftCards(response.data.data);
    } catch (error) {
      console.error('Error fetching gift cards:', error);
    }
  };

  const onRefresh = async () => {
    setRefreshing(true);
    await fetchGiftCards();
    setRefreshing(false);
  };

  const handleCreateCard = async () => {
    if (!formData.amount || !formData.recipient_email) {
      Alert.alert('Error', 'Please fill in all required fields');
      return;
    }

    setLoading(true);
    try {
      await api.post('/giftcards', {
        initial_balance: parseFloat(formData.amount),
        customer_email: formData.recipient_email,
        message: formData.message,
      });
      
      Alert.alert('Success', 'Gift card created successfully!');
      setShowCreateModal(false);
      setFormData({ amount: '', recipient_email: '', message: '' });
      await fetchGiftCards();
    } catch (error: any) {
      Alert.alert('Error', error.response?.data?.error || 'Failed to create gift card');
    } finally {
      setLoading(false);
    }
  };

  const handleRedeemCard = async (cardId: string) => {
    setLoading(true);
    try {
      await api.post(`/giftcards/${cardId}/redeem`, {
        amount: 50,
      });
      Alert.alert('Success', 'Gift card redeemed!');
      await fetchGiftCards();
    } catch (error: any) {
      Alert.alert('Error', error.response?.data?.error || 'Failed to redeem');
    } finally {
      setLoading(false);
    }
  };

  const showQRCode = (card: any) => {
    setSelectedCard(card);
    setShowQRModal(true);
  };

  const renderCard = ({ item }: { item: any }) => (
    <TouchableOpacity
      style={[styles.cardContainer, { backgroundColor: colors.card }]}
      onPress={() => showQRCode(item)}>
      <LinearGradient
        colors={['#667eea', '#764ba2']}
        start={{ x: 0, y: 0 }}
        end={{ x: 1, y: 1 }}
        style={styles.cardGradient}>
        <View style={styles.cardHeader}>
          <View>
            <Text style={styles.cardNumber}>{item.card_number}</Text>
            <Text style={styles.cardBalance}>
              ${parseFloat(item.current_balance).toFixed(2)}
            </Text>
          </View>
          <Ionicons name="gift" size={32} color="#fff" />
        </View>
        
        <View style={styles.cardFooter}>
          <View style={styles.cardStatus}>
            <View
              style={[
                styles.statusDot,
                { backgroundColor: item.status === 'active' ? '#4ade80' : '#ff4757' },
              ]}
            />
            <Text style={styles.statusText}>{item.status.toUpperCase()}</Text>
          </View>
          <TouchableOpacity
            style={styles.qrButton}
            onPress={() => showQRCode(item)}>
            <Ionicons name="qr-code" size={20} color="#fff" />
          </TouchableOpacity>
        </View>
      </LinearGradient>
    </TouchableOpacity>
  );

  return (
    <View style={[styles.container, { backgroundColor: colors.background }]}>
      {/* Header */}
      <View style={styles.header}>
        <Text style={[styles.headerTitle, { color: colors.text }]}>Gift Cards</Text>
        <TouchableOpacity
          style={styles.createButton}
          onPress={() => setShowCreateModal(true)}>
          <Ionicons name="add" size={24} color="#fff" />
        </TouchableOpacity>
      </View>

      {/* Gift Cards List */}
      <FlatList
        data={giftCards}
        renderItem={renderCard}
        keyExtractor={(item) => item.id}
        contentContainerStyle={styles.listContent}
        refreshControl={
          <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
        }
        ListEmptyComponent={
          <View style={styles.emptyContainer}>
            <Ionicons name="gift" size={64} color={colors.gray} />
            <Text style={[styles.emptyText, { color: colors.subtitle }]}>
              No gift cards yet
            </Text>
            <TouchableOpacity
              style={styles.emptyButton}
              onPress={() => setShowCreateModal(true)}>
              <Text style={styles.emptyButtonText}>Create Your First Card</Text>
            </TouchableOpacity>
          </View>
        }
      />

      {/* Create Modal */}
      <Modal
        visible={showCreateModal}
        animationType="slide"
        transparent={true}
        onRequestClose={() => setShowCreateModal(false)}>
        <View style={styles.modalOverlay}>
          <View style={[styles.modalContent, { backgroundColor: colors.card }]}>
            <View style={styles.modalHeader}>
              <Text style={[styles.modalTitle, { color: colors.text }]}>
                Create Gift Card
              </Text>
              <TouchableOpacity onPress={() => setShowCreateModal(false)}>
                <Ionicons name="close" size={24} color={colors.text} />
              </TouchableOpacity>
            </View>

            <View style={styles.formGroup}>
              <Text style={[styles.label, { color: colors.text }]}>Amount ($)</Text>
              <TextInput
                style={[styles.input, { borderColor: colors.border, color: colors.text }]}
                value={formData.amount}
                onChangeText={(text) => setFormData({ ...formData, amount: text })}
                placeholder="100.00"
                keyboardType="decimal-pad"
                placeholderTextColor={colors.gray}
              />
            </View>

            <View style={styles.formGroup}>
              <Text style={[styles.label, { color: colors.text }]}>Recipient Email</Text>
              <TextInput
                style={[styles.input, { borderColor: colors.border, color: colors.text }]}
                value={formData.recipient_email}
                onChangeText={(text) => setFormData({ ...formData, recipient_email: text })}
                placeholder="user@example.com"
                keyboardType="email-address"
                autoCapitalize="none"
                placeholderTextColor={colors.gray}
              />
            </View>

            <View style={styles.formGroup}>
              <Text style={[styles.label, { color: colors.text }]}>Message (Optional)</Text>
              <TextInput
                style={[
                  styles.input,
                  styles.textArea,
                  { borderColor: colors.border, color: colors.text },
                ]}
                value={formData.message}
                onChangeText={(text) => setFormData({ ...formData, message: text })}
                placeholder="Add a personal message..."
                multiline
                numberOfLines={3}
                placeholderTextColor={colors.gray}
              />
            </View>

            <TouchableOpacity
              style={[
                styles.submitButton,
                loading && styles.submitButtonDisabled,
              ]}
              onPress={handleCreateCard}
              disabled={loading}>
              <LinearGradient
                colors={['#667eea', '#764ba2']}
                style={styles.submitGradient}>
                <Text style={styles.submitButtonText}>
                  {loading ? 'Creating...' : 'Create Gift Card'}
                </Text>
              </LinearGradient>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>

      {/* QR Code Modal */}
      <Modal
        visible={showQRModal}
        animationType="slide"
        transparent={true}
        onRequestClose={() => setShowQRModal(false)}>
        <View style={styles.modalOverlay}>
          <View style={[styles.qrModalContent, { backgroundColor: colors.card }]}>
            <View style={styles.modalHeader}>
              <Text style={[styles.modalTitle, { color: colors.text }]}>QR Code</Text>
              <TouchableOpacity onPress={() => setShowQRModal(false)}>
                <Ionicons name="close" size={24} color={colors.text} />
              </TouchableOpacity>
            </View>

            {selectedCard && (
              <View style={styles.qrContainer}>
                <QRCode
                  value={selectedCard.card_number}
                  size={200}
                  color="#000"
                  backgroundColor="#fff"
                />
                <Text style={[styles.qrCardNumber, { color: colors.text }]}>
                  {selectedCard.card_number}
                </Text>
                <Text style={[styles.qrBalance, { color: colors.subtitle }]}>
                  Balance: ${parseFloat(selectedCard.current_balance).toFixed(2)}
                </Text>
              </View>
            )}

            <TouchableOpacity
              style={styles.closeButton}
              onPress={() => setShowQRModal(false)}>
              <Text style={styles.closeButtonText}>Close</Text>
            </TouchableOpacity>
          </View>
        </View>
      </Modal>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    padding: 20,
    paddingTop: 60,
  },
  headerTitle: {
    fontSize: 28,
    fontWeight: 'bold',
  },
  createButton: {
    backgroundColor: '#667eea',
    width: 44,
    height: 44,
    borderRadius: 22,
    justifyContent: 'center',
    alignItems: 'center',
  },
  listContent: {
    padding: 20,
  },
  cardContainer: {
    borderRadius: 15,
    marginBottom: 15,
    overflow: 'hidden',
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2,
    shadowRadius: 8,
    elevation: 5,
  },
  cardGradient: {
    padding: 20,
  },
  cardHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    marginBottom: 30,
  },
  cardNumber: {
    color: 'rgba(255, 255, 255, 0.8)',
    fontSize: 12,
    marginBottom: 8,
  },
  cardBalance: {
    color: '#fff',
    fontSize: 28,
    fontWeight: 'bold',
  },
  cardFooter: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
  },
  cardStatus: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  statusDot: {
    width: 8,
    height: 8,
    borderRadius: 4,
    marginRight: 8,
  },
  statusText: {
    color: '#fff',
    fontSize: 12,
    fontWeight: '600',
  },
  qrButton: {
    backgroundColor: 'rgba(255, 255, 255, 0.2)',
    padding: 8,
    borderRadius: 8,
  },
  emptyContainer: {
    alignItems: 'center',
    justifyContent: 'center',
    paddingVertical: 60,
  },
  emptyText: {
    fontSize: 18,
    marginTop: 15,
    marginBottom: 20,
  },
  emptyButton: {
    backgroundColor: '#667eea',
    paddingHorizontal: 20,
    paddingVertical: 12,
    borderRadius: 8,
  },
  emptyButtonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
  modalOverlay: {
    flex: 1,
    backgroundColor: 'rgba(0, 0, 0, 0.5)',
    justifyContent: 'center',
    alignItems: 'center',
  },
  modalContent: {
    width: '90%',
    borderRadius: 20,
    padding: 20,
  },
  modalHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 20,
  },
  modalTitle: {
    fontSize: 20,
    fontWeight: 'bold',
  },
  formGroup: {
    marginBottom: 15,
  },
  label: {
    fontSize: 14,
    fontWeight: '600',
    marginBottom: 8,
  },
  input: {
    borderWidth: 1,
    borderRadius: 8,
    padding: 12,
    fontSize: 16,
  },
  textArea: {
    height: 80,
    textAlignVertical: 'top',
  },
  submitButton: {
    borderRadius: 8,
    overflow: 'hidden',
    marginTop: 10,
  },
  submitButtonDisabled: {
    opacity: 0.6,
  },
  submitGradient: {
    paddingVertical: 15,
    alignItems: 'center',
  },
  submitButtonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
  qrModalContent: {
    width: '85%',
    borderRadius: 20,
    padding: 20,
    alignItems: 'center',
  },
  qrContainer: {
    backgroundColor: '#fff',
    padding: 20,
    borderRadius: 15,
    alignItems: 'center',
    marginVertical: 20,
  },
  qrCardNumber: {
    marginTop: 15,
    fontSize: 16,
    fontWeight: '600',
  },
  qrBalance: {
    marginTop: 8,
    fontSize: 14,
  },
  closeButton: {
    backgroundColor: '#667eea',
    paddingHorizontal: 30,
    paddingVertical: 12,
    borderRadius: 8,
    marginTop: 10,
  },
  closeButtonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
});
