/* =====================================================================
   Mike's Motorboats - Databases 1CWK100 group coursework
   Group: Group 10     DBMS: MySQL 8.0 (InnoDB, utf8mb4)
   Members: Yuanhao Peng 21909416; Jianwei Xiong 21909428; Jiayang Lyu 21909443; Jianuo Li 21909412; Jiahao Wu 21909481
   Script order: DROP -> CREATE -> INSERT -> SELECT -> QUERIES
   Self-contained: creates its own schema, e.g.  mysql -u root -p < Group10.sql
   ===================================================================== */

CREATE DATABASE IF NOT EXISTS mikes_motorboats CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE mikes_motorboats;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS OrderLine;
DROP TABLE IF EXISTS PartOrder;
DROP TABLE IF EXISTS MaintenancePart;
DROP TABLE IF EXISTS Maintenance;
DROP TABLE IF EXISTS Reservation;
DROP TABLE IF EXISTS PriceList;
DROP TABLE IF EXISTS SupplierPart;
DROP TABLE IF EXISTS Part;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS Boat;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS BoatSize;
DROP TABLE IF EXISTS BoatClass;
DROP TABLE IF EXISTS Dealer;
DROP TABLE IF EXISTS Manufacturer;
SET FOREIGN_KEY_CHECKS = 1;

-- ============================== CREATE ================================

CREATE TABLE Manufacturer (
    ManufacturerID   INT           NOT NULL,
    ManufacturerName VARCHAR(60)   NOT NULL,
    Address          VARCHAR(120)  NOT NULL,
    Postcode         VARCHAR(10)   NULL,
    Telephone        VARCHAR(15)   NULL,
    Email            VARCHAR(60)   NOT NULL,
    CONSTRAINT pk_manufacturer PRIMARY KEY (ManufacturerID),
    CONSTRAINT uq_manufacturer_email UNIQUE (Email)
) ENGINE = InnoDB;

CREATE TABLE Dealer (
    DealerID   INT          NOT NULL,
    DealerName VARCHAR(60)  NOT NULL,
    Telephone  VARCHAR(15)  NULL,
    Address    VARCHAR(120) NOT NULL,
    Postcode   VARCHAR(10)  NULL,
    Email      VARCHAR(60)  NULL,
    CONSTRAINT pk_dealer PRIMARY KEY (DealerID),
    CONSTRAINT uq_dealer_email UNIQUE (Email)
) ENGINE = InnoDB;

CREATE TABLE BoatClass (
    ClassID   TINYINT     NOT NULL,
    ClassName VARCHAR(12) NOT NULL,
    CONSTRAINT pk_boatclass PRIMARY KEY (ClassID),
    CONSTRAINT uq_boatclass_name UNIQUE (ClassName),
    CONSTRAINT ck_boatclass_name CHECK (ClassName IN ('Sailboat','Motorboat','Rowboat'))
) ENGINE = InnoDB;

CREATE TABLE BoatSize (
    SizeID   TINYINT     NOT NULL,
    SizeName VARCHAR(12) NOT NULL,
    CONSTRAINT pk_boatsize PRIMARY KEY (SizeID),
    CONSTRAINT uq_boatsize_name UNIQUE (SizeName),
    CONSTRAINT ck_boatsize_name CHECK (SizeName IN ('Very Large','Large','Standard','Small'))
) ENGINE = InnoDB;

CREATE TABLE Customer (
    CustomerID INT          NOT NULL,
    FirstName  VARCHAR(30)  NOT NULL,
    LastName   VARCHAR(30)  NOT NULL,
    Telephone  VARCHAR(15)  NOT NULL,
    Address    VARCHAR(120) NOT NULL,
    Postcode   VARCHAR(10)  NULL,
    Email      VARCHAR(60)  NOT NULL,
    CONSTRAINT pk_customer PRIMARY KEY (CustomerID),
    CONSTRAINT uq_customer_email UNIQUE (Email)
) ENGINE = InnoDB;

CREATE TABLE Supplier (
    SupplierID   INT         NOT NULL,
    SupplierName VARCHAR(60) NOT NULL,
    Telephone    VARCHAR(15) NULL,
    Email        VARCHAR(60) NULL,
    CONSTRAINT pk_supplier PRIMARY KEY (SupplierID),
    CONSTRAINT uq_supplier_email UNIQUE (Email)
) ENGINE = InnoDB;

CREATE TABLE Part (
    PartID         INT          NOT NULL,
    PartName       VARCHAR(50)  NOT NULL,
    ManufacturerID INT          NOT NULL,
    UnitCost       DECIMAL(8,2) NOT NULL,
    StockQty       INT          NOT NULL DEFAULT 0,
    ReorderLevel   INT          NOT NULL DEFAULT 5,
    CONSTRAINT pk_part PRIMARY KEY (PartID),
    CONSTRAINT fk_part_manufacturer FOREIGN KEY (ManufacturerID)
        REFERENCES Manufacturer (ManufacturerID),
    CONSTRAINT ck_part_cost CHECK (UnitCost >= 0),
    CONSTRAINT ck_part_stock CHECK (StockQty >= 0),
    CONSTRAINT ck_part_reorder CHECK (ReorderLevel >= 0)
) ENGINE = InnoDB;

CREATE TABLE SupplierPart (
    SupplierID  INT          NOT NULL,
    PartID      INT          NOT NULL,
    SupplyPrice DECIMAL(8,2) NOT NULL,
    CONSTRAINT pk_supplierpart PRIMARY KEY (SupplierID, PartID),
    CONSTRAINT fk_sp_supplier FOREIGN KEY (SupplierID) REFERENCES Supplier (SupplierID),
    CONSTRAINT fk_sp_part     FOREIGN KEY (PartID)     REFERENCES Part (PartID),
    CONSTRAINT ck_sp_price CHECK (SupplyPrice >= 0)
) ENGINE = InnoDB;

CREATE TABLE Boat (
    BoatID         INT          NOT NULL,
    Model          VARCHAR(40)  NOT NULL,
    ClassID        TINYINT      NOT NULL,
    SizeID         TINYINT      NOT NULL,
    ManufacturerID INT          NOT NULL,
    PurchaseDate   DATE         NOT NULL,
    PurchasePrice  DECIMAL(10,2) NOT NULL,
    LastServiceDate DATE        NULL,
    SoldDate       DATE         NULL,
    SellPrice      DECIMAL(10,2) NULL,
    DealerID       INT          NULL,
    CONSTRAINT pk_boat PRIMARY KEY (BoatID),
    CONSTRAINT fk_boat_class FOREIGN KEY (ClassID) REFERENCES BoatClass (ClassID),
    CONSTRAINT fk_boat_size  FOREIGN KEY (SizeID)  REFERENCES BoatSize (SizeID),
    CONSTRAINT fk_boat_manufacturer FOREIGN KEY (ManufacturerID)
        REFERENCES Manufacturer (ManufacturerID),
    CONSTRAINT fk_boat_dealer FOREIGN KEY (DealerID) REFERENCES Dealer (DealerID),
    CONSTRAINT ck_boat_price CHECK (PurchasePrice >= 0),
    CONSTRAINT ck_boat_sale_complete CHECK (
        SoldDate IS NULL OR (SellPrice IS NOT NULL AND DealerID IS NOT NULL)),
    CONSTRAINT ck_boat_sale_date CHECK (SoldDate IS NULL OR SoldDate >= PurchaseDate)
) ENGINE = InnoDB;

