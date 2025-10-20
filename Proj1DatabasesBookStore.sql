/*
	Project 1 of COP4710, fall 2025, for 7 weeks until Oct 19.

	This file contains 36 SQL queries in three parts: 
	1. BASIC-1 ~ BASIC-10
	2. Q1 ~ Q21
	3. ACTION-1 ~ ACTION-5

	Each query requires you to enter one (or more) SQL DML statement in the space provided 
	beneath the question.
	
	They are all about data retrieval or modification of the BookStore database in SQL Server. 
	
	Some are simple queries but many involve joins and/or subqueries as well as aggregates, 
	string or date functons, and sorting techniques. A few (i.e., Q9, 19, and 21) may require 
	to be solved more than once, each uses a different technique.

	For your convenience, the correct output is attached in each problem except Part 3. These 
	output are based on the original BookStore database. Once any of ACTION-1 ~ ACTION-5 is 
	performed, the output could be changed and different from what is attached.

	For ACTION-1 ~ ACTION-5, because each will modify the contents of certain table, it's
	suggested you "wrap" your action query up inside a transaction, which may contain SELECT
	statements to verify the data change immediately after the data change but can evenutally
	rollback to reverse/undo the data change. Without transaction, you may need to re-install
	the BookStore in order to use the original version of database.
*/

use [BookStore];

-------------------------------------------- PART 1 --------------------------------------------

/* BASIC-1.
Find authors whose salary is above $20,000 and who are female or whose 
gender is unidentified (U). Display the total number of these authors and
their average salary.

--output:

TotalAuthors  AverageSalary
------------  ---------------------
5             26000.00
*/

-- Query by Pedro Gonzalez-Guzman
SELECT COUNT(*) AS 'TotalAuthors', FORMAT(AVG(a.au_salary), 'C', 'en-US') AS 'AverageSalary'
FROM Authors a
WHERE a.au_salary > 20000 AND (a.au_gender = 'F' OR a.au_gender = 'U')


/* BASIC-2.
For authors who write one or more books, how many of them are male, 
and how many are female? How many books male authors write, and how
many female authors write? Do not count the same author or same title 
twice because an author may write more than one book.

--output:

au_gender TotalAuthors TotalBooks
--------- ------------ -----------
F         9            14
M         9            9
*/

-- Query by Amad Diarra
select a.au_gender, count(distinct a.au_id) as "TotalAuthors", count(distinct b.title_id) as "TotalBooks"
from Authors a inner join BookAuthor b
    on a.au_id = b.au_id
GROUP BY a.au_gender
HAVING a.au_gender = 'F' OR a.au_gender = 'M'


/* BASIC-3.
In the Jobs table, which three jobs have been assigned to most employees?
Display each job's id and total of employees. In case there are more than 
three jobs that satisfy the same condition, they must be all included. 

--output:

job_id TotalEmployees
------ --------------
5      7
6      4
7      4
8      4
9      4
10     4
11     4
*/

-- Query by Rory Croasdale
SELECT TOP 3 WITH TIES j.job_id, COUNT(e.job_id) as [TotalEmployees]
FROM Jobs j
	JOIN Employees e
		ON e.job_id = j.job_id
GROUP BY j.job_id
ORDER BY COUNT(e.job_id) DESC


/* BASIC-4.
Same question as BASIC-3 but include also job description in the output.

--output:

job_id job_desc                                           TotalEmployees
------ -------------------------------------------------- --------------
5      Publisher                                          7
6      Managing Editor                                    4
7      Marketing Manager                                  4
8      Public Relations Manager                           4
9      Acquisitions Manager                               4
10     Productions Manager                                4
11     Operations Manager                                 4
*/

-- Query by Pedro Gonzalez-Guzman
SELECT TOP 3 WITH TIES j.job_id, j.job_desc, COUNT(e.job_id) as [TotalEmployees]
FROM Jobs j
	JOIN Employees e
		ON e.job_id = j.job_id
GROUP BY j.job_id, j.job_desc
ORDER BY COUNT(e.job_id) DESC



/* BASIC-5.
In the Jobs table, which job(s) has never been assigned to an employee?
Display the job's id and description. 

--output:

job_id job_desc
------ --------------------------------------------------
1      New Hire - Job not specified
*/

-- Query by Amad Diarra
select i.job_id, i.job_desc
from Jobs i 
     left join Employees e on e.job_id = i.job_id
where e.job_id is null


/* BASIC-6.
Display the title of books if their title begins and ends with the same
letter or their title is ended with '?' or '!'.

--output:

title
----------------------------------
You Can Combat Computer Stress!
Straight Talk About Computers
Silicon Valley Gastronomic Treats
But Is It User Friendly?
Etiquette
Is Anger the Enemy?
Sushi, Anyone?
*/

