# Navigation System - Technical Reference

## Hash-Based Navigation Implementation

This document explains the navigation system implemented in `home.html`.

---

## 📍 URL Structure

```
Base URL: home.html
Navigations:
├── home.html#dashboard  → Shows Dashboard (guru only)
├── home.html#absensi       → Shows absensi list
├── home.html#guru       → Shows Guru list
└── home.html#profile    → Shows User profile
```

---

## 🔧 Core Functions

### 1. `navigateTo(page)`

Centralized navigation handler that:

- Updates tab styling (active/inactive)
- Calls appropriate display function
- Handles role-based visibility

```javascript
function navigateTo(page) {
  // Update active tab styling
  document.querySelectorAll(".nav-tab").forEach((tab) => {
    if (tab.id === `tab-${page}`) {
      tab.classList.remove("text-gray-600", "border-transparent");
      tab.classList.add("text-pink-600", "border-pink-600");
    } else {
      tab.classList.remove("text-pink-600", "border-pink-600");
      tab.classList.add("text-gray-600", "border-transparent");
    }
  });

  // Load appropriate page
  if (page === "dashboard") showDashboard();
  else if (page === "absensi") showabsensi();
  else if (page === "guru") showGuru();
  else if (page === "profile") showProfile();
}
```

### 2. Tab Click Handler

When user clicks a tab:

```javascript
document.querySelectorAll(".nav-tab").forEach((tab) => {
  tab.addEventListener("click", (e) => {
    const page = e.currentTarget.dataset.tab;
    window.location.hash = page; // This triggers hashchange
    navigateTo(page);
  });
});
```

### 3. Hash Change Handler

When URL hash changes (user click, back/forward button, or direct URL):

```javascript
window.addEventListener("hashchange", () => {
  const hash = window.location.hash.slice(1) || "dashboard";
  navigateTo(hash);
});
```

### 4. Page Load Handler

When page first loads, detect hash and show correct content:

```javascript
// Check hash on page load
const initialHash = window.location.hash.slice(1) || "dashboard";
navigateTo(initialHash);
```

---

## 🎬 Flow Diagrams

### Scenario 1: User Clicks Tab

```
┌─────────────────────────────────────┐
│ User clicks "absensi" tab              │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│ Tab click listener triggers          │
│ window.location.hash = "absensi"       │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│ Browser hashchange event fires       │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│ navigateTo("absensi") executes          │
└──────────────┬──────────────────────┘
               │
       ┌───────┴────────┐
       │                │
       ▼                ▼
┌──────────────┐  ┌──────────────┐
│ Update style │  │ Call          │
│ of tabs      │  │ showabsensi()   │
└──────────────┘  └──────────────┘
       │                │
       └────────┬───────┘
              │
              ▼
       ┌──────────────────┐
       │ absensi content     │
       │ displayed to user │
       └──────────────────┘
```

### Scenario 2: User Types URL or Browser History

```
┌────────────────────────────────────────┐
│ User visits: home.html#guru            │
│ OR clicks back button                  │
└──────────────┬─────────────────────────┘
               │
               ▼
┌────────────────────────────────────────┐
│ Browser detects hash change            │
│ hashchange event fires                 │
└──────────────┬─────────────────────────┘
               │
               ▼
┌────────────────────────────────────────┐
│ Hash extracted: "guru"                 │
└──────────────┬─────────────────────────┘
               │
               ▼
┌────────────────────────────────────────┐
│ navigateTo("guru") executes            │
└──────────────┬─────────────────────────┘
               │
       ┌───────┴──────────┐
       │                  │
       ▼                  ▼
┌──────────────┐  ┌──────────────┐
│ Update tab   │  │ Call         │
│ styles       │  │ showGuru()   │
└──────────────┘  └──────────────┘
       │                │
       └────────┬───────┘
              │
              ▼
       ┌──────────────────┐
       │ Guru list        │
       │ displayed        │
       └──────────────────┘
```

### Scenario 3: Page Load with Hash

```
┌──────────────────────────────────┐
│ Page load: home.html#absensi        │
└──────────────┬───────────────────┘
               │
               ▼
┌──────────────────────────────────┐
│ All imports and setup complete   │
│ loadUserName() called            │
│ setupRoleUI() called             │
└──────────────┬───────────────────┘
               │
               ▼
┌──────────────────────────────────┐
│ Check initialHash:               │
│ const initialHash = "absensi"       │
└──────────────┬───────────────────┘
               │
               ▼
┌──────────────────────────────────┐
│ navigateTo("absensi") executes      │
└──────────────┬───────────────────┘
               │
       ┌───────┴──────────┐
       │                  │
       ▼                  ▼
┌──────────────┐  ┌──────────────┐
│ Update tab   │  │ Call         │
│ styles       │  │ showabsensi()   │
└──────────────┘  └──────────────┘
       │                │
       └────────┬───────┘
              │
              ▼
       ┌──────────────────┐
       │ absensi content     │
       │ shown to user    │
       │ (no reload!)     │
       └──────────────────┘
```

---

## 🎨 Tab Styling System

### Active Tab (Currently Selected)

```css
.nav-tab.active or
.nav-tab when hash matches
├── color: #ec4899 (pink-600)
├── border: #ec4899 (pink-600)
└── ::after {
    background: linear-gradient(135deg, #ec4899, #d946ef)
    height: 3px
    bottom: 0
  }
```

