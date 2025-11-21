# 👨‍💻 DEVELOPER GUIDE - RESPONSIVE DESIGN SYSTEM

## Quick Start untuk Responsive Classes

### Tailwind Breakpoints

```
sm:  640px+    (Landscape mobile, small tablets)
md:  768px+    (Tablets)
lg:  1024px+   (Desktops)
xl:  1280px+   (Large desktops)
2xl: 1536px+   (Extra large monitors)
```

## Common Responsive Patterns

### 1. Responsive Text

```html
<!-- Scales: 24px (mobile) → 30px (tablet) → 36px (desktop) → 48px (large) -->
<h1 class="text-2xl sm:text-3xl md:text-4xl lg:text-5xl lg:text-6xl font-bold">
  Title
</h1>
```

### 2. Responsive Padding

```html
<!-- Padding scales responsively -->
<div class="px-3 sm:px-4 md:px-6 lg:px-8 py-6 sm:py-8 md:py-10 lg:py-12">
  Content
</div>
```

### 3. Responsive Grid

```html
<!-- 1 column mobile → 2 tablet → 3 desktop -->
<div
  class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-6 lg:gap-8"
>
  <div class="card">Item 1</div>
  <div class="card">Item 2</div>
  <div class="card">Item 3</div>
</div>
```

### 4. Responsive Display

```html
<!-- Show on mobile, hide on desktop -->
<div class="block sm:hidden">Mobile Menu</div>

<!-- Hide on mobile, show on desktop -->
<div class="hidden sm:block">Desktop Navigation</div>
```

### 5. Responsive Flex

```html
<!-- Stack vertically on mobile, horizontal on desktop -->
<div class="flex flex-col sm:flex-row gap-4">
  <div>Item 1</div>
  <div>Item 2</div>
</div>
```

### 6. Responsive Buttons

```html
<!-- Full width mobile, inline desktop -->
<button class="w-full sm:w-auto px-4 sm:px-6 py-3 text-sm sm:text-base">
  Click Me
</button>
```

### 7. Responsive Forms

```html
<div class="space-y-3 sm:space-y-4">
  <input
    type="text"
    class="w-full px-4 py-3 text-sm focus:ring-2"
    placeholder="Enter name"
  />
</div>
```

---

## Mobile-First CSS Media Queries

### Using Custom CSS

```css
/* Mobile First (default) */
.container {
  font-size: 14px;
  padding: 1rem;
}

/* Tablet */
@media (min-width: 640px) {
  .container {
    padding: 1.5rem;
  }
}

/* Desktop */
@media (min-width: 1024px) {
  .container {
    font-size: 16px;
    padding: 2rem;
  }
}
```

### Breakpoints di styles.css

```css
/* Mobile Extra Small: 320px - 479px */
@media (max-width: 479px) {
  /* Aggressive padding, font reductions */
}

/* Tablet Small: 480px - 767px */
@media (min-width: 480px) and (max-width: 767px) {
  /* Medium spacing, better typography */
}

/* Desktop: 768px+ */
@media (min-width: 768px) {
  /* Full layouts, generous spacing */
}

/* Large Desktop: 1024px+ */
@media (min-width: 1024px) {
  /* Max-width containers, enhanced spacing */
}

/* Extra Large: 1440px+ */
@media (min-width: 1440px) {
  /* Optimized for widescreen displays */
}
```

---

## Form Best Practices

### Input Fields

```html
<input
  type="email"
  placeholder="Email"
  title="Email address"
  class="w-full px-4 py-3 text-base"
/>
<!-- ✅ Larger padding for mobile touch -->
<!-- ✅ font-size: 16px prevents iOS zoom -->
<!-- ✅ Title attribute for accessibility -->
```

### Form Validation

```html
<div class="relative">
  <input id="email" type="email" class="w-full px-4 py-3" />
  <div id="error" class="hidden text-red-600 text-sm mt-1">
    Email is required
  </div>
</div>
```

