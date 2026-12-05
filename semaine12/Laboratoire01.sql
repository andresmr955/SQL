
-- Limpiar si ya existen para poder reejecutar el script sin errores
IF OBJECT_ID('dbo.Inscriptions', 'U') IS NOT NULL DROP TABLE dbo.Inscriptions;
IF OBJECT_ID('dbo.Etudiants', 'U') IS NOT NULL DROP TABLE dbo.Etudiants;
IF OBJECT_ID('dbo.Cours', 'U') IS NOT NULL DROP TABLE dbo.Cours;
IF OBJECT_ID('dbo.Commandes', 'U') IS NOT NULL DROP TABLE dbo.Commandes;
IF OBJECT_ID('dbo.Clients', 'U') IS NOT NULL DROP TABLE dbo.Clients;
IF OBJECT_ID('dbo.Employes', 'U') IS NOT NULL DROP TABLE dbo.Employes;
GO

-- 1. Contexto escolar (Etudiants, Cours, Inscriptions)
CREATE TABLE dbo.Etudiants (
    EtudiantID INT IDENTITY(1,1) PRIMARY KEY,
    Nom NVARCHAR(60) NOT NULL,
    Prenom NVARCHAR(60) NOT NULL,
    Programme NVARCHAR(80) NOT NULL,
    Statut NVARCHAR(20) NOT NULL CHECK (Statut IN ('Actif', 'Inactif', 'Diplome'))
);

CREATE TABLE dbo.Cours (
    CoursID INT IDENTITY(1,1) PRIMARY KEY,
    CodeCours NVARCHAR(15) NOT NULL UNIQUE,
    Titre NVARCHAR(100) NOT NULL,
    Credits INT NOT NULL CHECK (Credits > 0)
);

CREATE TABLE dbo.Inscriptions (
    InscriptionID INT IDENTITY(1,1) PRIMARY KEY,
    EtudiantID INT NOT NULL REFERENCES dbo.Etudiants(EtudiantID),
    CoursID INT NOT NULL REFERENCES dbo.Cours(CoursID),
    Note DECIMAL(5,2) NULL CHECK (Note BETWEEN 0 AND 100),
    CONSTRAINT UQ_Etudiant_Cours UNIQUE (EtudiantID, CoursID)
);

-- 2. Contexto empleados y clientes (para seguridad, joins y agregaciones)
CREATE TABLE dbo.Employes (
    EmployeID INT IDENTITY(1,1) PRIMARY KEY,
    Nom NVARCHAR(60) NOT NULL,
    Prenom NVARCHAR(60) NOT NULL,
    Poste NVARCHAR(60) NOT NULL,
    Departement NVARCHAR(60) NOT NULL,
    Statut NVARCHAR(20) NOT NULL CHECK (Statut IN ('Actif', 'Inactif')),
    Salaire DECIMAL(10,2) NOT NULL,
    NumeroNAS CHAR(11) NOT NULL
);

CREATE TABLE dbo.Clients (
    ClientID INT IDENTITY(1,1) PRIMARY KEY,
    NomClient NVARCHAR(100) NOT NULL,
    Ville NVARCHAR(60) NOT NULL,
    Pays NVARCHAR(60) NOT NULL
);

CREATE TABLE dbo.Commandes (
    CommandeID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT NOT NULL REFERENCES dbo.Clients(ClientID),
    MontantTotal DECIMAL(10,2) NOT NULL CHECK (MontantTotal >= 0),
    DateCommande DATE NOT NULL
);
GO

-- Datos: Etudiants (14 estudiantes)
INSERT INTO dbo.Etudiants (Nom, Prenom, Programme, Statut) VALUES
(N'Tremblay', N'Marc', N'Informatique', N'Actif'),
(N'Gagnon', N'Chloe', N'Informatique', N'Actif'),
(N'Roy', N'Lucas', N'Reseaux', N'Actif'),
(N'Cote', N'Emma', N'Informatique', N'Actif'),
(N'Bouchard', N'Noah', N'Reseaux', N'Inactif'),
(N'Gauthier', N'Lea', N'Informatique', N'Actif'),
(N'Morin', N'Leo', N'Cybersecurite', N'Actif'),
(N'Lavoie', N'Maya', N'Cybersecurite', N'Actif'),
(N'Fortin', N'Liam', N'Informatique', N'Diplome'),
(N'Pelletier', N'Zoe', N'Reseaux', N'Actif'),
(N'Belanger', N'Eli', N'Cybersecurite', N'Inactif'),
(N'Levesque', N'Sofia', N'Informatique', N'Actif'),
(N'Bergeron', N'Theo', N'Reseaux', N'Actif'),
(N'Leblanc', N'Camille', N'Informatique', N'Actif');

-- Datos: Cours
INSERT INTO dbo.Cours (CodeCours, Titre, Credits) VALUES
(N'BD101', N'Bases de donnees relationnelles', 4),
(N'PROG102', N'Programmation structuree', 4),
(N'RES103', N'Administration reseau', 3),
(N'SEC104', N'Fondamentaux de securite', 3);

-- Datos: Inscriptions
INSERT INTO dbo.Inscriptions (EtudiantID, CoursID, Note) VALUES
(1, 1, 88.50), (1, 2, 91.00),
(2, 1, 94.00), (2, 2, 85.50),
(3, 3, 76.00), (3, 1, 72.50),
(4, 1, 81.00), (4, 2, 79.50),
(5, 3, 65.00),
(6, 1, 90.00), (6, 4, 87.00),
(7, 4, 92.50), (7, 1, 84.00),
(8, 4, 89.00),
(9, 1, 95.00), (9, 2, 93.00),
(10, 3, 78.00),
(11, 4, 60.00),
(12, 1, 86.50), (12, 2, 88.00),
(13, 3, 74.00),
(14, 1, 91.50), (14, 4, 83.00);