-- Query by Rory Croasdale
SELECT title
FROM Books
WHERE LEFT(title, 1) = RIGHT(title, 1) OR
	  RIGHT(title, 1) = '?' OR
	  RIGHT(title, 1) = '!';


/* BASIC-7.
Find books with an unknown price. Display their title_id, title, 
type, price, and pubdate. Let the book published most recently
be printed first.

--output:

title_id title                               type         price  pubdate
-------- ----------------------------------- ------------ ------ ----------
MC3026	 The Psychology of Computer Cooking	 UNDECIDED    NULL	 2023-04-08
PC9999	 Etiquette							 popular_comp NULL	 2020-04-08
*/

-- Query by Pedro Gonzalez-Guzman
SELECT b.title_id, b.title, b.type, b.price, b.pubdate
FROM Books b
WHERE b.price IS NULL
ORDER BY b.pubdate DESC



/* BASIC-8.
If we divide all books in the Books table into two halves based on 
each book's ytd_sales--one is the best sellers and the other is not. 
What books belong to the best sellers? Print their title_id, title, 
and ytd_sales in the order of ytd_sales (z->a).

--output:

title_id title                                      ytd_sales
-------- ----------------------------------------- ---------
MC3021   The Gourmet Microwave                      22246
BU2075   You Can Combat Computer Stress!            18722
TC4203   Fifty Years in Buckingham Palace Kitchens  15096
PC1035   But Is It User Friendly?                    8780
PC8888   Secrets of Silicon Valley                   4095
BU7832   Straight Talk About Computers               4095
BU1032   The Busy Executive's Database Guide         4095
TC7777   Sushi, Anyone?                              4095
*/

-- Query by Amad Diarra
select top (select count(ytd_sales) / 2 from Books
) title_id, title, ytd_sales
from Books
order by ytd_sales desc;


/* BASIC-9.
Which author has written the most books? Here the books include 
those he/she wrote alone or with some other authors. Find his/her
au_id. It's possible there are more than one author satisfy this
condition, so, be sure your statement can always get all of them.

--output:

au_id
-----------
52 
*/

-- Query by Rory Croasdale
SELECT TOP 1 WITH TIES ba.au_id
FROM BookAuthor ba
GROUP BY ba.au_id
ORDER BY COUNT(DISTINCT ba.title_id) DESC;


/* BASIC-10.
Same question as BASIC-9 but include his/her first name and last name
in the output.

--output:

au_id  au_fname  au_lname    
-----  --------  ----------  
52     Stearns   MacFeather  
*/

-- Query by Pedro Gonzalez-Guzman
SELECT TOP 1 WITH TIES ba.au_id, a.au_fname, a.au_lname
FROM BookAuthor ba
	JOIN Authors a
		ON a.au_id = ba.au_id
GROUP BY ba.au_id, a.au_fname, a.au_lname
ORDER BY COUNT(DISTINCT ba.title_id) DESC;



-------------------------------------------- PART 2 --------------------------------------------

/* Q1.
Same question as BASIC-10 but include the total number of books he/she wrote
in the output.

--output:

au_id  au_fname  au_lname    TotalBooks
-----  --------  ----------  -----------
52     Stearns   MacFeather  3
*/

-- Query by Amad Diarra
select a.au_id, a.au_fname, a.au_lname, count(distinct b.title_id) as "TotalBooks"
from Authors a join BookAuthor b
    on a.au_id = b.au_id
group by a.au_id, a.au_fname, a.au_lname
having count(distinct b.title_id) = (
	select max(BookCount.TotalBooks)
	from (select count(distinct b2.title_id) as TotalBooks
		 from BookAuthor b2
		 group by b2.au_id
	) as BookCount
)


/* Q2.
Which book was not written by a single author? For each of such books, 
display its title_id, title, and the total number of authors.

--output:

title_id title                                                                            TotalAuthors
-------- -------------------------------------------------------------------------------- ------------
BU1032   The Busy Executive's Database Guide                                              2
BU1111   Cooking with Computers: Surreptitious Balance Sheets                             2
MC3021   The Gourmet Microwave                                                            2
PC8888   Secrets of Silicon Valley                                                        3
PS1372   Computer Phobic AND Non-Phobic Individuals: Behavior Variations                  2
PS2091   Is Anger the Enemy?                                                              2
TC3218   Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean                  4
TC7777   Sushi, Anyone?                                                                   3
*/

-- Query by Rory Croasdale
SELECT b.title_id, b.title, COUNT(a.au_id) AS 'TotalAuthors'
FROM Books b
	JOIN BookAuthor ba
		ON ba.title_id = b.title_id
	JOIN Authors a
		ON a.au_id = ba.au_id
