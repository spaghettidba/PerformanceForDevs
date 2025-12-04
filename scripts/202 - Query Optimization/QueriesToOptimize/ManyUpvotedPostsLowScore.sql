-- https://data.stackexchange.com/stackoverflow/query/7330/users-with-many-upvoted-posts-but-low-average-score
-- Users with many upvoted posts, but low average score
-- Maybe a different cutoff value for the number of posts or a
-- changed ordering would be preferable.
-- 3 minutes 30 seconds

with upvoted as (
  select
    posts.Id as PostId
  from
    posts inner join
    votes on posts.Id = votes.PostId
  where votes.VoteTypeId = 2 -- upvotes
    and posts.PostTypeId = 2 -- answers
  group by posts.Id
),

percentages as (
  select
    users.Id as UserId,
    count(posts.Id) as Posts,
    count(upvoted.PostId) as UpvotedPosts,
    count(upvoted.PostId) * 100.0 / count(posts.Id) as UpvotedPc,
    sum(posts.score) * 1.0 / count(posts.Id) as AvgScore
  from
    users   left outer join
    posts   on users.Id = posts.OwnerUserId
            left outer join
    upvoted on posts.Id = upvoted.PostId
  where
    posts.PostTypeId = 2
  group by users.Id
)

select top 1000
  UserId as [User Link],
  Posts,
  UpvotedPosts as [Upvoted Posts],
  round(UpvotedPc, 1) as [Upvoted %],
  round(AvgScore, 1) as [Average Score]
from percentages
where Posts >= 10
order by UpvotedPc DESC, Posts DESC, [Average Score] DESC;



-- rewrite
--

select top 1000
  UserId as [User Link],
  Posts,
  UpvotedPosts as [Upvoted Posts],
  round(UpvotedPc, 1) as [Upvoted %],
  round(AvgScore, 1) as [Average Score]
from (
  select
    users.Id as UserId,
    count(posts.Id) as Posts,
    count(upvoted.PostId) as UpvotedPosts,
    count(upvoted.PostId) * 100.0 / count(posts.Id) as UpvotedPc,
    sum(posts.score) * 1.0 / count(posts.Id) as AvgScore
  from users 
  left outer join posts 
    on users.Id = posts.OwnerUserId
  left outer join (
      select
        posts.Id as PostId
      from
        posts inner join
        votes on posts.Id = votes.PostId
      where votes.VoteTypeId = 2 -- upvotes
        and posts.PostTypeId = 2 -- answers
      group by posts.Id
  ) AS upvoted
    on posts.Id = upvoted.PostId
  where
    posts.PostTypeId = 2
  group by users.Id
) AS percentages
where Posts >= 10
order by UpvotedPc desc;



-- syntax simplification
-- 1 minute 10 seconds

WITH Results AS (
    SELECT 
        users.Id as UserId,
        COUNT(posts.Id) as Posts,
        SUM(upvoted.upvotedPosts) as [Upvoted Posts],
        ROUND(SUM(upvoted.upvotedPosts) * 100.0 / COUNT(posts.Id), 1) as [Upvoted %],
        ROUND(SUM(posts.score) * 1.0 / COUNT(posts.Id), 1) as [Average Score]
    FROM users 
    INNER JOIN posts 
        ON users.Id = posts.OwnerUserId
    CROSS APPLY (
        SELECT COUNT(DISTINCT PostId) AS upvotedPosts
        FROM votes 
        WHERE votes.VoteTypeId = 2 -- upvotes
            AND posts.PostTypeId = 2 -- answers
            AND Posts.Id = Votes.PostId
    ) AS upvoted
    WHERE
        posts.PostTypeId = 2
    GROUP BY users.Id
    HAVING COUNT(posts.Id) >= 10
)
SELECT TOP 1000 *
FROM Results
order by [Upvoted %] DESC, Posts DESC, [Average Score] DESC;

