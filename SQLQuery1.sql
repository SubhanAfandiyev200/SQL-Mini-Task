create database School
use School

create table Students(
[Id] int primary key identity (1,1),
[Name] nvarchar(100),
[Surname] nvarchar(100),
[Address] nvarchar(100),
[Age] int,
[Email] nvarchar(100) unique,
[Birthday] DateTime
)

create table Teachers(
[Id] int primary key identity(1,1),
[FullName] nvarchar(100),
[Salary] int,
[Age] int,
[Email] nvarchar(100) unique
)

create table Classes(
[Id] int primary key identity(1,1),
[Name] nvarchar(100)
)

create table Room(
[Id] int primary key identity(1,1),
[Name] nvarchar(100),
[Capacity] int
)

create table Subjects(
[Id] int primary key identity(1,1),
[Name] nvarchar(100)
)

create table StaffMembers(
[Id] int primary key identity(1,1),
[FullName] nvarchar(100),
[Salary] int
)

create table Roles(
[Id] int primary key identity(1,1),
[Name] nvarchar(100)
)

create table Cities(
[Id] int primary key identity(1,1),
[Name] nvarchar(100)
)

create table Countries(
[Id] int primary key identity(1,1),
[Name] nvarchar(100)
)

alter table Students
add ClassId int,
CityId int
alter table Students
add constraint FK_Students_Classes
foreign key (ClassId)
references Classes(Id)
alter table Students
add constraint FK_Students_Cities
foreign key (CityId)
references Cities(Id)

alter table Cities
add CountyId int
EXEC sp_rename 'Cities.CountyId', 'CountryId', 'COLUMN';
alter table Cities
add constraint FK_Cities_Contries
foreign key (CountryId)
references Countries(Id)

alter table StaffMembers
add CityId int
alter table StaffMembers
add constraint FK_StaffMembers_Cities
foreign key (CityId)
references Cities(Id)

create table StaffMembersRoles(
[Id] int primary key identity(1,1),
[StaffMemberId] int,
[RoleId] int
)

alter table StaffMembersRoles
add constraint FK_StaffMembersRoles_StaffMembers
foreign key (StaffMemberId)
references StaffMembers(Id)

alter table StaffMembersRoles
add constraint FK_StaffMembersRoles_Roles
foreign key (RoleId)
references Roles(Id)

create table TeacherClasses(
[Id] int primary key identity(1,1),
[TeacherId] int,
[ClassId] int
)

alter table TeacherClasses
add constraint FK_TeacherClasses_Teachers
foreign key (TeacherId)
references Teachers(Id)
alter table TeacherClasses
add constraint FK_TeacherClasses_Classes
foreign key (ClassId)
references Classes(Id)

create table RoomClasses(
[Id] int primary key identity(1,1),
[RoomId] int,
[ClassId] int
)

alter table RoomClasses
add constraint FK_RoomClasses_Room
foreign key (RoomId)
references Room(Id)
alter table RoomClasses
add constraint FK_RoomClasses_Classes
foreign key (ClassId)
references Classes(Id)

create table SubjectClasses(
[Id] int primary key identity(1,1),
[SubjectId] int,
[ClassId] int
)

alter table SubjectClasses
add constraint FK_SubjectClasses_Subjects
foreign key (SubjectId)
references Subjects(Id)
alter table SubjectClasses
add constraint FK_SubjectClasses_Classes
foreign key (ClassId)
references Classes(Id)

ALTER TABLE Students
ALTER COLUMN [Birthday] nvarchar(100);

use School

------1) Telebelerin ve muellimlerin orta yashlarinin hasilini tapin.

SELECT (SELECT AVG(Age) FROM Students) * (SELECT AVG(Age) FROM Teachers) 'Result'

---2) Bakidan qiraqda yashayan telebelerin sayini tapin.

select Count(*) 'Result' from Students s 
join Cities c
on c.Id = s.CityId
Where c.Name != 'Baku'