GROUP BY b.title_id, b.title
HAVING COUNT(a.au_id) > 1


/* Q3.
For each author of the book(s) that has the most authors, display his/her
au_id, phone, and the book's title_id and title in the order of author id.

--output:

au_id       au_phone     title_id title
----------- ------------ -------- ---------------------------------------------------------------
111         415 734-2919 TC3218   Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean
16          219 547-9982 TC3218   Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean
2           415 658-9932 TC3218   Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean
63          301 946-8853 TC3218   Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean
*/

-- Query by Pedro Gonzalez-Guzman
SELECT a.au_id, a.au_phone, ba.title_id, b.title
FROM Authors a
	JOIN BookAuthor ba
		ON ba.au_id = a.au_id
	JOIN Books b
		ON b.title_id = ba.title_id
WHERE ba.title_id IN 
	(
		SELECT TOP 1 WITH TIES ba1.title_id
		FROM BookAuthor ba1
		GROUP BY ba1.title_id
		ORDER BY COUNT(DISTINCT ba1.au_id) DESC
	)
ORDER BY ba.au_id


/* Q4.
Are there authors whose first name begins and ends with an identical letter?
Find their latest published books and display their au_id, first name, last name,
book's id, publishing date, and title.

--output:

au_id au_fname  au_lname   title_id	pubdate		title
----- --------  ---------- --------	----------	-----------------------------------------------
52	  Stearns	MacFeather	PS1372	2022-10-21	Computer Phobic AND Non-Phobic Individuals: Behavior Variations
*/

-- Query by Amad Diarra
with RankedBooks as (
    select 
        a.au_id,
        a.au_fname,
        a.au_lname,
        bk.title_id,
        bk.pubdate,
        bk.title,
        row_number() over (
            partition by a.au_id 
            order by bk.pubdate desc
        ) as rn
    from Authors a
    join BookAuthor ba on a.au_id = ba.au_id
    join Books bk on ba.title_id = bk.title_id
    where lower(left(a.au_fname, 1)) = lower(right(a.au_fname, 1))
)
select 
    au_id,
    au_fname,
    au_lname,
    title_id,
    pubdate,
    title
from RankedBooks
where rn = 1;


/* Q5.
Every author's phone is stored with a format like 415 735-4228, where 415 is 
the areacode and 735-4228 is the phone number. 

Find author's phone whose areacode and phone number begin and end with the same
digit separately like 615 696-8275, where both begin with 6 and end with 5.

Display his/her id, phone, both_begin, and both_end in the order of phone. Here
'both_begin' displays the digit that areacode and phone number begin with, and
'both_end' displays the digit that areacode and phone number end with.

--output:

au_id   au_phone		both_begin		both_end
-----	------------	-----------		---------
59		408 486-2428	4				8
19		615 696-8275	6				5
*/

-- Query by Rory Croasdale
SELECT a.au_id, a.au_phone, LEFT(a.au_phone, 1) AS both_begin, RIGHT(a.au_phone, 1) AS both_end
FROM Authors a
WHERE (LEFT(a.au_phone, 1) = SUBSTRING(a.au_phone, 5, 1)) AND (RIGHT(a.au_phone, 1) = SUBSTRING(a.au_phone, 3, 1))
ORDER BY a.au_phone;


/* Q6.
Albert Ringer has written more than one book. We are asked to find other
authors who did the same total number of books as Albert Ringer. Display 
their id, first name, and last name in the order of their id. Do not hard 
code any data values in your query except those are mentioned here.

--output:

au_id       au_fname             au_lname
----------- -------------------- ---------
100         Albert               Ringer
103         Anne                 Ringer
16          Michel               DeFrance
2           Abraham              Bennet
25          Johnson              Green
45          Burt                 Locksley
57          Michael              O'Leary
*/

-- Query by Pedro Gonzalez-Guzman
SELECT ba.au_id, a.au_fname, a.au_lname
FROM BookAuthor ba
	JOIN Authors a
		ON a.au_id = ba.au_id
GROUP BY ba.au_id, a.au_fname, a.au_lname
HAVING COUNT(DISTINCT ba.title_id) = 
	(
		SELECT COUNT(DISTINCT ba2.title_id)
		FROM BookAuthor ba2
		JOIN Authors ar
			ON ar.au_id = ba2.au_id
		WHERE ar.au_fname = 'Albert' AND ar.au_lname = 'Ringer'
	)
ORDER BY COUNT(DISTINCT ba.title_id) DESC;


