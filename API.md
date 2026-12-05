# Voltbay API

Base address:

- **On your PC:** `http://localhost:3000/api` (double-click `start-voltbay.bat` first).
- **Hosted online:** `https://<your-app>.onrender.com/api` (the address Render gives you). Every path below stays the same.

All requests and responses use JSON. Prices are in USD.

## Logging in

There are two ways to call the APIs that need an account:

- **In your browser:** log in on the store page, then open any `GET` address (for example `http://localhost:3000/api/cart`) in a new tab. Your browser is already logged in.
- **From Postman, PowerShell or another app:** call `POST /api/auth/login`, copy the `token` from the reply, and send it with every request as the header `Authorization: Bearer <token>`. The store's API page (click **API** in the top bar) also shows your token.

The **first account created** in a new store is the admin and can use the admin APIs.

## All endpoints

### Products

| Method | Address | Who | What it does |
|---|---|---|---|
| GET | `/api` | Anyone | This list of APIs. |
| GET | `/api/products` | Anyone | All products. Optional query: q, category, brand (comma-separated), minPrice, maxPrice, inStock=true, sort=price-asc\|price-desc\|rating\|name |
| GET | `/api/products/{productId}` | Anyone | One product with price, stock and specs. |
| GET | `/api/categories` | Anyone | Categories with product counts. |
| GET | `/api/brands` | Anyone | Brands with product counts. |

### Account

| Method | Address | Who | What it does |
|---|---|---|---|
| POST | `/api/auth/register` | Anyone | Create an account. The first account becomes the admin. |
| POST | `/api/auth/login` | Anyone | Log in. Returns a token. |
| POST | `/api/auth/logout` | Logged in | Log out (ends this token). |
| GET | `/api/me` | Logged in | The logged-in account, its token, order count and total spent. |

Request bodies:

`POST /api/auth/register`
```json
{
  "name": "Asha Rao",
  "email": "asha@example.com",
  "password": "secret12"
}
```
`POST /api/auth/login`
```json
{
  "email": "asha@example.com",
  "password": "secret12"
}
```

### Cart

| Method | Address | Who | What it does |
|---|---|---|---|
| GET | `/api/cart` | Logged in | Your cart: each item with unit price, quantity and line total, plus subtotal, shipping, tax and total. |
| POST | `/api/cart/items` | Logged in | Add a product to your cart (adds to the quantity if already there). |
| PUT | `/api/cart/items/{productId}` | Logged in | Set the quantity of an item in your cart. |
| DELETE | `/api/cart/items/{productId}` | Logged in | Remove one item from your cart. |
| DELETE | `/api/cart` | Logged in | Empty your cart. |

Request bodies:

`POST /api/cart/items`
```json
{
  "productId": "p001",
  "qty": 1
}
```
`PUT /api/cart/items/{productId}`
```json
{
  "qty": 2
}
```

### Orders

| Method | Address | Who | What it does |
|---|---|---|---|
| POST | `/api/orders` | Logged in | Check out: turns your cart into an order. Test card 4242424242424242 pays; any card ending in 0000 is declined. |
| GET | `/api/orders` | Logged in | Your orders, newest first, with every item and price. |
| GET | `/api/orders/{orderId}` | Logged in | One order by its ID, for example VB-1001. |

Request bodies:

`POST /api/orders`
```json
{
  "shipping": {
    "fullName": "Asha Rao",
    "address": "12 Marine Drive",
    "city": "Mumbai",
    "postalCode": "400020"
  },
  "cardNumber": "4242424242424242"
}
```

### Admin

| Method | Address | Who | What it does |
|---|---|---|---|
| GET | `/api/admin/stats` | Admin | Store totals: revenue, orders, items sold, average order, best sellers, sales by category, low stock. |
| GET | `/api/admin/orders` | Admin | Every order from every customer. Optional query: status=Paid\|Shipped\|Delivered\|Cancelled |
| PATCH | `/api/admin/orders/{orderId}` | Admin | Change an order status: Paid, Shipped, Delivered or Cancelled (cancelling puts the stock back). |
| GET | `/api/admin/users` | Admin | Every account with its order count and total spent. |
| GET | `/api/admin/carts` | Admin | Every cart that has items in it right now. |
| POST | `/api/admin/products` | Admin | Add a product. |
| PUT | `/api/admin/products/{productId}` | Admin | Change any of a product's fields, such as price or stock. |
| DELETE | `/api/admin/products/{productId}` | Admin | Delete a product. |

Request bodies:

`PATCH /api/admin/orders/{orderId}`
```json
{
  "status": "Shipped"
}
```
`POST /api/admin/products`
```json
{ "name": "Mini Speaker", "category": "Audio", "brand": "Sonix", "price": 39.99, "stock": 25, "emoji": "...", "description": "...", "specs": ["..."] }
```
`PUT /api/admin/products/{productId}`
```json
{
  "price": 1199,
  "stock": 10
}
```

## Example responses

These are real replies from the store.

### `GET /api/products/p007` — one product
```json
{
  "id": "p007",
  "name": "QuietWave 700",
  "category": "Headphones",
  "brand": "Sonix",
  "price": 349.0,
  "emoji": "🎧",
  "description": "Over-ear noise-cancelling headphones with 30-hour battery and multipoint Bluetooth.",
  "rating": 4.7,
  "reviews": 271,
  "stock": 24,
  "specs": [
    "Active noise cancelling",
    "30 h battery",
    "Bluetooth 5.3",
    "USB-C fast charge"
  ]
}
```

