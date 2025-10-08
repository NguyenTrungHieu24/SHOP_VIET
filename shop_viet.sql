-- Tạo database nếu chưa tồn tại
CREATE DATABASE IF NOT EXISTS shop_viet;
USE shop_viet;

-- =============================================
-- Bảng: user (Người dùng)
-- Quản lý tài khoản chung cho cả người mua và người bán
-- =============================================
CREATE TABLE `user` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `firstName` VARCHAR(50),
  `lastName` VARCHAR(50),
  `mobile` VARCHAR(15),
  `email` VARCHAR(50) NOT NULL,
  `passwordHash` VARCHAR(255) NOT NULL, -- Tăng độ dài để hỗ trợ các thuật toán băm hiện đại
  `role` TINYINT(1) NOT NULL DEFAULT 0, -- 0: Buyer, 1: Seller
  `registeredAt` DATETIME NOT NULL,
  `lastLogin` DATETIME,
  `profile` TEXT,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: shop (Gian hàng)
-- Mỗi người bán (user có role=1) sẽ sở hữu một gian hàng
-- =============================================
CREATE TABLE `shop` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `userId` BIGINT NOT NULL,
  `name` VARCHAR(100) NOT NULL,
  `description` TEXT,
  `createdAt` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`userId`) REFERENCES `user`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: category & tag
-- Vẫn giữ nguyên cấu trúc để phân loại sản phẩm
-- =============================================
CREATE TABLE `category` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `parentId` BIGINT,
  `title` VARCHAR(75) NOT NULL,
  `slug` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_slug` (`slug`),
  FOREIGN KEY (`parentId`) REFERENCES `category`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `tag` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(75) NOT NULL,
  `slug` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: product (Sản phẩm)
-- Thay thế cho bảng `post`
-- =============================================
CREATE TABLE `product` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `shopId` BIGINT NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `slug` VARCHAR(255) NOT NULL,
  `summary` TINYTEXT,
  `description` TEXT,
  `price` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  `stockQuantity` INT NOT NULL DEFAULT 0,
  `published` TINYINT(1) NOT NULL DEFAULT 0,
  `createdAt` DATETIME NOT NULL,
  `updatedAt` DATETIME,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_slug` (`slug`),
  FOREIGN KEY (`shopId`) REFERENCES `shop`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng trung gian cho Product, Category, và Tag
-- =============================================
CREATE TABLE `product_category` (
  `productId` BIGINT NOT NULL,
  `categoryId` BIGINT NOT NULL,
  PRIMARY KEY (`productId`, `categoryId`),
  FOREIGN KEY (`productId`) REFERENCES `product`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`categoryId`) REFERENCES `category`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `product_tag` (
  `productId` BIGINT NOT NULL,
  `tagId` BIGINT NOT NULL,
  PRIMARY KEY (`productId`, `tagId`),
  FOREIGN KEY (`productId`) REFERENCES `product`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`tagId`) REFERENCES `tag`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: order (Đơn hàng)
-- Bảng mới, rất quan trọng
-- =============================================
CREATE TABLE `order` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `buyerId` BIGINT NOT NULL,
  `status` VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, PROCESSING, SHIPPED, DELIVERED, CANCELED
  `totalAmount` DECIMAL(12, 2) NOT NULL,
  `shippingAddress` TEXT,
  `paymentMethod` VARCHAR(50),
  `createdAt` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`buyerId`) REFERENCES `user`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: order_item (Chi tiết đơn hàng)
-- Mỗi đơn hàng có thể chứa nhiều sản phẩm từ nhiều shop
-- =============================================
CREATE TABLE `order_item` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `orderId` BIGINT NOT NULL,
  `productId` BIGINT NOT NULL,
  `shopId` BIGINT NOT NULL,
  `quantity` INT NOT NULL,
  `priceAtPurchase` DECIMAL(10, 2) NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`orderId`) REFERENCES `order`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`productId`) REFERENCES `product`(`id`) ON DELETE RESTRICT,
  FOREIGN KEY (`shopId`) REFERENCES `shop`(`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =============================================
-- Bảng: product_review (Đánh giá sản phẩm)
-- Thay thế cho `post_comment`
-- =============================================
CREATE TABLE `product_review` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `productId` BIGINT NOT NULL,
  `userId` BIGINT NOT NULL,
  `rating` TINYINT(1) NOT NULL, -- Rating từ 1 đến 5
  `title` VARCHAR(100),
  `content` TEXT,
  `createdAt` DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`productId`) REFERENCES `product`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`userId`) REFERENCES `user`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;