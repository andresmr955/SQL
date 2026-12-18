drop database skynet

CREATE DATABASE SkyNet

use SkyNet

CREATE TABLE Employes(
	no_emp INT Identity(10,10), 
	prenom_emp VARCHAR(20), 
	nom_emp VARCHAR(20), 
	fonction VARCHAR(20),
	date_embauche DATE, 
	date_naissance DATE, 
	pays VARCHAR(20)
	)


INSERT INTO Employes VALUES 
('Michel', 'Tremblay', 'Vendeur', '2020-02-03', '1970-10-12', 'Canada'),
('Olivier', 'Dupont', 'Acheteur', '2010-12-05', '1982-05-12', 'Canada'),
('Bao', 'Tran', 'Analyste', '2015-05-06', '1980-09-25', 'Corée'),
('Nathalie', 'Dagenais','Directrice', '2000-01-03', '1975-02-10', 'Canada'),
('Éric', 'Paré', 'Acheteur', '2010-05-04', '1985-02-09', 'Canada'),
('Marc', 'Bergeron', 'Vendeur', '2012-10-22', '1988-05-16', 'Canada'),
('Maxime', 'Laberge','Vendeur', '2005-12-06', '1983-12-23', 'Canada'),
('Pierre', 'Lorimier', 'Acheteur', '2002-10-16', '1984-06-24', 'Canada'),
('Valérie', 'Ward', 'Analyste', '2011-07-26', '1990-05-06', 'Canada'),
('Luc', 'Picard', 'Vendeur', '2008-12-18', '1976-11-11', 'Canada')

CREATE TABLE Fournisseurs (no_fournisseur INT , nom_fournisseur VARCHAR(20), Pays VARCHAR(20), Ville VARCHAR(20))


INSERT INTO fournisseurs(no_fournisseur, nom_fournisseur, Pays, ville) VALUES 
(10, 'Research In Motion', 'Canada', 'Waterloo'), 
(20, 'Samsung', 'Corée', 'Séoul'), 
(30, 'Apple', 'États_Unis', 'Boston')


CREATE TABLE Categories (no_categorie INT IDENTITY (100,100), nom_categorie VARCHAR(20))

INSERT INTO Categories(nom_categorie) 
VALUES ('Tablette'), ('Cellulaire'),( 'Ordinateur Portable')


CREATE TABLE Produits (no_produit INT IDENTITY(100,1), nom_produit VARCHAR(20), no_categorie INT, no_fournisseur INT, prix_unitaire MONEY, unites_commandees INT, unites_en_stock INT)

INSERT INTO Produits VALUES 
('Galaxy Tab2', 100, 20, 249, 40, 9),
('Iphone5', 200, 30, 400, 39, 102), 
('BalckBerry Curve', 200, 10, 189, 28, 23), 
('PlayBook', 100, 10, 149, 23, 56), 
('Galaxy S3', 200,20, 489, 9,81), 
('Ipad', 100, 10,499,43,13), 
('Samsung 15', 300,20,399,8,0)

CREATE TABLE Clients (no_client INT IDENTITY(10,10), nom_client VARCHAR(20), Pays VARCHAR(20), Ville VARCHAR(20))

INSERT INTO Clients VALUES
('Futur Shop', 'Canada', 'Toronto'), 
('BestBuy', 'Canada', 'Montréal'),
('BureauEnGros', 'Canada', 'Montréal'),
('ElectroHola', 'Mexique', 'Mexico')

CREATE TABLE Commandes (no_commande INT IDENTITY (1000, 1), no_client INT, date_envoi DATE, date_commande DATE, ville_livraison VARCHAR(20), pays_livraison VARCHAR(20), code_postal_livraison VARCHAR(20), no_employe INT, a_livrer_avant DATE)

INSERT INTO Commandes VALUES
(30,'2020-02-06','2020-01-02','Montréal','Canada','H7R4Y8',3,'2020-02-08'),
(40,'2021-02-06','2021-02-03','Mexico','Mexique','HOLA',7,'2020-02-09'),
(20,'2020-12-02','2020-12-09','Montréal','Canada','H7R3B2',1,'2020-12-03'),
(10,'2021-01-22','2021-02-22','Toronto','Canada','H7R2G1',2,'2021-01-25')

CREATE TABLE Details_commandes
(
no_commande		INT,
no_produit		INT,
prix_unitaire	MONEY,
quantite		INT
)

--Peupler la table Details_commandes
INSERT INTO Details_commandes VALUES
(1000,100,249,1),
(1000,103,149,5),
(1000,106,399,2),
(1001,103,149,8),
(1001,104,489,22),
(1002,101,400,13),
(1002,102,189,8),
(1002,105,499,5),
(1003,100,249,3),
(1003,106,399,2),
(1004,104,489,9),
(1005,103,149,24)