---3) Butun telebe ve muellimlerin yashlarinin cemini tapin.

select (select sum(Age) from Students) + (select sum(Age) from Teachers) 'Result'

-----4) Telebeleri Adini,Soyadini,Email-ni,Age-ni, Yashadigi seheri, Olkeni, onlarin oxudugu sinifi, tedris kecdiyi otagi birlikde gosteren bir view yazin.

create view vw_Students
as
select s.Name 'Student Name',s.Surname,s.Email,s.Age,c.Name'City Name',ct.Name'Country Name',cl.Name 'Class',r.Name 'Room Name' from Students s
join Cities c
on c.Id = s.CityId
join Countries ct
on c.CountryId=ct.Id
join Classes cl
on cl.Id = s.ClassId
join RoomClasses rc 
on rc.ClassId = cl.Id
join Room r 
on r.Id = rc.RoomId
select * from vw_Students

-----5) Sinifleri fennleri ile birlikde gosteren view yazin.

create view vw_ClassesAndSubjects
as
SELECT cl.Name 'Class', s.Name 'Subject' FROM SubjectClasses sc
JOIN Classes cl 
ON cl.Id = sc.ClassId
JOIN Subjects s 
ON s.Id = sc.SubjectId;
select * from vw_ClassesAndSubjects

----6) Telebeler ucun parametr olaraq serchText qebul eden search function yazin. (Name ve surname-e gore)

create function fn_SearchText(@text nvarchar(100))
returns table 
as
return(
select [Name],Surname,Email,Age from Students 
WHERE Name + ' ' + Surname LIKE '%' + @text + '%'
       OR Surname + ' ' + Name LIKE '%' + @text + '%'
)
select * from dbo.fn_SearchText('k')

--------7) Mektebin daxili ishcilerini rollari ile birlikde gosterin.

select sm.FullName 'Employee Fullname',r.Name 'Role' from StaffMembersRoles smr
inner join StaffMembers sm
on sm.Id = smr.StaffMemberId
inner join Roles r
on r.Id = smr.RoleId

------8) Telebeler ucun age qebul eden function yazin. Function yashi gelen ageselect * from-den ashagi olan telebelerin sayini qaytarsin.

create function fn_FilterByAge(@age int)
returns int
as
begin
declare @studentCount int
select @studentCount = Count(*) from Students where Age<@age
return @studentCount
end
select dbo.fn_FilterByAge(20) 'Result'

----9) Bazaya telebele elave eden procedure yazin.

create procedure sp_AddStudent
@Name NVARCHAR(50),
@Surname NVARCHAR(50),
@Age INT,
@Email NVARCHAR(100),
@ClassId INT,
@CityId INT
AS
BEGIN
INSERT INTO Students (Name, Surname, Age, Email, ClassId, CityId)
VALUES (@Name, @Surname, @Age, @Email, @ClassId, @CityId)
END

exec sp_AddStudent 'Nail','Kemerli',21,'kemerli.nail@gmail.com',1,1

-----10) Muellimin datalarini bazadan silen procedure yazin.(SoftDelete ile)
ALTER TABLE Teachers ADD IsDeleted BIT NOT NULL DEFAULT 0;
CREATE PROCEDURE sp_SoftDeleteTeacherById
@TeacherId INT
AS
BEGIN
UPDATE Teachers
SET IsDeleted = 1
WHERE Id = @TeacherId;
END; 

----11) Function yazirsiz. Function TeacherId qebul edecek. Hemin function, Muellimi functiona gelen id-li muellime beraber olan telebelerin butun datalarini ve muelliminin adini qaytarsin.