### Inactive Tab

```css
.nav-tab (not selected)
├── color: #6b7280 (gray-600)
├── border: transparent
└── no underline
```

### CSS Classes Used

```
.nav-tab              → Base tab styling
.text-pink-600        → Active text color
.border-pink-600      → Active border color
.text-gray-600        → Inactive text color
.border-transparent   → Inactive border (invisible)
```

---

## 🔐 Role-Based Navigation

### For Siswa (Students)

```javascript
Visible Tabs:
├── Dashboard (hidden)  ← setupRoleUI() adds "hidden" class
├── absensi (visible)
├── Guru (visible)
└── Profile (visible)
```

### For Guru (Teachers)

```javascript
Visible Tabs:
├── Dashboard (visible) ← setupRoleUI() removes "hidden" class
├── absensi (visible)
├── Guru (visible)
└── Profile (visible)
```

### Implementation

```javascript
function setupRoleUI() {
  const role = getUserRole();
  const tabGuru = document.getElementById("tab-guru");

  if (role === "guru") {
    tabGuru.classList.remove("hidden");
  } else {
    tabGuru.classList.add("hidden");
  }
}
```

---

## 🐛 Debugging Tips

### Check Current Hash

```javascript
// In browser console:
console.log(window.location.hash);
```

### Test Navigation Programmatically

```javascript
// In browser console:
window.location.hash = "absensi"; // Go to absensi
window.location.hash = "guru"; // Go to Guru
window.location.hash = "profile"; // Go to Profile
```

### Check Active Tab

```javascript
// In browser console:
document.querySelectorAll(".nav-tab").forEach((tab) => {
  console.log(
    tab.textContent,
    tab.classList.contains("text-pink-600") ? "ACTIVE" : "inactive"
  );
});
```

### Monitor Hash Changes

```javascript
// Add to console:
window.addEventListener("hashchange", () => {
  console.log("Hash changed to:", window.location.hash);
});
```

---

## 🚀 Performance Characteristics

| Operation                   | Time          | Notes                         |
| --------------------------- | ------------- | ----------------------------- |
| Tab click to display        | ~0-50ms       | Instant, no network request   |
| Hash detection              | ~1ms          | Browser native, very fast     |
| DOM update (styling)        | ~5-10ms       | Minimal, only class additions |
| Content rendering           | Variable      | Depends on API call speed     |
| **Total perceived latency** | **Very fast** | No page reload = instant feel |

---

## 🔄 Integration with Redirect Pages

When user visits `dashboard.html`:

```
1. dashboard.html loads
2. JavaScript redirects to: home.html#dashboard
3. Browser loads home.html with hash
4. hashchange fires
5. navigateTo("dashboard") executes
6. Dashboard content displays
7. URL shows: home.html#dashboard
```

**User sees**: Smooth redirect, correct content, no flash

---

## 📊 State Management

### Where Data Comes From

```
Page Load:
├── User data → localStorage (auth token)
├── Page content → API calls (showDashboard, showabsensi, etc.)
└── Tab state → window.location.hash (browser native)
```

### No Extra State Needed

```
❌ No Redux needed (single page)
❌ No vuex needed (simple routing)
❌ No session storage needed (API handles it)
✅ localStorage handles user session
✅ window.location.hash handles page state
✅ API calls fetch fresh data
```

---

## 🎯 Common Tasks

### Add New Tab

```html
<!-- 1. Add HTML button -->
<button class="nav-tab" data-tab="newtab">
  <i class="fas fa-icon"></i>New Tab
</button>

<!-- 2. Add display function -->
<script>
  async function showNewTab() {
    // Your content here
  }
</script>

<!-- 3. Update navigateTo() -->
function navigateTo(page) { // ... existing code ... else if (page === "newtab")
showNewTab(); }
```

### Change Active Color

```css
/* Current: Pink #ec4899 */
/* To change, update these: */
.text-pink-600
  →
  .text-blue-600
  .border-pink-600
  →
  .border-blue-600
  .gradient-header
  background
  colors;
```

### Add Transition Between Pages

```javascript
// Add to navigateTo():
document.getElementById("content").style.opacity = "0";
setTimeout(() => {
  // Call appropriate function
  // Then:
  document.getElementById("content").style.opacity = "1";
}, 150);
```

---

## 🌐 Browser Compatibility

| Feature              | Chrome   | Firefox  | Safari   | Edge     |
| -------------------- | -------- | -------- | -------- | -------- |
| window.location.hash | ✅       | ✅       | ✅       | ✅       |
| hashchange event     | ✅       | ✅       | ✅       | ✅       |
| classList API        | ✅       | ✅       | ✅       | ✅       |
| querySelectorAll     | ✅       | ✅       | ✅       | ✅       |
| **Overall Support**  | **100%** | **100%** | **100%** | **100%** |

---

## 📚 References

- [MDN: window.location.hash](https://developer.mozilla.org/en-US/docs/Web/API/Location/hash)
- [MDN: hashchange event](https://developer.mozilla.org/en-US/docs/Web/API/Window/hashchange_event)
- [MDN: classList API](https://developer.mozilla.org/en-US/docs/Web/API/Element/classList)
- [Hash-based Routing Tutorial](https://www.youtube.com/results?search_query=hash+based+routing+javascript)