/* Q7.
We are told that Sheryl Hunter is an author of some book but she is 
not the only author of the book. Find this book's id and title together
with every author's id and name, NOT including Sheryl Hunter.

--output:

title_id title                      au_id       au_fname au_lname
-------- -------------------------  ----------- -------- -----------
PC8888   Secrets of Silicon Valley  21          Ann      Dull
PC8888   Secrets of Silicon Valley  52          Stearns  MacFeather
*/

-- Query by Amad Diarra
select b.title_id, bk.title, a.au_id, a.au_fname, a.au_lname
from BookAuthor b join Authors a 
on b.au_id = a.au_id
join Books bk on b.title_id = bk.title_id
where b.title_id in (
    select ba.title_id
    from BookAuthor ba
    join Authors au on ba.au_id = au.au_id
    where au.au_fname = 'Sheryl' and au.au_lname = 'Hunter'
)
and not (a.au_fname = 'Sheryl' and a.au_lname = 'Hunter');


/* Q8.
Find the employee who works for the publisher with a job description 
'Marketing Manager' and the publisher publishes a book whose title is
'Is Anger the Enemy?' Display his id, emp_name, and hire date. Solve this
query by using only join(s) with no subqueries. Here emp_name displays
the full name of the employee like 'John P Smith' or 'John - Smith',
i.e., display '-' if no middle initial.

--output:

emp_id    emp_name          hire_date	pub_name
--------- -----------------	----------  ---------------------
M-L67958F Maria - Larsson	2022-03-27	Algodata Infosystems
PDI47470M Palle D Ibsen     2023-05-09	New Moon Books
*/

-- Query by Rory Croasdale

-- NOTE TO GRADER: Publisher "Algodata Infosystems" doesn't seem to publish a book titled "Is Anger the Enemy?".	
--                 This query can only return an employee from Publisher "Palle D Ibsen"

SELECT e.emp_id, 
	   e.fname + ' ' + IIF(e.minit = '', '-', e.minit) + ' ' + e.lname AS emp_name,
	   e.hire_date, p.pub_name
FROM Employees e
	JOIN Jobs j
		ON e.job_id = j.job_id
	JOIN Publishers p
		ON e.pub_id = p.pub_id
	JOIN Books b
		ON p.pub_id = b.pub_id
WHERE j.job_desc = 'Marketing Manager' AND b.title = 'Is Anger the Enemy?';



/* Q9.
Find who was most recently hired by any publisher in Boston, MA. Display 
full detail about this employee. In case there are more than one hired on the 
same day, your query must be able to retrieve and display them all.

Solve this query by (1) using a subquery, and (2) using a join.

--output:

emp_id    fname   minit lname      job_id job_lvl pub_id hire_date
--------- ------- ----- ---------- ------ ------- ------ ----------
MGK44605M Matti   G     Karttunen  6      220     0736   2024-05-01
*/

-- Queries by Pedro Gonzalez-Guzman

--(1)
SELECT TOP 1 WITH TIES e.*
FROM Employees e
WHERE pub_id IN 
	(
		SELECT p.pub_id
		FROM Publishers p
		WHERE p.city = 'Boston' AND p.state = 'MA'
	)
ORDER BY hire_date DESC

	
--(2)
SELECT TOP 1 WITH TIES e.*
FROM Employees e
	JOIN Publishers p
		ON p.pub_id = e.pub_id
WHERE p.city = 'Boston' AND p.state = 'MA'
ORDER BY hire_date DESC


/* Q10.
Are there employees of publishers called 'Five Lakes Publishing' and
'Scootney Books' who are hired three years before the one found in Q9? 
Show their name, hire date, and publisher name.

--output:

fname                lname                          hire_date   pub_name
-------------------- ------------------------------ ----------  ---------------------
Francisco            Chang                          2020-11-03  Scootney Books
Philip               Cramer                         2019-11-11  Scootney Books
Rita                 Muller                         2018-10-09  ive Lakes Publishing
*/

-- Query by Amad Diarra
SELECT e.fname, e.lname, e.hire_date, p.pub_name
FROM Employees e
	JOIN Publishers p
		ON p.pub_id = e.pub_id
WHERE p.pub_name in ('Five Lakes Publishing', 'Scootney Books') 
	AND e.hire_date <= dateadd(year, -3, '2024-05-01') 
order by e.hire_date desc;


/* Q11.
For the publisher who publishes books of the lowest average price, display
the total books it published, the highest, the lowest, and the average price 
of its books.

--output:

TotalBook	HighestPrice          LowestPrice			AveragePrice
---------	--------------------- --------------------- ------------
5			19.99                 2.99					9.784
*/

-- Query by Rory Croasdale
SELECT TOP 1 WITH TIES COUNT(*) AS 'Total Books', MAX(b.price) AS 'HighestPrice', 
					   MIN(b.price) AS 'LowestPrice', AVG(b.price) AS AveragePrice
