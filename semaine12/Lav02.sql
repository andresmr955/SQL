
CREATE DATABASE Lab02VuesSQL;
GO
USE Lab02VuesSQL;
GO
-- Nettoyage si nécessaire
IF OBJECT_ID('dbo.Commandes', 'U') IS NOT NULL DROP TABLE dbo.Commandes;
IF OBJECT_ID('dbo.Clients', 'U') IS NOT NULL DROP TABLE dbo.Clients;
IF OBJECT_ID('dbo.Categories', 'U') IS NOT NULL DROP TABLE dbo.Categories;

-- Table Categories
CREATE TABLE dbo.Categories (
    CategorieID INT PRIMARY KEY,
    NomCategorie NVARCHAR(50) NOT NULL,
    TauxTaxe DECIMAL(5, 2) NOT NULL -- ex. 0.15 pour 15%
);

-- Table Clients
CREATE TABLE dbo.Clients (
    ClientID INT PRIMARY KEY,
    NomComplet NVARCHAR(100) NOT NULL,
    Courriel NVARCHAR(120) NULL,
    DateInscription DATE NOT NULL
);

-- Table Commandes
CREATE TABLE dbo.Commandes (
    CommandeID INT PRIMARY KEY,
    ClientID INT NOT NULL REFERENCES dbo.Clients(ClientID),
    CategorieID INT NOT NULL REFERENCES dbo.Categories(CategorieID),
    MontantHT DECIMAL(10, 2) NOT NULL,
    Quantite INT NOT NULL,
    DateCommande DATETIME2 NOT NULL,
    DateLivraison DATETIME2 NULL
);

-- Données Categories
INSERT INTO dbo.Categories (CategorieID, NomCategorie, TauxTaxe) VALUES
(1, N'Logiciels', 0.15),
(2, N'Matériel', 0.15),
(3, N'Services', 0.05);

-- Données Clients (inclut des cas limites pour CHARINDEX, LEFT, SUBSTRING, NULLIF)
INSERT INTO dbo.Clients (ClientID, NomComplet, Courriel, DateInscription) VALUES
(1, N'Camille Bouchard', N'camille.bouchard@exemple.ca', '2024-03-15'),
(2, N'Lucas Gagnon', N'lucas.gagnon@entreprise.org', '2025-01-10'),
(3, N'Sofia Roy', N'adresse_sans_arobase', '2025-06-22'),
(4, N'Marc-Antoine Tremblay', N'', '2026-02-01'),
(5, N'Élodie Côté', NULL, '2026-09-05');

-- Données Commandes
INSERT INTO dbo.Commandes (CommandeID, ClientID, CategorieID, MontantHT, Quantite, DateCommande, DateLivraison) VALUES
(101, 1, 1, 200.00, 2, '2026-01-12 09:30:00', '2026-01-14 14:00:00'),
(102, 1, 2, 450.00, 1, '2026-02-05 11:15:00', '2026-02-09 16:45:00'),
(103, 2, 3, 800.00, 4, '2026-03-20 08:00:00', '2026-03-21 10:30:00'),
(104, 3, 2, 150.00, 3, '2026-07-18 15:20:00', NULL),
(105, 4, 1, 300.00, 1, '2026-10-10 13:45:00', '2026-10-12 09:00:00'),
(106, 2, 1, 500.00, 5, '2026-11-25 10:10:00', '2026-11-26 17:00:00');

-- 3.1 Vues avec jointures
-- Exercice 1 — Vue simple avec INNER JOIN

GO
CREATE VIEW vw_CommandesClients AS
SELECT Co.CommandeID, 
        Cl.NomComplet, 
        Co.MontantHT,
        Co.DateCommande
FROM Clients Cl
INNER JOIN Commandes Co
    ON Cl.ClientID = Co.ClientID
GO
-- Exercice 2 — Vue multi-tables (INNER JOIN sur 3 tables)
GO 
CREATE VIEW vw_DetailCommandes AS
SELECT Co.CommandeID, Cl.NomComplet, Ca.NomCategorie, Co.Quantite, Co.MontantHT
FROM Clients Cl
INNER JOIN Commandes Co
    ON Cl.ClientID = Co.ClientID
INNER JOIN Categories Ca
    ON Co.CategorieID = Ca.CategorieID