CREATE TABLE PriceList (
    ClassID TINYINT      NOT NULL,
    SizeID  TINYINT      NOT NULL,
    Period  ENUM('HD','FD') NOT NULL,
    Price   DECIMAL(8,2) NOT NULL,
    CONSTRAINT pk_pricelist PRIMARY KEY (ClassID, SizeID, Period),
    CONSTRAINT fk_price_class FOREIGN KEY (ClassID) REFERENCES BoatClass (ClassID),
    CONSTRAINT fk_price_size  FOREIGN KEY (SizeID)  REFERENCES BoatSize (SizeID),
    CONSTRAINT ck_price_value CHECK (Price > 0)
) ENGINE = InnoDB;

CREATE TABLE Reservation (
    ReservationID INT          NOT NULL,
    CustomerID    INT          NOT NULL,
    RentalDate    DATE         NOT NULL,
    Days          DECIMAL(3,1) NOT NULL,
    ClassID       TINYINT      NOT NULL,
    SizeID        TINYINT      NOT NULL,
    HirePrice     DECIMAL(8,2) NOT NULL,
    Paid          CHAR(1)      NOT NULL DEFAULT 'N',
    BoatID        INT          NULL,
    ReturnDate    DATE         NULL,
    CONSTRAINT pk_reservation PRIMARY KEY (ReservationID),
    CONSTRAINT fk_res_customer FOREIGN KEY (CustomerID) REFERENCES Customer (CustomerID),
    CONSTRAINT fk_res_class    FOREIGN KEY (ClassID)    REFERENCES BoatClass (ClassID),
    CONSTRAINT fk_res_size     FOREIGN KEY (SizeID)     REFERENCES BoatSize (SizeID),
    CONSTRAINT fk_res_boat     FOREIGN KEY (BoatID)     REFERENCES Boat (BoatID),
    CONSTRAINT ck_res_days CHECK (Days > 0),
    CONSTRAINT ck_res_price CHECK (HirePrice >= 0),
    CONSTRAINT ck_res_paid CHECK (Paid IN ('Y','N')),
    CONSTRAINT ck_res_return CHECK (ReturnDate IS NULL OR (BoatID IS NOT NULL AND ReturnDate >= RentalDate)),
    CONSTRAINT uq_res_boat_date UNIQUE (BoatID, RentalDate)
) ENGINE = InnoDB;

CREATE TABLE Maintenance (
    MaintenanceID   INT          NOT NULL,
    BoatID          INT          NOT NULL,
    MaintenanceType ENUM('Service','Repair') NOT NULL,
    FaultDate       DATE         NULL,
    FaultDescription VARCHAR(80) NULL,
    ActionTaken     VARCHAR(80)  NULL,
    MaintenanceDate DATE         NOT NULL,
    Priority        TINYINT      NOT NULL DEFAULT 2,
    CONSTRAINT pk_maintenance PRIMARY KEY (MaintenanceID),
    CONSTRAINT fk_maint_boat FOREIGN KEY (BoatID) REFERENCES Boat (BoatID),
    CONSTRAINT ck_maint_priority CHECK (Priority BETWEEN 1 AND 3),
    CONSTRAINT ck_maint_service CHECK (MaintenanceType = 'Repair' OR FaultDate IS NULL)
) ENGINE = InnoDB;

CREATE TABLE MaintenancePart (
    MaintenanceID INT NOT NULL,
    PartID        INT NOT NULL,
    QuantityUsed  INT NOT NULL,
    CONSTRAINT pk_maintenancepart PRIMARY KEY (MaintenanceID, PartID),
    CONSTRAINT fk_mp_maintenance FOREIGN KEY (MaintenanceID) REFERENCES Maintenance (MaintenanceID),
    CONSTRAINT fk_mp_part        FOREIGN KEY (PartID)        REFERENCES Part (PartID),
    CONSTRAINT ck_mp_qty CHECK (QuantityUsed > 0)
) ENGINE = InnoDB;

CREATE TABLE PartOrder (
    OrderID     INT  NOT NULL,
    SupplierID  INT  NOT NULL,
    OrderDate   DATE NOT NULL,
    ExpectedDate DATE NULL,
    CONSTRAINT pk_partorder PRIMARY KEY (OrderID),
    CONSTRAINT fk_order_supplier FOREIGN KEY (SupplierID) REFERENCES Supplier (SupplierID),
    CONSTRAINT ck_order_dates CHECK (ExpectedDate IS NULL OR ExpectedDate >= OrderDate)
) ENGINE = InnoDB;

CREATE TABLE OrderLine (
    OrderID      INT  NOT NULL,
    PartID       INT  NOT NULL,
    Quantity     INT  NOT NULL,
    DeliveredQty INT  NOT NULL DEFAULT 0,
    DeliveryDate DATE NULL,
    CONSTRAINT pk_orderline PRIMARY KEY (OrderID, PartID),
    CONSTRAINT fk_ol_order FOREIGN KEY (OrderID) REFERENCES PartOrder (OrderID)
        ON DELETE CASCADE,
    CONSTRAINT fk_ol_part  FOREIGN KEY (PartID)  REFERENCES Part (PartID),
    CONSTRAINT ck_ol_qty CHECK (Quantity > 0),
    CONSTRAINT ck_ol_delivered CHECK (DeliveredQty >= 0 AND DeliveredQty <= Quantity)
) ENGINE = InnoDB;

CREATE INDEX idx_boat_class ON Boat (ClassID);
CREATE INDEX idx_boat_size ON Boat (SizeID);
CREATE INDEX idx_res_customer ON Reservation (CustomerID);
CREATE INDEX idx_res_date ON Reservation (RentalDate);
CREATE INDEX idx_res_boat ON Reservation (BoatID);
CREATE INDEX idx_maint_boat ON Maintenance (BoatID);
CREATE INDEX idx_maint_date ON Maintenance (MaintenanceDate);