### Mobile Form Layout

```html
<form class="space-y-4">
  <!-- Vertical stack on all devices -->
  <input type="text" placeholder="Name" class="w-full px-4 py-3" />
  <input type="email" placeholder="Email" class="w-full px-4 py-3" />
  <button class="w-full px-4 py-3">Submit</button>
</form>
```

---

## Table Responsive Strategy

### Desktop Table

```html
<table class="w-full">
  <thead>
    <tr>
      <th>Name</th>
      <th>Email</th>
      <th>Status</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>John</td>
      <td>john@example.com</td>
      <td>Active</td>
    </tr>
  </tbody>
</table>
```

### Mobile Card View (CSS)

```css
@media (max-width: 768px) {
  table {
    display: block;
    border: none;
  }

  thead {
    display: none;
  }

  tr {
    display: block;
    border: 1px solid #ddd;
    margin-bottom: 1rem;
  }

  td {
    display: block;
    padding: 0.5rem;
    text-align: right;
    padding-left: 50%;
  }

  td:before {
    content: attr(data-label);
    position: absolute;
    left: 0.5rem;
    font-weight: bold;
  }
}
```

---

## Navigation Responsive

### Mobile Menu

```html
<!-- Hamburger Menu Icon -->
<button id="menu-toggle" class="sm:hidden">
  <i class="fas fa-bars"></i>
</button>

<!-- Mobile Menu (toggle with JavaScript) -->
<nav id="mobile-menu" class="hidden sm:block">
  <a href="/">Home</a>
  <a href="/about">About</a>
</nav>

<!-- Desktop Navigation (always visible) -->
<nav class="hidden sm:flex gap-8">
  <a href="/">Home</a>
  <a href="/about">About</a>
</nav>
```

---

## Modal Responsive

### Bottom Sheet (Mobile)

```html
<div id="modal" class="fixed inset-0 flex items-end sm:items-center">
  <div
    class="bg-white rounded-t-3xl sm:rounded-3xl p-6 w-full sm:max-w-md sm:m-4"
  >
    <!-- Content -->
  </div>
</div>

<style>
  @media (max-width: 639px) {
    /* Bottom sheet positioning */
    #modal > div {
      position: fixed;
      bottom: 0;
      width: 100%;
      border-radius: 1.5rem 1.5rem 0 0;
    }
  }

  @media (min-width: 640px) {
    /* Centered modal */
    #modal > div {
      margin: auto;
      max-width: 500px;
      border-radius: 1.5rem;
    }
  }
</style>
```

---

## Images Responsive

### Responsive Image

```html
<!-- Scales with container -->
<img src="image.jpg" alt="Description" class="w-full h-auto object-cover" />

<!-- Picture element for art direction -->
<picture>
  <source media="(max-width: 640px)" srcset="small.jpg" />
  <source media="(min-width: 641px)" srcset="large.jpg" />
  <img src="default.jpg" alt="Description" class="w-full h-auto" />
</picture>
```

---

## Typography Responsive

### Heading Scaling

```html
<!-- H1: 24px → 36px → 48px -->
<h1 class="text-2xl sm:text-3xl lg:text-5xl font-bold">Main Title</h1>

<!-- H2: 20px → 28px → 36px -->
<h2 class="text-xl sm:text-2xl lg:text-4xl font-bold">Subtitle</h2>

<!-- P: 14px → 15px → 16px -->
<p class="text-sm sm:text-base lg:text-lg">Paragraph</p>
```

### Line Height (Readability)

```css
/* Mobile: tighter */
line-height: 1.4;

/* Desktop: more spacious */
@media (min-width: 768px) {
  line-height: 1.6;
}
```

---

## Touch Targets (Accessibility)

### Minimum Touch Target

```html
<!-- Minimum 44x44px for touch devices -->
<button class="px-4 py-3 text-base">Touch Button</button>

<!-- Too small - avoid -->
<button class="px-2 py-1 text-xs">❌ Bad</button>
```

