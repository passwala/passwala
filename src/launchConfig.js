// ─────────────────────────────────────────────────────────────────────────────
//  🚀 PASSWALA LAUNCH CONFIG — Single source of truth
//
//  LAUNCH_MODE = true  → Only LAUNCH_FEATURES are visible (soft launch)
//  LAUNCH_MODE = false → All features visible (full launch)
//
//  Features are HIDDEN in the UI but NEVER removed from code.
//  To roll out more features: add their ID to LAUNCH_FEATURES.
//
//  Available feature IDs:
//    'events'      → Event Tickets
//    'rides'       → City Rides
//    'shopping'    → Near Shops / cart / order history
//    'community'   → Neighbors Community
//    'services'    → Local Experts / Pro Services
// ─────────────────────────────────────────────────────────────────────────────

// Check if running on WebApp port 3010 (Vite webapp mode)
const isWebapp = (typeof window !== 'undefined' && window.location.port === '3010') ||
                 (typeof import.meta !== 'undefined' && (import.meta.env?.MODE === 'webapp' || import.meta.env?.VITE_APP_MODE === 'webapp'));

// On port 3010, remove all hiding and enable all features!
// On other sides/ports, preserve default soft launch constraints.
export const LAUNCH_MODE = !isWebapp;

export const LAUNCH_FEATURES = isWebapp
  ? ['events', 'sports', 'rides', 'shopping', 'community', 'services']
  : ['events', 'sports'];

// Derived helpers
export const isFeatureEnabled = (featureId) =>
  !LAUNCH_MODE || LAUNCH_FEATURES.includes(featureId);

// Features that show shopping-related UI (cart, order history, wallet, delivery address)
export const SHOPPING_FEATURES = ['shopping'];
export const showShoppingUI = () => !LAUNCH_MODE || SHOPPING_FEATURES.some(f => isFeatureEnabled(f));

// Returns true if the user has at least one event booking (unlocks Order History in launch mode)
export const hasEventBookings = () => {
  try { return localStorage.getItem('passwala_has_bookings') === 'true'; } catch (_) { return false; }
};