-- ============================== INSERT ================================
INSERT INTO Manufacturer (ManufacturerID, ManufacturerName, Address, Postcode, Telephone, Email) VALUES
(1, 'SuperBoat', 'Unit 7 Centurion Court, Leyland', 'PR25 3UO', '01772459666', 'admin@superboat.co.uk'),
(2, 'Explorer Boats UK', 'Meadow Lane, Burscough', 'L40 0AA', '01704807654', 'admin@explorerboats.co.uk'),
(3, 'The Northwich Boat Company', 'Unit 1 Kings Lock Boatyard, Booth Lane, Middlewich', 'CW10 0JJ', '01270160160', 'admin@northwichboats.co.uk'),
(4, 'Collingwood Boat Builders', '29 Townsend Street, Liverpool', 'L5 3AA', '01513742985', 'admin@collingwoodboats.co.uk'),
(5, 'Elton Moss Boat Builders', 'Unit 4 Kings Lock Boatyard, Booth Lane, Middlewich', 'CW10 0JJ', '01270760160', 'admin@eltonmossboats.co.uk'),
(6, 'Aintree Boat Company Ltd', 'Brookfield Drive, Liverpool', 'L9 7AN', '01515239000', 'admin@aintreeboats.co.uk'),
(7, 'Braidbar Boats Ltd', 'Lord Vernons Wharf, Lyme Road Higher, Poynton', 'SK12 1TH', '01625873471', 'admin@braidbarboats.co.uk'),
(8, 'Bourne Boat Builders Ltd', 'Teddesley Road, Penkridge', 'ST19 5RP', '01785714692', 'admin@bourneboats.co.uk'),
(9, 'Stoke on Trent Boat Building Co Ltd', 'Longport Wharf, Station Street, Stoke-on-Trent', 'ST6 4NB', '01782813831', 'admin@stokeboats.co.uk'),
(10, 'MGM Boats Narrowboat Builders', '27 Mill Lane, Leicester', 'LE2 7AB', '01162640009', 'admin@mgmboats.co.uk'),
(11, 'Peel Port Boatbuilders', 'East Float Dock Road, Birkenhead', 'CH41 1AA', '01516660411', 'admin@peelportboats.co.uk'),
(12, 'Ribble Marine Engineering', 'Chain Caul Way, Preston', 'PR2 2YL', '01772890452', 'admin@ribblemarine.co.uk'),
(13, 'Trent Valley Boat Works', 'Meadow Lane, Nottingham', 'NG2 3HS', '01159870433', 'admin@trentvalleyboats.co.uk'),
(14, 'Weaver Navigation Boats', 'Navigation Road, Northwich', 'CW8 1BE', '01609870255', 'admin@weavernavboats.co.uk'),
(15, 'Shropshire Union Craft Ltd', 'Whitchurch Road, Nantwich', 'CW5 8DH', '01270910366', 'admin@shropshireunioncraft.co.uk');

INSERT INTO Dealer (DealerID, DealerName, Telephone, Address, Postcode, Email) VALUES
(1, 'Dalis Vannoort', '07574137463', '77 A828, Appin', 'PA38 4BL', 'dvannoort0@salon.com'),
(2, 'Joe''s Junk', '07365534221', '15 Back Lane, Buxton', 'SK17 6AA', 'JoesJunk@zdnet.com'),
(3, 'Hoebart Kubera', '07874051869', '4 Finedon House, Marine Parade, Littlestone', 'TN28 8QQ', 'hkubera2@who.int'),
(4, 'Eva Iacomettii', '07880072148', '9 Hartlands, Onslow Road, Newent', 'GL18 1AA', 'eiacomettii3@admin.ch'),
(5, 'Alley Pate', '07822040557', '07610 Arizona Alley', NULL, 'apate4@gnu.org'),
(6, 'Korrie Legge', '07380018233', '1076 Evesham Road, Astwood Bank', 'B96 6AA', 'klegge5@reference.com'),
(7, 'Minne Hinkens', '07978390430', '53 Balby Road, Balby', 'DN4 0RD', 'mhinkens6@smh.com.au'),
(8, 'Inigo MacAllaster', '07893419552', '1910 Farwell Plaza', NULL, 'imacallaster7@blogspot.com'),
(9, 'Linell Skeeles', '07532931207', '57 Great Russell Street, London', 'WC1B 3AA', 'lskeeles8@goo.gl'),
(10, 'Sioux Drogan', '07417098738', '75 Thomas Parsons Square, Ely', 'CB7 4AA', 'sdrogan9@dropbox.com'),
(11, 'Hugh Rawlinson', '07700912345', '18 Ashfield Road, Sale', 'M33 4AB', 'hrawlinson@boatdealers.co.uk'),
(12, 'Petra Vincze', '07811223344', '5 Wellington Quay, Leeds', 'LS1 4AP', 'pvincze@marinesales.co.uk'),
(13, 'Denby Marine Salvage', '01512340987', 'Unit 12 Huskisson Dock, Liverpool', 'L3 4BX', 'sales@denbymarine.co.uk'),
(14, 'Ottoline Fairhurst', '07900556677', '42 Bridge Street, Chester', 'CH1 1NQ', 'ofairhurst@nwboats.co.uk'),
(15, 'Wyre Boat Traders', '01253778899', 'Dock Road, Fleetwood', 'FY7 6HR', 'info@wyreboattraders.co.uk');

INSERT INTO BoatClass (ClassID, ClassName) VALUES
(1, 'Sailboat'),
(2, 'Motorboat'),
(3, 'Rowboat');

INSERT INTO BoatSize (SizeID, SizeName) VALUES
(1, 'Very Large'),
(2, 'Large'),
(3, 'Standard'),
(4, 'Small');

INSERT INTO Customer (CustomerID, FirstName, LastName, Telephone, Address, Postcode, Email) VALUES
(1, 'Dion', 'Brodnecke', '07174826351', '9 Oak Street, Liverpool', 'L1 1AA', 'dbroes1d@who.int'),
(2, 'Scarlett', 'Galley', '03260476982', '886 Northport Parkway, Liverpool', 'L2 2BB', 'scargr1c@imgur.com'),
(3, 'Sissy', 'Gadson', '04924556740', '95 Putney Road, Liverpool', 'L3 3CC', 'sgadson1b@ucoz.com'),
(4, 'Tabby', 'Minichi', '07795213673', '6 Amoth Court, Warrington', 'WA1 1DD', 'minitabc@imgur.com'),
(5, 'Nellie', 'Greenmon', '03816078215', '40 Graceland Crossing, Liverpool', 'L4 4EE', 'nelliegreen12@patch.com'),
(6, 'Hanny', 'Marsters', '07075576685', '2 Almo Trail, Liverpool', 'L5 5FF', 'hmarsters@netlog.com'),
(7, 'Oswell', 'Aspinell', '09931348133', '64 Jackson Road, Liverpool', 'L6 6GG', 'OsAspinell@digg.com'),
(8, 'Florance', 'Baston', '07315082134', '40 Magdeline Lane, Warrington', 'WA2 2HH', 'FloBar@dirtg.com'),
(9, 'Candice', 'Tumilson', '016398246574', '1 Farragut Parkway, Liverpool', 'L7 7II', 'candidum15@bloomberg.com'),
(10, 'Clair', 'Bavin', '06245985897', '87 Toban Drive, Liverpool', 'L8 8JJ', 'clairBav@sprog.it'),
(11, 'Marcus', 'Hollins', '07455123098', '3 Sandringham Road, Liverpool', 'L9 2PQ', 'mhollins@talktalk.net'),
(12, 'Prudence', 'Dunmore', '07833221094', '77 Church Lane, Birkenhead', 'CH42 5QR', 'pdunmore@btinternet.com'),
(13, 'Gareth', 'Kingsley', '07002991188', '12 Holmfield Avenue, Southport', 'PR8 2ST', 'gkingsley@sky.com'),
(14, 'Rosalind', 'Norbury', '07544887766', '9 Marlborough Road, Wallasey', 'CH45 7JN', 'rnorbury@virginmedia.com'),
(15, 'Ellis', 'Waverley', '07322665544', '58 Mill Lane, Formby', 'L37 6DP', 'ewaverley@outlook.com');

