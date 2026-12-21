CREATE DATABASE IF NOT EXISTS icemart;
USE icemart;
CREATE TABLE IF NOT EXISTS suppliers (
  id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(150) NOT NULL,
  city VARCHAR(60) NOT NULL, state VARCHAR(60) NOT NULL, phone VARCHAR(20) NOT NULL);
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(200) NOT NULL,
  price DECIMAL(10,2) NOT NULL, unit VARCHAR(20) NOT NULL,
  flavour VARCHAR(60) NOT NULL, form VARCHAR(40) NOT NULL, pack_size VARCHAR(40) NOT NULL,
  veg TINYINT(1) DEFAULT 1, emoji VARCHAR(8), color VARCHAR(20), supplier_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX (flavour), INDEX (price), FOREIGN KEY (supplier_id) REFERENCES suppliers(id));
CREATE TABLE IF NOT EXISTS enquiries (
  id INT AUTO_INCREMENT PRIMARY KEY, product_id INT NOT NULL, name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NOT NULL, message VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (product_id) REFERENCES products(id));

INSERT INTO suppliers (name,city,state,phone) VALUES
('Cream & Berry Ice Cream Pvt Ltd','Bengaluru','Karnataka','+91 98450 11111'),
('Kalasanskruti Import Export','Mumbai','Maharashtra','+91 98200 22222'),
('Dia Foods','Delhi','Delhi','+91 98100 33333'),
('Paras Trademart Pvt Ltd','Hyderabad','Telangana','+91 98480 44444'),
('Heaven Kitchenware','Pune','Maharashtra','+91 98220 55555'),
('Amul Distributors','Chennai','Tamil Nadu','+91 98400 66666');
INSERT INTO products (name,price,unit,flavour,form,pack_size,veg,emoji,color,supplier_id) VALUES
('Desi Kulfi Malai Stick Kulfi',20,'Piece','Kulfi','Stick','40 ml',1,'🍡','#f3e3c3',1),
('The Sorbet Studio Mango-Ginger Coconut Lime',120,'Pack','Mango','Tub','125 ml',1,'🥭','#ffd27a',2),
('Powder La Casa Belgian Chocolate Mix',180,'Kg','Chocolate','Powder','1 Kg',0,'🍫','#8b5a3c',3),
('Cargill Fat for Frozen Desserts',2950,'Piece','Plain','Fat','15 Kg',1,'🧈','#e8b4a0',4),
('Candy Ice Cream Butterscotch',35,'Piece','Butterscotch','Cone','80 ml',1,'🍦','#f6c26b',5),
('Amul Vanilla Ice Cream Tub',30,'Piece','Vanilla','Tub','100 ml',1,'🍨','#fff1c9',6),
('Strawberry Ice Cream Cup',25,'Piece','Strawberry','Cup','60 ml',1,'🍓','#ffb3c1',1),
('Royal Falooda Ice Cream',99,'Pack','Falooda','Tub','500 ml',1,'🍧','#f7a8d0',2),
('Chocolate Ice Cream Bar',40,'Piece','Chocolate','Bar','70 ml',0,'🍫','#a1704f',3),
('Vanilla Bulk Ice Cream 5L',650,'Pack','Vanilla','Tub','5 L',1,'🍨','#fff1c9',4),
('Chocolate Fudge Cone',38,'Piece','Chocolate','Cone','90 ml',0,'🍦','#7a4a32',6),
('Strawberry Ice Cream Bar',15,'Piece','Strawberry','Bar','50 ml',1,'🍓','#ff9eb5',5);
