-- ATHÉNAÏA — Database schema
-- Create the database, then run:  mysql -u root -p stock < schema.sql

CREATE DATABASE IF NOT EXISTS stock CHARACTER SET utf8mb4;
USE stock;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(50) NOT NULL,          -- 'director', 'manager', 'professor'
    password VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS articles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    stock INT NOT NULL DEFAULT 0,
    image_url VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    article_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',   -- 'pending', 'accepted', 'rejected'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (article_id) REFERENCES articles(id)
);

CREATE TABLE IF NOT EXISTS special_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    manager_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    FOREIGN KEY (manager_id) REFERENCES users(id)
);

-- ---------------------------------------------------------------
-- Demo data (for local testing only)
-- ---------------------------------------------------------------
INSERT INTO users (name, role, password) VALUES
    ('director', 'director', 'demo123'),
    ('manager',  'manager',  'demo123'),
    ('professor','professor','demo123');

INSERT INTO articles (title, description, stock, image_url) VALUES
    ('Vidéoprojecteur', 'Vidéoprojecteur HD pour salles de cours', 5,  ''),
    ('Feutres tableau blanc', 'Boîte de 10 feutres effaçables',    40, ''),
    ('Câble HDMI', 'Câble HDMI 2m',                                15, ''),
    ('Rallonge électrique', 'Multiprise 5 ports avec rallonge 3m', 8,  '');