GO

-- Exercice 3 — Filtrage et tri dans une vue avec jointure
GO 
CREATE VIEW vw_ResumeParClient AS
SELECT Co.CommandeID, Co.ClientID, Ca.NomCategorie, Co.MontantHT, Co.DateCommande
FROM Commandes Co
INNER JOIN Categories Ca
    On Co.CategorieID = Ca.CategorieID
WHERE Ca.NomCategorie = 'Matériel'
GO

-- 3.2 Vues avec agrégations
-- Exercice 1 — Agrégation par client (COUNT, SUM, GROUP BY)

GO 
CREATE VIEW vw_ResumeParClient AS
SELECT Cl.ClientID, 
        Cl.NomComplet, 
        COUNT(Co.CommandeID) AS TotalCommande,
        SUM(Co.MontantHT) AS TotalHT
FROM Clients Cl
LEFT JOIN Commandes Co
    ON Cl.ClientID = Co.ClientID
GROUP BY Cl.ClientID, Cl.NomComplet
GO
--Left join porque debemos garantizar mostrar los clientes que no tienen comandas
-- Exercice 2 — Statistiques par catégorie (AVG, MIN, MAX)

GO 
CREATE VIEW vw_StatsParCategorie AS
SELECT Ca.NomCategorie, 
        AVG(Co.MontantHT) AS MontantMoyenHT,
        Max(Co.MontantHT) AS MontantMax,
        Min(Co.MontantHT) AS MontantMin
FROM Categories Ca
INNER JOIN Commandes Co
    ON Ca.CategorieID = Co.CategorieID
GROUP BY Ca.NomCategorie
GO

-- Exercice 3 — Filtrage des groupes avec HAVING
GO
CREATE VIEW vw_ClientsActifs AS
SELECT Cl.ClientID, Cl.NomComplet
FROM Clients Cl
INNER JOIN Commandes Co
    ON Cl.ClientID = Co.ClientID
GROUP BY Cl.ClientID, Cl.NomComplet
HAVING SUM(Co.MontantHT) >= 400
GO 

-- 3.3 Vues avec calculs et colonnes dérivées

--  3.3.1 Calculs arithmétiques

GO 
CREATE VIEW vw_EcartBudget AS
SELECT (Co.MontantHT / NULLIF(Co.Quantite , 0)) AS PrixUnitaireHT,
        (Co.MontantHT * (1 + Ca.TauxTaxe)) AS MontantTTC
FROM Commandes Co
INNER JOIN Categories Ca
    ON Co.CategorieID = Ca.CategorieID
GO

-- Exercice 2 — Écart par rapport à un budget cible
GO
CREATE VIEW vw_EcartBudget AS
SELECT ROUND((Co.MontantHT - 500) * 100, 2) AS EcartBudget  
FROM Commandes Co
GO

-- Exercice 3 — Valeur totale pondérée avec NULLIF

GO
CREATE VIEW vw_RatioMontantQuantite AS
SELECT (Co.MontantHT / NULLIF(Co.Quantite, 0)) AS MontantParUnite
FROM  Commandes Co
GO

-- 3.3.2 Manipulations de chaînes (NULLIF, LEFT, CHARINDEX, SUBSTRING)
-- Exercice 1 — Extraction sécurisée du préfixe avant @ (NULLIF, CHARINDEX, LEFT)

GO 
CREATE VIEW vw_UtilisateurCourriel AS
SELECT  Cl.ClientID, Cl.NomComplet, Cl.Courriel, NULLIF(LEFT(Cl.Courriel, CHARINDEX('@', Cl.Courriel) - 1), 0) AS IdentifiantAvantArobase
FROM Clients Cl
GO


-- Exercice 2 — Extraction du domaine après @ (CHARINDEX, SUBSTRING, LEN)
-- Crée une vue nommée dbo.vw_DomaineCourriel sur dbo.Clients qui extrait le nom de domaine situé après le caractère @ (ex. exemple.ca) à l'aide de CHARINDEX et SUBSTRING, 
-- en retournant NULL lorsque @ est absent ou que le courriel est vide/NULL.