INSERT INTO Supplier (SupplierID, SupplierName, Telephone, Email) VALUES
(1, 'SuperBoat Parts', '01772459666', 'parts@superboat.co.uk'),
(2, 'Explorer Marine Supplies', '01704807654', 'supplies@explorerboats.co.uk'),
(3, 'Northwich Chandlery', '01270160160', 'chandlery@northwichboats.co.uk'),
(4, 'Collingwood Components', '01513742985', 'components@collingwoodboats.co.uk'),
(5, 'Aintree Spares', '01515239000', 'spares@aintreeboats.co.uk');

INSERT INTO Part (PartID, PartName, ManufacturerID, UnitCost, StockQty, ReorderLevel) VALUES
(1, 'Impeller Kit', 2, 45.0, 12, 5),
(2, 'Propeller', 3, 120.0, 4, 3),
(3, 'Bilge Pump', 1, 85.0, 6, 4),
(4, 'Head Pump', 1, 95.0, 2, 3),
(5, 'Cutless Bearing', 5, 60.0, 8, 4),
(6, 'Steering Cable', 7, 75.0, 5, 3),
(7, 'Engine Oil Filter', 2, 12.0, 30, 10),
(8, 'Antifouling Paint', 7, 25.0, 15, 6),
(9, 'Sail Repair Kit', 2, 40.0, 3, 2),
(10, 'Rowlock', 6, 18.0, 20, 8),
(11, 'Coolant Hose', 2, 15.0, 7, 3);

INSERT INTO SupplierPart (SupplierID, PartID, SupplyPrice) VALUES
(1, 1, 40.0),
(1, 7, 10.0),
(2, 2, 110.0),
(2, 9, 38.0),
(3, 3, 80.0),
(3, 8, 22.0),
(4, 5, 55.0),
(4, 10, 16.0),
(5, 6, 70.0),
(5, 5, 58.0);

INSERT INTO Boat (BoatID, Model, ClassID, SizeID, ManufacturerID, PurchaseDate, PurchasePrice, LastServiceDate, SoldDate, SellPrice, DealerID) VALUES
(1, 'Explorer', 2, 3, 1, '2010-11-22', 3910.0, '2020-10-22', '2020-11-30', 1500.0, 2),
(2, 'TurboSail', 1, 1, 2, '2009-10-12', 3840.0, '2019-10-08', '2021-03-15', 1600.0, 2),
(3, 'MasterSail', 1, 2, 2, '2015-10-12', 3240.0, '2020-10-12', NULL, NULL, NULL),
(4, 'SmallSailor', 1, 4, 3, '2015-11-12', 2040.0, '2020-10-14', NULL, NULL, NULL),
(5, 'SmallSailor', 1, 4, 3, '2015-11-12', 2040.0, '2020-10-13', NULL, NULL, NULL),
(6, 'Grande', 2, 2, 5, '2015-01-14', 5440.0, '2020-10-15', NULL, NULL, NULL),
(7, 'Grande', 2, 2, 5, '2015-01-14', 5440.0, '2020-09-13', NULL, NULL, NULL),
(8, 'Turbo Mid', 2, 3, 2, '2015-01-14', 5440.0, '2020-09-13', NULL, NULL, NULL),
(9, 'RowStream', 3, 2, 3, '2015-01-12', 440.0, '2020-08-10', NULL, NULL, NULL),
(10, 'RowerX', 3, 3, 4, '2015-01-12', 320.0, '2020-09-22', NULL, NULL, NULL),
(11, 'Explorer', 1, 2, 1, '2016-01-10', 3320.0, '2020-03-03', NULL, NULL, NULL),
(12, 'Navigator', 1, 3, 1, '2016-01-10', 3320.0, '2020-04-03', NULL, NULL, NULL),
(13, 'Turbo Mid', 2, 3, 2, '2018-02-14', 4440.0, '2020-09-14', NULL, NULL, NULL),
(14, 'Turbo Mid', 2, 3, 2, '2018-02-14', 4440.0, '2020-09-13', NULL, NULL, NULL),
(15, 'MasterBlaster', 2, 2, 7, '2018-01-14', 5440.0, '2019-10-14', NULL, NULL, NULL),
(16, 'HappyRower', 3, 4, 8, '2018-01-10', 340.0, '2020-10-02', NULL, NULL, NULL),
(17, 'HappyRower', 3, 4, 8, '2018-01-10', 340.0, '2020-10-02', NULL, NULL, NULL),
(18, 'Streamer', 3, 1, 3, '2017-01-09', 640.0, '2020-10-07', NULL, NULL, NULL),
(19, 'Great Row', 3, 1, 4, '2019-01-19', 650.0, '2020-09-12', NULL, NULL, NULL),
(20, 'SuperBlaster', 2, 1, 7, '2018-01-14', 7440.0, '2020-08-07', NULL, NULL, NULL),
(21, 'Lizard', 3, 3, 6, '2017-01-09', 340.0, '2020-10-04', NULL, NULL, NULL),
(22, 'Grande', 2, 2, 5, '2018-02-14', 5440.0, '2020-09-13', NULL, NULL, NULL),
(23, 'MasterSail', 1, 2, 2, '2015-10-12', 3240.0, '2020-01-27', NULL, NULL, NULL),
(24, 'RowStream', 3, 2, 3, '2016-05-10', 480.0, '2020-09-25', NULL, NULL, NULL),
(25, 'HappyRower', 3, 4, 8, '2019-06-12', 350.0, '2020-10-01', NULL, NULL, NULL),
(26, 'Grande', 2, 2, 5, '2019-03-20', 5600.0, '2020-10-05', NULL, NULL, NULL),
(27, 'MasterSail', 1, 2, 2, '2017-08-14', 3300.0, '2020-09-30', NULL, NULL, NULL),
(28, 'Turbo Mid', 2, 3, 2, '2020-02-10', 4600.0, '2020-10-12', NULL, NULL, NULL),
(29, 'Lizard', 3, 3, 6, '2018-07-01', 360.0, '2020-10-08', NULL, NULL, NULL);

INSERT INTO PriceList (ClassID, SizeID, Period, Price) VALUES
(1, 1, 'FD', 240),
(1, 1, 'HD', 170),
(1, 2, 'FD', 180),
(1, 2, 'HD', 120),
(1, 3, 'FD', 160),
(1, 3, 'HD', 100),
(1, 4, 'FD', 140),
(1, 4, 'HD', 90),
(2, 1, 'FD', 280),
(2, 1, 'HD', 175),
(2, 2, 'FD', 240),
(2, 2, 'HD', 150),
(2, 3, 'FD', 200),
(2, 3, 'HD', 125),
(2, 4, 'FD', 170),
(2, 4, 'HD', 110),
(3, 1, 'FD', 160),
(3, 1, 'HD', 100),
(3, 2, 'FD', 140),
(3, 2, 'HD', 90),
(3, 3, 'FD', 120),
(3, 3, 'HD', 80),
(3, 4, 'FD', 110),
(3, 4, 'HD', 70);

