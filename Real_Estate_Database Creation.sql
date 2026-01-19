-- CREATING DATABASE AND TABLES
CREATE DATABASE Real_Estate;
USE Real_Estate;

create table real_estate_table (
		CustomerID varchar(50),
        FullName varchar (100),
        Phone varchar (20),
        Email varchar (100),
        Gender varchar (20),
        DateRegistered Date ,
        AgentID varchar (20),
        AgentName varchar (50),
        AgencyName varchar (50),
        AgentPhone varchar (20),
        AgentEmail varchar (100),
        OfficeLocation_City varchar (50),
        OfficeLocation_State varchar (50),
        PropertyID varchar (20),
        PropertyTitle varchar (100),
        PropertyType varchar (55),
        Category varchar (50),
        Price float (10,2),
        Size int,
        Bedrooms int,
        Bathrooms int,
        PropertyLocation_City varchar (50),
        PropertyLocation_State varchar (50),
        Latitude decimal (10, 6),
		Longitude decimal (10, 6),
        ListedDate Date,
        PropertyStatus varchar (20),
        TransactionID varchar (50),
        TransactionDate date,
        AmountPaid float (10,2),
        PaymentMode varchar (20),
        Remark varchar (30)
	);
select * 
from real_estate_table;
    
-- Normalization of the real estate data into relational tables
-- Creating Customers Table
Create Table Customers(
		CustomerID varchar (50) primary key not null,
        FullName varchar (100),
        Phone varchar (20),
        Email varchar (100),
        Gender varchar (20),
        DateRegistered Date
		);

-- Populate Customers Table 
INSERT INTO Customers( CustomerID, FullName, Phone, Email, Gender, DateRegistered)
SELECT CustomerID, FullName, Phone, Email, Gender, DateRegistered
FROM real_estate_table AS ret;

SELECT * FROM Customers;
-- Create Agents Table 
Create Table Agents( 
		AgentID varchar (50) primary key not null,
        AgentName varchar (50),
        AgencyName varchar (50),
        AgentPhone varchar (20),
        AgentEmail varchar (100),
        OfficeLocation_City varchar (50),
        OfficeLocation_State varchar (50)
        );

-- Populate Customers Table 
INSERT INTO Agents( AgentID, AgentName, AgencyName, AgentPhone, AgentEmail, OfficeLocation_City, OfficeLocation_State)
SELECT AgentID, AgentName, AgencyName, AgentPhone, AgentEmail, OfficeLocation_City, OfficeLocation_State
FROM real_estate_table;

-- Create Properties Table 
Create Table Properties(
		PropertyID varchar (50) primary key not null,
        PropertyTitle varchar (100),
        PropertyType varchar (55),
        Category varchar (50),
        Price float (10,2),
        Size int,
        Bedrooms int,
        Bathrooms int,
        PropertyLocation_City varchar (50),
        PropertyLocation_State varchar (50),
        Latitude decimal (10, 6),
		Longitude decimal (10, 6),
        ListedDate Date,
        PropertyStatus varchar (20)
        );
      
-- Populate Properties Table 
INSERT INTO Properties( PropertyID, PropertyTitle, PropertyType, Category, Price, Size, Bedrooms, Bathrooms,
			PropertyLocation_City, PropertyLocation_State, Latitude, Longitude, ListedDate, PropertyStatus)
SELECT PropertyID, PropertyTitle, PropertyType, Category, Price, Size, Bedrooms, Bathrooms,
		PropertyLocation_City, PropertyLocation_State, Latitude, Longitude, ListedDate, PropertyStatus	
FROM real_estate_table;

-- Create Transactions Table 
Create Table Transactions(
		TransactionID varchar (50) primary key not null,
        TransactionDate date,
        AmountPaid float (10,2),
        PaymentMode varchar (20),
        CustomerID varchar (50),
        AgentID varchar (50),
        PropertyID varchar (50),
        Remark varchar (30),
        
        Foreign Key (CustomerID) References Customers(CustomerID),
        Foreign Key (AgentID) References Agents (AgentID),
        Foreign Key (PropertyID) References Properties(PropertyID)
	);
    
 -- Populate Transactions Table 
 INSERT INTO Transactions( TransactionID, TransactionDate, AmountPaid, PaymentMode, CustomerID, AgentID, PropertyID, Remark)
SELECT TransactionID, TransactionDate, AmountPaid, PaymentMode, ret.CustomerID, ret.AgentID, ret.PropertyID, Remark
FROM real_estate_table AS ret

JOIN Customers as c ON ret.CustomerID = c.CustomerID
JOIN Agents as a ON ret.AgentID = a.AgentID
JOIN Properties as p ON ret.PropertyID = p.PropertyID;

-- Count transactions by agent 
SELECT a.AgentID, a.AgentName, a.AgencyName, count(t.TransactionID) AS Agent_Transac
FROM Agents as a
JOIN Transactions as t ON t.AgentID = a.AgentID
GROUP BY AgentID, AgentName, AgencyName
ORDER BY count(TransactionID) DESC;


-- Total amount paid by each customer 
SELECT c.CustomerID, c.FullName, sum(AmountPaid) AS Total_Amount
FROM Transactions as t 
JOIN Customers as c ON c.CustomerID = t.CustomerID
GROUP BY CustomerID, FullName
ORDER BY sum(AmountPaid) DESC;


-- Most active cities or states
SELECT PropertyLocation_City, PropertyLocation_State, PropertyType, COUNT(*) AS Property_Count
FROM Properties
GROUP BY PropertyLocation_City, PropertyLocation_State, PropertyType
ORDER BY Property_Count DESC;


