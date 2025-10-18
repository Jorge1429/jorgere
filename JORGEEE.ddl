# Generando el script SQL completo (16 entidades, nombres en español, 10 inserts por tabla)
script = r"""
/*===============================================================================
  SCRIPT SQL listo para Oracle SQL Developer
  Proyecto: EcomStore S.A. - Base de datos con 16 entidades (español)
  Incluye: secuencias, tablas, constraints y 10 INSERTs por tabla (datos de ejemplo).
  Ejecutar en el orden presentado. COMMIT al final.
===============================================================================*/

-- ----------------------------------------------------------
-- 1) SECUENCIAS (una por tabla)
-- ----------------------------------------------------------
CREATE SEQUENCE seq_categoria START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_proveedor START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_producto START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_compra START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_detalle_compra START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_cliente START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_direccion_cliente START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_usuario START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_rol START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_empleado START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_ordenventa START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_detalle_venta START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_pago START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_envio START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_devolucion START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_auditoria START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- ----------------------------------------------------------
-- 2) TABLAS (DDL)
-- ----------------------------------------------------------
-- CATEGORIA
CREATE TABLE Categoria (
  Categoria_Id   NUMBER PRIMARY KEY,
  Nombre         VARCHAR2(100) NOT NULL,
  Descripcion    VARCHAR2(4000)
);

-- PROVEEDOR
CREATE TABLE Proveedor (
  Proveedor_Id   NUMBER PRIMARY KEY,
  Razon_Social   VARCHAR2(200) NOT NULL,
  Contacto       VARCHAR2(100),
  Email          VARCHAR2(200),
  Telefono       VARCHAR2(30),
  Direccion      VARCHAR2(400)
);

-- PRODUCTO
CREATE TABLE Producto (
  Producto_Id    NUMBER PRIMARY KEY,
  SKU            VARCHAR2(30) UNIQUE NOT NULL,
  Nombre         VARCHAR2(200) NOT NULL,
  Descripcion    VARCHAR2(2000),
  Precio         NUMBER(12,2) NOT NULL,
  Stock          NUMBER DEFAULT 0,
  Categoria_Id   NUMBER,
  Proveedor_Id   NUMBER,
  Fecha_alta     DATE DEFAULT SYSDATE,
  CONSTRAINT FK_Producto_Categoria FOREIGN KEY (Categoria_Id)
    REFERENCES Categoria (Categoria_Id) ON DELETE SET NULL,
  CONSTRAINT FK_Producto_Proveedor FOREIGN KEY (Proveedor_Id)
    REFERENCES Proveedor (Proveedor_Id) ON DELETE SET NULL
);

-- COMPRA (pedidos a proveedor)
CREATE TABLE Compra (
  Compra_Id      NUMBER PRIMARY KEY,
  Proveedor_Id   NUMBER NOT NULL,
  Fecha_compra   DATE DEFAULT SYSDATE,
  Total_compra   NUMBER(14,2),
  Estado         VARCHAR2(30) DEFAULT 'PENDIENTE',
  CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (Proveedor_Id)
    REFERENCES Proveedor (Proveedor_Id) ON DELETE CASCADE
);

-- DETALLE_COMPRA
CREATE TABLE Detalle_Compra (
  DetalleCompra_Id NUMBER PRIMARY KEY,
  Compra_Id        NUMBER NOT NULL,
  Producto_Id      NUMBER NOT NULL,
  Cantidad         NUMBER NOT NULL,
  Precio_Unitario  NUMBER(12,2) NOT NULL,
  CONSTRAINT FK_DC_Compra FOREIGN KEY (Compra_Id)
    REFERENCES Compra (Compra_Id) ON DELETE CASCADE,
  CONSTRAINT FK_DC_Producto FOREIGN KEY (Producto_Id)
    REFERENCES Producto (Producto_Id) ON DELETE RESTRICT
);

-- CLIENTE
CREATE TABLE Cliente (
  Cliente_Id     NUMBER PRIMARY KEY,
  Nombre         VARCHAR2(100) NOT NULL,
  Apellido       VARCHAR2(100) NOT NULL,
  Email          VARCHAR2(200) UNIQUE NOT NULL,
  Telefono       VARCHAR2(30),
  Fecha_registro DATE DEFAULT SYSDATE
);

-- DIRECCION_CLIENTE (varias direcciones por cliente)
CREATE TABLE Direccion_Cliente (
  Direccion_Id   NUMBER PRIMARY KEY,
  Cliente_Id     NUMBER NOT NULL,
  Direccion      VARCHAR2(400) NOT NULL,
  Ciudad         VARCHAR2(100),
  Pais           VARCHAR2(100),
  Codigo_Postal  VARCHAR2(20),
  Es_Principal   CHAR(1) DEFAULT 'N',
  CONSTRAINT FK_Dir_Cliente FOREIGN KEY (Cliente_Id)
    REFERENCES Cliente (Cliente_Id) ON DELETE CASCADE
);

-- ROL (para usuarios)
CREATE TABLE Rol (
  Rol_Id         NUMBER PRIMARY KEY,
  Nombre_Rol     VARCHAR2(50) UNIQUE NOT NULL,
  Descripcion    VARCHAR2(400)
);

-- USUARIO (para acceso al sistema)
CREATE TABLE Usuario (
  Usuario_Id     NUMBER PRIMARY KEY,
  Usuario_Login  VARCHAR2(100) UNIQUE NOT NULL,
  Contrasena     VARCHAR2(200) NOT NULL,
  Cliente_Id     NUMBER, -- usuario puede estar asociado a cliente
  Empleado_Id    NUMBER, -- o a un empleado
  Rol_Id         NUMBER NOT NULL,
  Fecha_creacion DATE DEFAULT SYSDATE,
  CONSTRAINT FK_Usuario_Cliente FOREIGN KEY (Cliente_Id)
    REFERENCES Cliente (Cliente_Id) ON DELETE SET NULL,
  CONSTRAINT FK_Usuario_Empleado FOREIGN KEY (Empleado_Id)
    REFERENCES Empleado (Empleado_Id) ON DELETE SET NULL,
  CONSTRAINT FK_Usuario_Rol FOREIGN KEY (Rol_Id)
    REFERENCES Rol (Rol_Id) ON DELETE RESTRICT
);

-- EMPLEADO
CREATE TABLE Empleado (
  Empleado_Id    NUMBER PRIMARY KEY,
  Nombre         VARCHAR2(100) NOT NULL,
  Apellido       VARCHAR2(100) NOT NULL,
  Cargo          VARCHAR2(100),
  Email          VARCHAR2(200) UNIQUE,
  Telefono       VARCHAR2(30),
  Fecha_ingreso  DATE DEFAULT SYSDATE
);

-- ORDEN_VENTA (venta al cliente)
CREATE TABLE Orden_Venta (
  Orden_Id       NUMBER PRIMARY KEY,
  Cliente_Id     NUMBER NOT NULL,
  Fecha_venta    DATE DEFAULT SYSDATE,
  Forma_de_Pago  NUMBER NOT NULL, -- 1=Efectivo,2=Tarjeta,3=Transferencia,4=PagoMovil
  Estado         VARCHAR2(30) DEFAULT 'PENDIENTE',
  Total_Estimado NUMBER(14,2),
  CONSTRAINT FK_Orden_Cliente FOREIGN KEY (Cliente_Id)
    REFERENCES Cliente (Cliente_Id) ON DELETE CASCADE
);

-- DETALLE_VENTA
CREATE TABLE Detalle_Venta (
  DetalleVenta_Id NUMBER PRIMARY KEY,
  Orden_Id        NUMBER NOT NULL,
  Producto_Id     NUMBER NOT NULL,
  Cantidad        NUMBER NOT NULL,
  Precio_Unitario NUMBER(12,2) NOT NULL,
  CONSTRAINT FK_DV_Orden FOREIGN KEY (Orden_Id)
    REFERENCES Orden_Venta (Orden_Id) ON DELETE CASCADE,
  CONSTRAINT FK_DV_Producto FOREIGN KEY (Producto_Id)
    REFERENCES Producto (Producto_Id) ON DELETE RESTRICT
);

-- PAGO (asociado a orden)
CREATE TABLE Pago (
  Pago_Id        NUMBER PRIMARY KEY,
  Orden_Id       NUMBER NOT NULL,
  Fecha_Pago     DATE DEFAULT SYSDATE,
  Monto          NUMBER(14,2) NOT NULL,
  Metodo_Pago    VARCHAR2(50),
  Estado         VARCHAR2(30) DEFAULT 'COMPLETADO',
  CONSTRAINT FK_Pago_Orden FOREIGN KEY (Orden_Id)
    REFERENCES Orden_Venta (Orden_Id) ON DELETE CASCADE
);

-- ENVIO (logística)
CREATE TABLE Envio (
  Envio_Id       NUMBER PRIMARY KEY,
  Orden_Id       NUMBER NOT NULL,
  Fecha_Salida   DATE,
  Fecha_Entrega  DATE,
  Transportista  VARCHAR2(200),
  Tracking       VARCHAR2(200),
  Estado_Envio   VARCHAR2(50) DEFAULT 'EN_PREPARACION',
  CONSTRAINT FK_Envio_Orden FOREIGN KEY (Orden_Id)
    REFERENCES Orden_Venta (Orden_Id) ON DELETE CASCADE
);

-- DEVOLUCION (reclamaciones / devoluciones)
CREATE TABLE Devolucion (
  Devolucion_Id  NUMBER PRIMARY KEY,
  Orden_Id       NUMBER NOT NULL,
  DetalleVenta_Id NUMBER,
  Fecha_Devolucion DATE DEFAULT SYSDATE,
  Motivo         VARCHAR2(1000),
  Estado         VARCHAR2(50) DEFAULT 'SOLICITADA',
  CONSTRAINT FK_Dev_Orden FOREIGN KEY (Orden_Id)
    REFERENCES Orden_Venta (Orden_Id) ON DELETE CASCADE,
  CONSTRAINT FK_Dev_Detalle FOREIGN KEY (DetalleVenta_Id)
    REFERENCES Detalle_Venta (DetalleVenta_Id) ON DELETE SET NULL
);

-- AUDITORIA (registra acciones importantes)
CREATE TABLE Auditoria (
  Auditoria_Id   NUMBER PRIMARY KEY,
  Usuario_Id     NUMBER,
  Fecha_Accion   DATE DEFAULT SYSDATE,
  Entidad        VARCHAR2(100),
  Accion         VARCHAR2(100),
  Descripcion    VARCHAR2(4000),
  CONSTRAINT FK_Aud_Usuario FOREIGN KEY (Usuario_Id)
    REFERENCES Usuario (Usuario_Id) ON DELETE SET NULL
);

-- Índices
CREATE INDEX IDX_PRODUCTO_SKU ON Producto(SKU);
CREATE INDEX IDX_ORDEN_CLIENTE ON Orden_Venta(Cliente_Id);
CREATE INDEX IDX_DV_ORDEN ON Detalle_Venta(Orden_Id);

-- ----------------------------------------------------------
-- 3) DATOS DE EJEMPLO (INSERTS) - 10 registros por tabla
-- Nota: se usan las secuencias para los IDs primarios cuando corresponde
-- ----------------------------------------------------------

-- CATEGORIA (10)
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Computadoras', 'Laptops, PCs y accesorios');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Celulares', 'Smartphones y accesorios');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Audio', 'Auriculares y parlantes');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Redes', 'Routers y switches');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Almacenamiento', 'SSD, HDD y pendrives');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Periféricos', 'Teclados y mouses');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Impresión', 'Impresoras y tinta');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Fotografía', 'Cámaras y lentes');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Software', 'Licencias y suscripciones');
INSERT INTO Categoria (Categoria_Id, Nombre, Descripcion) VALUES (seq_categoria.NEXTVAL, 'Gadgets', 'Dispositivos y accesorios innovadores');

-- PROVEEDOR (10)
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'TechSupply S.A.', 'María Gómez', 'contacto@techsupply.com', '999100001', 'Av. Industria 100');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'Distribuciones Peru', 'Luis Paredes', 'ventas@distperu.com', '999100002', 'Calle Comercio 45');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'AudioWorld', 'Carlos Ruiz', 'info@audioworld.com', '999100003', 'Jr. Sonido 12');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'RedesGlobal', 'Ana Torres', 'soporte@redesglobal.com', '999100004', 'Av. Red 77');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'StoragePlus', 'Pablo Iglesias', 'storage@storageplus.com', '999100005', 'Parque Tec 9');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'Perifericos SAS', 'Sofia Linares', 'contact@perifericos.com', '999100006', 'Zona Industrial 3');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'Imprenta Express', 'Diego Molina', 'ventas@imprenta.com', '999100007', 'Av. Impresion 5');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'FotoGear', 'Elena Rojas', 'info@fotogear.com', '999100008', 'Calle Foto 88');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'SoftLicenses', 'Andrés Peña', 'licencias@soft.com', '999100009', 'Edif. Software 2');
INSERT INTO Proveedor (Proveedor_Id, Razon_Social, Contacto, Email, Telefono, Direccion) VALUES (seq_proveedor.NEXTVAL, 'GadgetHouse', 'Rosa Diaz', 'contact@gadgethouse.com', '999100010', 'Centro Gadgets 1');

-- PRODUCTO (10)
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-LAP-001', 'Laptop UltraFast 14"', 'Laptop 14 pulgadas i5, 8GB RAM, 512GB SSD', 2599.00, 15, 1, 1, DATE '2022-10-01');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-SM-001', 'Smartphone XPro', '6.5'' AMOLED, 8GB RAM, 128GB', 1299.90, 30, 2, 2, DATE '2023-01-15');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-AU-001', 'Auriculares NoiseFree', 'Inalámbricos con ANC', 199.50, 50, 3, 3, DATE '2021-11-05');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-R-001', 'Router Gigabit AC', 'Wi-Fi 6, 4 puertos LAN', 349.00, 25, 4, 4, DATE '2022-06-21');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-SSD-001', 'SSD 1TB NVMe', 'Alto rendimiento NVMe 1TB', 489.00, 40, 5, 5, DATE '2022-08-30');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-KEY-001', 'Teclado Mecánico', 'Switch azul, retroiluminado', 149.99, 60, 6, 6, DATE '2021-09-10');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-PRT-001', 'Impresora 3en1', 'Láser, copia y escaneo', 899.00, 10, 7, 7, DATE '2020-12-05');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-CAM-001', 'Cámara Mirrorless', '24MP, lente 18-55 kit', 2199.00, 8, 8, 8, DATE '2023-03-02');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-SW-001', 'Antivirus Pro', 'Licencia 1 año para 1 PC', 59.90, 999, 9, 9, DATE '2021-05-12');
INSERT INTO Producto (Producto_Id, SKU, Nombre, Descripcion, Precio, Stock, Categoria_Id, Proveedor_Id, Fecha_alta)
VALUES (seq_producto.NEXTVAL, 'PROD-GAD-001', 'Smartwatch Lite', 'Monitor de actividad', 249.90, 45, 10, 10, DATE '2022-02-18');

-- COMPRA (10) - pedidos a proveedores
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 1, DATE '2023-01-05', 5000.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 2, DATE '2023-02-10', 3000.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 3, DATE '2023-03-03', 1500.00, 'PENDIENTE');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 4, DATE '2023-03-20', 2500.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 5, DATE '2023-04-01', 8000.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 6, DATE '2023-04-10', 1200.00, 'PENDIENTE');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 7, DATE '2023-05-05', 2200.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 8, DATE '2023-05-20', 4300.00, 'RECIBIDO');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 9, DATE '2023-06-01', 600.00, 'PENDIENTE');
INSERT INTO Compra (Compra_Id, Proveedor_Id, Fecha_compra, Total_compra, Estado) VALUES (seq_compra.NEXTVAL, 10, DATE '2023-06-10', 980.00, 'RECIBIDO');

-- DETALLE_COMPRA (10)
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 1, 1, 5, 2500.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 2, 2, 10, 1200.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 3, 3, 20, 180.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 4, 4, 8, 340.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 5, 5, 15, 480.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 6, 6, 12, 140.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 7, 7, 5, 880.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 8, 8, 6, 2100.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 9, 9, 50, 55.00);
INSERT INTO Detalle_Compra (DetalleCompra_Id, Compra_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_compra.NEXTVAL, 10, 10, 20, 240.00);

-- CLIENTE (10)
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Ana', 'Pérez', 'ana.perez@example.com', '999000001', DATE '2021-01-10');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Luis', 'Ramírez', 'luis.ramirez@example.com', '999000002', DATE '2021-03-02');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Carlos', 'Mendez', 'carlos.m@example.com', '999000003', DATE '2020-07-21');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Laura', 'Ruiz', 'laura.ruiz@example.com', '999000004', DATE '2020-09-10');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Alberto', 'Flores', 'alberto.f@example.com', '999000005', DATE '2019-11-30');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Lucia', 'Hidalgo', 'lucia.h@example.com', '999000006', DATE '2022-02-14');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Marcos', 'Varela', 'marcos.v@example.com', '999000007', DATE '2022-05-18');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Sofia', 'Peña', 'sofia.p@example.com', '999000008', DATE '2023-01-20');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Diego', 'Luna', 'diego.l@example.com', '999000009', DATE '2023-02-11');
INSERT INTO Cliente (Cliente_Id, Nombre, Apellido, Email, Telefono, Fecha_registro) VALUES (seq_cliente.NEXTVAL, 'Lorena', 'Castillo', 'lorena.c@example.com', '999000010', DATE '2023-03-08');

-- DIRECCION_CLIENTE (10)
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 1, 'Av. Central 123', 'Lima', 'Perú', '15001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 2, 'Calle Falsa 456', 'Lima', 'Perú', '15002', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 3, 'Jr. Comercio 12', 'Arequipa', 'Perú', '04001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 4, 'Av. Siempre Viva 7', 'Trujillo', 'Perú', '13001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 5, 'Calle Luna 90', 'Lima', 'Perú', '15003', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 6, 'Av. Sol 200', 'Cusco', 'Perú', '08001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 7, 'Jr. Paz 45', 'Piura', 'Perú', '20001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 8, 'Calle Mar 33', 'Ica', 'Perú', '11001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 9, 'Av. Norte 10', 'Chiclayo', 'Perú', '14001', 'S');
INSERT INTO Direccion_Cliente (Direccion_Id, Cliente_Id, Direccion, Ciudad, Pais, Codigo_Postal, Es_Principal) VALUES (seq_direccion_cliente.NEXTVAL, 10, 'Jr. Cultura 77', 'Huancayo', 'Perú', '12001', 'S');

-- ROL (3) y algunos extras para 10 registros (replicar roles o crear ficticios)
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'ADMIN', 'Administrador del sistema');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'VENDEDOR', 'Vendedor interno');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'CLIENTE', 'Cliente registrado');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'LOGISTICA', 'Encargado de envíos');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'CONTABILIDAD', 'Encargado financiero');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'SOPORTE', 'Soporte técnico');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'MARKETING', 'Marketing y ventas');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'BODEGA', 'Personal de bodega');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'ANALITICA', 'Analista de datos');
INSERT INTO Rol (Rol_Id, Nombre_Rol, Descripcion) VALUES (seq_rol.NEXTVAL, 'AUDITORIA', 'Auditor interno');

-- EMPLEADO (10)
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Juan', 'Lopez', 'Gerente', 'juan.lopez@ecomstore.com', '998000001', DATE '2018-01-10');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'María', 'Gonzales', 'Jefa Bodega', 'maria.g@ecomstore.com', '998000002', DATE '2019-03-15');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Pedro', 'Vargas', 'Soporte', 'pedro.v@ecomstore.com', '998000003', DATE '2020-05-20');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Lucia', 'Silva', 'Analista', 'lucia.s@ecomstore.com', '998000004', DATE '2021-02-10');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Diego', 'Marin', 'Contador', 'diego.m@ecomstore.com', '998000005', DATE '2017-11-01');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Sofia', 'Romero', 'Marketing', 'sofia.r@ecomstore.com', '998000006', DATE '2022-06-12');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Carlos', 'Mora', 'Logística', 'carlos.m@ecomstore.com', '998000007', DATE '2020-09-09');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Ana', 'Vargas', 'Atención', 'ana.v@ecomstore.com', '998000008', DATE '2021-12-01');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Mario', 'Paredes', 'Desarrollador', 'mario.p@ecomstore.com', '998000009', DATE '2019-08-20');
INSERT INTO Empleado (Empleado_Id, Nombre, Apellido, Cargo, Email, Telefono, Fecha_ingreso) VALUES (seq_empleado.NEXTVAL, 'Rosa', 'Quispe', 'Auditor', 'rosa.q@ecomstore.com', '998000010', DATE '2016-04-14');

-- USUARIO (10) - asociamos algunos a empleados y clientes
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'admin', 'admin_hash', NULL, 1, 1, DATE '2018-01-10');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'vendedor1', 'vend1_hash', NULL, 2, 2, DATE '2019-03-15');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'cliente_ana', 'cli_ana_hash', 1, NULL, 3, DATE '2021-01-11');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'soporte1', 'soporte_hash', NULL, 3, 6, DATE '2020-05-21');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'mkt1', 'mkt_hash', NULL, 6, 7, DATE '2022-06-12');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'bodega1', 'bodega_hash', NULL, 2, 8, DATE '2019-03-16');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'conta1', 'conta_hash', NULL, 5, 5, DATE '2017-11-02');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'analista1', 'ana_hash', NULL, 4, 9, DATE '2021-02-11');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'auditor1', 'aud_hash', NULL, 10, 10, DATE '2016-04-15');
INSERT INTO Usuario (Usuario_Id, Usuario_Login, Contrasena, Cliente_Id, Empleado_Id, Rol_Id, Fecha_creacion) VALUES (seq_usuario.NEXTVAL, 'cliente_luis', 'cli_luis_hash', 2, NULL, 3, DATE '2021-03-03');

-- ORDEN_VENTA (10)
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 1, DATE '2023-01-10', 1, 'COMPLETADO', 50.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 2, DATE '2023-01-12', 2, 'COMPLETADO', 1299.90);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 3, DATE '2023-02-05', 2, 'COMPLETADO', 24.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 4, DATE '2023-02-20', 3, 'COMPLETADO', 349.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 5, DATE '2023-03-15', 1, 'COMPLETADO', 30.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 6, DATE '2023-03-16', 2, 'COMPLETADO', 25.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 7, DATE '2023-04-01', 1, 'PENDIENTE', 17.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 8, DATE '2023-04-10', 3, 'EN_CAMINO', 32.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 9, DATE '2023-05-05', 2, 'COMPLETADO', 22.00);
INSERT INTO Orden_Venta (Orden_Id, Cliente_Id, Fecha_venta, Forma_de_Pago, Estado, Total_Estimado) VALUES (seq_ordenventa.NEXTVAL, 10, DATE '2023-05-20', 2, 'COMPLETADO', 199.90);

-- DETALLE_VENTA (10)
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 1, 1, 1, 2599.00);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 2, 2, 1, 1299.90);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 3, 3, 2, 199.50);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 4, 4, 1, 349.00);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 5, 5, 1, 489.00);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 6, 6, 2, 149.99);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 7, 7, 1, 899.00);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 8, 8, 1, 2199.00);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 9, 9, 4, 59.90);
INSERT INTO Detalle_Venta (DetalleVenta_Id, Orden_Id, Producto_Id, Cantidad, Precio_Unitario) VALUES (seq_detalle_venta.NEXTVAL, 10, 10, 1, 249.90);

-- PAGO (10)
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 1, DATE '2023-01-10', 50.00, 'EFECTIVO', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 2, DATE '2023-01-12', 1299.90, 'TARJETA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 3, DATE '2023-02-05', 24.00, 'TARJETA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 4, DATE '2023-02-20', 349.00, 'TRANSFERENCIA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 5, DATE '2023-03-15', 30.00, 'EFECTIVO', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 6, DATE '2023-03-16', 25.00, 'TARJETA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 7, DATE '2023-04-01', 17.00, 'EFECTIVO', 'PENDIENTE');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 8, DATE '2023-04-10', 32.00, 'TRANSFERENCIA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 9, DATE '2023-05-05', 22.00, 'TARJETA', 'COMPLETADO');
INSERT INTO Pago (Pago_Id, Orden_Id, Fecha_Pago, Monto, Metodo_Pago, Estado) VALUES (seq_pago.NEXTVAL, 10, DATE '2023-05-20', 199.90, 'TARJETA', 'COMPLETADO');

-- ENVIO (10)
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 1, DATE '2023-01-11', DATE '2023-01-13', 'DHL', 'TRK0001', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 2, DATE '2023-01-13', DATE '2023-01-15', 'UPS', 'TRK0002', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 3, DATE '2023-02-06', DATE '2023-02-08', 'SERPOST', 'TRK0003', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 4, DATE '2023-02-21', DATE '2023-02-25', 'DHL', 'TRK0004', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 5, DATE '2023-03-16', DATE '2023-03-18', 'MRW', 'TRK0005', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 6, DATE '2023-03-17', DATE '2023-03-20', 'DHL', 'TRK0006', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 7, DATE '2023-04-02', DATE '2023-04-05', 'SERPOST', 'TRK0007', 'EN_CAMINO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 8, DATE '2023-04-11', DATE '2023-04-13', 'UPS', 'TRK0008', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 9, DATE '2023-05-06', DATE '2023-05-10', 'MRW', 'TRK0009', 'ENTREGADO');
INSERT INTO Envio (Envio_Id, Orden_Id, Fecha_Salida, Fecha_Entrega, Transportista, Tracking, Estado_Envio) VALUES (seq_envio.NEXTVAL, 10, DATE '2023-05-21', DATE '2023-05-24', 'DHL', 'TRK0010', 'ENTREGADO');

-- DEVOLUCION (10)
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 1, 1, DATE '2023-01-20', 'Defecto', 'PROCESANDO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 2, 2, DATE '2023-02-01', 'No conforme', 'RESUELTO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 3, NULL, DATE '2023-02-15', 'Cancelación', 'RESUELTO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 4, 4, DATE '2023-03-10', 'Daño en tránsito', 'PROCESANDO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 5, 5, DATE '2023-03-25', 'Error en modelo', 'RESUELTO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 6, 6, DATE '2023-04-05', 'Insatisfacción', 'PROCESANDO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 7, 7, DATE '2023-04-20', 'Accesorio faltante', 'RESUELTO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 8, NULL, DATE '2023-05-01', 'Cambio de opinión', 'RESUELTO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 9, 9, DATE '2023-05-12', 'Defecto', 'PROCESANDO');
INSERT INTO Devolucion (Devolucion_Id, Orden_Id, DetalleVenta_Id, Fecha_Devolucion, Motivo, Estado) VALUES (seq_devolucion.NEXTVAL, 10, 10, DATE '2023-06-01', 'Producto distinto', 'PROCESANDO');

-- AUDITORIA (10)
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 1, DATE '2023-01-10', 'Orden_Venta', 'CREAR', 'Se creó la orden 1');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 2, DATE '2023-01-12', 'Orden_Venta', 'PAGAR', 'Pago recibido orden 2');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 3, DATE '2023-02-05', 'Cliente', 'CREAR', 'Cliente 3 registrado');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 4, DATE '2023-02-20', 'Envio', 'ACTUALIZAR', 'Envio 4 en tránsito');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 5, DATE '2023-03-15', 'Producto', 'STOCK', 'Ajuste de stock producto 5');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 6, DATE '2023-03-20', 'Compra', 'RECEPCION', 'Compra 4 recepcionada');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 7, DATE '2023-04-01', 'Usuario', 'CREAR', 'Usuario soporte creado');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 8, DATE '2023-04-10', 'Pago', 'REEMBOLSO', 'Reembolso orden 8');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 9, DATE '2023-05-05', 'Devolucion', 'CREAR', 'Devolucion 9 registrada');
INSERT INTO Auditoria (Auditoria_Id, Usuario_Id, Fecha_Accion, Entidad, Accion, Descripcion) VALUES (seq_auditoria.NEXTVAL, 10, DATE '2023-05-20', 'Orden_Venta', 'CERRAR', 'Orden 10 completada');




SELECT Nombre AS Titulo, Precio
FROM Producto
WHERE EXTRACT(YEAR FROM Fecha_Alta) < 2000
  AND Precio > 15.00
ORDER BY Nombre;



SELECT Nombre, Email
FROM Cliente
WHERE UPPER(SUBSTR(Nombre, 1, 1)) IN ('A', 'L');



SELECT COUNT(*) AS Total_Ventas
FROM Orden_Venta;


SELECT 
    CASE Forma_de_Pago
        WHEN 1 THEN 'Efectivo'
        WHEN 2 THEN 'Tarjeta'
        WHEN 3 THEN 'Transferencia'
        WHEN 4 THEN 'Pago Móvil'
    END AS Forma_Pago,
    COUNT(*) AS Total_Ventas
FROM Orden_Venta
GROUP BY Forma_de_Pago
HAVING COUNT(*) > 2
ORDER BY Total_Ventas DESC;


SELECT 
    C.Nombre || ' ' || C.Apellido AS Cliente,
    O.Fecha_Venta,
    P.Nombre AS Producto
FROM Orden_Venta O
JOIN Detalle_Venta DV ON O.Orden_Id = DV.Orden_Id
JOIN Producto P ON DV.Producto_Id = P.Producto_Id
JOIN Cliente C ON O.Cliente_Id = C.Cliente_Id
ORDER BY O.Fecha_Venta DESC;


SELECT 
    PR.Razon_Social AS Proveedor,
    COUNT(P.Producto_Id) AS Total_Productos
FROM Proveedor PR
LEFT JOIN Producto P ON PR.Proveedor_Id = P.Proveedor_Id
GROUP BY PR.Razon_Social
ORDER BY Total_Productos DESC;



SELECT 
    O.Orden_Id,
    O.Fecha_Venta,
    SUM(DV.Cantidad * DV.Precio_Unitario) AS Total_Recaudado
FROM Orden_Venta O
JOIN Detalle_Venta DV ON O.Orden_Id = DV.Orden_Id
GROUP BY O.Orden_Id, O.Fecha_Venta
ORDER BY O.Orden_Id;





SELECT Nombre, Apellido, Total_Gasto
FROM (
  SELECT 
    C.Nombre,
    C.Apellido,
    SUM(DV.Cantidad * DV.Precio_Unitario) AS Total_Gasto,
    RANK() OVER (ORDER BY SUM(DV.Cantidad * DV.Precio_Unitario) DESC) AS Posicion
  FROM Cliente C
  JOIN Orden_Venta O ON C.Cliente_Id = O.Cliente_Id
  JOIN Detalle_Venta DV ON O.Orden_Id = DV.Orden_Id
  GROUP BY C.Nombre, C.Apellido
)
WHERE Posicion = 1;


SELECT 
    P.Nombre AS Producto,
    AVG(DV.Cantidad) AS Cantidad_Promedio
FROM Detalle_Venta DV
JOIN Producto P ON DV.Producto_Id = P.Producto_Id
GROUP BY P.Nombre
HAVING AVG(DV.Cantidad) > (
    SELECT AVG(Cantidad) FROM Detalle_Venta
SELECT 

    

SELECT 
    PR.Razon_Social AS Proveedor,
    SUM(DV.Cantidad * DV.Precio_Unitario) AS Ingreso_Total,
    RANK() OVER (ORDER BY SUM(DV.Cantidad * DV.Precio_Unitario) DESC) AS Ranking
FROM Proveedor PR
JOIN Producto P ON PR.Proveedor_Id = P.Proveedor_Id
JOIN Detalle_Venta DV ON P.Producto_Id = DV.Producto_Id
GROUP BY PR.Razon_Social
ORDER BY Ranking;





