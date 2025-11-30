DROP DATABASE IF EXISTS cavoshcafe;
CREATE DATABASE cavoshcafe;
USE cavoshcafe;

-- =====================================================
-- TABLAS MAESTRAS
-- =====================================================

CREATE TABLE Distrito (
    id INT PRIMARY KEY AUTO_INCREMENT,
    Detalle CHAR(30) UNIQUE
);

CREATE TABLE Categoria (
    id INT PRIMARY KEY AUTO_INCREMENT,
    Detalle CHAR(30) UNIQUE
);

CREATE TABLE FormaPago (
    id INT PRIMARY KEY AUTO_INCREMENT,
    Detalle CHAR(30) UNIQUE
);

CREATE TABLE Cliente (
    id INT PRIMARY KEY AUTO_INCREMENT,
    Nombres CHAR(30) NOT NULL,
    Correo CHAR(30) UNIQUE,
    Passwordd CHAR(20) NOT NULL
);

CREATE TABLE CodigoVerificacion (
    idCliente INT,
    Codigo CHAR(4) NOT NULL,
    FechaCaducidad TIME NOT NULL,
    FOREIGN KEY (idCliente) REFERENCES Cliente(id)
);

CREATE TABLE Producto (
    id INT PRIMARY KEY AUTO_INCREMENT,
    idCategoria INT,
    Detalle CHAR(30) NOT NULL,
    Precio DECIMAL(6,2) NOT NULL,
    Descripcion TEXT,
    FOREIGN KEY (idCategoria) REFERENCES Categoria(id)
);

CREATE TABLE ProductoFavorito (
    idCliente INT,
    idProducto INT,
    FOREIGN KEY (idCliente) REFERENCES Cliente(id),
    FOREIGN KEY (idProducto) REFERENCES Producto(id)
);

CREATE TABLE Cafe (
    id INT PRIMARY KEY AUTO_INCREMENT,
    idDistrito INT,
    Horario CHAR(30) NOT NULL,
    Direccion CHAR(100) NOT NULL,
    Latitud CHAR(20) NOT NULL,
    Longitud CHAR(20) NOT NULL,
    GoogleMap TEXT,
    FOREIGN KEY (idDistrito) REFERENCES Distrito(id)
);

CREATE TABLE Pedido (
    id INT PRIMARY KEY AUTO_INCREMENT,
    idCafe INT,
    idCliente INT,
    idFormaPago INT,
    Estado CHAR(1) NOT NULL,              -- S, P, L
    FechaVenta DATETIME,
    FechaEntrega DATETIME,
    Total DECIMAL(6,2),
    Descuento DECIMAL(6,2),
    FOREIGN KEY (idCafe) REFERENCES Cafe(id),
    FOREIGN KEY (idCliente) REFERENCES Cliente(id),
    FOREIGN KEY (idFormaPago) REFERENCES FormaPago(id)
);

CREATE TABLE PedidoDetalle (
    id INT PRIMARY KEY AUTO_INCREMENT,
    idPedido INT,
    idProducto INT,
    Detalle CHAR(100),
    Cantidad INT NOT NULL,
    Precio DECIMAL(6,2),
    SubTotal DECIMAL(6,2),
    FOREIGN KEY (idPedido) REFERENCES Pedido(id),
    FOREIGN KEY (idProducto) REFERENCES Producto(id)
);

-- =====================================================
-- INSERTS
-- =====================================================

INSERT INTO Distrito(Detalle) VALUES 
('Lima'),
('Independencia'),
('San Isidro'),
('Miraflores');

INSERT INTO Categoria(Detalle) VALUES 
('Hot drinks'),
('Cold drinks'),
('Sandwiches');

INSERT INTO Producto VALUES
(NULL, 1, 'Caramel Macchiato', 4.00, 'Caramel Macchiato'),
(NULL, 1, 'Vanilla Latte', 3.00, 'Vanilla Latte'),
(NULL, 1, 'Traditional Capuccino', 5.00, 'Traditional Capuccino'),
(NULL, 1, 'White Chocolate Mocha', 6.00, 'White Chocolate Mocha');

INSERT INTO Cafe VALUES
(NULL, 1, 'Abierto 10:00 am - 22:00pm', 'Jirón de la Unión 498, Lima 15001', '-12.0469936', '-77.0346338', 'https://...'),
(NULL, 2, 'Abierto 10:00 am - 22:00pm', 'C.C. Mega Plaza, Independencia', '-11.9906997', '77.0633648', 'https://...'),
(NULL, 3, 'Abierto 10:00 am - 22:00pm', 'Av. Dos de Mayo 880, San Isidro', '-12.0963319', '-77.0477833', 'https://...'),
(NULL, 4, 'Abierto 10:00 am - 22:00pm', 'Av. José Larco 632, Miraflores', '-12.11673', '-77.0339569', 'https://...');