-- Datos: Employes
INSERT INTO dbo.Employes (Nom, Prenom, Poste, Departement, Statut, Salaire, NumeroNAS) VALUES
(N'Caicedo', N'Andres', N'Developpeur', N'TI', N'Actif', 72000.00, N'123-456-789'),
(N'Dubois', N'Marie', N'Analyste', N'TI', N'Actif', 68000.00, N'234-567-890'),
(N'Martin', N'Paul', N'Technicien', N'Support', N'Inactif', 49000.00, N'345-678-901'),
(N'Lemaire', N'Claire', N'Analyste', N'TI', N'Actif', 71000.00, N'456-789-012');

-- Datos: Clients y Commandes
INSERT INTO dbo.Clients (NomClient, Ville, Pays) VALUES
(N'Nordik Solutions', N'Montreal', N'Canada'),
(N'Saint-Laurent Tech', N'Montreal', N'Canada'),
(N'Capitale Services', N'Quebec', N'Canada'),
(N'Andes Export', N'Bogota', N'Colombie');

INSERT INTO dbo.Commandes (ClientID, MontantTotal, DateCommande) VALUES
(1, 1250.00, '2026-10-12'),
(1, 840.50, '2026-11-03'),
(3, 2100.00, '2026-11-15'),
(4, 3400.00, '2026-11-20');
GO

--- 1.
GO
CREATE VIEW vw_Etudiants_Actifs AS
SELECT E.EtudiantID,
       E.Nom,
       E.Prenom,
       E.Programme
FROM Etudiants E
WHERE E.Statut = 'Actif'
GO
SELECT * FROM vw_Etudiants_Actifs
WHERE Programme = 'Informatique'
-- 2. 
GO
CREATE VIEW vw_Employees_Repertoire AS
SELECT E.EmployeID, E.Nom, E.Prenom, E.Poste, E.Departement, E.Statut
FROM Employes E
GO

SELECT *
FROM vw_Employees_Repertoire 


SELECT salaire, NumeroNAS
FROM vw_Employees_Repertoire 
--- No me deja porque por seguridad no estamos mostrando informacion sensible eso es lo bueno de las vistas

-- 3.

GO 
CREATE VIEW vw_Notes_Detaillees AS
SELECT E.EtudiantID, E.Nom, E.Prenom, C.CodeCours, C.Titre, I.Note
FROM Etudiants E
INNER JOIN Inscriptions I
    ON E.EtudiantID = I.EtudiantID
INNER JOIN Cours C
    ON I.CoursID = C.CoursID
GO 
SELECT * FROM vw_Notes_Detaillees


-- 4.
GO 
CREATE VIEW vw_Moyenne_Par_Etudiant AS
SELECT  E.EtudiantID, 
        E.Nom, 
        E.Prenom, 
        COUNT(C.CoursID) AS NbCours, 
        AVG(I.Note) AS MoyenneNote
FROM Etudiants E
LEFT JOIN Inscriptions I
    ON I.EtudiantID = E.EtudiantID
LEFT JOIN Cours C
    On I.CoursID = C.CoursID
GROUP BY E.EtudiantID, E.Nom, E.Prenom
GO 

SELECT * FROM vw_Moyenne_Par_Etudiant
-- 5.

GO 
CREATE VIEW vw_Etudiants_Honneur AS
SELECT EtudiantID, Nom, Prenom, NbCours, MoyenneNote
FROM vw_Moyenne_Par_Etudiant
WHERE MoyenneNote >= 85.00 
GO 

SELECT * FROM vw_Etudiants_Honneur

-- 6. 
GO
ALTER VIEW vw_Etudiants_Actifs AS
SELECT E.EtudiantID,
       E.Nom,
       E.Prenom,
       E.Programme,
       E.Statut
FROM Etudiants E
WHERE Statut = 'Actif'
GO

SELECT * FROM vw_Etudiants_Actifs
DROP VIEW IF EXISTS vw_Etudiants_Honneur

--7. 

INSERT INTO vw_Etudiants_Actifs (
       Nom,
       Prenom,
       Programme,
       Statut) VALUES ('Marquez', 'Melodie', 'Garderie', 'Actif')
select * from Etudiants

INSERT INTO vw_Etudiants_Actifs VALUES ('Gagnon', 'Samuel', 'Reseau', 'Inactif')
select * from vw_Etudiants_Actifs

GO
ALTER VIEW vw_Etudiants_Actifs AS
SELECT E.EtudiantID,
       E.Nom,
       E.Prenom,
       E.Programme,
       E.Statut
FROM Etudiants E
WHERE Statut = 'Actif'
WITH CHECK OPTION
GO

INSERT INTO vw_Etudiants_Actifs VALUES ('Smuel', 'Negro', 'Math', 'Inactif')
select * from vw_Etudiants_Actifs

delete from Etudiants
where EtudiantID = 17

SELECT v.name AS NombreVista,
       SCHEMA_NAME(v.schema_id) AS Esquema,
       m.definition AS DefinicionSQL
FROM sys.views AS v
INNER JOIN sys.sql_modules AS m
    ON v.object_id = m.object_id
WHERE v.is_ms_shipped = 0;
GO