### Click/Touch Spacing

```html
<div class="space-y-4">
  <!-- 16px gap between items -->
  <button class="w-full py-3">Button 1</button>
  <button class="w-full py-3">Button 2</button>
</div>
```

---

## Performance Tips

### 1. Use CSS Media Queries

```css
/* ✅ Better - CSS handles responsive */
@media (max-width: 768px) {
  .container { font-size: 14px; }
}

/* ❌ Avoid - JavaScript overhead */
if (window.innerWidth < 768) {
  element.style.fontSize = '14px';
}
```

### 2. Mobile-First Media Queries

```css
/* ✅ Better - reduces overrides */
.container {
  font-size: 14px;
}
@media (min-width: 768px) {
  .container {
    font-size: 16px;
  }
}

/* ❌ Harder to maintain - desktop first */
.container {
  font-size: 16px;
}
@media (max-width: 767px) {
  .container {
    font-size: 14px;
  }
}
```

### 3. Responsive Images

```html
<!-- ✅ Better - native lazy loading -->
<img src="image.jpg" alt="..." loading="lazy" class="w-full" />

<!-- ✅ Better - source selection -->
<picture>
  <source media="(max-width: 640px)" srcset="small.jpg" />
  <img src="large.jpg" alt="..." />
</picture>
```

---

## Testing Responsive Design

### Browser DevTools

```
1. Open DevTools (F12)
2. Toggle device toolbar (Ctrl+Shift+M)
3. Select device (iPhone, iPad, etc.)
4. Test all breakpoints
5. Check touch interactions
```

### Responsive Sizes to Test

```
375px   (iPhone SE)
390px   (iPhone 12)
540px   (Galaxy S9)
640px   (iPad Mini)
768px   (iPad)
1024px  (iPad Pro)
1366px  (Laptop)
1920px  (Desktop)
```

### Testing Checklist

```
☐ Text readable without zoom
☐ Images scale properly
☐ Buttons/links touch-friendly
☐ Forms usable on mobile
☐ No horizontal scrolling
☐ Navigation accessible
☐ Colors/contrast sufficient
☐ Videos responsive
☐ Tables readable
☐ Modals appropriate position
```

---

## Common Issues & Fixes

### Issue: Text Too Small on Mobile

```html
<!-- ❌ Wrong -->
<p class="text-xs">Text</p>

<!-- ✅ Correct -->
<p class="text-base">Text</p>
```

### Issue: Buttons Too Small to Tap

```html
<!-- ❌ Wrong -->
<button class="px-2 py-1">Btn</button>

<!-- ✅ Correct -->
<button class="px-4 py-3">Button</button>
```

### Issue: Content Overflow on Mobile

```html
<!-- ❌ Wrong -->
<div class="w-900">Fixed width</div>

<!-- ✅ Correct -->
<div class="w-full max-w-2xl">Responsive</div>
```

### Issue: Images Stretched

```html
<!-- ❌ Wrong -->
<img src="pic.jpg" style="width: 200px" />

<!-- ✅ Correct -->
<img src="pic.jpg" class="w-full h-auto" />
```

---

## Resources

### Documentation

- [Tailwind CSS Responsive Design](https://tailwindcss.com/docs/responsive-design)
- [MDN Responsive Design](https://developer.mozilla.org/en-US/docs/Learn/CSS/CSS_layout/Responsive_Design)
- [W3C Media Queries](https://www.w3.org/TR/css3-mediaqueries/)

### Tools

- Chrome DevTools Device Mode
- Responsive Design Checker
- BrowserStack for real devices
- PageSpeed Insights

### Best Practices

- Mobile-first approach
- Flexible layouts
- Fluid typography
- Touch-friendly interactions
- Performance optimization

---

**Version:** 1.0.0  
**Last Updated:** November 18, 2025  
**Maintained by:** Frontend Team