FROM Publishers p
	JOIN Books b
		ON b.pub_id = p.pub_id
GROUP BY p.pub_name
ORDER BY AVG(b.price) ASC;


/* Q12.
The Books table contains five different types of books. For books of
a type that has more books than the popular_comp type, Find and display
the total books and total authors of these books. Do not count twice 
the same book or the same author of different books.

--output:

TotalBook	TotalAuthor
---------	-----------
9			10
*/

-- Query by Pedro Gonzalez-Guzman
SELECT COUNT(DISTINCT b.title_id) AS 'TotalBook', COUNT(DISTINCT ba.au_id) AS 'TotalAuthor'
FROM Books b
	JOIN BookAuthor ba
		ON ba.title_id = b.title_id
WHERE b.type IN 
	(
		SELECT b.type
		FROM Books b 
		GROUP BY b.type
		HAVING COUNT(*)	>
			(
				SELECT COUNT(DISTINCT b.title_id) 
				FROM Books b 
				WHERE b.type = 'popular_comp'
			)
	)


/* Q13.
Suppose every string separated by spaces is defined to be a word.
Which book's title contains three or less words? Display their id
and title. 

--output:

title_id title
-------- ---------------------
MC3021   The Gourmet Microwave
PC9999   Etiquette
PS2106   Life Without Fear
TC7777   Sushi, Anyone?
*/

-- Query by Amad Diarra
select title_id, title
from Books
where (len(title) - len(replace(title, ' ', '')) + 1) <= 3;


/* Q14.
What other types of books are published by the publisher(s) who publishes 
the most popular_comp type of books? Display the publisher's id, name, and 
book type with no duplicated rows. Do not include popular_comp type again 
in the output.

--output:

pub_id	pub_name				type
------	--------------------	--------
1389	Algodata Infosystems	business    
*/

-- Query by Rory Croasdale
WITH popCompPub AS
(
	SELECT b.pub_id, COUNT(*) AS 'cnt'
	FROM Books b
	WHERE b.type = 'popular_comp'
	GROUP BY b.pub_id
),

maxPopCompPub AS
(
	SELECT pcp.pub_id
	FROM popCompPub pcp
	WHERE pcp.cnt = 
	(
		SELECT MAX(cnt) 
		FROM popCompPub
	)
)

SELECT DISTINCT p.pub_id, p.pub_name, b.type
FROM Publishers p
	JOIN maxPopCompPub mpcp   
		ON mpcp.pub_id = p.pub_id
	JOIN Books b         
		ON b.pub_id = p.pub_id
WHERE b.type <> 'popular_comp'


/* Q15.
For the books published the last in 2019, find their publishers to display
their id and name, plus total employees, the date of their first and last 
employees hired.

--output:

pub_id   pub_name				TotalEmployee	FirstHired	LastHired
-------- -------------------	-------------	----------	----------
0736	New Moon Books			10				2018-06-19	2024-05-01
1389	Algodata Infosystems	10				2018-09-29	2024-01-19
*/

-- Query by Pedro Gonzalez-Guzman
SELECT p.pub_id, p.pub_name, COUNT(e.pub_id) 'Total employees', MIN(e.hire_date) AS 'First Hired', MAX(e.hire_date) AS 'Last Hired'
FROM Publishers p
	JOIN Employees e
		ON e.pub_id = p.pub_id
	JOIN Books b
		ON b.pub_id = p.pub_id
WHERE b.pubdate IN
(
	SELECT TOP 1 b.pubdate
	FROM Books b
	WHERE YEAR(b.pubdate) = '2019'
	ORDER BY b.pubdate DESC
)
GROUP BY p.pub_id, p.pub_name


/* Q16.
For books with multiple authors, display their main author's id, last name, 
and first name, plus the book's title id and title in the order of title id. 
Note that any author with au_ord equals to 1 indicates he/she is the main 
author of a book. 

--output:

au_id	au_lname	au_lname    title_id	title
-----	--------	--------	--------	---------------------------------------------------------------
2		Bennet		Abraham		BU1032		The Busy Executive's Database Guide
52		MacFeather	Stearns		BU1111		Cooking with Computers: Surreptitious Balance Sheets
16		DeFrance	Michel		MC3021		The Gourmet Microwave
21		Dull		Ann			PC8888		Secrets of Silicon Valley
44		Karsen		Livia		PS1372		Computer Phobic AND Non-Phobic Individuals: Behavior Variations
100		Ringer		Albert		PS2091		Is Anger the Enemy?
63		Panteley	Sylvia		TC3218		Onions, Leeks, and Garlic: Cooking Secrets of the Mediterranean
124		Yokomoto	Akiko		TC7777		Sushi, Anyone?
*/

