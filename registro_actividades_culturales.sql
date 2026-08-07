-- ============================================================
-- SISTEMA DE REGISTRO DE ACTIVIDADES CULTURALES
-- Base de datos: actividades_culturales
-- Compatible con MySQL / MariaDB (XAMPP)
-- Incluye procedimientos: INSERTAR, SELECCIONAR y ELIMINAR
-- ============================================================

DROP DATABASE IF EXISTS actividades_culturales;
CREATE DATABASE actividades_culturales
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE actividades_culturales;

-- ============================================================
-- TABLA: ORGANIZADORES
-- ============================================================
CREATE TABLE organizadores (
    id_organizador INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    correo VARCHAR(120) UNIQUE,
    institucion VARCHAR(150),
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- TABLA: PARTICIPANTES
-- ============================================================
CREATE TABLE participantes (
    id_participante INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(100) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    cedula VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    correo VARCHAR(120) UNIQUE,
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================
-- TABLA: ACTIVIDADES
-- ============================================================
CREATE TABLE actividades (
    id_actividad INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    fecha_actividad DATE NOT NULL,
    hora_actividad TIME,
    tipo_actividad ENUM(
        'Taller',
        'Conferencia',
        'Exposicion',
        'Festival',
        'Danza',
        'Musica',
        'Teatro',
        'Cine',
        'Feria',
        'Otro'
    ) NOT NULL DEFAULT 'Otro',
    lugar VARCHAR(180) NOT NULL,
    cupos INT UNSIGNED NOT NULL DEFAULT 0,
    id_organizador INT UNSIGNED NOT NULL,
    fecha_registro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_actividad_organizador
        FOREIGN KEY (id_organizador)
        REFERENCES organizadores(id_organizador)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- TABLA: PARTICIPANTES POR ACTIVIDAD
-- Relaciona participantes ordinarios con actividades.
-- ============================================================
CREATE TABLE actividad_participantes (
    id_actividad INT UNSIGNED NOT NULL,
    id_participante INT UNSIGNED NOT NULL,
    fecha_inscripcion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_actividad, id_participante),

    CONSTRAINT fk_ap_actividad
        FOREIGN KEY (id_actividad)
        REFERENCES actividades(id_actividad)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_ap_participante
        FOREIGN KEY (id_participante)
        REFERENCES participantes(id_participante)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- PROCEDIMIENTOS ALMACENADOS
-- ============================================================

DELIMITER $$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: INSERTAR ORGANIZADOR
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_insertar_organizador$$

CREATE PROCEDURE sp_insertar_organizador(
    IN p_nombres VARCHAR(100),
    IN p_apellidos VARCHAR(100),
    IN p_cedula VARCHAR(20),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(120),
    IN p_institucion VARCHAR(150)
)
BEGIN
    INSERT INTO organizadores
        (nombres, apellidos, cedula, telefono, correo, institucion)
    VALUES
        (p_nombres, p_apellidos, p_cedula, p_telefono, p_correo, p_institucion);
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: INSERTAR PARTICIPANTE
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_insertar_participante$$

CREATE PROCEDURE sp_insertar_participante(
    IN p_nombres VARCHAR(100),
    IN p_apellidos VARCHAR(100),
    IN p_cedula VARCHAR(20),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(120)
)
BEGIN
    INSERT INTO participantes
        (nombres, apellidos, cedula, telefono, correo)
    VALUES
        (p_nombres, p_apellidos, p_cedula, p_telefono, p_correo);
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: INSERTAR ACTIVIDAD
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_insertar_actividad$$

CREATE PROCEDURE sp_insertar_actividad(
    IN p_nombre VARCHAR(150),
    IN p_descripcion TEXT,
    IN p_fecha_actividad DATE,
    IN p_hora_actividad TIME,
    IN p_tipo_actividad VARCHAR(30),
    IN p_lugar VARCHAR(180),
    IN p_cupos INT UNSIGNED,
    IN p_id_organizador INT UNSIGNED
)
BEGIN
    INSERT INTO actividades
        (
            nombre,
            descripcion,
            fecha_actividad,
            hora_actividad,
            tipo_actividad,
            lugar,
            cupos,
            id_organizador
        )
    VALUES
        (
            p_nombre,
            p_descripcion,
            p_fecha_actividad,
            p_hora_actividad,
            p_tipo_actividad,
            p_lugar,
            p_cupos,
            p_id_organizador
        );
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: INSCRIBIR PARTICIPANTE EN ACTIVIDAD
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_inscribir_participante$$

CREATE PROCEDURE sp_inscribir_participante(
    IN p_id_actividad INT UNSIGNED,
    IN p_id_participante INT UNSIGNED
)
BEGIN
    DECLARE v_cupos INT UNSIGNED;
    DECLARE v_inscritos INT UNSIGNED;

    SELECT cupos
      INTO v_cupos
      FROM actividades
     WHERE id_actividad = p_id_actividad;

    IF v_cupos IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La actividad no existe.';
    END IF;

    SELECT COUNT(*)
      INTO v_inscritos
      FROM actividad_participantes
     WHERE id_actividad = p_id_actividad;

    IF v_inscritos >= v_cupos AND v_cupos > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existen cupos disponibles para esta actividad.';
    END IF;

    INSERT INTO actividad_participantes
        (id_actividad, id_participante)
    VALUES
        (p_id_actividad, p_id_participante);
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: SELECCIONAR ACTIVIDADES
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_seleccionar_actividades$$

CREATE PROCEDURE sp_seleccionar_actividades()
BEGIN
    SELECT
        a.id_actividad,
        a.nombre AS actividad,
        a.descripcion,
        a.fecha_actividad,
        a.hora_actividad,
        a.tipo_actividad,
        a.lugar,
        a.cupos,
        CONCAT(o.nombres, ' ', o.apellidos) AS organizador
    FROM actividades a
    INNER JOIN organizadores o
        ON a.id_organizador = o.id_organizador
    ORDER BY a.fecha_actividad ASC, a.hora_actividad ASC;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: SELECCIONAR PARTICIPANTES
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_seleccionar_participantes$$

CREATE PROCEDURE sp_seleccionar_participantes()
BEGIN
    SELECT
        id_participante,
        nombres,
        apellidos,
        cedula,
        telefono,
        correo,
        fecha_registro
    FROM participantes
    ORDER BY apellidos, nombres;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: SELECCIONAR ORGANIZADORES
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_seleccionar_organizadores$$

CREATE PROCEDURE sp_seleccionar_organizadores()
BEGIN
    SELECT
        id_organizador,
        nombres,
        apellidos,
        cedula,
        telefono,
        correo,
        institucion,
        fecha_registro
    FROM organizadores
    ORDER BY apellidos, nombres;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: SELECCIONAR INSCRITOS POR ACTIVIDAD
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_seleccionar_inscritos$$

CREATE PROCEDURE sp_seleccionar_inscritos(
    IN p_id_actividad INT UNSIGNED
)
BEGIN
    SELECT
        a.id_actividad,
        a.nombre AS actividad,
        p.id_participante,
        p.nombres,
        p.apellidos,
        p.cedula,
        p.telefono,
        p.correo,
        ap.fecha_inscripcion
    FROM actividad_participantes ap
    INNER JOIN actividades a
        ON ap.id_actividad = a.id_actividad
    INNER JOIN participantes p
        ON ap.id_participante = p.id_participante
    WHERE a.id_actividad = p_id_actividad
    ORDER BY p.apellidos, p.nombres;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: ELIMINAR ACTIVIDAD
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_eliminar_actividad$$

CREATE PROCEDURE sp_eliminar_actividad(
    IN p_id_actividad INT UNSIGNED
)
BEGIN
    DELETE FROM actividades
    WHERE id_actividad = p_id_actividad;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: ELIMINAR PARTICIPANTE
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_eliminar_participante$$

CREATE PROCEDURE sp_eliminar_participante(
    IN p_id_participante INT UNSIGNED
)
BEGIN
    DELETE FROM participantes
    WHERE id_participante = p_id_participante;
END$$

-- ------------------------------------------------------------
-- PROCEDIMIENTO: ELIMINAR ORGANIZADOR
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_eliminar_organizador$$

CREATE PROCEDURE sp_eliminar_organizador(
    IN p_id_organizador INT UNSIGNED
)
BEGIN
    DELETE FROM organizadores
    WHERE id_organizador = p_id_organizador;
END$$

DELIMITER ;

-- ============================================================
-- DATOS DE PRUEBA
-- Se incluyen para comprobar que la base funciona correctamente.
-- ============================================================

INSERT INTO organizadores
    (nombres, apellidos, cedula, telefono, correo, institucion)
VALUES
    ('Carlos', 'Mendoza', '0601000001', '0991111111', 'carlos.mendoza@ejemplo.com', 'Centro Cultural Municipal'),
    ('Maria', 'Vega', '0601000002', '0982222222', 'maria.vega@ejemplo.com', 'Casa de la Cultura');

INSERT INTO participantes
    (nombres, apellidos, cedula, telefono, correo)
VALUES
    ('Juan', 'Perez', '0602000001', '0993333333', 'juan.perez@ejemplo.com'),
    ('Ana', 'Gonzalez', '0602000002', '0984444444', 'ana.gonzalez@ejemplo.com'),
    ('Luis', 'Torres', '0602000003', '0975555555', 'luis.torres@ejemplo.com');

INSERT INTO actividades
    (nombre, descripcion, fecha_actividad, hora_actividad, tipo_actividad, lugar, cupos, id_organizador)
VALUES
    (
        'Taller de Danza Tradicional',
        'Actividad cultural orientada al aprendizaje de danzas tradicionales.',
        '2026-09-10',
        '10:00:00',
        'Danza',
        'Centro Cultural Municipal',
        30,
        1
    ),
    (
        'Exposicion de Arte',
        'Exposicion de obras de artistas locales.',
        '2026-09-15',
        '15:00:00',
        'Exposicion',
        'Galeria Municipal',
        50,
        2
    ),
    (
        'Festival de Musica',
        'Presentacion musical con artistas locales.',
        '2026-09-20',
        '18:00:00',
        'Musica',
        'Plaza Cultural',
        100,
        1
    );

INSERT INTO actividad_participantes
    (id_actividad, id_participante)
VALUES
    (1, 1),
    (1, 2),
    (2, 2),
    (2, 3),
    (3, 1);

-- ============================================================
-- CONSULTAS DE COMPROBACION
-- ============================================================

-- Ver actividades:
-- CALL sp_seleccionar_actividades();

-- Ver participantes:
-- CALL sp_seleccionar_participantes();

-- Ver organizadores:
-- CALL sp_seleccionar_organizadores();

-- Ver inscritos de la actividad 1:
-- CALL sp_seleccionar_inscritos(1);

-- Insertar un participante:
-- CALL sp_insertar_participante(
--     'Pedro',
--     'Ramirez',
--     '0602000004',
--     '0966666666',
--     'pedro.ramirez@ejemplo.com'
-- );

-- Insertar un organizador:
-- CALL sp_insertar_organizador(
--     'Sofia',
--     'Castillo',
--     '0601000003',
--     '0957777777',
--     'sofia.castillo@ejemplo.com',
--     'Universidad Local'
-- );

-- Insertar una actividad:
-- CALL sp_insertar_actividad(
--     'Taller de Teatro',
--     'Taller introductorio de expresion teatral.',
--     '2026-10-05',
--     '14:00:00',
--     'Teatro',
--     'Auditorio Principal',
--     40,
--     1
-- );

-- Inscribir participante:
-- CALL sp_inscribir_participante(1, 3);

-- Eliminar actividad:
-- CALL sp_eliminar_actividad(3);

-- ============================================================
-- FIN DEL SCRIPT
-- ============================================================
