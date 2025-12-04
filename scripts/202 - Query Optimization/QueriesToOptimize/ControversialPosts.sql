-- https://data.stackexchange.com/stackoverflow/query/466/most-controversial-posts-on-the-site
-- 10 minutes
set nocount on 

declare @VoteStats table (PostId int, up int, down int) 

insert @VoteStats
select
    PostId, 
    up = sum(case when VoteTypeId = 2 then 1 else 0 end), 
    down = sum(case when VoteTypeId = 3 then 1 else 0 end)
from Votes
where VoteTypeId in (2,3)
group by PostId

set nocount off


select top 100 p.id as [Post Link] , up, down from @VoteStats 
join Posts p on PostId = p.Id
where down > (up * 0.5) and p.CommunityOwnedDate is null and p.ClosedDate is null
order by up desc



-- rewrite
-- 1 minute 11 sec
WITH VoteStats AS (
    select
        PostId, 
        up = sum(case when VoteTypeId = 2 then 1 else 0 end), 
        down = sum(case when VoteTypeId = 3 then 1 else 0 end)
    from Votes
    where VoteTypeId in (2,3)
    group by PostId
)

select top 100 p.id as [Post Link] , up, down 
from VoteStats 
join Posts p 
    on PostId = p.Id
where down > (up * 0.5) 
    and p.CommunityOwnedDate is null 
    and p.ClosedDate is null
order by up desc, [Post Link] asc


-- rewrite 2
-- 22 sec

select top 100
    PostId as [Post Link], 
    up = sum(case when VoteTypeId = 2 then 1 else 0 end), 
    down = sum(case when VoteTypeId = 3 then 1 else 0 end)
from Votes AS v
where VoteTypeId in (2,3)
group by PostId
having sum(case when VoteTypeId = 3 then 1 else 0 end) > (sum(case when VoteTypeId = 2 then 1 else 0 end) * 0.5)
    and exists (
        SELECT *
        FROM Posts AS p
        WHERE p.CommunityOwnedDate is null 
            and p.ClosedDate is null
            and p.Id = v.PostId
    )
order by up desc, [Post Link] asc