CREATE FUNCTION fn_GetStudentsByTeacherId (@TeacherId INT)
RETURNS TABLE
AS
RETURN
(
SELECT s.Id AS StudentId,s.Name 'StudentName',s.Surname 'StudentSurname',s.Age 'StudentAge',s.Email 'StudentEmail',s.Address 'StudentAddress',s.Birthday,s.ClassId,s.CityId,t.FullName 'TeacherFullName' FROM Students s
JOIN TeacherClasses tc 
ON tc.ClassId = s.ClassId
JOIN Teachers t 
ON t.Id = tc.TeacherId
WHERE t.Id = @TeacherId
);

select * from fn_GetStudentsByTeacherId(2)

----- 12)Telebeler ucun function yazirsiz. Dogum tarixi functiona gelen tarixler arasinda olan telebelerin sayini hemin function qaytarsin.
---????

----13) StaffMembers ucun function yazirsiz.Function Maashi functiona gelen 2 maash araliginda olan member-lerin maashlarinin cemini qaytarsin.
create function fn_SalaryIntervalForEmployees(@minSalary int,@maxSalary int)
returns int
as
begin
declare @sumOfSalaries int
select @sumOfSalaries = Sum(Salary) from StaffMembers
where Salary>@minSalary and Salary<@maxSalary
return @sumOfSalaries
end

select dbo.fn_SalaryIntervalForEmployees(10,1000) 'result'

----14) Muellimler ucun Procedure yazirsiz. Procedure muellimin Id-sine gore maashini deyise bilsin. Id procedura parametr olaraq gelecek.
create procedure sp_UpdateteacherSalary
@TeacherId int,
@NewSalary int
as
begin
UPDATE Teachers
    SET Salary = @NewSalary
    WHERE Id = @TeacherId;
end

----15) Function yazirsiz. Function 2 parametr qebul edir, Hemin function yashlari hemin araqlinda olan butun muellimlerin, telebelerin sayini qaytarsin.

create function fn_CountOfStudentsAndTeachersBetweenAgeInterval(@minAge int,@maxAge int)
returns int
as
begin
declare @countOfStudentsAndTeachers int
select @countOfStudentsAndTeachers = (SELECT COUNT(*) FROM Students WHERE Age BETWEEN @minAge AND @maxAge) +(SELECT COUNT(*) FROM Teachers WHERE Age BETWEEN @minAge AND @maxAge);
return @countOfStudentsAndTeachers
end

select dbo.fn_CountOfStudentsAndTeachersBetweenAgeInterval(10,30) 'Result'

-----16) Muellimler ucun function yazirsiz. Function emaili hemin functiona gelen parametrle bashlayan muellimlerin yash ortalamasini qaytarsin.

create function fn_GetAvarageAgesOfTeachersByEmail(@email nvarchar(100))
returns int
as
begin
declare @avgAge int
select @avgAge = avg(age)from Teachers where Email LIKE @email + '%';
return @avgAge
end

select dbo.fn_GetAvarageAgesOfTeachersByEmail('a') 'Result'

----17) View yaradirsiz. Viewda StaffMember-ler, Onlarin yashadigi olke ve sheher gorunmelidir.

create view vw_StaffMembersCityAndCountry
as
select sm.FullName,c.Name'City',ct.name'Country' from StaffMembers sm
join Cities c
on sm.CityId = c.Id
join Countries ct
on c.CountryId = Ct.Id

select * from vw_StaffMembersCityAndCountry

----18) Telebeler table-dan en boyuk yash ile muellimler table-dan en kicik yashi tapib onlarin hasilini geri qaytaran function yazin.

create function fn_MaxAgeOfStudentsAndMinAgeOfTeachers()
returns int
as
begin
DECLARE @maxStudentAge INT
DECLARE @minTeacherAge INT
DECLARE @result INT
SELECT @maxStudentAge = MAX(Age) FROM Students
SELECT @minTeacherAge = MIN(Age) FROM Teachers
SET @result = @maxStudentAge * @minTeacherAge
RETURN @result
END

select dbo.fn_MaxAgeOfStudentsAndMinAgeOfTeachers() 'Result'
