SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET TIME_ZONE = '+00:00';

-- Eliminar base de datos si ya existe
DROP DATABASE IF EXISTS senati_vi_cavoshcafe_flask;

-- Crear nueva base de datos
CREATE DATABASE senati_vi_cavoshcafe_flask CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Seleccionar la base de datos
USE senati_vi_cavoshcafe_flask;

-- =============================================
-- 2. TABLAS MAESTRAS
-- =============================================

CREATE TABLE currencies (
    id CHAR(3) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    symbol VARCHAR(10) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE countries (
    id CHAR(2) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE states (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    country_id CHAR(2) NOT NULL REFERENCES countries(id),
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_state (country_id, name)
) ENGINE=InnoDB;

CREATE TABLE cities (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    state_id BIGINT REFERENCES states(id),
    name VARCHAR(100) NOT NULL,
    postal_code_pattern VARCHAR(20),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_city_name (name)
) ENGINE=InnoDB;

-- =============================================
-- 3. ESTABLECIMIENTOS
-- =============================================

CREATE TABLE stores (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    city_id BIGINT REFERENCES cities(id),
    name VARCHAR(100) NOT NULL,
    address_line VARCHAR(150) NOT NULL,
    postal_code VARCHAR(20),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    opens_at TIME NOT NULL,
    closes_at TIME NOT NULL,
    image_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_store_city (city_id),
    INDEX idx_store_coords (latitude, longitude),
    INDEX idx_store_active (is_active)
) ENGINE=InnoDB;

-- =============================================
-- 4. USUARIOS
-- =============================================

CREATE TABLE people (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    person_id BIGINT UNIQUE NOT NULL REFERENCES people(id),
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    email_verified_at TIMESTAMP NULL,
    last_login_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_user_email (email),
    INDEX idx_user_active (is_active)
) ENGINE=InnoDB;

CREATE TABLE user_preferences (
    user_id BIGINT PRIMARY KEY REFERENCES users(id),
    receive_notifications BOOLEAN DEFAULT TRUE,
    share_location_data BOOLEAN DEFAULT FALSE,
    student_discount BOOLEAN DEFAULT FALSE,
    currency_code CHAR(3) DEFAULT 'PLN' REFERENCES currencies(id),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =============================================
-- 5. PUNTOS Y LOYALTY
-- =============================================

CREATE TABLE user_point_balances (
    user_id BIGINT PRIMARY KEY REFERENCES users(id),
    total_points INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE user_point_transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    order_id BIGINT NULL,
    points_change INT NOT NULL,
    reason ENUM('order','referral','review','redeem') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_point_user (user_id),
    INDEX idx_point_reason (reason)
) ENGINE=InnoDB;

-- =============================================
-- 6. PRODUCTOS Y PERSONALIZACIÓN
-- =============================================

CREATE TABLE categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    icon_url VARCHAR(255),
    display_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category_order (display_order)
) ENGINE=InnoDB;

CREATE TABLE products (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    category_id BIGINT NOT NULL REFERENCES categories(id),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    base_price DECIMAL(8,2) NOT NULL,
    image_url VARCHAR(255),
    thumbnail_url VARCHAR(255),
    times_ordered INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    INDEX idx_product_category (category_id),
    INDEX idx_product_active (is_active),
    INDEX idx_product_ordered (times_ordered DESC)
) ENGINE=InnoDB;

CREATE TABLE product_variants (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    sku VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(50) NOT NULL,
    size_ml INT,
    price_override DECIMAL(8,2) NULL,
    image_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_variant_sku (sku),
    INDEX idx_variant_product (product_id)
) ENGINE=InnoDB;

CREATE TABLE addons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    icon_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE addon_options (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    addon_id BIGINT NOT NULL REFERENCES addons(id),
    name VARCHAR(60) NOT NULL,
    additional_price DECIMAL(6,2) DEFAULT 0.00,
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_option_addon (addon_id)
) ENGINE=InnoDB;

CREATE TABLE product_addons (
    product_id BIGINT NOT NULL REFERENCES products(id),
    addon_id BIGINT NOT NULL REFERENCES addons(id),
    is_required BOOLEAN DEFAULT FALSE,
    max_selections INT DEFAULT 1,
    PRIMARY KEY (product_id, addon_id)
) ENGINE=InnoDB;

-- =============================================
-- 7. CARRITO
-- =============================================

CREATE TABLE carts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    store_id BIGINT NOT NULL REFERENCES stores(id),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    expired_at TIMESTAMP NULL,
    INDEX idx_cart_user_active (user_id, is_active),
    INDEX idx_cart_store (store_id)
) ENGINE=InnoDB;

CREATE TABLE cart_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    cart_id BIGINT NOT NULL REFERENCES carts(id) ON DELETE CASCADE,
    product_variant_id BIGINT NOT NULL REFERENCES product_variants(id),
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(8,2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_cartitem_cart (cart_id)
) ENGINE=InnoDB;

CREATE TABLE cart_item_addons (
    cart_item_id BIGINT NOT NULL REFERENCES cart_items(id) ON DELETE CASCADE,
    addon_option_id BIGINT NOT NULL REFERENCES addon_options(id),
    PRIMARY KEY (cart_item_id, addon_option_id)
) ENGINE=InnoDB;

-- =============================================
-- 8. PROMOCODES
-- =============================================

CREATE TABLE promo_codes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) UNIQUE NOT NULL,
    description TEXT,
    discount_percent DECIMAL(5,2),
    discount_amount DECIMAL(8,2),
    min_order_value DECIMAL(8,2),
    applies_globally BOOLEAN DEFAULT TRUE,
    start_date DATE,
    end_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_promo_code (code),
    INDEX idx_promo_dates (start_date, end_date)
) ENGINE=InnoDB;

