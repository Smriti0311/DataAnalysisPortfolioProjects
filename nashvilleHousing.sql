/* 
        
    Cleaning Data in SQL queries 

*/


-- Standardise Date Format

select SaleDate, CONVERT(Date, SaleDate)
from [dbo].[NashvilleHousing];

-- did not run this statement, this is from the video
alter table [dbo].[NashvilleHousing]
add SaleDateConverted Date;

-- did not run this as the SaleDate Column was already imported as Date during Data import
update  [dbo].[NashvilleHousing]
set SaleDate = CONVERT(Date, SaleDate)
-- in video, it was imported as DateTime so each entry has 00:00:00 as well



-- Populate Property Address Data

-- 

select *
from [dbo].[NashvilleHousing]
where PropertyAddress is null
order by ParcelID;

-- there are properties with Property Address as null,
-- now the property address is not going to change
-- if we had a reference point to base it off of, we could populate the Property address
-- 


-- on analysing the data from this sql query, we find that there are some records with 
-- the same Parcel ID and address, so Parcel ID maps to Property address
-- so if there multiple records with the same Parcel ID where some records have an address
-- and some records don't have an address, we can map the same address for such records
select *
from [dbo].[NashvilleHousing]
-- where PropertyAddress is null
order by ParcelID;

-- so how to do this?
-- self join

select h1.ParcelID, h1.PropertyAddress, h2.ParcelID, h2.PropertyAddress, 
isnull(h1.PropertyAddress, h2.PropertyAddress) as RequiredPropertyAddress
from [dbo].[NashvilleHousing] h1 
join [dbo].[NashvilleHousing] h2
on h1.ParcelID = h2.ParcelID 
and h1.UniqueID != h2.UniqueID -- this means the ParcelId is the same but it is not the same row
where h1.PropertyAddress is null;

-- updating the table using self join and isNull(MSSQL)
UPDATE h1
SET PropertyAddress = isnull(h1.PropertyAddress, h2.PropertyAddress)
from [dbo].[NashvilleHousing] h1 
join [dbo].[NashvilleHousing] h2
on h1.ParcelID = h2.ParcelID 
and h1.UniqueID != h2.UniqueID -- this means the ParcelId is the same but it is not the same row
where h1.PropertyAddress is null;



-- Breaking Out Address Into Individual Columns (Address, City, State)

-- this query splits the property address into address and state
select substring(PropertyAddress, 1, charindex(',', PropertyAddress) - 1) as Address, -- -1 to remove the comma in the substring
substring(PropertyAddress, charindex(',', PropertyAddress) + 1, len(PropertyAddress)) as State
from [dbo].[NashvilleHousing]

-- now alter the table and add two new columns to store the split address

alter table [dbo].[NashvilleHousing]
add PropertySplitAddress NVARCHAR(255);

update [dbo].[NashvilleHousing]
set PropertySplitAddress = substring(PropertyAddress, 1, charindex(',', PropertyAddress) - 1);

alter table [dbo].[NashvilleHousing]
add PropertySplitCity NVARCHAR(255);

update [dbo].[NashvilleHousing]
set PropertySplitCity = substring(PropertyAddress, charindex(',', PropertyAddress) + 1, len(PropertyAddress))

select * 
from [dbo].[NashvilleHousing];

-- splitting owner address

-- another way to split is using ParseName, it is less of a hassle than substring

-- select substring(OwnerAddress, charindex(',', OwnerAddress), len(OwnerAddress)) as SplitOwnerAddress-- -1 to remove the comma in the substring
-- from [dbo].[NashvilleHousing]

-- parsename expects periods(dots) so replace the commas with dots
-- also parsename works on the data from right to left

select PARSENAME(replace(OwnerAddress, ',', '.'), 3) as SplitOwnerAddress,
PARSENAME(replace(OwnerAddress, ',', '.'), 2) SplitOwnerCity,
PARSENAME(replace(OwnerAddress, ',', '.'), 1) as SplitOwnerState
from [dbo].[NashvilleHousing];

-- keep the alter table statements first, execute them, then run the updates
alter table [dbo].[NashvilleHousing]
add SplitOwnerAddress NVARCHAR(255);

alter table [dbo].[NashvilleHousing]
add SplitOwnerCity NVARCHAR(255);

alter table [dbo].[NashvilleHousing]
add SplitOwnerState NVARCHAR(255);

update [dbo].[NashvilleHousing]
set SplitOwnerAddress = PARSENAME(replace(OwnerAddress, ',', '.'), 3)

update [dbo].[NashvilleHousing]
set SplitOwnerCity = PARSENAME(replace(OwnerAddress, ',', '.'), 2)

update [dbo].[NashvilleHousing]
set SplitOwnerState = PARSENAME(replace(OwnerAddress, ',', '.'), 1)



-- Change Y and N to Yes and No in 'Sold As Vacant' Field
-- stored as bit in this database so didn't run these

select DISTINCT(SoldAsVacant), count(SoldAsVacant)
-- select count(SoldAsVacant)
from [dbo].[NashvilleHousing]
group by SoldAsVacant

select SoldAsVacant,
CASE when SoldAsVacant='Y' then 'Yes'
    else SoldAsVacant='N' then 'No'
    end
from [dbo].[NashvilleHousing]

update [dbo].[NashvilleHousing]
CASE when SoldAsVacant='Y' then 'Yes'
    else SoldAsVacant='N' then 'No'
    end

-- Remove Duplicates (to be done carefully)

WITH RowNumCTE AS (
select *,
ROW_NUMBER() OVER (
    PARTITION BY ParcelID,
                PropertyAddress,
                SalePrice,
                SaleDate,
                LegalReference
                ORDER BY 
                    UniqueId
    ) row_num
from [dbo].[NashvilleHousing]
-- order by ParcelID
)
select *
from RowNumCTE
where row_num > 1
order by PropertyAddress

select *
from [dbo].[NashvilleHousing]

-- delete the duplicates
WITH RowNumCTE AS (
select *,
ROW_NUMBER() OVER (
    PARTITION BY ParcelID,
                PropertyAddress,
                SalePrice,
                SaleDate,
                LegalReference
                ORDER BY 
                    UniqueId
    ) row_num
from [dbo].[NashvilleHousing]
-- order by ParcelID
)
DELETE
from RowNumCTE
where row_num > 1
-- order by PropertyAddress




-- Delete Unused Column (DO this very carefully)

select *
from [dbo].[NashvilleHousing]

-- make sure to delete columns or data carefully
-- while splitting the Property Address into more usable columns, first we created the new columns, then populated the new columns 
-- with data. After verifying that all the data was correctly populated, then we deleted the original Property Address column down here

alter table [dbo].[NashvilleHousing]
drop column OwnerAddress, TaxDistrict, PropertyAddress

alter table [dbo].[NashvilleHousing]
drop column SaleDate

-- why we clean the data - to have columns that are more usable
