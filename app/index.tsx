import { StyleSheet, Text, View } from 'react-native';

/**
 * Placeholder root screen. Booking, admin, and role flows ship in later steps.
 */
export default function Index() {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>KLiPD</Text>
      <Text style={styles.sub}>Scaffold ready — screens not built yet.</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 24,
    backgroundColor: '#F5F7FF',
  },
  title: {
    fontSize: 22,
    fontWeight: '700',
    color: '#0D1B4B',
  },
  sub: {
    marginTop: 8,
    fontSize: 14,
    color: '#7A88B8',
    textAlign: 'center',
  },
});
