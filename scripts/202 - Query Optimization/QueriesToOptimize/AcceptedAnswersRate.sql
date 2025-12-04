-- https://data.stackexchange.com/stackoverflow/query/949/what-is-my-accepted-answer-percentage-rate
-- What is my accepted answer percentage rate
-- On avg how often are answers I give, accepted

DECLARE @UserId int = 22656 -- Jon Skeet = 60.23%

SELECT 
    (CAST(Count(a.Id) AS float) / (SELECT Count(*) FROM Posts WHERE OwnerUserId = @UserId AND PostTypeId = 2) * 100) AS AcceptedPercentage
FROM
    Posts q
  INNER JOIN
    Posts a ON q.AcceptedAnswerId = a.Id
WHERE
    a.OwnerUserId = @UserId
  AND
    a.PostTypeId = 2



------- REWRITE ----------

SELECT CAST(SUM(IsAcceptedAnswer) AS float) / COUNT(*) * 100
FROM (
    SELECT 
        IsAcceptedAnswer = (
                    SELECT COUNT(*)
                    FROM Posts AS q 
                    WHERE AcceptedAnswerId = a.Id
                )
    FROM Posts AS a
    WHERE OwnerUserId = 22656
        AND PostTypeId = 2
) AS ans