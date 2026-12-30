CREATE DATABASE IF NOT EXISTS TecnoStoreDB CHARACTER SET utf8mb4;
USE TecnoStoreDB;

CREATE TABLE usuario (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Email VARCHAR(255) UNIQUE NOT NULL,
    PasswordHash VARCHAR(255) NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Rol ENUM('cliente', 'admin') NOT NULL DEFAULT 'cliente',
    Telefono VARCHAR(50),
    DireccionEnvio TEXT,
    FechaRegistro DATETIME DEFAULT CURRENT_TIMESTAMP,
    Activo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE producto (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(150) NOT NULL,
    Descripcion TEXT NOT NULL,
    Precio DECIMAL(10,2) NOT NULL,
    Categoria VARCHAR(50) NOT NULL,
    Marca VARCHAR(50) NOT NULL,
    Stock INT NOT NULL,
    Estado ENUM('disponible', 'sin_stock', 'inactivo') NOT NULL DEFAULT 'disponible',
    fecha_alta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    imagenUrl VARCHAR(500)
);

CREATE TABLE carrito (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT UNIQUE NOT NULL,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuario(Id) ON DELETE CASCADE
);

CREATE TABLE item_carrito (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    carrito_id INT NOT NULL,
    producto_id INT NOT NULL,
    Cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_agregado DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (carrito_id) REFERENCES carrito(Id) ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES producto(Id)
);

CREATE TABLE orden (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    estado ENUM('pendiente', 'pago aprobado', 'enviada', 'entregado', 'cancelada') NOT NULL DEFAULT 'pendiente',
    Subtotal DECIMAL(10,2) NOT NULL,
    costo_envio DECIMAL(10,2) NOT NULL,
    Total DECIMAL(10,2) NOT NULL,
    direccion_envio TEXT NOT NULL,
    Ciudad VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20) NOT NULL,
    dni VARCHAR(20) NOT NULL,
    numero_seguimiento VARCHAR(100),
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (usuario_id) REFERENCES usuario(Id)
);

CREATE TABLE item_orden (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    orden_id INT NOT NULL,
    producto_id INT NOT NULL,
    Cantidad INT NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    Subtotal DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (orden_id) REFERENCES orden(Id) ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES producto(Id)
);

CREATE TABLE pago (
    Id INT AUTO_INCREMENT PRIMARY KEY,
    orden_id INT UNIQUE NOT NULL,
    Monto DECIMAL(10,2) NOT NULL,
    Metodo VARCHAR(50) NOT NULL DEFAULT 'mercadopago',
    estado ENUM('pendiente', 'aprobado', 'rechazado', 'cancelado') NOT NULL DEFAULT 'pendiente',
    transaccion_id VARCHAR(150) UNIQUE,
    fecha_pago DATETIME NULL,
    FOREIGN KEY (orden_id) REFERENCES orden(Id) ON DELETE CASCADE
);

-- Productos de ejemplo
INSERT INTO producto (Nombre, Descripcion, Precio, Categoria, Marca, Stock) VALUES
('Teclado mecánico', 'Teclado mecánico de ejemplo', 85000, 'Teclados', 'Genérico', 10),
('Mouse inalámbrico', 'Mouse inalámbrico de ejemplo', 42000, 'Mouse', 'Genérico', 15),
('Monitor 24 pulgadas', 'Monitor de ejemplo', 230000, 'Monitores', 'Genérico', 5);