-- Query by Amad Diarra
select a.au_id, a.au_lname, a.au_fname, b.title_id, t.title
from Authors a join BookAuthor b
      on a.au_id = b.au_id
	  join Books t on t.title_id = b.title_id
where b.au_ord = 1 and b.title_id in ( 
               select title_id
	           from BookAuthor
	           group by title_id
	           having count(*) > 1
	           )
order by b.title_id


/* Q17.
For books with multiple authors, find their main author only if he/she 
also writes other books but not as their main author.

Display their id, last name, first name, book's title id and title in 
the order of title id.

--output:

au_id	au_lname	au_lname    title_id	title
-----	--------	--------	--------	---------------------------------------------------------------
2		Bennet		Abraham		BU1032		The Busy Executive's Database Guide
52		MacFeather	Stearns		BU1111		Cooking with Computers: Surreptitious Balance Sheets
16		DeFrance	Michel		MC3021		The Gourmet Microwave
*/

-- Query by Rory Croasdale
SELECT a.au_id, a.au_lname, a.au_fname, b.title_id, b.title
FROM Authors a
	JOIN BookAuthor ba
		ON a.au_id = ba.au_id
	JOIN Books b
		ON ba.title_id = b.title_id
WHERE 
      ba.au_ord = 1                --> this is the main author of the book
      AND EXISTS (                 --> this book has at least another author
        SELECT 1
        FROM BookAuthor 
        WHERE title_id = ba.title_id
          AND au_id <> a.au_id
      )
      AND EXISTS (                 --> this author is not the main author on a different book
	    SELECT 1 
		FROM BookAuthor  
		WHERE au_id = a.au_id
	      AND au_ord > 1  
		  AND title_id <> ba.title_id 
       )
ORDER BY b.title_id;


/* Q18.
Every book in Books table has a 'notes' column describing the book's contents. 
Find the author's id, salary, id and notes of books whose notes contains 'and'
as a word. Notes with more than one 'and' word or notes with no 'and' word but 
a word containing 'and' such as 'land', 'sand', or 'understand' should not be 
included.

Sort the output in the order of salary (a->z).

--output:

au_id   au_salary	title_id	notes
-----	---------	--------	---------------------------
100		5200.00		PS2106		New exercise, meditation, and nutritional techniques that can reduce the shock  of daily interactions. Popular audience. Sample menus included, exercise video available  separately.
18		7000.00		MC2222		Favorite recipes for quick, easy, and elegant meals.
40		9000.00		PC8888		Muckraking reporting on the world's largest computer  hardware and software manufacturers.
21		10000.00	PC8888		Muckraking reporting on the world's largest computer  hardware and software manufacturers.
25		10000.00	BU2075		The latest medical and psychological techniques for living  with the electronic office. Easy-to-understand explanations.
52		18000.00	PC8888		Muckraking reporting on the world's largest computer  hardware and software manufacturers.
*/

-- Query by Pedro Gonzalez-Guzman
SELECT a.au_id, a.au_salary, b.title_id, b.notes
FROM Authors a
	JOIN BookAuthor ba
		ON ba.au_id = a.au_id
	JOIN Books b 
		ON b.title_id = ba.title_id
WHERE (b.notes LIKE '% and %' OR b.notes LIKE 'and%' OR b.notes LIKE '%and') AND b.notes NOT LIKE '% and % and %'
ORDER BY a.au_salary ASC


/* Q19.
Although there are many authors in the Authors table, many of them have
a salary but never write a book.

Display a summary of these authors by the state where they live, including 
the total authors as 'TotalAuthorsWritingNoBooks' and their total salary as
'TotalSalary'. Sort the output so the state with the most authors is printed 
first. In case two states with the same total authors, let the one with 
the larger total salary be printed first.

Solve this query twice: (1) using a roght outer join, and (2) using only 
a subquery.

--output:

au_state TotalAuthorsWritingNoBooks TotalSalary
-------- -------------------------- ------------
CA       40                         359240.00
MD       6                          92000.00
KS       6                          42890.00
IN       5                          55900.00
TN       5                          50700.00
MI       4                          42900.00
UT       4                          32100.00
OR       2                          30000.00
*/

-- Queries by Amad Diarra

--(1) Using outer join:
select a.au_state, count(a.au_id) as TotalAuthorsWritingNoBooks, sum(a.au_salary) as TotalSalary
from BookAuthor b right outer join Authors a
     on b.au_id = a.au_id
where b.au_id is null
group by a.au_state
order by count(a.au_id) desc, sum(a.au_salary) desc;




--(2) Using subquery:
SELECT 
    au_state,
    COUNT(au_id) AS TotalAuthorsWritingNoBooks,
    SUM(au_salary) AS TotalSalary
