----TASK1 

SELECT   c.Code,UPPER(c.Title) as Course_Name ,d.Name as Department_Name,
CONCAT(c.CreditHours ,' Credit Hours ') as Course_Hours
,CONCAT(CAST(ROUND(c.Price, 2) AS DECIMAL(18, 2)), ' EGP') AS Course_Price 
  FROM academic.Courses as c
  inner join academic.Departments as d
	on c.DepartmentId = d.Id
  where c.IsActive = 1
  order by c.Price desc , c.Code asc;

  ---TASK 4
  SELECT   
      c.Code AS Code ,
      c.Title AS Course,
      c.CreditHours AS CreditHours,
      c.Price AS Price  
  FROM  academic.Courses AS c
  LEFT JOIN content.CourseModules AS m
  ON c.id = m.CourseId
  WHERE m.CourseId is null
  order by Course desc , CreditHours asc

------------- task 5 

SELECT  i.InvoiceNumber as InvoiceNumber  
         ,sp.Id AS StudentNumber
       ,CONCAT(i.DueAtUtc, ' ', i.DueAtUtc) AS [Due (UTC)]

      ,i.TotalAmount AS Total 
      ,i.PaidAmount AS Paid,
       (i.TotalAmount - i.PaidAmount) AS Remining
       ,DATEDIFF(day, i.DueAtUtc, SYSUTCDATETIME()) AS DaysUntilDue
  FROM finance.Invoices AS i
  LEFT JOIN [identity].StudentProfiles AS sp
   ON sp.id = i.StudentId
  WHERE  PaidAmount IS NOT NULL AND  PaidAmount < TotalAmount
ORDER BY Remining ASC, InvoiceNumber DESC;

--------------------- task 7
SELECT   
     c.Title as Course,
     concat(c.Code,'-',s.SectionCode) As Section,
     t.Name as Term,
     DATEDIFF(day, t.StartDate, t.EndDate) AS TermLength,
     count(e.StudentId) as seats
  FROM [LmsTrainingLab].[delivery].[Sections] as s
  inner join academic.Courses as c 
  on s.CourseId = c.Id
  inner join delivery.AcademicTerms  as t 
    on s.TermId = t.Id
left join delivery.Enrollments AS e
    ON e.SectionId = s.Id
   group by c.Title,s.SectionCode,c.Code,t.Name,t.StartDate,t.EndDate
    
  order by Section asc,Term desc,t.StartDate desc

  ----------- task 8
    select  
        sp.StudentNumber as StudentNo, 
        s.SectionCode as Section,
        CONCAT(u.FirstName,' ',u.LastName) as FullName,
        e.EnrolledAtUtc as Enrolled,
        e.FinalScore as FinalScore,
        case
            when e.FinalScore is null then 'Pending'
            else e.FinalGrade 
            end as Grade

   from delivery.Enrollments as e 
   join delivery.Sections as s
   on e.SectionId = s.Id
   join [identity].StudentProfiles as sp
    on e.StudentId  = sp.Id
   left join [identity].Users as u
        on sp.UserId = u.Id
    group by sp.StudentNumber, s.SectionCode,u.FirstName,u.LastName, e.EnrolledAtUtc,e.FinalScore,e.FinalGrade
    order by Grade asc,StudentNo desc
    --------------task 9 
    select 
	c.Title as Course,
	m.Title as Module,
	l.Title as Title,
	case 
		when l.EstimatedMinutes is null then 0 
		else l.EstimatedMinutes 
		end as  Minutes,
	case
		when m.id is null then ' Module Missing'
		when l.id is null then 'Lesson Missing'
		when l.IsPublished = 0 then 'Draft'
		when l.IsPublished = 1 then 'Ready'
		end as Status
