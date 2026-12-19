#task20
q20.3 

  1-developer A :
   - Logical Operation: Left Semi Join
    - Physical Operation: Adaptive Join

    for oerpator A:
    1-read data from INDEX SCAN 
    2- reach data from search in index scan 
    3- left semi join as logical and adaptive join as physical 
    4- sort results 
    5-Parallelism concat and count result 
    6- final get result of select 

For Developer B:
        1- Index Scan (StudentProfiles): Reads students from the 
        2-Index Scan (Enrollments): Reads enrollment records 
        3- Index Seek (Enrollments): Provides an alternative way to locate matching enrollment records.
        4-Adaptive Join (Left Semi Join): Uses EXISTS to return students who have at least one matching enrollment. 
        5-Sort: Sorts results by StudentNumber and Id to satisfy ORDER BY.
       6- Parallelism (Gather Streams): Combines results from multiple worker threads.
        7- SELECT: Returns the final Id and StudentNumber.


#task 20.4 
in EXISTS operation in developer B  
    as return if there are one enrollment 


#task 20.5 


Developer A

Operation                    Table

Index Scan                   StudentProfiles

Index Scan                   Enrollments

Index Seek                   Enrollments

Sort                         Result rows

Table Scan                   Not found

Aggregate                     Not found


Developer B 

Operation                    Table

Index Scan                   StudentProfiles

Index Scan                   Enrollments

Index Seek                   Enrollments

Sort                         Result rows

Table Scan                   Not found

Aggregate                     Not found



#task 20.5

developer A 
 

 1- Enrollments has the highest Logical Reads (9,241)
 2-StudentProfiles has 777 Logical Reads.
 3-Physical Reads = 0 for all tables, meaning no physical disk reads were reported.


Metric             values


CPU Time         1470 ms

Elapsed Time     1760 ms



developer B
 

 1- Enrollments has the highest Logical Reads (9,241)
 2-StudentProfiles has 777 Logical Reads.
 3-Physical Reads = 0 for all tables, meaning no physical disk reads were reported.


Metric             values


CPU Time         1375 ms

Elapsed Time     1669 ms


#task 20.6

n             Query A            Query B

1             1635ms               1695ms

2              1720ms              1787ms

3               1643ms                  1877ms

4               1606ms                    1584ms

5               1613ms                  1828ms


avg Quer1 =  1,643.4

avg Quer2 =  1,754.2



Metric	Developer A	Developer B
Returned rows	187,965	187,965

Average elapsed time (ms)	1,643.4	1,754.2
Main logical operators	Left Semi Join	Not available
Main physical operators	Adaptive Join, Index Scan, Index Seek, Sort	Not available
Estimated subtree cost	Not available	Not available
Final conclusion	Faster	Slower