INSERT INTO Reservation (ReservationID, CustomerID, RentalDate, Days, ClassID, SizeID, HirePrice, Paid, BoatID, ReturnDate) VALUES
(5341, 4, '2019-10-20', 1, 2, 2, 240, 'N', 6, NULL),
(5342, 1, '2020-04-27', 1, 1, 2, 180, 'Y', 23, '2020-04-27'),
(5343, 2, '2019-12-09', 1, 2, 2, 240, 'Y', 6, '2019-12-09'),
(5344, 1, '2020-10-20', 1, 3, 2, 140, 'Y', 9, '2020-10-20'),
(5345, 2, '2020-10-20', 1, 3, 4, 110, 'Y', 16, '2020-10-20'),
(5346, 4, '2020-10-20', 1, 2, 2, 240, 'Y', 6, '2020-10-20'),
(5347, 9, '2020-10-20', 1, 2, 2, 240, 'Y', 7, '2020-10-20'),
(5348, 6, '2020-10-20', 1, 2, 2, 240, 'Y', 15, '2020-10-20'),
(5349, 7, '2020-10-20', 1, 3, 2, 140, 'Y', 24, '2020-10-20'),
(5350, 2, '2020-10-20', 1, 1, 2, 180, 'Y', 3, '2020-10-20'),
(5351, 2, '2020-10-20', 1, 1, 2, 180, 'N', 11, '2020-10-20'),
(5352, 5, '2020-10-20', 1, 3, 4, 110, 'Y', 17, '2020-10-20'),
(5353, 5, '2020-10-20', 1, 3, 4, 110, 'Y', 25, '2020-10-20'),
(5354, 9, '2020-10-20', 2, 2, 3, 400, 'Y', 14, '2020-10-21'),
(5355, 9, '2020-10-20', 2, 2, 3, 400, 'Y', 13, '2020-10-21'),
(5356, 1, '2020-10-20', 1, 2, 3, 200, 'Y', 8, '2020-10-20'),
(5357, 6, '2020-10-20', 1, 2, 3, 200, 'Y', 1, '2020-10-20'),
(5358, 7, '2020-10-20', 1, 3, 3, 120, 'Y', 10, '2020-10-20'),
(5359, 10, '2020-10-20', 1, 1, 3, 160, 'N', NULL, NULL),
(5360, 4, '2020-10-20', 1, 2, 1, 280, 'Y', 20, NULL),
(5361, 8, '2020-10-20', 1, 1, 1, 240, 'Y', 2, NULL),
(5362, 3, '2020-10-20', 1, 3, 1, 160, 'N', NULL, NULL),
(5363, 3, '2020-10-20', 1, 3, 1, 160, 'N', NULL, NULL),
(5364, 8, '2020-10-20', 1, 1, 4, 140, 'Y', 4, '2020-10-20'),
(5365, 3, '2020-10-20', 1, 3, 3, 120, 'N', NULL, NULL),
(5366, 10, '2020-10-20', 0.5, 3, 3, 80, 'Y', 21, '2020-10-20'),
(5367, 3, '2020-10-21', 1, 1, 3, 160, 'N', NULL, NULL),
(5368, 5, '2020-10-22', 1, 2, 2, 240, 'N', NULL, NULL),
(5369, 2, '2020-10-24', 1, 1, 4, 140, 'N', NULL, NULL),
(5370, 7, '2019-08-15', 1, 2, 3, 200, 'N', 8, '2019-08-15'),
(5371, 9, '2020-05-10', 1, 2, 1, 280, 'Y', 20, '2020-05-10'),
(5372, 10, '2020-10-21', 1, 3, 1, 160, 'Y', 18, '2020-10-21'),
(5373, 6, '2019-11-20', 2, 1, 2, 360, 'N', 3, '2019-11-21'),
(5374, 1, '2020-10-25', 1, 2, 2, 240, 'N', 22, '2020-10-25'),
(5375, 2, '2019-06-01', 1, 3, 4, 110, 'Y', 16, NULL),
(5376, 8, '2020-09-12', 3, 2, 3, 600, 'Y', 13, '2020-09-14'),
(5377, 3, '2020-08-01', 0.5, 1, 1, 170, 'Y', 2, '2020-08-01'),
(5378, 5, '2019-07-04', 1, 2, 2, 240, 'Y', 7, '2019-07-04'),
(5379, 6, '2018-09-09', 1, 2, 3, 200, 'Y', 8, '2018-09-09'),
(5380, 4, '2020-10-13', 1, 2, 2, 240, 'Y', 15, '2020-10-13');

INSERT INTO Maintenance (MaintenanceID, BoatID, MaintenanceType, FaultDate, FaultDescription, ActionTaken, MaintenanceDate, Priority) VALUES
(1, 1, 'Repair', '2015-02-15', 'Chipped propeller', 'Replace propeller', '2015-02-27', 1),
(2, 1, 'Repair', '2015-07-10', 'Bilge pumps gone', 'New bilge pumps', '2015-08-27', 1),
(3, 1, 'Repair', '2015-08-15', 'Head pump failure', 'Fit new head pump', '2015-08-20', 2),
(4, 1, 'Service', NULL, 'Normal service', NULL, '2016-03-20', 2),
(5, 1, 'Repair', '2016-12-02', 'Cutless bearing worn through', 'Fit new bearing', '2017-01-27', 2),
(6, 8, 'Repair', '2019-07-08', 'Engine overheating', 'Replace impeller', '2019-07-08', 1),
(7, 13, 'Repair', '2019-07-08', 'Steering cable seized', 'Fit new steering cable', '2019-07-09', 1),
(8, 20, 'Repair', '2019-07-08', 'Propeller damaged', 'Replace propeller', '2019-07-12', 1),
(9, 3, 'Service', NULL, 'Normal service', NULL, '2020-10-12', 2),
(10, 6, 'Service', NULL, 'Normal service', NULL, '2020-10-15', 2),
(11, 7, 'Service', NULL, 'Normal service', NULL, '2020-09-13', 2),
(12, 16, 'Service', NULL, 'Normal service', NULL, '2020-10-02', 2),
(13, 20, 'Service', NULL, 'Normal service', NULL, '2020-08-07', 2),
(14, 9, 'Repair', '2020-08-01', 'Split oar', 'Replace oar', '2020-08-10', 3),
(15, 11, 'Service', NULL, 'Normal service', NULL, '2020-03-03', 2),
(16, 23, 'Service', NULL, 'Normal service', NULL, '2020-01-27', 2),
(17, 2, 'Service', NULL, 'Normal service', NULL, '2019-10-08', 2),
(18, 15, 'Service', NULL, 'Normal service', NULL, '2019-10-14', 2),
(19, 18, 'Service', NULL, 'Normal service', NULL, '2020-10-07', 2),
(20, 19, 'Service', NULL, 'Normal service', NULL, '2020-09-12', 2),
(21, 21, 'Service', NULL, 'Normal service', NULL, '2020-10-04', 2),
(22, 10, 'Service', NULL, 'Normal service', NULL, '2020-09-22', 2),
(23, 4, 'Service', NULL, 'Normal service', NULL, '2020-10-14', 2),
(24, 5, 'Service', NULL, 'Normal service', NULL, '2020-10-13', 2),
(25, 17, 'Service', NULL, 'Normal service', NULL, '2020-10-02', 2),
(26, 22, 'Service', NULL, 'Normal service', NULL, '2020-09-13', 2),
(27, 14, 'Service', NULL, 'Normal service', NULL, '2020-09-13', 2),
(28, 24, 'Service', NULL, 'Normal service', NULL, '2020-09-25', 2),
(29, 25, 'Service', NULL, 'Normal service', NULL, '2020-10-01', 2),
(30, 27, 'Service', NULL, 'Normal service', NULL, '2020-09-30', 2),
(31, 28, 'Repair', '2020-10-19', 'Coolant leak', 'Replace coolant hose', '2020-10-20', 1),
(32, 3, 'Repair', '2017-06-12', 'Torn sail', 'Replace sail', '2017-06-20', 2),
(33, 5, 'Service', NULL, 'Normal service', NULL, '2018-05-05', 2),
(34, 11, 'Repair', '2016-08-08', 'Hull crack', 'Fibreglass repair', '2016-08-20', 1),
(35, 2, 'Service', NULL, 'Normal service', NULL, '2017-05-10', 2),
(36, 23, 'Service', NULL, 'Normal service', NULL, '2017-04-02', 2),
(37, 4, 'Repair', '2019-08-19', 'Leaking hull', 'Seal hull', '2019-08-25', 1),
(38, 5, 'Repair', '2020-06-06', 'Mast damaged', 'Replace mast fitting', '2020-06-15', 2),
(39, 27, 'Repair', '2019-09-09', 'Sail torn', 'Replace sail', '2019-09-15', 2),
(40, 2, 'Repair', '2018-11-11', 'Rudder loose', 'Tighten rudder', '2018-11-18', 2),
(41, 12, 'Service', NULL, 'Normal service', NULL, '2016-09-15', 2);

