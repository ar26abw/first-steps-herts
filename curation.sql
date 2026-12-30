-- curation.sql: what Aayaz sees, and why
--
-- Persona (see persona.md): a new international student in Hatfield who
-- arrived in January. He is a beginner, on a budget and has no car or bike.
--
-- Posts are matched on site_id AND id, because the same id can appear on more
-- than one site. This replaces the starter rule that hid any title containing
-- "food": it missed most of the food posts, because it only checked titles.
--
-- A post is not hidden just for being badly written, if its facts are useful.


-- ============================================================
-- 1. HIDE posts that do not help Aayaz
-- ============================================================

-- 1.1 Blog leftovers and menu pages (53 posts)
-- They only made sense on the old blogs. Aayaz would open a card and find
-- nothing to do.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (8, 10, 15, 17, 19, 622, 624, 625, 626, 627, 628, 629, 631,
        635, 637, 639, 641, 690, 876, 878, 966, 1326, 1692,
        1705, 1709, 1713, 1715, 1771))
   OR (site_id = 'site2' AND id IN (1, 3, 8, 44, 48, 72, 146, 164, 170, 172, 175, 182, 193, 198,
        231))
   OR (site_id = 'site3' AND id IN (3, 6, 15, 17))
   OR (site_id = 'site4' AND id IN (41, 45, 531))
   OR (site_id = 'site5' AND id IN (9, 108, 305));

-- 1.2 Example packages and an unnamed discount code (5 posts)
-- The prices are made up for coursework, and the code names no gym. Either
-- could mislead someone on a tight budget.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (1298))
   OR (site_id = 'site2' AND id IN (203, 256, 257, 258));

-- 1.3 Food, recipes and cafes away from an activity (11 posts)
-- Aayaz wants to try an activity, not plan meals. Two campus cafes near the
-- Sports Village stay, as somewhere to go after a session.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (1122, 1171, 1968, 1996, 2226, 2232, 2236, 2242, 2247))
   OR (site_id = 'site2' AND id IN (39, 189));

-- 1.4 Finished events and club news (7 posts)
-- He cannot join something that has already happened.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (80, 1137, 1501, 2055, 2060, 2070))
   OR (site_id = 'site2' AND id IN (71));

-- 1.5 Family days out (7 posts)
-- Written for parents or teenagers. The parks he can reach are covered by
-- other posts.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (50, 66, 70, 1231, 2003, 2396, 2404));

-- 1.6 Too far without a car, or a costly gym (16 posts)
-- He travels on foot or by bus. These are a long trip, give no route from
-- Hatfield, or cost more than similar gyms nearby.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (52, 64, 72, 1957, 1960, 1976, 1982, 1988, 2000, 2008))
   OR (site_id = 'site3' AND id IN (273, 286, 301))
   OR (site_id = 'site5' AND id IN (249, 277, 287));

-- 1.7 General accessibility articles (10 posts)
-- They explain accessibility in general, not a place to go. The two practical
-- posts stay public: accessible venues (site1/84) and planning a trip
-- (site1/1144).
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (82, 1311, 1532, 1577, 1587, 1595, 1647, 1656, 1670, 1979));

-- 1.8 Extra cycling guides (3 posts)
-- He has no bike. One short guide stays, because the campus scheme lends bikes
-- free for two hours.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (42, 58, 1632));

-- 1.9 Parks with no confirmed details (3 posts)
-- These posts say their own routes and facilities could not be checked, so
-- they do not help him plan a visit.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site3' AND id IN (263, 269, 271));

-- 1.10 Misleading, unfinished or repeated posts (6 posts)
-- One is called free but recommends paid attractions, one stops mid-page, and
-- the others copy or conflict with a better post.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (56, 76))
   OR (site_id = 'site2' AND id IN (67))
   OR (site_id = 'site5' AND id IN (11, 12, 13));

-- 1.11 General advice and town guides (30 posts)
-- Broad tips or sightseeing with no clear first step. More specific posts
-- cover the places he can reach.
UPDATE posts SET isPublic = 0
WHERE (site_id = 'site1' AND id IN (44, 46, 48, 60, 68, 74, 78, 1115, 1162, 1240, 1533, 1570,
        1620, 1653, 1879, 1963, 1972, 2076, 2077, 2382, 2388))
   OR (site_id = 'site2' AND id IN (68, 69, 70, 204))
   OR (site_id = 'site3' AND id IN (48, 51, 54, 57, 496));
