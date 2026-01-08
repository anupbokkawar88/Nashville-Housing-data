DROP TABLE if EXISTS NashvilleHousing;

CREATE TABLE NashvilleHousing
(
    UniqueID VARCHAR (255),
    ParcelID VARCHAR (255),
    LandUse	VARCHAR (255),
    PropertyAddress	VARCHAR (255),
    SaleDate DATE,	
    SalePrice VARCHAR (255),	
    LegalReference	VARCHAR (255),
    SoldAsVacant	VARCHAR (255),
    OwnerName	VARCHAR (255),
    OwnerAddress	VARCHAR (255),
    Acreage	FLOAT,
    TaxDistrict	VARCHAR (255),
    LandValue	NUMERIC,
    BuildingValue	NUMERIC,
    TotalValue	NUMERIC,
    YearBuilt	VARCHAR (255),
    Bedrooms	NUMERIC,
    FullBath	NUMERIC,
    HalfBath NUMERIC
)    


COPY NashvilleHousing(UniqueID,ParcelID,LandUse,PropertyAddress,SaleDate,SalePrice,LegalReference,SoldAsVacant,OwnerName,OwnerAddress,Acreage,TaxDistrict,LandValue,BuildingValue,TotalValue,YearBuilt,Bedrooms,FullBath,HalfBath)
FROM 'D:\Sample Dataset\Nashville_Housing_Data.csv'
DELIMITER ','
CSV HEADER;

select * from NashvilleHousing limit 100;

select * from NashvilleHousing where PropertyAddress is null;
--- We have some 29 entries were property address is null. Let's fill it up with some relevant values.
--- If parcel id is same, then the property address can be same

--- Self Join

select a.parcelid, a.PropertyAddress, b.parcelid, b.PropertyAddress 
from NashvilleHousing a join NashvilleHousing b 
on a.ParcelID = b.ParcelID
and a.UniqueID <> b.UniqueID

---Check only null rows from A table

select a.parcelid, a.PropertyAddress, b.parcelid, b.PropertyAddress 
from NashvilleHousing a join NashvilleHousing b 
on a.ParcelID = b.ParcelID
and a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress is null

--- Use Coalesce to fill the NUll values
select a.parcelid, a.PropertyAddress, b.parcelid, b.PropertyAddress, coalesce(a.PropertyAddress,b.PropertyAddress) as filledaddress
from NashvilleHousing a join NashvilleHousing b 
on a.ParcelID = b.ParcelID
and a.UniqueID <> b.UniqueID
WHERE a.PropertyAddress is null

---Now update the table by using this logic

UPDATE NashvilleHousing a 
set PropertyAddress = coalesce(a.PropertyAddress,b.PropertyAddress)
FROM NashvilleHousing b 
where a.ParcelID = b.ParcelID
and a.UniqueID <> b.UniqueID
and a.PropertyAddress is null

select * from NashvilleHousing limit 100;
select PropertyAddress from NashvilleHousing limit 100;

---Breaking out Propertyaddress into seperate columns like Address, City 

---First seperate address, the string before the "," delimitor

select substring(PropertyAddress,1, (POSITION(',' IN PropertyAddress)-1) ) as Address,
SUBSTRING(PropertyAddress,POSITION(',' in PropertyAddress)+1,length(PropertyAddress) ) as City
from NashvilleHousing;

---Now add these columns in the table

ALTER TABLE NashvilleHousing
ADD Address VARCHAR (255);

UPDATE NashvilleHousing
set Address =  substring(PropertyAddress,1, (POSITION(',' IN PropertyAddress)-1) );

Alter TABLE NashvilleHousing
add City VARCHAR (255);

update NashvilleHousing
set City = SUBSTRING(PropertyAddress,POSITION(',' in PropertyAddress)+1,length(PropertyAddress) );


    ---Breaking out owneraddress into seperate columns like Address, City 

    select split_part(owneraddress,',',1) as ownaddress, 
        split_part(owneraddress,',',2) as owncity,
        split_part(owneraddress,',',3) as ownstate
    from NashvilleHousing;

---Now add these columns in the table

Alter TABLE NashvilleHousing
add ownaddress VARCHAR (255),
add owncity VARCHAR (255),
add ownstate VARCHAR (255);

update NashvilleHousing
set ownaddress = split_part(owneraddress,',',1),
owncity = split_part(owneraddress,',',2) ,
ownstate = split_part(owneraddress,',',3);


---SoldasVacnt has 4 distinct entries, Yes, Y, N, No.
---So let's rename Y with Yes and N with No

SELECT DISTINCT SoldAsVacant, COUNT(soldasvacant)
FROM NashvilleHousing
GROUP BY soldasvacant;

Select replace(SoldasVacant,'N','No') 
from NashvilleHousing
where soldasvacant = 'N';

---or

select soldasvacant, 
    case when SoldasVacant = 'Y' then 'Yes'
         WHEN soldasvacant = 'N' THEN 'No'
         ELSE SoldasVacant
         END
from NashvilleHousing

---Now add these columns in the table

UPDATE NashvilleHousing
set SoldasVacant = case when SoldasVacant = 'Y' then 'Yes'
         WHEN soldasvacant = 'N' THEN 'No'
         ELSE SoldasVacant
         END;

---Remove Duplicate

---This code will help us rank the duplicate columns, check row_num column values

Select *, row_number() OVER (PARTITION by parcelid, propertyaddress, saleprice, saledate, legalreference order by uniqueid ) row_num
from nashvillehousing

---Now filter out rows, have vaule more than 1 in row_num column
---Use CTE as row_num can not be used in where clause

with rownumbers AS
(
Select *, row_number() OVER (PARTITION by parcelid, propertyaddress, saleprice, saledate, legalreference order by uniqueid ) row_num
from nashvillehousing)
select * from rownumbers
WHERE row_num > 1

---We got 104 rows as duplicate rows

---Now delete them from table

with rownumbers as 
(
select *, row_number() over( partition by parcelid, propertyaddress, saleprice, saledate, legalreference  order by uniqueid) row_num 
from nashvillehousing
)
Delete from nashvillehousing
where uniqueid in ( 
    select uniqueid from rownumbers
    where row_num > 1
);


---Delete unused Columns

alter TABLE nashvillehousing
Drop COLUMN acreage, 
Drop COLUMN taxdistrict;

Select * from nashvillehousing limit 10;

