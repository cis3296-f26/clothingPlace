
import { useState } from 'react';
import { Platform, StyleSheet, Text, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import {
  SafeAreaProvider,
  SafeAreaView,
  initialWindowMetrics,
  useSafeAreaInsets,
} from 'react-native-safe-area-context';

import Navbar, { type TabName } from './components/Navbar';
import ProductDetailSheet from './components/ProductDetailSheet';
import ProductFeed from './components/ProductFeed';
import SearchBar from './components/SearchBar';

import type { Product } from './data/sampleProducts';

import { CatalogProvider, useCatalog } from './src/catalog/CatalogContext';
import BuyerVendorProfileScreen from './src/screens/BuyerVendorProfileScreen';
import SavedItemsScreen from './src/screens/SavedItemsScreen';
import { ProfileProvider } from './src/profile/ProfileContext';
import { StyleQuizProvider } from './src/quiz/StyleQuizContext';
import StyleQuizModal from './src/quiz/StyleQuizModal';
import { SavedItemsProvider } from './src/saved/SavedItemsContext';

const NAV_HEIGHT = 56;
const NAV_MARGIN = 12;

function ClothingPlaceApp() {
  const [activeTab, setActiveTab] = useState<TabName>('Home');
  const [query, setQuery] = useState('');
  const [selectedProduct, setSelectedProduct] =
    useState<Product | null>(null);

  const insets = useSafeAreaInsets();
  const { findProduct } = useCatalog();

  const navBottom = Math.max(insets.bottom, NAV_MARGIN);
  const feedBottomPadding = navBottom + NAV_HEIGHT + 20;

  const openProduct = (productId: string) => {
    const product = findProduct(productId);

    if (product) {
      setSelectedProduct(product);
    }
  };

  const showProducts =
    activeTab === 'Home' || activeTab === 'Discover';

  const isWeb = Platform.OS === 'web';

  return (
    <View style={isWeb ? styles.webBackdrop : styles.nativeRoot}>
      <SafeAreaView
        style={[styles.container, isWeb && styles.webShell]}
        edges={['top', 'left', 'right']}
      >
        <StatusBar style="auto" />

        {showProducts && (
          <>
            <View style={styles.header}>
              <Text style={styles.title}>ClothingPlace</Text>

              <Text style={styles.subtitle}>
                {activeTab === 'Discover'
                  ? 'Discover independent clothing brands'
                  : 'Find your next outfit'}
              </Text>

              <SearchBar
                value={query}
                onChangeText={setQuery}
                containerStyle={styles.searchBar}
              />
            </View>

            <ProductFeed
              query={query}
              onSelectProduct={setSelectedProduct}
              bottomPadding={feedBottomPadding}
            />
          </>
        )}

        {activeTab === 'Wishlist' && (
          <View style={styles.screenContent}>
            <SavedItemsScreen
              onBrowse={() => setActiveTab('Discover')}
              onOpenProduct={openProduct}
              bottomPadding={feedBottomPadding}
            />
          </View>
        )}

        {activeTab === 'Profile' && (
          <View style={styles.screenContent}>
            <BuyerVendorProfileScreen
              onOpenWishlist={() => setActiveTab('Wishlist')}
              onOpenProduct={openProduct}
              bottomPadding={feedBottomPadding}
            />
          </View>
        )}

        {/* Floating navigation bar */}
        <View
          style={[
            styles.navDock,
            { bottom: navBottom },
          ]}
        >
          <Navbar
            activeTab={activeTab}
            onTabChange={setActiveTab}
          />
        </View>

        {/* Product details and Wishlist button */}
        <ProductDetailSheet
          product={selectedProduct}
          onClose={() => setSelectedProduct(null)}
        />
      </SafeAreaView>
    </View>
  );
}

export default function App() {
  return (
    <SafeAreaProvider initialMetrics={initialWindowMetrics}>
      <CatalogProvider>
        <SavedItemsProvider userId="demo-user">
          <ProfileProvider userId="demo-user">
            <StyleQuizProvider>
              <ClothingPlaceApp />
              <StyleQuizModal />
            </StyleQuizProvider>
          </ProfileProvider>
        </SavedItemsProvider>
      </CatalogProvider>
    </SafeAreaProvider>
  );
}

const styles = StyleSheet.create({
  nativeRoot: {
    flex: 1,
  },

  webBackdrop: {
    flex: 1,
    backgroundColor: '#f5f5f5',
    alignItems: 'center',
  },

  container: {
    flex: 1,
    backgroundColor: '#ffffff',
  },

  webShell: {
    width: '100%',
    maxWidth: 480,
    borderLeftWidth: StyleSheet.hairlineWidth,
    borderRightWidth: StyleSheet.hairlineWidth,
    borderColor: '#e5e5e5',
    shadowColor: '#000000',
    shadowOpacity: 0.06,
    shadowRadius: 24,
    shadowOffset: { width: 0, height: 0 },
  },

  header: {
    paddingHorizontal: 16,
    paddingTop: 8,
    paddingBottom: 12,
    backgroundColor: '#ffffff',
    borderBottomWidth: StyleSheet.hairlineWidth,
    borderBottomColor: '#e5e5e5',
  },

  title: {
    fontSize: 28,
    fontWeight: '700',
    color: '#111111',
  },

  subtitle: {
    marginTop: 4,
    color: '#666666',
    fontSize: 14,
  },

  searchBar: {
    marginTop: 16,
  },

  screenContent: {
    flex: 1,
    backgroundColor: '#ffffff',
  },

  navDock: {
    position: 'absolute',
    left: 0,
    right: 0,
    pointerEvents: 'box-none',
  },
});