### `GET /api/cart` — your cart with item prices and totals
```json
{
  "userId": "u-1234",
  "items": [
    {
      "productId": "p008",
      "name": "Bassline Buds",
      "emoji": "🎧",
      "brand": "Sonix",
      "category": "Headphones",
      "unitPrice": 129.0,
      "qty": 2,
      "lineTotal": 258.0,
      "stockLeft": 60,
      "addedAt": "2026-11-19T10:39:18.8404837Z"
    }
  ],
  "itemCount": 2,
  "distinctItems": 1,
  "subtotal": 258.0,
  "shipping": 0,
  "tax": 20.64,
  "total": 278.64,
  "currency": "USD",
  "updatedAt": "2026-11-19T10:39:18.8408765Z"
}
```

### `GET /api/orders/VB-1001` — one order with its ID, items and prices
```json
{
  "id": "VB-1001",
  "userId": "u-1234",
  "customerName": "Asha Rao",
  "customerEmail": "asha@test.com",
  "items": [
    {
      "productId": "p007",
      "name": "QuietWave 700",
      "emoji": "🎧",
      "brand": "Sonix",
      "category": "Headphones",
      "unitPrice": 349.0,
      "qty": 1,
      "lineTotal": 349.0
    },
    {
      "productId": "p021",
      "name": "Glide Mouse Pro",
      "emoji": "🖱️",
      "brand": "Sonix",
      "category": "Accessories",
      "unitPrice": 69.0,
      "qty": 1,
      "lineTotal": 69.0
    }
  ],
  "itemCount": 2,
  "subtotal": 418.0,
  "shipping": 0,
  "tax": 33.44,
  "total": 451.44,
  "currency": "USD",
  "payment": {
    "method": "card",
    "cardLast4": "4242",
    "status": "Approved"
  },
  "shippingAddress": {
    "fullName": "Asha Rao",
    "address": "12 Marine Drive",
    "city": "Mumbai",
    "postalCode": "400020"
  },
  "status": "Paid",
  "createdAt": "2026-11-19T10:38:47.2420236Z",
  "updatedAt": "2026-11-19T10:38:47.2420236Z"
}
```

### `GET /api/admin/stats` — store totals (admin)
```json
{
  "revenue": 451.44,
  "currency": "USD",
  "orderCount": 1,
  "activeOrderCount": 1,
  "averageOrderValue": 451.44,
  "itemsSold": 2,
  "customerCount": 1,
  "productCount": 24,
  "ordersByStatus": {
    "Paid": 1,
    "Shipped": 0,
    "Delivered": 0,
    "Cancelled": 0
  },
  "bestSellers": [
    {
      "productId": "p021",
      "name": "Glide Mouse Pro",
      "qtySold": 1,
      "revenue": 69.0
    },
    {
      "productId": "p007",
      "name": "QuietWave 700",
      "qtySold": 1,
      "revenue": 349.0
    }
  ],
  "salesByCategory": [
    {
      "category": "Headphones",
      "qtySold": 1,
      "revenue": 349.0
    },
    {
      "category": "Accessories",
      "qtySold": 1,
      "revenue": 69.0
    }
  ],
  "lowStock": [
    {
      "productId": "p015",
      "name": "Nexa OLED 65\"",
      "stock": 4
    },
    {
      "productId": "p019",
      "name": "SwitchGo Handheld",
      "stock": 0
    }
  ],
  "openCarts": 1
}
```

## PowerShell examples

PowerShell is built into Windows. Open it from the Start menu and paste these lines one at a time.

```powershell
# Log in and keep the token
$login = Invoke-RestMethod http://localhost:3000/api/auth/login -Method Post -ContentType 'application/json' -Body '{"email":"asha@example.com","password":"secret12"}'
$auth  = @{ Authorization = "Bearer $($login.token)" }

# Products
Invoke-RestMethod "http://localhost:3000/api/products?category=Laptops&sort=price-asc"

# Add to cart, then see the cart
Invoke-RestMethod http://localhost:3000/api/cart/items -Method Post -Headers $auth -ContentType 'application/json' -Body '{"productId":"p001","qty":1}'
Invoke-RestMethod http://localhost:3000/api/cart -Headers $auth

# Check out
Invoke-RestMethod http://localhost:3000/api/orders -Method Post -Headers $auth -ContentType 'application/json' -Body '{"shipping":{"fullName":"Asha Rao","address":"12 Marine Drive","city":"Mumbai","postalCode":"400020"},"cardNumber":"4242424242424242"}'

# Your orders, and one order by its ID
Invoke-RestMethod http://localhost:3000/api/orders -Headers $auth
Invoke-RestMethod http://localhost:3000/api/orders/VB-1001 -Headers $auth
```

## Errors

When something goes wrong the reply has an `error` message and a status code: `400` bad input, `401` not logged in, `402` payment declined, `403` admin only, `404` not found, `409` email already used.

```json
{ "error": "Only 4 of Nexa OLED 65\" left in stock." }
```
