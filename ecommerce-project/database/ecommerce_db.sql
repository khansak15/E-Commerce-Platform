CREATE DATABASE IF NOT EXISTS ecommerce_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ecommerce_db;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  image_url TEXT NOT NULL,
  category VARCHAR(100) NOT NULL,
  description TEXT NULL,
  stock INT DEFAULT 100,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unique_product_name (name)
);

CREATE TABLE IF NOT EXISTS cart_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY unique_user_product (user_id, product_id),
  CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_cart_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  total_amount DECIMAL(10, 2) NOT NULL,
  payment_method VARCHAR(50) NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'placed',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NULL,
  product_name VARCHAR(255) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  quantity INT NOT NULL,
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS contact_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products (name, price, image_url, category, description, stock) VALUES
('Running Shoes', 37.00, 'https://i.postimg.cc/8CmBZH5N/shoes.webp', 'Fashion', 'Comfortable running shoes for everyday wear.', 100),
('Leather Jacket', 45.00, 'https://i.postimg.cc/76X9ZV8m/Screenshot.png', 'Fashion', 'Stylish leather jacket for casual outfits.', 100),
('Casual Shirt', 25.00, 'https://i.postimg.cc/j2FhzSjf/bs2.png', 'Fashion', 'Casual shirt for daily use.', 100),
('Premium Shoes', 55.00, 'https://i.postimg.cc/QtjSDzPF/bs3.png', 'Fashion', 'Premium shoes with modern styling.', 100),
('T-Shirt', 12.00, 'https://i.postimg.cc/fbnB2yfj/na1.png', 'Fashion', 'Basic fashion t-shirt.', 100),
('Hand Bag', 20.00, 'https://i.postimg.cc/zD02zJq8/na2.png', 'Fashion', 'Hand bag for daily carry.', 100),
('Sunglasses', 10.00, 'https://i.postimg.cc/Dfj5VBcz/sunglasses1.jpg', 'Fashion', 'Fashion sunglasses.', 100),
('Sneakers', 42.00, 'https://i.postimg.cc/FszW12Kc/na4.png', 'Fashion', 'Comfortable casual sneakers.', 100),
('Winter Hoodie', 30.00, 'https://i.postimg.cc/Xqmwr12c/clothing.webp', 'Fashion', 'Warm hoodie for winter.', 100),
('Accessories Pack', 18.00, 'https://i.postimg.cc/MHv7KJYp/access.webp', 'Fashion', 'Fashion accessories pack.', 100),
('Sports Shoes', 35.00, 'https://i.postimg.cc/8CmBZH5N/shoes.webp', 'Fashion', 'Sports shoes for active wear.', 100),
('Formal Shirt', 22.00, 'https://i.postimg.cc/j2FhzSjf/bs2.png', 'Fashion', 'Formal shirt for office and events.', 100),
('Travel Bag', 28.00, 'https://i.postimg.cc/zD02zJq8/na2.png', 'Fashion', 'Travel bag with useful space.', 100),
('Black Glasses', 14.00, 'https://i.postimg.cc/Dfj5VBcz/sunglasses1.jpg', 'Fashion', 'Black fashion glasses.', 100),
('Basic Tee', 9.00, 'https://i.postimg.cc/fbnB2yfj/na1.png', 'Fashion', 'Simple basic tee.', 100),
('Street Sneakers', 50.00, 'https://i.postimg.cc/FszW12Kc/na4.png', 'Fashion', 'Street style sneakers.', 100),
('Denim Jacket', 48.00, 'https://i.postimg.cc/Xqmwr12c/clothing.webp', 'Fashion', 'Denim jacket for casual looks.', 100),
('Fashion Kit', 21.00, 'https://i.postimg.cc/MHv7KJYp/access.webp', 'Fashion', 'Complete fashion kit.', 100),
('Premium Sneakers', 60.00, 'https://i.postimg.cc/QtjSDzPF/bs3.png', 'Fashion', 'Premium sneakers for modern outfits.', 100),
('Winter Coat', 70.00, 'https://i.postimg.cc/76X9ZV8m/Screenshot.png', 'Fashion', 'Warm winter coat.', 100),
('Niacinamide serum', 3442.00, 'https://www.mamaorganic.pk/cdn/shop/files/NiacinamideFaceSerum30ml.jpg?v=1747026633', 'Skin Care', 'Niacinamide serum for men.', 100),
('Peel Off Charcoal Mask', 2634.00, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ3ZCCssQI52qUNn52wcZ19MnixUor10pXu5g&s', 'Skin Care', 'Peel off charcoal mask.', 100),
('Glass skin Facial kit', 3534.00, 'https://bioaqua.com.pk/cdn/shop/files/2dc8a7c32ac8eb6e82ab8dc828f33c6d.jpg_960x960q80.jpg_97e287c5-58b4-46ec-8004-a827d736ff59_1200x.webp?v=1774700732', 'Skin Care', 'Facial kit for glass skin routine.', 100),
('Tee Tree acne kit', 1111.00, 'https://hips.hearstapps.com/hmg-prod/images/mhl-facemasks-lead-455-693af50ebfa61.jpg?crop=0.502xw:1.00xh;0.245xw,0&resize=640:*', 'Skin Care', 'Acne kit for skin care routine.', 100),
('Organic Avocado Mask', 1322.00, 'https://m.media-amazon.com/images/I/71+t4QRvngL._AC_UF1000,1000_QL80_.jpg', 'Skin Care', 'Organic avocado mask for dry skin.', 100),
('Hydration mask', 1147.00, 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSCS8gt427Bv96Ae3w5jtLUJYJLzWUwEgKH7w&s', 'Skin Care', 'Hydration mask for skin care.', 100),
('Salicylic Acid serum', 293.00, 'https://www.themancompany.com/cdn/shop/files/1_aa076f60-fc8c-408b-939c-c1a39be30a79.png?v=1770979295&width=533', 'Skin Care', 'Salicylic acid serum.', 100),
('Korean Cleansing Kit', 1945.00, 'https://backtureorganics.com/cdn/shop/files/rutina_facial_hombre_-_pack_cuidado_facial_hombre_-_pack_facial_hombre_-_cuidado_piel_hombre_40_-_Backture_Organics_RUTINAS.jpg?v=1746722869&width=1024', 'Skin Care', 'Korean cleansing kit for men.', 100)
ON DUPLICATE KEY UPDATE
  price = VALUES(price),
  image_url = VALUES(image_url),
  category = VALUES(category),
  description = VALUES(description),
  stock = VALUES(stock);