FROM Authors
WHERE au_id NOT IN (
    SELECT DISTINCT au_id
    FROM BookAuthor
)
GROUP BY au_state
ORDER BY 
    COUNT(au_id) DESC,
    SUM(au_salary) DESC;


/* Q20.
Based on either summary generated by Q19, we are very concerned by the state 
that has the most and the least total authors who write zero books. Use a set
operator UNION to write a query to list the first name, last name, and state 
of all authors in these two types of states. An additional 'Status' column 
should be used to distinguish the type of the states, which displays either 
'State of most authors with zero books' or 'State of least authors with zero
books'.

--output (29 rows):

au_fname	au_lname        au_state	Status
----------- ----------		--------	--------------------------------------
Abraham		Bennet			CA			State of most authors with zero books
Akiko		Yokomoto		CA			State of most authors with zero books
Amy			Stringer		CA			State of most authors with zero books
Andy		Karsen			CA			State of most authors with zero books
Andy		Yokomoto		CA			State of most authors with zero books
Ann			Dull			CA			State of most authors with zero books
Burt		Gringlesby		CA			State of most authors with zero books
Charlene	Locksley		CA			State of most authors with zero books
Cheryl		Bennet			CA			State of most authors with zero books
Cheryl		Carson			CA			State of most authors with zero books
Dean		Straight		CA			State of most authors with zero books
Dirk		Stringer		CA			State of most authors with zero books
Heather		McBadden		CA			State of most authors with zero books
Janny		White			CA			State of most authors with zero books
John		Carson			CA			State of most authors with zero books
John		Yokomoto		CA			State of most authors with zero books
Johnson		Bennet			CA			State of most authors with zero books
Johnson		Green			CA			State of most authors with zero books
Johnson		Straight		CA			State of most authors with zero books
Johnson		White			CA			State of most authors with zero books
Lianne		Stringer		CA			State of most authors with zero books
Livia		Karsen			CA			State of most authors with zero books
Marjorie	Green			CA			State of most authors with zero books
Meander		Smith			CA			State of most authors with zero books
Michael		O'Leary			CA			State of most authors with zero books
Sheryl		Hunter			CA			State of most authors with zero books
Stearns		MacFeather		CA			State of most authors with zero books
Johnson		Blotchet-Halls	OR			State of least authors with zero books
Reginald	Blotchet-Halls	OR			State of least authors with zero books
*/

-- Query by Rory Croasdale

SELECT DISTINCT
       a.au_fname, a.au_lname, a.au_state, 'State of most authors with zero books' AS Status
FROM Authors AS a
WHERE 
	NOT EXISTS (                                      --> author with zero books
		SELECT 1
		FROM BookAuthor AS ba
		WHERE ba.au_id = a.au_id
	)
	AND a.au_state IN (                               
		SELECT TOP 1 WITH TIES am.au_state            --> states with the most zero book authors 
		FROM Authors AS am
		WHERE NOT EXISTS (
			SELECT 1
			FROM BookAuthor AS bam
			WHERE bam.au_id = am.au_id
		)
		GROUP BY am.au_state
		ORDER BY COUNT(*) DESC                        --> taking the largest zero book authors count
	)

UNION ALL

SELECT DISTINCT
       a.au_fname, a.au_lname, a.au_state, 'State of least authors with zero books' AS Status
FROM Authors AS a
WHERE NOT EXISTS (                                 --> author with zero books
    SELECT 1
    FROM BookAuthor AS ba
    WHERE ba.au_id = a.au_id
)
AND a.au_state IN (    
    SELECT TOP 1 WITH TIES al.au_state             --> states with the least zero book authors
    FROM Authors AS al
    WHERE NOT EXISTS (
        SELECT 1
        FROM BookAuthor AS baz
        WHERE baz.au_id = al.au_id
    )
    GROUP BY al.au_state
    ORDER BY COUNT(*) ASC                          --> taking the smallest zero books authors count
)
ORDER BY au_state, au_fname, au_lname;


/* Q21.
Which employee(s) was hired within 90 days before or after Peter H Franken 
was hired? Display his/her name and date hired. No harded date value is
allowed.

Solve this query twice: one with no CTE and the other with CTE.

--output:

fname    minit lname      hire_date
-------- ----- ---------- ----------
Carine   G     Schmitt    2022-07-07
Maria          Larsson    2022-03-27
*/

-- Queries by Pedro Gonzalez-Guzman

--(1) Without using CTE:
SELECT e.fname, e.minit, e.lname, e.hire_date
FROM Employees e
	CROSS JOIN 
	(
		SELECT hire_date
		FROM Employees
		WHERE fname='Peter' AND minit='H' AND lname='Franken'
	) AS p