CREATE TABLE order_promo_codes (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    promo_code_id BIGINT NOT NULL REFERENCES promo_codes(id),
    applied_amount DECIMAL(8,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_order_promo (order_id, promo_code_id)
) ENGINE=InnoDB;

-- =============================================
-- 9. PEDIDOS
-- =============================================

CREATE TABLE delivery_methods (
    id TINYINT PRIMARY KEY,
    name ENUM('Pick Up', 'Delivery') NOT NULL
) ENGINE=InnoDB;

CREATE TABLE order_statuses (
    id TINYINT PRIMARY KEY,
    code VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_number VARCHAR(20) UNIQUE NOT NULL,
    user_id BIGINT NOT NULL REFERENCES users(id),
    cart_id BIGINT NOT NULL REFERENCES carts(id),
    store_id BIGINT NOT NULL REFERENCES stores(id),
    delivery_method_id TINYINT NOT NULL REFERENCES delivery_methods(id),
    subtotal DECIMAL(8,2) NOT NULL,
    discount DECIMAL(8,2) DEFAULT 0.00,
    delivery_fee DECIMAL(8,2) DEFAULT 0.00,
    total DECIMAL(8,2) NOT NULL,
    status_id TINYINT NOT NULL REFERENCES order_statuses(id),
    placed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    estimated_ready_at TIMESTAMP,
    cancelled_at TIMESTAMP NULL,
    pickup_time TIME,
    pickup_date DATE,
    customer_notes TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_order_user (user_id),
    INDEX idx_order_status (status_id),
    INDEX idx_order_number (order_number),
    INDEX idx_order_placed (placed_at DESC)
) ENGINE=InnoDB;

CREATE TABLE order_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_variant_id BIGINT NOT NULL REFERENCES product_variants(id),
    quantity INT NOT NULL,
    unit_price DECIMAL(8,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE order_item_addons (
    order_item_id BIGINT NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    addon_option_id BIGINT NOT NULL REFERENCES addon_options(id),
    price DECIMAL(6,2) NOT NULL,
    PRIMARY KEY (order_item_id, addon_option_id)
) ENGINE=InnoDB;

CREATE TABLE order_status_histories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id),
    status_id TINYINT NOT NULL REFERENCES order_statuses(id),
    note TEXT,
    changed_by BIGINT NULL REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_history_order (order_id, created_at DESC)
) ENGINE=InnoDB;

-- =============================================
-- 10. PAGOS
-- =============================================