SELECT  COUNT( DISTINCT no_produit)
FROM Produits
WHERE no_categorie IN (100,200)

SELECT no_emp, prenom_emp, fonction FROM Employes
WHERE fonction IS NOT NULL

-- 3.	Afficher les pays de provenance de nos clients
select Pays
from Clients

-- 4.	Afficher la liste des produits dont le nom contient la lettre c

select *
from Produits
where nom_produit like '%c%'

-- 5.	Afficher le produit ayant le plus petit prix


SELECT MIN(prix_unitaire) AS PrixPetit
FROM Produits
--********************			********************
--******************** EXERCISE 2 ********************
--********************			********************

--------------------			--------------------
-------------------- TABLE 1 --------------------
--------------------			--------------------


CREATE TABLE Employe (
	no_emplo INT IDENTITY(1000, 1) CHECK (no_emplo BETWEEN 1000 AND 9999),
	nom VARCHAR(30),
	typeEmploi INT CHECK (typeEmploi IN (1,2,3,4,5,6,7,8,9))
)

-- 6.	Modification de la table Employe pour l’ajout des contraintes ci-dessous 
-- •	Clé primaire sur la colonne no_emp
-- •	Type emploi doit être l’une des valeurs : 1,2,3,4,5,6,7,8,9
-- •	La catégorie de l’employé doit être soit CON pour contractuel ou PER pour permanant.
-- •	La colonne actif n’accepte que les valeurs O ou N


CREATE TABLE Permanent (
	actif char(1) CHECK(actif IN ('O','N')),
	dateEmbauche DATE,
	salaire DECIMAL(8,2)
)

CREATE TABLE CONTRACTUEL (
	debutContrat DATE,
	dureeContrat INT
)

CREATE TABLE FIRMECONSULTANT (
	no_firme INT IDENTITY (10, 1),
	nom VARCHAR(30),

	CHECK(no_firme BETWEEN 10 AND 99)
)

INSERT INTO FIRMECONSULTANT VALUES ('dAVID')
select * from FIRMECONSULTANT
--------------------			--------------------
-------------------- TABLE 2 --------------------
--------------------			--------------------
DROP TABLE IF EXISTS TypeLocal
CREATE TABLE TypeLocal(
   no_local INT PRIMARY KEY check(no_local IN (1,2,3,4)),
   nom_local VARCHAR(20)

)


DROP TABLE IF EXISTS Local
CREATE TABLE Local (
	noLocal VARCHAR(5),
	etage VARCHAR(5),
	telephone DECIMAL(10,0),
	no_local INT  , 
	dateOccupation DATE

	FOREIGN KEY (no_local)
	REFERENCES TypeLocal(no_local)
)


CREATE TABLE CLIENT (
	noClient INT IDENTITY(10,1),
	nom varchar(30), 
	telephone DECIMAL(10,0)

)

CREATE TABLE EQUIPEMENT (
	noSerie VARCHAR(10),
	etat INT CHECK(etat IN (0,1,2,3,4)),
	commentaire VARCHAR(50)
)

--------------------			--------------------
-------------------- TABLE 3 --------------------
--------------------			--------------------

CREATE TABLE LOGICIEL (
	no_log INT IDENTITY(1000, 1) CHECK (no_log BETWEEN 1000 AND 9999),
	nom VARCHAR(30),
	version VARCHAR(10),
	no_cle VARCHAR(20),
	max_licence INT
)


CREATE TABLE TypeLogiciel (
	code_log INT IDENTITY(10, 1) CHECK(code_log BETWEEN 10 AND 99),
	description VARCHAR(30)
)

CREATE TABLE MODELEQUIPEMENT (
	no_mod INT IDENTITY(1000, 1) CHECK(no_mod BETWEEN 1000 AND 9999),
	marque VARCHAR(30),
	fabriquante VARCHAR(30)
)

CREATE TABLE TypeEquiement (
	code_Equipement INT IDENTITY(10, 99) CHECK(code_Equipement BETWEEN 10 AND 99),
	description VARCHAR(30)
)


ALTER TABLE Client ADD CONSTRAINT pk_client PRIMARY KEY(noClient);
EXEC sp_help 'Client'

ALTER TABLE FIRMECONSULTANT ADD CONSTRAINT pk_consultant PRIMARY KEY(no_firme);

-- 4. Modification de la table type_equipement pour l’ajout d’une contrainte clé primaire sur la colonne code_equ



ALTER TABLE TypeEquiement ADD CONSTRAINT pk_type_equipe PRIMARY KEY(code_Equipement)
--  5.	Modification de la table type_logiciel pour l’ajout d’une contrainte clé primaire sur la colonne code_log


ALTER TABLE TypeLogiciel ADD CONSTRAINT pk_type_logiciel PRIMARY KEY (code_log)
