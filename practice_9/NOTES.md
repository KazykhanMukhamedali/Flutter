# Practice 9 — Put It High, Subscribe Low

## Level 1: Constructor count

To add the total price to the badge, I had to touch **3 constructors** in **3 files**:
- `CartBadge` (added `total` parameter) — `lib/cart_badge.dart`
- `BooksScreen` (added `total` parameter) — `lib/books_screen.dart`
- `Shell` / `_ShellState.build` (passed `_cart.fold(...)` down) — `lib/main.dart`

This is the "prop drilling" tax: every intermediate widget must know about the value even if it does not use it.

### Rebuild count (Level 1, with setState)

After tapping **Add** once, the console printed:
- `BooksScreen build` — **1 time**
- `row <title>` — **6 times** (one per book)

So one tap rebuilt **the whole screen and every row** — 7 build calls for 1 change.

## Level 2: Model without widgets

`Cart` printed `1 items, 3100 ₸` before the first frame — the model works with no widget in sight.

Trying `cart.items.add(books[0])` throws: