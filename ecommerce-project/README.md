# E-Commerce Project

This is a complete beginner-friendly e-commerce website built with a plain HTML, CSS, and JavaScript frontend, a Node.js/Express backend, and a MySQL database using XAMPP.

The frontend shows the website pages and sends API requests to the backend. The backend receives those requests, validates data, connects to MySQL, and returns JSON responses. The MySQL database stores users, products, carts, orders, order items, and contact messages.

## Main Features

- Responsive e-commerce home page
- Product listing loaded from MySQL
- Sign Up and Sign In modal
- Password hashing with `bcryptjs`
- JWT login token stored in browser `localStorage`
- Logout
- Database-backed cart
- Add to Cart and Buy Now
- View Cart page
- Quantity increase and decrease
- Remove one cart item
- Clear full cart
- Checkout dashboard
- Payment method simulation
- Orders saved in MySQL
- Cart clears after successful checkout
- Contact/feedback form saved in MySQL
- Blog cards on the home page
- Full static blog pages
- Mobile responsive layout and hamburger menu

## Tech Stack

Frontend:

- HTML
- CSS
- JavaScript
- jQuery CDN

Backend:

- Node.js
- Express.js
- CORS
- dotenv

Database:

- MySQL
- XAMPP
- phpMyAdmin
- `mysql2`

Authentication:

- `bcryptjs` for password hashing
- `jsonwebtoken` for JWT authentication

## Folder Structure

```text
ecommerce-project/
  README.md
  package.json
  package-lock.json

  frontend/
    index.html
    view-cart.html
    blog-summer-fashion.html
    blog-perfect-shoes.html
    blog-skin-care.html

  backend/
    server.js
    db.js
    package.json
    package-lock.json
    .env
    .env.example

    routes/
      authRoutes.js
      productRoutes.js
      cartRoutes.js
      orderRoutes.js
      contactRoutes.js

    middleware/
      authMiddleware.js

  database/
    ecommerce_db.sql
```

## Frontend Explanation

### `frontend/index.html`

This is the main website page. It contains:

- Top black bar with shipping text, Sign In/Login state, Logout, and View Cart button
- Navbar with links for Home, Shop, Blog, and Contact
- Responsive mobile hamburger menu
- Home/banner section
- Product section
- Blog section with 3 clickable blog cards
- Contact/feedback form
- Sign In and Sign Up modal
- JavaScript functions for products, auth, cart, and contact form

The product list is loaded from the backend API:

```text
GET http://127.0.0.1:3000/api/products
```

### Blog Pages

The home page Blog section links to these static article pages:

```text
frontend/blog-summer-fashion.html
frontend/blog-perfect-shoes.html
frontend/blog-skin-care.html
```

Each blog page has:

- Same general website theme
- Blog title
- Hero image
- Article content
- Back to Blog link
- Responsive design

### `frontend/view-cart.html`

This page opens from the `View Cart` button. It contains:

- Cart item list
- Product image, name, price, quantity, and subtotal
- Plus and minus quantity buttons
- Remove item button
- Clear Cart button
- Cart total
- Checkout dashboard
- User info
- Payment method selection
- Place Order button

The cart and checkout features require the backend server and MySQL database.

## Backend Explanation

The backend is inside the `backend/` folder.

### `backend/server.js`

This is the main Express server file. It:

- Loads environment variables with `dotenv`
- Creates the Express app
- Enables CORS
- Enables JSON request parsing
- Tests the MySQL connection
- Mounts all API routes
- Starts the backend server on port `3000` by default

Backend base URL:

```text
http://127.0.0.1:3000
```

API base URL used by the frontend:

```text
http://127.0.0.1:3000/api
```

### `backend/db.js`

This file creates the MySQL connection pool using `mysql2/promise`.

Default XAMPP database settings:

```text
Host: 127.0.0.1
User: root
Password: empty
Database: ecommerce_db
```

### `backend/middleware/authMiddleware.js`

This middleware protects private routes. It reads the JWT token from:

```text
Authorization: Bearer <token>
```

If the token is valid, the logged-in user information is added to `req.user`.

## API Routes

### Health Routes

```text
GET /
GET /api/health
```

These routes confirm that the backend server is running.

### Auth Routes

```text
POST /api/auth/signup
POST /api/auth/login
GET /api/auth/me
```

Signup creates a new user, hashes the password with `bcryptjs`, saves the user in MySQL, and returns a JWT token.

Login checks the email and password, compares the password hash, and returns a JWT token.

`/api/auth/me` returns the logged-in user's profile and requires a valid token.

### Product Routes

```text
GET /api/products
GET /api/products/:id
```

These routes return products from the MySQL `products` table.

### Cart Routes

All cart routes require login.

```text
GET /api/cart
POST /api/cart/add
PUT /api/cart/update/:id
DELETE /api/cart/remove/:id
DELETE /api/cart/clear
```

Cart data is stored in MySQL in the `cart_items` table. This means the cart stays saved after page refresh or browser close, as long as the user logs in again.

### Order Routes

All order routes require login.

```text
POST /api/orders/checkout
GET /api/orders
```

Checkout creates an order, creates order items, saves the selected payment method, and clears the user's cart.

Payment is only simulated. There is no real payment gateway.

### Contact Route

```text
POST /api/contact
```

This route saves contact/feedback form messages in the `contact_messages` table.

## Database Explanation

Database file:

```text
database/ecommerce_db.sql
```

Database name:

```text
ecommerce_db
```

The SQL file creates the database, creates all required tables, and inserts sample products.

### Tables

`users`

- Stores registered users
- Stores `name`, `email`, and `password_hash`
- Passwords are not stored as plain text

`products`

- Stores all shop products
- Includes product name, price, image URL, category, description, and stock

`cart_items`

- Stores each logged-in user's cart items
- Connects users to products
- Stores quantity

`orders`

- Stores completed checkout orders
- Stores user ID, total amount, payment method, status, and date

`order_items`

- Stores products inside each order
- Keeps product name, price, and quantity at the time of checkout

`contact_messages`

- Stores messages submitted from the contact form

## Authentication Flow

1. User clicks `SIGN IN`.
2. The modal opens.
3. Existing users enter email and password and click Sign In.
4. New users can switch to Sign Up inside the same modal.
5. On signup, the backend hashes the password using `bcryptjs`.
6. On login/signup success, the backend returns a JWT token and user data.
7. The frontend saves the token and user data in `localStorage`.
8. Protected requests send:

```text
Authorization: Bearer <token>
```

9. Logout removes the token and user data from `localStorage`.

## Cart Flow

1. User logs in.
2. User clicks `Add to Cart` on a product.
3. Frontend sends the product ID to:

```text
POST /api/cart/add
```

4. Backend saves the product in `cart_items`.
5. If the product is already in the cart, quantity is increased.
6. User clicks `View Cart` to open `frontend/view-cart.html`.
7. Cart page loads items from MySQL.
8. User can increase quantity, decrease quantity, remove one item, or clear the full cart.
9. Cart total updates based on item prices and quantities.

## Checkout Flow

1. User opens the View Cart page.
2. User reviews cart items and total amount.
3. User selects a payment method:
   - Credit Card
   - Cash on Delivery
4. User clicks `Place Order`.
5. Frontend sends checkout request to:

```text
POST /api/orders/checkout
```

6. Backend calculates the total from cart items.
7. Backend creates a record in `orders`.
8. Backend creates records in `order_items`.
9. Backend clears the user's cart.
10. Frontend shows order success message.

## Contact Flow

The contact form is on `frontend/index.html`.

Fields:

- Name
- Email
- Message

When the form is submitted:

1. Frontend sends data to:

```text
POST /api/contact
```

2. Backend validates the fields.
3. Backend saves the message in the `contact_messages` table.
4. Frontend shows a success or error message.

## How To Run The Project

### A. Requirements

Install these first:

- XAMPP
- Node.js
- A browser
- A code editor such as VS Code

### B. Start XAMPP

1. Open XAMPP Control Panel.
2. Start `MySQL`.
3. Start `Apache` if you want to use phpMyAdmin.

### C. Import The Database

1. Open phpMyAdmin:

```text
http://localhost/phpmyadmin
```

2. Import this file:

```text
database/ecommerce_db.sql
```

3. Confirm that the `ecommerce_db` database exists.
4. Confirm these tables exist:

```text
users
products
cart_items
orders
order_items
contact_messages
```

### D. Check Backend Configuration

Backend environment file:

```text
backend/.env
```

Example file:

```text
backend/.env.example
```

Default values:

```env
PORT=3000
DB_HOST=127.0.0.1
DB_USER=root
DB_PASSWORD=
DB_NAME=ecommerce_db
JWT_SECRET=supersecret123
```

For default XAMPP MySQL, the username is usually `root` and the password is empty.

### E. Install Backend Dependencies

You can install from the project root:

```powershell
npm install
```

The root `postinstall` script installs backend dependencies automatically.

Or install directly inside the backend folder:

```powershell
cd backend
npm install
```

### F. Start The Backend Server

From the project root:

```powershell
npm start
```

Or from the backend folder:

```powershell
cd backend
npm start
```

You can also run:

```powershell
node server.js
```

Expected backend URL:

```text
http://127.0.0.1:3000
```

Health check:

```text
http://127.0.0.1:3000/api/health
```

### G. Open The Frontend

Open this file in your browser:

```text
frontend/index.html
```

You can also use VS Code Live Server.

The frontend calls the backend at:

```text
http://127.0.0.1:3000/api
```

## Testing Checklist

After setup, test these features:

- Open `frontend/index.html`
- Check that products load
- Open Sign In modal
- Create a new account with Sign Up
- Login
- Logout
- Add a product to cart
- Click `View Cart`
- Increase and decrease quantity
- Remove one cart item
- Clear the cart
- Add products again
- Select a payment method
- Place an order
- Confirm cart clears after checkout
- Submit the contact form
- Open all 3 blog pages from the Blog section
- Use the website on mobile size and check the hamburger menu

## Troubleshooting

### Products, login, cart, or checkout do not work

Make sure the backend is running:

```text
http://127.0.0.1:3000/api/health
```

The frontend can open by itself, but database features need the backend.

### MySQL connection failed

Check:

- XAMPP MySQL is started
- `ecommerce_db` is imported
- `backend/.env` has correct database settings
- MySQL username is `root`
- MySQL password is empty for default XAMPP

### Database tables are missing

Import this file again in phpMyAdmin:

```text
database/ecommerce_db.sql
```

### Port 3000 already in use

Another app may already be using port `3000`.

Close the other app or change `PORT` in:

```text
backend/.env
```

If you change the backend port, also update the frontend `API_BASE` value in the frontend files.

### Frontend opens but API calls fail

Check:

- Backend is running
- Backend URL is `http://127.0.0.1:3000`
- Browser console has no API connection errors
- XAMPP MySQL is running
- Database was imported

### Login required message appears

Cart and checkout routes are protected. Login first, then try Add to Cart or View Cart again.

## Important Notes

- MongoDB is not used in this project.
- Do not run MongoDB for this project.
- MySQL with XAMPP is used.
- Backend must be running for login, signup, products, cart, checkout, orders, and contact form database features.
- The frontend pages can open directly in a browser, but database features require the backend server.
- Payment methods are simulation only. There is no real payment gateway.
- Do not change the database tables unless the backend code is updated to match.

## Quick Start Commands

From the project root:

```powershell
npm install
npm start
```

Then open:

```text
frontend/index.html
```
