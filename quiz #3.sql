

CREATE DATABASE IF NOT EXISTS sistema_lectura;
USE sistema_lectura;



CREATE TABLE escritor (
    id_escritor INT AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    pais_origen VARCHAR(50),
    PRIMARY KEY (id_escritor)
) ENGINE=InnoDB;

CREATE TABLE editorial_libros (
    id_editorial INT AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    pais VARCHAR(50),
    PRIMARY KEY (id_editorial)
) ENGINE=InnoDB;

CREATE TABLE genero (
    id_genero INT AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    PRIMARY KEY (id_genero)
) ENGINE=InnoDB;

CREATE TABLE lector (
    id_lector INT AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    fecha_registro DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_lector)
) ENGINE=InnoDB;



CREATE TABLE obra (
    id_obra INT AUTO_INCREMENT,
    titulo VARCHAR(150) NOT NULL,
    anio YEAR,
    id_escritor INT NOT NULL,
    id_editorial INT NOT NULL,
    PRIMARY KEY (id_obra),

    CONSTRAINT fk_obra_escritor
        FOREIGN KEY (id_escritor)
        REFERENCES escritor(id_escritor)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_obra_editorial
        FOREIGN KEY (id_editorial)
        REFERENCES editorial_libros(id_editorial)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;



CREATE TABLE obra_genero (
    id_obra INT,
    id_genero INT,

    PRIMARY KEY (id_obra, id_genero),

    CONSTRAINT fk_og_obra
        FOREIGN KEY (id_obra)
        REFERENCES obra(id_obra)
        ON DELETE CASCADE,

    CONSTRAINT fk_og_genero
        FOREIGN KEY (id_genero)
        REFERENCES genero(id_genero)
        ON DELETE RESTRICT
) ENGINE=InnoDB;



CREATE TABLE prestamo_libro (
    id_prestamo INT AUTO_INCREMENT,
    id_lector INT NOT NULL,
    fecha_salida DATE NOT NULL,
    PRIMARY KEY (id_prestamo),

    CONSTRAINT fk_prestamo_lector
        FOREIGN KEY (id_lector)
        REFERENCES lector(id_lector)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE detalle_prestamo_libro (
    id_detalle INT AUTO_INCREMENT,
    id_prestamo INT NOT NULL,
    id_obra INT NOT NULL,
    fecha_entrega DATE,

    PRIMARY KEY (id_detalle),

    UNIQUE (id_prestamo, id_obra),

    CONSTRAINT fk_detalle_prestamo
        FOREIGN KEY (id_prestamo)
        REFERENCES prestamo_libro(id_prestamo)
        ON DELETE CASCADE,

    CONSTRAINT fk_detalle_obra
        FOREIGN KEY (id_obra)
        REFERENCES obra(id_obra)
        ON DELETE RESTRICT
) ENGINE=InnoDB;



INSERT INTO escritor (nombre, pais_origen) VALUES 
('Julio Cortázar', 'Argentina'),
('Mario Vargas Llosa', 'Perú'),
('Stephen King', 'Estados Unidos'),
('J.R.R. Tolkien', 'Reino Unido'),
('Jane Austen', 'Inglaterra');

INSERT INTO editorial_libros (nombre, pais) VALUES 
('Anagrama', 'España'),
('Debolsillo', 'México'),
('Minotauro', 'Argentina'),
('HarperCollins', 'EE.UU.');

INSERT INTO genero (nombre) VALUES 
('Novela'),
('Drama'),
('Suspenso'),
('Fantasía'),
('Romance');

INSERT INTO lector (nombre, email, fecha_registro) VALUES 
('Carlos Pérez', 'carlos@mail.com', '2026-03-01'),
('Ana López', 'ana@mail.com', '2026-03-15');

INSERT INTO obra (titulo, anio, id_escritor, id_editorial) VALUES 
('Rayuela', 1963, 1, 1),
('La Ciudad y los Perros', 1963, 2, 2),
('It', 1986, 3, 4),
('El Hobbit', 1937, 4, 3),
('Orgullo y Prejuicio', 1813, 5, 1);

INSERT INTO obra_genero (id_obra, id_genero) VALUES 
(1,1),(2,2),(3,3),(4,4),(5,5);

INSERT INTO prestamo_libro (id_lector, fecha_salida) VALUES 
(1,'2026-04-05'),
(2,'2026-04-12');

INSERT INTO detalle_prestamo_libro (id_prestamo,id_obra,fecha_entrega) VALUES 
(1,1,'2026-04-20'),
(1,3,'2026-04-20'),
(2,4,NULL);

-- Listar obras
SELECT * FROM obra;

SELECT titulo, anio FROM obra;

-- Lectores recientes
SELECT * FROM lector ORDER BY fecha_registro DESC;

-- Libros con su escritor
SELECT o.titulo AS Libro, e.nombre AS Escritor
FROM obra o
JOIN escritor e ON o.id_escritor = e.id_escritor;

-- Libros con editorial
SELECT o.titulo, ed.nombre, ed.pais
FROM obra o
JOIN editorial_libros ed ON o.id_editorial = ed.id_editorial;

-- Libros con género
SELECT o.titulo, g.nombre
FROM obra o
JOIN obra_genero og ON o.id_obra = og.id_obra
JOIN genero g ON og.id_genero = g.id_genero;

-- Préstamos realizados
SELECT l.nombre, o.titulo, p.fecha_salida
FROM lector l
JOIN prestamo_libro p ON l.id_lector = p.id_lector
JOIN detalle_prestamo_libro dp ON p.id_prestamo = dp.id_prestamo
JOIN obra o ON dp.id_obra = o.id_obra;

-- Libros no devueltos
SELECT o.titulo, l.nombre, p.fecha_salida
FROM obra o
JOIN detalle_prestamo_libro dp ON o.id_obra = dp.id_obra
JOIN prestamo_libro p ON dp.id_prestamo = p.id_prestamo
JOIN lector l ON p.id_lector = l.id_lector
WHERE dp.fecha_entrega IS NULL;

-- Historial completo
SELECT p.id_prestamo, l.nombre, o.titulo, e.nombre, p.fecha_salida, dp.fecha_entrega
FROM prestamo_libro p
JOIN lector l ON p.id_lector = l.id_lector
JOIN detalle_prestamo_libro dp ON p.id_prestamo = dp.id_prestamo
JOIN obra o ON dp.id_obra = o.id_obra
JOIN escritor e ON o.id_escritor = e.id_escritor
ORDER BY p.fecha_salida DESC;

-- Cantidad de libros por género
SELECT g.nombre, COUNT(*) AS cantidad
FROM genero g
JOIN obra_genero og ON g.id_genero = og.id_genero
GROUP BY g.nombre
ORDER BY cantidad DESC;

-- Cantidad de préstamos por lector
SELECT l.nombre, COUNT(*) AS total_prestamos
FROM lector l
JOIN prestamo_libro p ON l.id_lector = p.id_lector
GROUP BY l.nombre
ORDER BY total_prestamos DESC;

-- Libros más prestados
SELECT o.titulo, COUNT(*) AS veces_prestado
FROM obra o
JOIN detalle_prestamo_libro dp ON o.id_obra = dp.id_obra
GROUP BY o.titulo
ORDER BY veces_prestado DESC
LIMIT 1;
```