-- =====================================================
-- VISTAS
-- =====================================================

CREATE VIEW view_getCafes AS 
SELECT * 
FROM Cafe 
ORDER BY id;

-- =====================================================
-- PROCEDIMIENTOS
-- =====================================================

DELIMITER //

CREATE PROCEDURE sp_getCliente(IN _correo CHAR(30), IN _passwordd CHAR(20))
BEGIN
    SELECT *
    FROM Cliente
    WHERE Correo = _correo AND Passwordd = _passwordd;
END //

CREATE PROCEDURE sp_getCafes()
BEGIN
    SELECT * FROM Cafe ORDER BY id;
END //

CREATE PROCEDURE sp_setCodigoVerificacion(
    IN _correo CHAR(30),
    IN _codigo CHAR(4),
    IN _fechaCaducidad TIME
)
BEGIN
    INSERT INTO CodigoVerificacion (idCliente, Codigo, FechaCaducidad)
    VALUES (
        (SELECT id FROM Cliente WHERE Correo = _correo),
        _codigo,
        _fechaCaducidad
    );
END //

CREATE PROCEDURE sp_getCodigoVerificacion(IN _correo CHAR(30))
BEGIN
    SELECT *
    FROM CodigoVerificacion
    WHERE idCliente = (SELECT id FROM Cliente WHERE Correo = _correo)
    ORDER BY FechaCaducidad DESC
    LIMIT 1;
END //

CREATE PROCEDURE sp_setCliente(
    IN _id INT,
    IN _nombres CHAR(30),
    IN _correo CHAR(30),
    IN _passwordd CHAR(20)
)
BEGIN
    DECLARE _count INT;

    IF (_id = 0) THEN
        SELECT COUNT(*) INTO _count FROM Cliente WHERE Correo = _correo;

        IF (_count = 0) THEN
            INSERT INTO Cliente VALUES (NULL, _nombres, _correo, _passwordd);
            SELECT LAST_INSERT_ID() AS insertID;
        ELSE
            SELECT 'Correo ya está registrado' AS error;
        END IF;

    ELSE
        UPDATE Cliente
        SET Nombres = _nombres,
            Correo = _correo,
            Passwordd = _passwordd
        WHERE id = _id;

        IF (ROW_COUNT() = 0) THEN
            SELECT 'Cliente no está registrado' AS error;
        END IF;
    END IF;
END //

CREATE PROCEDURE sp_getClienteCodigo(IN _correo CHAR(30))
BEGIN
    DECLARE _count INT;
    DECLARE _id INT;
    DECLARE _codigo INT;
    DECLARE _fechaAdd TIME;

    SELECT COUNT(*) INTO _count FROM Cliente WHERE Correo = _correo;

    IF (_count = 0) THEN

        SELECT 'Correo no está registrado' AS error;

    ELSE
        SET _codigo = FLOOR(RAND() * 9000 + 1000);
        SET _fechaAdd = DATE_ADD(NOW(), INTERVAL 5 MINUTE);
        SET _id = (SELECT id FROM Cliente WHERE Correo = _correo);

        INSERT INTO CodigoVerificacion VALUES (_id, _codigo, _fechaAdd);

        SELECT _id AS id, _codigo AS codigo;
    END IF;
END //

CREATE PROCEDURE sp_getClienteCodigoValidar(IN _id INT, IN _codigo INT)
BEGIN
    DECLARE _fechaCaducidad TIME;
    DECLARE _minutos INT;

    SELECT FechaCaducidad
    INTO _fechaCaducidad
    FROM CodigoVerificacion
    WHERE idCliente = _id AND Codigo = _codigo;

    SET _minutos = TIMESTAMPDIFF(MINUTE, NOW(), _fechaCaducidad);

    SELECT _minutos AS minutos_restantes;
END //

-- CREATE PROCEDURE sp_getClienteCodigoValidar_v2(IN _id INT, IN _codigo INT)
-- BEGIN
--     DECLARE _fechaCaducidad TIME;
--     DECLARE _minutos INT;

--     SELECT FechaCaducidad
--     INTO _fechaCaducidad
--     FROM CodigoVerificacion
--     WHERE idCliente = _id AND Codigo = _codigo;

--     SET _minutos = TIMESTAMPDIFF(MINUTE, NOW(), _fechaCaducidad);

--     IF (_minutos < 0) THEN
--         SELECT "Código expirado";
--     ELSE 
--         SELECT _minutos AS minutos_restantes;

-- END //

DELIMITER ;