INSERT INTO MaintenancePart (MaintenanceID, PartID, QuantityUsed) VALUES
(1, 2, 1),
(2, 3, 2),
(3, 4, 1),
(5, 5, 1),
(6, 1, 1),
(8, 2, 1),
(31, 11, 1),
(32, 9, 1),
(34, 9, 1),
(38, 9, 1);

INSERT INTO PartOrder (OrderID, SupplierID, OrderDate, ExpectedDate) VALUES
(1, 1, '2020-09-01', '2020-09-10'),
(2, 2, '2020-09-15', '2020-09-25'),
(3, 3, '2020-10-01', '2020-10-12'),
(4, 4, '2020-10-10', '2020-10-20'),
(5, 5, '2020-10-18', '2020-10-28');

INSERT INTO OrderLine (OrderID, PartID, Quantity, DeliveredQty, DeliveryDate) VALUES
(1, 1, 10, 10, '2020-09-09'),
(1, 7, 20, 20, '2020-09-09'),
(2, 2, 5, 3, '2020-09-24'),
(2, 9, 3, 3, '2020-09-24'),
(3, 4, 4, 4, '2020-10-11'),
(3, 8, 10, 10, '2020-10-11'),
(4, 5, 6, 2, '2020-10-19'),
(5, 6, 5, 0, NULL);


-- ======================= SELECT ALL DATA (3c) =========================
SELECT * FROM Manufacturer;
SELECT * FROM Dealer;
SELECT * FROM BoatClass;
SELECT * FROM BoatSize;
SELECT * FROM Customer;
SELECT * FROM Supplier;
SELECT * FROM Part;
SELECT * FROM SupplierPart;
SELECT * FROM Boat;
SELECT * FROM PriceList;
SELECT * FROM Reservation;
SELECT * FROM Maintenance;
SELECT * FROM MaintenancePart;
SELECT * FROM PartOrder;
SELECT * FROM OrderLine;


-- ===================== PART 3 QUERIES (3d) ======================

-- Q1a - Section 1 - Reservations for 20-21 October 2020 - Yuanhao Peng 21909416
SELECT r.ReservationID AS `Reservation No`,
       r.CustomerID   AS `Customer No`,
       r.RentalDate   AS `Rental Date`,
       bc.ClassName   AS `Class`,
       bs.SizeName    AS `Size`
FROM Reservation r
JOIN BoatClass bc ON bc.ClassID = r.ClassID
JOIN BoatSize  bs ON bs.SizeID  = r.SizeID
WHERE r.RentalDate BETWEEN '2020-10-20' AND '2020-10-21'
ORDER BY r.CustomerID ASC;


-- Q1b - Section 1 - Maintenance jobs completed 28/04/2016 - 20/10/2020 - Jianwei Xiong 21909428
SELECT BoatID            AS `Boat ID`,
       FaultDate         AS `Fault Date`,
       MaintenanceDate   AS `Maintenance Date`,
       FaultDescription  AS `Fault Description`,
       ActionTaken       AS `Action Taken`
FROM Maintenance
WHERE MaintenanceDate BETWEEN '2016-04-28' AND '2020-10-20'
ORDER BY MaintenanceDate DESC;


-- Q1c - Section 1 - Unpaid reservations 19-25 October 2020 - Jiayang Lyu 21909443
SELECT ReservationID AS `Reservation No`,
       CustomerID    AS `Customer No`,
       RentalDate    AS `Rental Date`,
       ClassID       AS `Class`,
       SizeID        AS `Size`
FROM Reservation
WHERE RentalDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND Paid = 'N'
ORDER BY CustomerID ASC, RentalDate ASC;


-- Q1d - Section 1 - Reservations 19-25 October 2020 never picked up - Jianuo Li 21909412
SELECT ReservationID AS `Reservation No`,
       CustomerID    AS `Customer No`,
       RentalDate    AS `Rental Date`,
       ClassID       AS `Class`,
       SizeID        AS `Size`
FROM Reservation
WHERE RentalDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND BoatID IS NULL
ORDER BY RentalDate ASC;


-- Q1e - Section 1 - Unpaid rentals before 2020 that were picked up - Jiahao Wu 21909481
SELECT ReservationID AS `Reservation No`,
       CustomerID    AS `Customer No`,
       RentalDate    AS `Rental Date`,
       ClassID       AS `Class`,
       SizeID        AS `Size`
FROM Reservation
WHERE RentalDate < '2020-01-01'
  AND Paid = 'N'
  AND BoatID IS NOT NULL
ORDER BY RentalDate ASC;


-- Q2a - Section 2 - Normal services carried out in 2020 - Yuanhao Peng 21909416
SELECT CONCAT(MaintenanceID, ' ', COALESCE(ActionTaken, FaultDescription)) AS `Maintenance`,
       MaintenanceDate AS `Maintenance Date`
FROM Maintenance
WHERE MaintenanceType = 'Service'
  AND YEAR(MaintenanceDate) = 2020
ORDER BY MaintenanceDate ASC, MaintenanceID ASC;