GO
CREATE VIEW vw_DomainCourriel AS
SELECT SUBSTRING(Cl.courriel, NULLIF(CHARINDEX('@', Cl.courriel), 0) + 1, LEN(Cl.courriel) ) AS Domain
FROM Clients Cl  
GO
select * from clients
--Exercice 3 — Initiales et sous-chaîne du nom (LEFT, SUBSTRING, CHARINDEX)
-- Crée une vue nommée dbo.vw_InitialesClients sur dbo.Clients qui extrait la première lettre du prénom avec LEFT(NomComplet, 1) et la première lettre du nom de famille située après le premier espace avec SUBSTRING et 
-- CHARINDEX (en gérant le cas où il n'y a pas d'espace avec NULLIF ou CASE).

GO 
CREATE VIEW vw_InitialesClients 
SELECT  LEFT(Cl.NomComplet, 1) AS PremierLetreDuNom, 
        SUBSTRING(Cl.NomComplet, NULLIF(CHARINDEX(' ', Cl.NomComplet) + 1, 0),1 ) AS PremierLettreDuPrenom 
FROM Clients Cl
GO

-- La diferencia es que esta tiene espacio
SELECT  LEFT(Cl.NomComplet, 1) AS PremierLetreDuNom, 
        SUBSTRING(Cl.NomComplet, NULLIF(CHARINDEX(' ', Cl.NomComplet), 0),2 ) AS PremierLettreDuPrenom 
FROM Clients Cl
GO

Select cl.NomComplet, CHARINDEX(' ', Cl.NomComplet)
FROM Clients Cl
GO


-- 3.3.3 Manipulations de dates
-- Exercice 1 — Année, mois et nom du mois de commande
-- Crée une vue nommée dbo.vw_CalendrierCommandes sur dbo.Commandes qui extrait AnneeCommande (YEAR), MoisCommande (MONTH) et NomMois (DATENAME(MONTH, DateCommande)).

-- Exercice 2 — Délai de livraison en jours (DATEDIFF)
--Crée une vue nommée dbo.vw_DelaiLivraison sur dbo.Commandes qui calcule le nombre de jours entre DateCommande et DateLivraison (DATEDIFF(DAY, DateCommande, DateLivraison)) 
-- ainsi qu'un indicateur indiquant si la commande est livrée ou en attente (DateLivraison IS NULL).

-- Exercice 3 — Ancienneté du client et projection de date (DATEDIFF, DATEADD)
-- Crée une vue nommée dbo.vw_AncienneteClients sur dbo.Clients qui calcule l'ancienneté en jours depuis DateInscription 
-- (DATEDIFF(DAY, DateInscription, GETDATE())) et ajoute 1 an à la date d'inscription (DATEADD(YEAR, 1, DateInscription)) comme date de renouvellement.

-- 3.4 Vues imbriquées et performance
-- Exercice 1 — Vue construite sur une autre vue (2 niveaux)
-- Crée une vue de base dbo.vw_BaseVentes joignant Commandes et Categories avec MontantTTC.

-- Crée une seconde vue dbo.vw_SyntheseAnnuelleVentes qui interroge dbo.vw_BaseVentes et agrège TotalTTC par année (YEAR(DateCommande)).

-- Exercice 2 — Chaîne de 3 vues imbriquées et inspection du plan/texte
-- Construis une troisième vue dbo.vw_TopAnneesVentes au-dessus de dbo.vw_SyntheseAnnuelleVentes qui filtre les années où TotalTTC > 500. 
-- Observe comment SQL Server développe la requête finale et explique pourquoi empiler trop de vues peut alourdir la lecture ou introduire des jointures superflues.

-- Exercice 3 — Impact de la suppression d'une vue intermédiaire
-- Teste ce qui se produit lorsqu'une vue intermédiaire est modifiée ou supprimée :

-- Vérifie l'état de dbo.vw_TopAnneesVentes lorsqu'elle dépend de dbo.vw_SyntheseAnnuelleVentes.

--- Supprime dbo.vw_SyntheseAnnuelleVentes (DROP VIEW dbo.vw_SyntheseAnnuelleVentes) puis interroge dbo.vw_TopAnneesVentes pour observer l'erreur retournée par SQL Server. Recrée ensuite la vue intermédiaire pour rétablir l'environnement.

-- Souhaites-tu les solutions commentées pour ces exercices ou veux-tu pratiquer d'autres variantes avec NULLIF, SUBSTRING et DATEDIFF ?