WHERE e.hire_date BETWEEN DATEADD(day,-90, p.hire_date) AND DATEADD(day, 90, p.hire_date) AND
	NOT (e.fname = 'Peter' AND e.minit = 'H' AND e.lname = 'Franken')


--(2) Using CTE:
WITH peterDate AS
(
	SELECT e1.hire_date
	FROM Employees e1
	WHERE e1.fname = 'Peter' AND e1.minit = 'H' AND e1.lname = 'Franken'
)

SELECT e.fname, e.minit, e.lname, e.hire_date
FROM Employees e
	CROSS JOIN peterDate AS p
WHERE e.hire_date BETWEEN DATEADD(day, -90, p.hire_date) AND DATEADD(day, +90, p.hire_date) AND 
	NOT(e.fname = 'Peter' AND e.minit = 'H' AND e.lname = 'Franken')





-------------------------------------------- PART 3 --------------------------------------------

/* ACTION-1.
In the Jobs table of the database, add three new jobs as defined below:

	job_id	job_desc	min_lvl	max_lvl
	------	-----------	------- -------
	90		IT			70		160
	91		Sysadmin	90		220
	92		Security	65		125
*/

-- Query by Amad Diarra
DELETE FROM Jobs
WHERE job_id IN (90, 91, 92)
 
INSERT INTO Jobs (job_id, job_desc, min_lvl, max_lvl)
VALUES
    (90, 'IT', 70, 160),
    (91, 'Sysadmin', 90, 220),
    (92, 'Security', 65, 125);



/* ACTION-2.
Two publishers, Five Lakes Publishing and Scootney Books, have new hired 
people listed below:

Five Lakes Publishing hired three, all on the same date of 7-12-25:
Daniel Harris Cheney, employee ID: DHC33612M, Job: IT, starting level: 72
John Whitmire, employee ID: J-W81501M, Job: Sales Representative, starting level: 50
Dana Ann Bristol, employee ID: DAB72703F, Job: Sales Representative, starting from min level

Scootney Books has two new hired:
On 6-28-25, Philip Rance, ID: P-R49366M, Sysadmin, starting level: 100
On 8-11-25, Dana Elizabeth Harrell, ID:DEH08297F, as a New Hire with job not specified, starting from min level
*/

-- Query by Rory Croasdale
INSERT INTO Employees (emp_id, fname, minit, lname, job_id, job_lvl, pub_id, hire_date)
VALUES
	('DHC33612M', 'Daniel', 'H', 'Cheney', 90, 72, 1622, '2025-07-12'),
	('J-W81501M', 'John', '', 'Whitmire', 13, 50, 1622, '2025-07-12'),
	('DAB72703F', 'Dana', 'A', 'Bristol', 13, 25, 1622, '2025-07-12'),
	('P-R49366M', 'Philip', '', 'Rance', 91, 100, 9952, '2025-06-28'),
	('DEH08297F', 'Dana', 'E', 'Harrell', 1, 10, 9952, '2025-08-11');


/* ACTION-3.
The publisher New Moon Books has moved from Boston, MA, to Toronto, ON, 
Canada. Its data in the database needs to be modified to reflect the new
address. In the mean time, all publishers whose address has a unknown 
state are required to set to be '--'.
*/

-- Query by Pedro Gonzalez-Guzman
UPDATE Publishers
SET city = 'Toronto',
	state = 'ON',
	country = 'Canada'
WHERE pub_name = 'New Moon Books'

Update Publishers
SET state = '--'
WHERE state IS NULL;


/* ACTION-4.
Employees hired by publishers with zero books published should not
exist in the database. Write a action query to remove these employees,
if there are.
*/

-- Query by Amad Diarra
delete from employees
where pub_id in (
    select p.pub_id
	from Publishers p
	left join books b on p.pub_id = b.pub_id
	where b.title_id is null
);


/* ACTION-5.
Find authors of books that are published by a publisher who
publishes the most of the books and store these authors with
no duplicates in new table called Authors_of_largest_publisher.

Hint: SELECT...INTO
*/

-- Query by Rory Croasdale
SELECT DISTINCT a.*
INTO Authors_of_largest_publisher
FROM Authors a
	JOIN BookAuthor ba 
		ON ba.au_id = a.au_id
	JOIN Books b       
		ON b.title_id = ba.title_id
WHERE b.pub_id IN 
(
	SELECT TOP 1 WITH TIES p.pub_id
	FROM Publishers AS p
		LEFT JOIN Books b1 
			ON b1.pub_id = p.pub_id
	GROUP BY p.pub_id
	ORDER BY COUNT(b1.title_id) DESC
);



-------------------------------------------- END --------------------------------------------

