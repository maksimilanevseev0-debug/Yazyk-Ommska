create database ANO_YazykOmska
go

use ANO_YazykOmska
go

-- Организация
create table Organizations 
(
OrgID int identity(1,1) primary key,
Name nvarchar(200) not null,
OGRN char(13) unique,
Address nvarchar(300)
)

-- Люди (учредители, директор, сотрудники)
create table Persons 
(
PersonID int identity(1,1) primary key,
FIO nvarchar(200) not null,
Phone nvarchar(50)
)

-- Связь "учредители"
create table Founders 
(
OrgID int foreign key references Organizations(OrgID),
PersonID int foreign key references Persons(PersonID),
primary key (OrgID, PersonID)
)

-- Сотрудники
create table Employees 
(
EmpID int identity(1,1) primary key,
OrgID int foreign key references Organizations(OrgID),
PersonID int foreign key references Persons(PersonID),
Position nvarchar(100),
HireDate date
)

-- Проекты
create table Projects 
(
ProjectID int identity(1,1) primary key,
OrgID int foreign key references Organizations(OrgID),
ProjectName nvarchar(200),
Budget decimal(12,2),
Status nvarchar(30) default 'ACTIVE'
)

-- Гранты
create table Grants 
(
GrantID int identity(1,1) primary key,
ProjectID int foreign key references Projects(ProjectID),
GrantName nvarchar(200),
Amount decimal(12,2)
)

create login DirLogin with password = 'Dir123!'
create login MgrLogin with password = 'Mgr123!'
create login VolLogin with password = 'Vol123!'

create user DirUser for login DirLogin
create user MgrUser for login MgrLogin
create user VolUser for login VolLogin

alter role db_owner add member DirUser
alter role db_datareader add member MgrUser
grant insert, update on Projects to MgrUser
alter role db_datareader add member VolUser

insert into Organizations(Name, OGRN, Address) values
('АНО «Язык Омска»', '1234567890123', 'с. Дружино, ул. Пушкина, 18')

insert into Persons(FIO, Phone) values
('Гардер Александр Денисович', '111'),
('Прохоренко Иван Иванович', '222'),
('Иванов Петр Сергеевич', '333'),
('Смирнова Анна Алексеевна', '444'),
('Кузнецов Дмитрий Владимирович', '555'),
('Попова Елена Олеговна', '666'),
('Сидоров Олег Игоревич', '777')

insert into Founders values 
(1,1),
(1,2)  -- 2 учредителя

insert into Employees(OrgID, PersonID, Position, HireDate) values
(1,1,'Директор','2026-10-16'),
(1,3,'Разработчик','2026-11-01'),
(1,4,'Контент-менеджер','2026-11-01'),
(1,5,'Системный администратор','2026-11-01'),
(1,6,'Волонтер','2026-11-01')

insert into Projects(OrgID, ProjectName, Budget) values
(1,'Мобильное приложение «Язык Омска»',250000),
(1,'Сленг омской молодежи',50000),
(1,'Омск: говорим правильно',30000)

insert into Grants(ProjectID, GrantName, Amount) values
(1,'Фонд президентских грантов',250000),
(2,'Грант мэрии Омска',50000),
(3,'Региональный грант',30000)