-- Q2b - Section 2 - Boats with Blaster or Turbo in the model name - Jianwei Xiong 21909428
SELECT CONCAT(BoatID, ' ', Model) AS `Boat`,
       PurchasePrice AS `Purchase Price`
FROM Boat
WHERE Model LIKE '%Blaster%' OR Model LIKE '%Turbo%'
ORDER BY BoatID ASC;


-- Q2d - Section 2 - Propeller-related maintenance January - March 2015 - Jiayang Lyu 21909443
SELECT BoatID AS `Boat ID`,
       CONCAT(MaintenanceID, ' ', ActionTaken) AS `Maintenance`,
       MaintenanceDate AS `Maintenance Date`
FROM Maintenance
WHERE MaintenanceDate BETWEEN '2015-01-01' AND '2015-03-31'
  AND FaultDescription LIKE '%propeller%'
ORDER BY MaintenanceDate ASC;


-- Q2e - Section 2 - Customers whose last name starts with T or A - Jianuo Li 21909412
SELECT CustomerID AS `Customer ID`,
       CONCAT(FirstName, ' ', LastName) AS `Name`
FROM Customer
WHERE LastName LIKE 'T%' OR LastName LIKE 'A%'
ORDER BY LastName ASC;


-- Q2f - Section 2 - Boats being repaired on 8 July 2019 (services excluded) - Jiahao Wu 21909481
SELECT COUNT(DISTINCT BoatID) AS `Boats Fixed`
FROM Maintenance
WHERE MaintenanceType = 'Repair'
  AND MaintenanceDate = '2019-07-08';


-- Q3a - Section 3 - Rentals not paid for prior to 22/10/2020 - Yuanhao Peng 21909416
SELECT COUNT(*) AS `Unpaid Rentals`
FROM Reservation
WHERE Paid = 'N'
  AND RentalDate < '2020-10-22';


-- Q3b - Section 3 - Average price of a rental in 2020 - Jianwei Xiong 21909428
SELECT ROUND(AVG(HirePrice), 2) AS `Average Rental Price 2020`
FROM Reservation
WHERE YEAR(RentalDate) = 2020
  AND BoatID IS NOT NULL;


-- Q3c - Section 3 - Reservations per week in October 2020 - Jiayang Lyu 21909443
SELECT COUNT(*)                  AS `Reservations in October 2020`,
       ROUND(COUNT(*) / 4, 2)     AS `Average per Week`
FROM Reservation
WHERE RentalDate BETWEEN '2020-10-01' AND '2020-10-31';


-- Q3d - Section 3 - Motorboat reservations in 2019 - Jianuo Li 21909412
SELECT COUNT(*) AS `Motorboat Reservations 2019`
FROM Reservation
WHERE YEAR(RentalDate) = 2019
  AND ClassID = 2;


-- Q3e - Section 3 - Pump-related maintenance in 2015 up to end of October - Jiahao Wu 21909481
SELECT COUNT(*) AS `Pump Maintenance Jobs`
FROM Maintenance
WHERE MaintenanceDate BETWEEN '2015-01-01' AND '2015-10-31'
  AND (LOWER(FaultDescription) LIKE '%pump%' OR LOWER(ActionTaken) LIKE '%pump%');


-- Q4a - Section 4 - Completed hires in October 2020 by class and size - Yuanhao Peng 21909416
SELECT bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       COUNT(*)     AS `Number of completed Boat Hires`
FROM Reservation r
JOIN BoatClass bc ON bc.ClassID = r.ClassID
JOIN BoatSize  bs ON bs.SizeID  = r.SizeID
WHERE r.RentalDate BETWEEN '2020-10-01' AND '2020-10-31'
  AND r.ReturnDate IS NOT NULL
GROUP BY bc.ClassName, bs.SizeName
ORDER BY COUNT(*) DESC, bc.ClassName, bs.SizeName;


-- Q4b - Section 4 - Most and least popular class/size combinations in 2020 - Jianwei Xiong 21909428
SELECT bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       COUNT(*)     AS `Reservations`
FROM Reservation r
JOIN BoatClass bc ON bc.ClassID = r.ClassID
JOIN BoatSize  bs ON bs.SizeID  = r.SizeID
WHERE YEAR(r.RentalDate) = 2020
GROUP BY bc.ClassName, bs.SizeName
ORDER BY COUNT(*) DESC;


-- Q4c - Section 4 - Most common hire periods since 2018 - Jiayang Lyu 21909443
SELECT Days AS `Hire Period Length`,
       COUNT(*) AS `Number of Hires`
FROM Reservation
WHERE RentalDate >= '2018-01-01'
GROUP BY Days
ORDER BY COUNT(*) DESC;


-- Q4d - Section 4 - Most popular rental prices for completed rentals - Jianuo Li 21909412
SELECT HirePrice AS `Rental Price`,
       COUNT(*)  AS `Number of Completed Rentals`
FROM Reservation
WHERE ReturnDate IS NOT NULL
GROUP BY HirePrice
ORDER BY COUNT(*) DESC, HirePrice DESC;


-- Q4e - Section 4 - Boat stock by class and size (sold boats excluded) - Jiahao Wu 21909481
SELECT bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       COUNT(*)     AS `Boats in Stock`
FROM Boat b
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
WHERE b.SoldDate IS NULL
GROUP BY bc.ClassName, bs.SizeName
ORDER BY COUNT(*) DESC;


-- Q5b - Section 5 - Boats that have never been rented out - Yuanhao Peng 21909416
SELECT b.BoatID    AS `Boat ID`,
       bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       b.Model      AS `Model`
FROM Boat b
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
WHERE NOT EXISTS (SELECT 1 FROM Reservation r WHERE r.BoatID = b.BoatID)
ORDER BY b.BoatID;


-- Q5c - Section 5 - All boats with manufacturer name - Jianwei Xiong 21909428
SELECT b.BoatID    AS `Boat ID`,
       bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       b.Model      AS `Model`,
       m.ManufacturerName AS `Manufacturer`
FROM Boat b
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
JOIN Manufacturer m ON m.ManufacturerID = b.ManufacturerID
ORDER BY b.BoatID;


-- Q5d - Section 5 - Boats that have never been maintained - Jiayang Lyu 21909443
SELECT b.BoatID    AS `Boat ID`,
       bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       b.Model      AS `Model`
FROM Boat b
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
WHERE NOT EXISTS (SELECT 1 FROM Maintenance mt WHERE mt.BoatID = b.BoatID)
ORDER BY b.BoatID;


-- Q5e - Section 5 - Reservations for 20 October 2020 - Jianuo Li 21909412
SELECT bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       r.Days       AS `Reservation Period`,
       c.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`
FROM Reservation r
JOIN Customer  c  ON c.CustomerID = r.CustomerID
JOIN BoatClass bc ON bc.ClassID = r.ClassID
JOIN BoatSize  bs ON bs.SizeID  = r.SizeID
WHERE r.RentalDate = '2020-10-20'
ORDER BY bc.ClassName, bs.SizeName, c.CustomerID;


-- Q5f - Section 5 - Boats that were never returned - Jiahao Wu 21909481
SELECT r.BoatID    AS `Boat ID`,
       r.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
       c.Email      AS `Email`,
       r.RentalDate AS `Rental Date`,
       bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`