CREATE TABLE payment_method_types (
    id TINYINT PRIMARY KEY,
    name ENUM('Card', 'Cash', 'PayPal', 'Apple Pay') NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE payment_providers (
    id TINYINT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    code VARCHAR(20) UNIQUE NOT NULL,
    website VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE user_payment_methods (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    payment_method_type_id TINYINT NOT NULL REFERENCES payment_method_types(id),
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_payment (user_id, is_default)
) ENGINE=InnoDB;

CREATE TABLE payment_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_payment_method_id BIGINT NOT NULL REFERENCES user_payment_methods(id),
    provider_id TINYINT NOT NULL REFERENCES payment_providers(id),
    token VARCHAR(100) NOT NULL,
    card_last4 CHAR(4),
    card_brand VARCHAR(20),
    exp_month TINYINT,
    exp_year SMALLINT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_token_user (user_payment_method_id)
) ENGINE=InnoDB;

CREATE TABLE payments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id),
    payment_token_id BIGINT REFERENCES payment_tokens(id),
    amount DECIMAL(8,2) NOT NULL,
    currency CHAR(3) DEFAULT 'PLN' REFERENCES currencies(id),
    transaction_reference VARCHAR(100),
    status ENUM('pending','paid','failed','refunded') DEFAULT 'pending',
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_payment_order (order_id)
) ENGINE=InnoDB;

-- =============================================
-- 11. FAVORITOS
-- =============================================

CREATE TABLE favorites (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    product_variant_id BIGINT NOT NULL REFERENCES product_variants(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_favorite (user_id, product_variant_id)
) ENGINE=InnoDB;

CREATE TABLE favorite_addons (
    favorite_id BIGINT NOT NULL REFERENCES favorites(id) ON DELETE CASCADE,
    addon_option_id BIGINT NOT NULL REFERENCES addon_options(id),
    PRIMARY KEY (favorite_id, addon_option_id)
) ENGINE=InnoDB;

-- =============================================
-- 12. AUTENTICACIÓN
-- =============================================

CREATE TABLE auth_token_types (
    id TINYINT PRIMARY KEY,
    code VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    expires_in_minutes INT NOT NULL DEFAULT 1440,
    is_active BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE auth_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    type_id TINYINT NOT NULL REFERENCES auth_token_types(id),
    token_hash VARCHAR(255) NOT NULL,
    jti CHAR(36) UNIQUE NOT NULL,
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    revoked_at TIMESTAMP NULL,
    INDEX idx_token_user (user_id),
    INDEX idx_token_jti (jti),
    INDEX idx_token_expires (expires_at)
) ENGINE=InnoDB;

CREATE TABLE password_resets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    token CHAR(6) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP NULL,
    is_used BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_reset_token (token),
    INDEX idx_reset_expires (expires_at)
) ENGINE=InnoDB;

-- =============================================
-- 13. ÍNDICES FINALES
-- =============================================

ALTER TABLE products ADD INDEX idx_product_search (name, category_id, is_active);
ALTER TABLE cart_items ADD INDEX idx_cartitem_price (unit_price);

SET FOREIGN_KEY_CHECKS = 1;


DELIMITER $$

CREATE PROCEDURE register_user_sp(
    IN p_email VARCHAR(100),
    IN p_full_name VARCHAR(100),
    IN p_password VARCHAR(255)
)
BEGIN
    DECLARE hashed_password VARCHAR(255);

    -- Hash SHA256
    SET hashed_password = SHA2(p_password, 256);

    -- Insertar persona
    INSERT INTO people (full_name)
    VALUES (p_full_name);

    -- Insertar usuario
    INSERT INTO users (person_id, email, password_hash)
    VALUES (LAST_INSERT_ID(), p_email, hashed_password);

    -- Retornar ID final
    SELECT id, email FROM users WHERE id = LAST_INSERT_ID();
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE login_user_sp(
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(255)
)
BEGIN
    DECLARE hashed_password VARCHAR(255);

    -- Hash de entrada
    SET hashed_password = SHA2(p_password, 256);

    SELECT id, email, person_id
    FROM users
    WHERE email = p_email
      AND password_hash = hashed_password
      AND is_active = TRUE
    LIMIT 1;
END$$

DELIMITER ;