from academic.Courses as c
left join  content.CourseModules as m 
on m.CourseId = c.Id
left join content.Lessons as l
on l.ModuleId = m.Id
ORDER BY
    c.Title,
    m.Title,
    l.Title;

    -----------task 10

    SELECT   stp.EmployeeNumber as EmployeeNumber
      ,CONCAT(u.FirstName,' ',u.LastName) as Instructor,
      stp.AcademicTitle as Title,
      c.Title as Course,
      ds.SectionCode as Section,
      DATEDIFF(MONTH, stp.HireDate, GETDATE()) as MonthsofService
  FROM [LmsTrainingLab].[identity].[InstructorProfiles] as  stp
  inner join [identity].Users as u 
  on stp.UserId = u.Id
  left join delivery.SectionInstructors as dis
  on dis.InstructorId = stp.Id
  left join delivery.Sections as ds
  on dis.SectionId = ds.Id 
  left join academic.Courses as c
  on ds.CourseId  = c.id
  order by MonthsofService desc , Instructor asc


  -------Task 11 — Passed or Failed? not finished yet

  SELECT  
      sp.StudentNumber as studentNumber
      ,CONCAT(u.FirstName,' ',u.LastName) as FullName,c.Code as Code, c.Title as  Course,ds.SectionCode as Section
  FROM [LmsTrainingLab].[delivery].[Enrollments] as de
  left join delivery.Sections as ds
  on de.SectionId = ds.Id
  left join academic.Courses as c 
  on ds.CourseId = c.Id
  inner join [identity].StudentProfiles as sp
  on de.StudentId  = sp.Id
  inner join [identity].Users as u
  on sp.UserId = u.Id
  group by   sp.StudentNumber,u.FirstName,u.LastName,c.Title,c.Code,ds.SectionCode

  
 ------------task 12
  WITH EnrollStatus AS (
    SELECT
        e.SectionId,
        COUNT(*) AS EnrolledCount
    FROM delivery.Enrollments AS e
    INNER JOIN ref.EnrollmentStatuses AS es
        ON e.EnrollmentStatusId = es.Id
    WHERE es.Code = 'ENROLLED'
    GROUP BY e.SectionId
),
SectionSeats AS (
    SELECT
        s.SectionCode,
        s.CourseId,
        s.Capacity,
        COALESCE(est.EnrolledCount, 0) AS EnrolledCount,
        s.Capacity - COALESCE(est.EnrolledCount, 0) AS Seats
    FROM delivery.Sections AS s
    LEFT JOIN EnrollStatus AS est
        ON est.SectionId = s.Id
),
CourseData AS (
    SELECT
        c.Title AS Course,
        ss.SectionCode,
        ss.Capacity,
        ss.EnrolledCount,
        ss.Seats,
        CAST(
            (CAST(ss.EnrolledCount AS DECIMAL(18, 2)) * 100)
            / NULLIF(ss.Capacity, 0)
            AS DECIMAL(10, 2)
        ) AS OccupancyPercentage
    FROM academic.Courses AS c
    INNER JOIN SectionSeats AS ss
        ON ss.CourseId = c.Id
)
SELECT *
FROM CourseData;

---------------- task 13
SELECT 

    c.Code AS Code,
    c.Title AS Course,
   COUNT(e.FinalScore) AS Graded,
MAX(e.FinalScore) AS Highest,
MIN(e.FinalScore) AS Lowest,
AVG(e.FinalScore) AS Average,
SUM(
    CASE
         WHEN e.FinalScore > c.PassingScore THEN 1 ELSE 0 END)  AS Passed,
SUM(
    CASE
         WHEN e.FinalScore < c.PassingScore THEN 1 ELSE 0 END)  AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s
    ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id

WHERE e.FinalScore IS NOT NULL
GROUP BY c.Code,c.Title
ORDER BY Code 

--------------------task 15

SELECT 
   Code,Title, CONCAT(price,' ','EGP') as price
FROM academic.Courses
WHERE IsActive = 1
AND Price > (
    SELECT AVG(Price)
    FROM academic.Courses
    WHERE IsActive = 1
);

-----------taaks 16

with rankedData as (
  select *,DENSE_RANK() OVER(ORDER BY CreditHours DESC) AS rnk
  from academic.Courses
) 
 
SELECT  Code , Title, CreditHours,Price
FROM academic.Courses
WHERE IsActive = 1 and   CreditHours  in (select CreditHours  from rankedData where rnk <=2)
order by CreditHours desc, price  desc


-------task 17 

with rankedData as (
  select *,DENSE_RANK() OVER(ORDER BY price DESC) AS rnk
  from academic.Courses
)

 
 
SELECT  Code , Title, CreditHours,Price
FROM academic.Courses
WHERE IsActive = 1 and   price  in (select price  from rankedData where rnk =2)
order by CreditHours desc, price  desc

---------task 18
WITH CoursePrice AS (
    SELECT  c.title,c.code,d.Name,c.price,
           DENSE_RANK() OVER (
               PARTITION BY c.DepartmentId
               ORDER BY c.price  DESC
           ) AS rnk
    FROM academic.Courses   AS c
    INNER JOIN academic.Departments as d
       ON c.DepartmentId = d.Id and c.IsActive =1
)
SELECT  *
FROM CoursePrice
WHERE rnk = 1;

---------task 19
SELECT  d.Name as Department,Count(CourseData.CourseId) As Graded,AVG(CourseData.CourseAverage) as DepartmentAvergae
FROM (
    SELECT
        s.CourseId,
        c.DepartmentId,
        AVG(e.FinalScore) AS CourseAverage
    FROM delivery.Enrollments AS e
    INNER JOIN delivery.Sections AS s
        ON e.SectionId = s.Id
    INNER JOIN academic.Courses AS c
        ON s.CourseId = c.Id
    GROUP BY s.CourseId, c.DepartmentId
) AS CourseData
inner join academic.Departments as d 
on CourseData.DepartmentId = d.id
group by CourseData.DepartmentId,d.Name