FROM Reservation r
JOIN Customer  c  ON c.CustomerID = r.CustomerID
JOIN BoatClass bc ON bc.ClassID = r.ClassID
JOIN BoatSize  bs ON bs.SizeID  = r.SizeID
WHERE r.BoatID IS NOT NULL
  AND r.ReturnDate IS NULL
ORDER BY r.RentalDate;


-- Q6b - Section 6 - Customers who have hired a boat for longer than one day - Yuanhao Peng 21909416
SELECT r.ReservationID AS `Reservation ID`,
       c.FirstName     AS `First Name`,
       c.LastName      AS `Last Name`,
       c.Email         AS `Email`,
       r.RentalDate    AS `Rental Date`,
       b.Model         AS `Boat Model`,
       bc.ClassName    AS `Class`,
       bs.SizeName     AS `Size`,
       r.Days          AS `Rental Period`
FROM Reservation r
JOIN Customer  c  ON c.CustomerID = r.CustomerID
JOIN Boat      b  ON b.BoatID = r.BoatID
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
WHERE r.Days > 1
ORDER BY r.RentalDate DESC;


-- Q6c - Section 6 - Maintenance by class/size 2015-2020 (services excluded) - Jianwei Xiong 21909428
SELECT bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       COUNT(*)     AS `Maintenance Jobs`
FROM Maintenance mt
JOIN Boat      b  ON b.BoatID = mt.BoatID
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID  = b.SizeID
WHERE mt.MaintenanceType = 'Repair'
  AND mt.MaintenanceDate BETWEEN '2015-01-01' AND '2020-12-31'
GROUP BY bc.ClassName, bs.SizeName
ORDER BY COUNT(*) DESC;


-- Q6d - Section 6 - Maintenance on sailing boats since 2015 by size - Jiayang Lyu 21909443
SELECT bs.SizeName AS `Sailboat Size`,
       COUNT(*)     AS `Maintenance Jobs`
FROM Maintenance mt
JOIN Boat      b  ON b.BoatID = mt.BoatID
JOIN BoatSize  bs ON bs.SizeID = b.SizeID
WHERE b.ClassID = 1
  AND mt.MaintenanceDate >= '2015-01-01'
GROUP BY bs.SizeName
ORDER BY COUNT(*) DESC;


-- Q6e - Section 6 - Blaster-model reservations for customers whose first name starts with T - Jianuo Li 21909412
SELECT r.ReservationID AS `Reservation ID`,
       c.FirstName     AS `First Name`,
       c.LastName      AS `Last Name`,
       c.Telephone     AS `Telephone`,
       b.Model         AS `Boat Model`
FROM Reservation r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Boat     b ON b.BoatID = r.BoatID
WHERE b.Model LIKE '%Blaster%'
  AND c.FirstName LIKE 'T%'
ORDER BY r.RentalDate DESC;


-- Q6a - Section 6 - Boats that were never returned (with model) - Jiahao Wu 21909481
SELECT r.BoatID    AS `Boat ID`,
       r.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
       c.Email      AS `Email`,
       r.RentalDate AS `Rental Date`,
       bc.ClassName AS `Class`,
       bs.SizeName  AS `Size`,
       b.Model      AS `Model`
FROM Reservation r
JOIN Customer  c  ON c.CustomerID = r.CustomerID
JOIN Boat      b  ON b.BoatID = r.BoatID
JOIN BoatClass bc ON bc.ClassID = b.ClassID
JOIN BoatSize  bs ON bs.SizeID = b.SizeID
WHERE r.ReturnDate IS NULL
ORDER BY r.RentalDate;


-- Q7a - Section 7 - Percentage of picked-up rentals that were not paid for - Yuanhao Peng 21909416
SELECT CONCAT(ROUND(100 * SUM(CASE WHEN Paid = 'N' THEN 1 ELSE 0 END) / COUNT(*), 2), '%')
       AS `Percentage Unpaid`
FROM Reservation
WHERE BoatID IS NOT NULL;


-- Q7b - Section 7 - Percentage of reservations never picked up - Jianwei Xiong 21909428
SELECT CONCAT(ROUND(100 * SUM(CASE WHEN BoatID IS NULL THEN 1 ELSE 0 END) / COUNT(*), 2), '%')
       AS `Percentage Never Picked Up`
FROM Reservation;


-- Q7c - Section 7 - Rentals 20-25/10/2020 for customers with unpaid rentals before 2020 - Jiayang Lyu 21909443
SELECT r.ReservationID AS `Reservation ID`,
       r.CustomerID    AS `Customer ID`,
       r.RentalDate    AS `Rental Date`
FROM Reservation r
WHERE r.RentalDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.BoatID IS NOT NULL
  AND r.CustomerID IN (
        SELECT CustomerID
        FROM Reservation
        WHERE RentalDate < '2020-01-01'
          AND Paid = 'N')
ORDER BY r.CustomerID, r.RentalDate;


-- Q7e - Section 7 - Rentals 20-25/10/2020 for customers who previously failed to return a boat - Jianuo Li 21909412
SELECT r.ReservationID AS `Reservation ID`,
       r.CustomerID    AS `Customer ID`,
       c.FirstName     AS `First Name`,
       c.LastName      AS `Last Name`,
       c.Telephone     AS `Telephone`,
       r.RentalDate    AS `Rental Date`
FROM Reservation r
JOIN Customer c ON c.CustomerID = r.CustomerID
WHERE r.RentalDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.BoatID IS NOT NULL
  AND r.CustomerID IN (
        SELECT CustomerID
        FROM Reservation
        WHERE ReturnDate IS NULL
          AND BoatID IS NOT NULL
          AND RentalDate < '2020-10-20')
ORDER BY r.CustomerID, r.RentalDate;


-- Q7f - Section 7 - Standard motorboats: stock, booked and under maintenance on 20/10/2020 - Jiahao Wu 21909481
SELECT 'Stock' AS `Status`, COUNT(*) AS `Number of Boats`
FROM Boat b
WHERE b.ClassID = 2 AND b.SizeID = 3 AND b.SoldDate IS NULL
  AND NOT EXISTS (SELECT 1 FROM Reservation r
                  WHERE r.BoatID = b.BoatID AND r.RentalDate = '2020-10-20')
  AND NOT EXISTS (SELECT 1 FROM Maintenance m
                  WHERE m.BoatID = b.BoatID AND m.MaintenanceDate = '2020-10-20')
UNION ALL
SELECT 'Booked', COUNT(*)
FROM Reservation r
JOIN Boat b ON b.BoatID = r.BoatID
WHERE r.RentalDate = '2020-10-20'
  AND b.ClassID = 2 AND b.SizeID = 3
UNION ALL
SELECT 'Under Maintenance', COUNT(DISTINCT m.BoatID)
FROM Maintenance m
JOIN Boat b ON b.BoatID = m.BoatID
WHERE m.MaintenanceDate = '2020-10-20'
  AND b.ClassID = 2 AND b.SizeID = 3;


-- ===================== END OF SCRIPT =====================
