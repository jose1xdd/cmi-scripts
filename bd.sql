-- =========================================
-- TABLA: CensoProceso
-- =========================================
CREATE TABLE `CensoProceso` (
  `id` int NOT NULL AUTO_INCREMENT,
  `anio` int NOT NULL,
  `generadoPor` varchar(100) NOT NULL,
  `estado` enum('PENDIENTE','EN_PROGRESO','COMPLETADO','ERROR') DEFAULT 'PENDIENTE',
  `mensaje` text,
  `fechaInicio` datetime DEFAULT CURRENT_TIMESTAMP,
  `fechaFin` datetime DEFAULT NULL,
  `esPrueba` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Parcialidad
-- =========================================
CREATE TABLE `Parcialidad` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Persona
-- =========================================
CREATE TABLE `Persona` (
  `id` varchar(255) NOT NULL,
  `tipoDocumento` enum('CC','TI','RC') DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `apellido` varchar(255) DEFAULT NULL,
  `fechaNacimiento` date DEFAULT NULL,
  `parentesco` enum('PA','MA','HI','AB','SO','CU','YR','CF','HE') DEFAULT NULL,
  `sexo` enum('F','M') DEFAULT NULL,
  `profesion` varchar(255) DEFAULT NULL,
  `escolaridad` enum('PR','SE','UN','NI') DEFAULT NULL,
  `direccion` varchar(255) DEFAULT NULL,
  `telefono` varchar(255) DEFAULT NULL,
  `idParcialidad` int DEFAULT NULL,
  `fechaDefuncion` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_persona_parcialidad` (`idParcialidad`),
  CONSTRAINT `fk_persona_parcialidad`
    FOREIGN KEY (`idParcialidad`)
    REFERENCES `Parcialidad` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Familia
-- =========================================
CREATE TABLE `Familia` (
  `id` int NOT NULL AUTO_INCREMENT,
  `fechaCreacion` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` enum('ACTIVA','INACTIVA') NOT NULL DEFAULT 'ACTIVA',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: MiembroFamilia
-- =========================================
CREATE TABLE `MiembroFamilia` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `personaId` varchar(255) NOT NULL,
  `familiaId` int NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `esRepresentante` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_mf_persona` (`personaId`),
  KEY `idx_mf_familia` (`familiaId`),
  CONSTRAINT `fk_mf_persona`
    FOREIGN KEY (`personaId`)
    REFERENCES `Persona` (`id`)
    ON DELETE CASCADE,
  CONSTRAINT `fk_mf_familia`
    FOREIGN KEY (`familiaId`)
    REFERENCES `Familia` (`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Usuario
-- =========================================
CREATE TABLE `Usuario` (
  `email` varchar(255) NOT NULL,
  `personaId` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `rol` enum('admin','usuario') DEFAULT NULL,
  PRIMARY KEY (`email`),
  UNIQUE KEY `uk_usuario_persona` (`personaId`),
  CONSTRAINT `fk_usuario_persona`
    FOREIGN KEY (`personaId`)
    REFERENCES `Persona` (`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Reunion
-- =========================================
CREATE TABLE `Reunion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `titulo` varchar(255) DEFAULT NULL,
  `fecha` date DEFAULT NULL,
  `horaInicio` time DEFAULT NULL,
  `horaFinal` time DEFAULT NULL,
  `ubicacion` varchar(50) DEFAULT NULL,
  `estado` enum('PROGRAMADA','EN_CURSO','CERRADA') DEFAULT 'PROGRAMADA',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Asistencia
-- =========================================
CREATE TABLE `Asistencia` (
  `id` int NOT NULL AUTO_INCREMENT,
  `asistenteId` varchar(255) DEFAULT NULL,
  `reunionId` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_asistencia_persona` (`asistenteId`),
  KEY `idx_asistencia_reunion` (`reunionId`),
  CONSTRAINT `fk_asistencia_persona`
    FOREIGN KEY (`asistenteId`)
    REFERENCES `Persona` (`id`)
    ON DELETE CASCADE,
  CONSTRAINT `fk_asistencia_reunion`
    FOREIGN KEY (`reunionId`)
    REFERENCES `Reunion` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Publicacion
-- =========================================
CREATE TABLE `Publicacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `titulo` varchar(255) DEFAULT NULL,
  `contenido` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: Foto
-- =========================================
CREATE TABLE `Foto` (
  `id` int NOT NULL AUTO_INCREMENT,
  `publicacion_id` int DEFAULT NULL,
  `imagen` longblob,
  PRIMARY KEY (`id`),
  KEY `idx_foto_publicacion` (`publicacion_id`),
  CONSTRAINT `fk_foto_publicacion`
    FOREIGN KEY (`publicacion_id`)
    REFERENCES `Publicacion` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: CodigoRecuperacion
-- =========================================
CREATE TABLE `CodigoRecuperacion` (
  `id` int NOT NULL AUTO_INCREMENT,
  `codigo` varchar(255) DEFAULT NULL,
  `estado` tinyint(1) DEFAULT NULL,
  `emailUsuario` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_codigo_email` (`emailUsuario`),
  CONSTRAINT `fk_codigo_usuario`
    FOREIGN KEY (`emailUsuario`)
    REFERENCES `Usuario` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- =========================================
-- TABLA: CensoAnual (HISTÓRICA)
-- =========================================
CREATE TABLE `CensoAnual` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `anio` year NOT NULL,
  `personaIdOrigen` varchar(255) DEFAULT NULL,
  `tipoDocumento` enum('CC','TI','RC') DEFAULT NULL,
  `numeroDocumento` varchar(50) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `apellido` varchar(255) DEFAULT NULL,
  `fechaNacimiento` date DEFAULT NULL,
  `parentesco` enum('PA','MA','HI','AB','SO','CU','YR','CF','HE') DEFAULT NULL,
  `sexo` enum('F','M') DEFAULT NULL,
  `profesion` varchar(255) DEFAULT NULL,
  `escolaridad` enum('PR','SE','UN','NI') DEFAULT NULL,
  `direccion` varchar(255) DEFAULT NULL,
  `telefono` varchar(255) DEFAULT NULL,
  `activo` tinyint(1) DEFAULT 1,
  `fechaDefuncion` date DEFAULT NULL,
  `familiaIdOrigen` int DEFAULT NULL,
  `familiaEstado` enum('ACTIVA','INACTIVA') DEFAULT NULL,
  `familiaRepresentanteIdOrigen` varchar(255) DEFAULT NULL,
  `familiaRepresentanteNombre` varchar(255) DEFAULT NULL,
  `parcialidadNombre` varchar(255) DEFAULT NULL,
  `fechaCaptura` datetime DEFAULT CURRENT_TIMESTAMP,
  `registradoPor` varchar(255) DEFAULT NULL,
  `idCensoProceso` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_censo_anio` (`anio`),
  KEY `idx_censo_persona_origen` (`personaIdOrigen`),
  CONSTRAINT `fk_censo_proceso`
    FOREIGN KEY (`idCensoProceso`)
    REFERENCES `CensoProceso` (`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
