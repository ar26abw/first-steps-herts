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


-- ============================================================
-- 2. CORRECT mistakes in posts we keep
-- ============================================================
-- Each one could send Aayaz to the wrong place or confuse him. The authors did
-- not write our corrections, so every post changed here starts with a "Note
-- from this site" saying what we did. No new sentence is placed inside an
-- author's text. The supplied data file is never changed: this runs on the
-- copy in the browser.

-- 2.1 This post says Ellenbrook Fields has a weekly parkrun. Two others
-- (site3/458 and site3/490) say it has stopped. The author's text is untouched.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> This post mentions a weekly parkrun at Ellenbrook Fields. Two other posts here say it no longer takes place. They list Stanborough Park as a nearby option, on Saturdays at 9am.</p>'
  || content
WHERE site_id = 'site4' AND id = 263;

-- 2.2 The Active Students post ends with a review of Westminster Lodge, a
-- leisure centre in St Albans. Cut the review and keep the real advice.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We removed the review at the end of this post because it described a different place, Westminster Lodge.</p>'
  || SUBSTR(content, 1, INSTR(content, '<h3 class="wp-block-heading">Quick info</h3>') - 1)
WHERE site_id = 'site4' AND id = 427
  AND INSTR(content, '<h3 class="wp-block-heading">Quick info</h3>') > 0;

-- 2.3 The Sports Village is on the de Havilland campus, not College Lane.
-- Hatfield Leisure Centre has no pool: Better's page for it lists none, and
-- site1/84 and site3/474 both put the pool at Hatfield Swim Centre.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We corrected the Sports Village address. The original post said College Lane Campus, but it is on de Havilland Campus. We also removed swimming from Hatfield Leisure Centre, because the pool is at Hatfield Swim Centre, a different building.</p>'
  || REPLACE(
       REPLACE(content, 'College Lane Campus, Hatfield', 'de Havilland Campus, Hatfield'),
       'Gym equipment, swimming, and badminton court bookings',
       'Gym equipment and badminton court bookings')
WHERE site_id = 'site5' AND id = 154;

-- 2.4 This post ends with the writer's working notes ("SEO keywords"). Cut
-- those and leave the authors' list of venues as they wrote it.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We removed working notes from the end of this post. The list of venues is unchanged.</p>'
  || SUBSTR(content, 1, INSTR(content, '<h2 class="wp-block-heading">Simple football ground diagram</h2>') - 1)
WHERE site_id = 'site5' AND id = 205
  AND INSTR(content, '<h2 class="wp-block-heading">Simple football ground diagram</h2>') > 0;

-- 2.5 The dated events are over. Keep only the weekly campus walk, which has
-- no end date.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We removed the other events in this post because their dates have passed or they are not activities. Check that the walk is still running before you go.</p>'
  || SUBSTR(content, INSTR(content, '<h3 class="wp-block-heading">Campus Wellness Walk</h3>'))
WHERE site_id = 'site5' AND id = 135
  AND INSTR(content, '<h3 class="wp-block-heading">Campus Wellness Walk</h3>') > 0;


-- ============================================================
-- 3. FIX unclear titles
-- ============================================================
-- Aayaz decides from the card. Titles such as "Sports", "Parks and natures"
-- and "Hatfield" do not tell him what he would get. These titles are ours, and
-- the page says so.

UPDATE posts SET title = CASE id
  WHEN 84 THEN 'Accessible Gyms and Pools in Hertfordshire'
  WHEN 1076 THEN 'Staying Active in Hatfield'
  WHEN 1087 THEN 'Stanborough Park: Lakes and Open Spaces'
  WHEN 1144 THEN 'Planning an Accessible Day Out'
  WHEN 1156 THEN 'Get Moving: Simple Ways to Stay Fit'
  WHEN 1185 THEN 'Cycling Routes and Tips for Beginners'
  WHEN 1189 THEN 'Find Your Sport: Clubs, Tasters and Casual Games'
  WHEN 1904 THEN 'Verulamium Park: Roman Walls and Lakeside Paths'
  WHEN 2211 THEN 'Café Sport at the Sports Village'
  WHEN 2221 THEN 'Café Ambition on de Havilland Campus'
END
WHERE site_id = 'site1' AND id IN (84, 1076, 1087, 1144, 1156, 1185, 1189, 1904, 2211, 2221);

UPDATE posts SET title = CASE id
  WHEN 65 THEN 'Active Places in Welwyn Garden City'
  WHEN 66 THEN 'Active Places in St Albans'
  WHEN 232 THEN 'Active Places in Hatfield'
END
WHERE site_id = 'site2' AND id IN (65, 66, 232);

UPDATE posts SET title = CASE id
  WHEN 265 THEN 'Ellenbrook Fields: Plan Your Visit'
  WHEN 297 THEN 'PureGym Hatfield'
  WHEN 310 THEN 'College Lane Outdoor Court (MUGA) and 3G Pitch'
END
WHERE site_id = 'site3' AND id IN (265, 297, 310);

UPDATE posts SET title = CASE id
  WHEN 10 THEN 'Casual Campus Football and Fitness Groups'
  WHEN 135 THEN 'Free Campus Wellness Walk on Wednesdays'
  WHEN 154 THEN 'Hatfield Gyms: Prices and Joining Fees'
  WHEN 182 THEN 'Six Hertfordshire Parks to Walk In'
  WHEN 205 THEN 'Football Pitches in Hatfield'
END
WHERE site_id = 'site5' AND id IN (10, 135, 154, 182, 205);


-- ============================================================
-- 4. ADD short summaries for the main posts
-- ============================================================
-- Without one, the card shows the first 160 characters and often stops mid-
-- word. These answer his questions first: cost, whether beginners are welcome
-- and how to get there. These are our words, not the authors', and the page
-- says so. The facts come from the posts.

UPDATE posts SET excerpt = CASE id
  WHEN 2524 THEN 'Two campus gyms, a pool, a climbing wall and 28 sports clubs, with a free shuttle bus between campuses. Show your student ID to board.'
  WHEN 2537 THEN 'Free Active Students sessions for complete beginners. No sign-up fee and no commitment. Also covers club tasters and free bike hire.'
  WHEN 54 THEN 'How to choose a gym, what to ask about contracts and joining fees, and a simple plan for your first week.'
END
WHERE site_id = 'site1' AND id IN (2524, 2537, 54);

UPDATE posts SET excerpt = CASE id
  WHEN 232 THEN 'The Sports Village, local gyms, and parks with free outdoor gym equipment.'
END
WHERE site_id = 'site2' AND id IN (232);

UPDATE posts SET excerpt = CASE id
  WHEN 287 THEN 'Free park in St Albans with a lake and Roman remains. The Uno 602 bus is a common link from Hatfield.'
  WHEN 277 THEN 'Two lakes, long paths and seasonal watersports. Uno buses from Hatfield serve the road beside it.'
  WHEN 256 THEN 'Free walks near both campuses, from short woodland loops to the Alban Way.'
  WHEN 305 THEN 'The town''s main public pool, with a gym and classes. Reach it by local bus from College Lane.'
  WHEN 310 THEN 'An outdoor court for casual games, listed as free for students. The 3G pitch costs extra.'
  WHEN 458 THEN 'Free walks, parkrun, campus courts, student clubs and workouts in your room.'
  WHEN 461 THEN 'Three easy walks with clear routes, including a first outing on the Alban Way.'
  WHEN 476 THEN 'What to bring, what to do and how to keep it short in your first week.'
  WHEN 480 THEN 'A 20-minute workout for your room. No equipment needed.'
  WHEN 482 THEN 'How clubs and tasters work, and what to check before you pay. Ask the club if it is still taking new members.'
  WHEN 490 THEN 'Free 5k events on Saturdays at 9am. You can walk, and a volunteer always finishes last. Register online first.'
  WHEN 498 THEN 'Ways to meet people by doing something regularly, starting with one small invitation.'
END
WHERE site_id = 'site3' AND id IN (287, 277, 256, 305, 310, 458, 461, 476, 480, 482, 490, 498);

UPDATE posts SET excerpt = CASE id
  WHEN 263 THEN 'Free, mostly flat paths near de Havilland campus. Other posts say the weekly parkrun here has stopped.'
  WHEN 276 THEN 'A flat, traffic-free path between Hatfield and St Albans. Free, and you can turn back whenever you like.'
  WHEN 283 THEN 'Casual sport sessions for Herts students. No experience needed: you just turn up.'
  WHEN 290 THEN 'Free parks, trails and weekly 5k events for students on a budget.'
  WHEN 291 THEN 'Pay for each visit to a gym or pool, with no contract or monthly fee.'
  WHEN 418 THEN 'Not a confident swimmer? Lanes are split by speed, so you can stay in the slow one.'
  WHEN 421 THEN 'Beginners are welcome. You will usually need an induction or taster session first.'
  WHEN 427 THEN 'Relaxed sessions where many people are trying a sport for the first time. No pressure to come every week.'
  WHEN 445 THEN 'Gentle, guided classes with easier versions of each pose. Tell the instructor it is your first time.'
  WHEN 451 THEN 'When paying per visit makes sense, and when a membership may be cheaper.'
END
WHERE site_id = 'site4' AND id IN (263, 276, 283, 290, 291, 418, 421, 427, 445, 451);

UPDATE posts SET excerpt = CASE id
  WHEN 10 THEN 'Beginner-friendly 5-a-side and casual fitness groups. Free or low cost.'
  WHEN 135 THEN 'Every Wednesday at 2pm, outside the Forum on College Lane. Free. Last checked in October 2026, so confirm it is still running.'
  WHEN 154 THEN 'Compare NRG, PureGym, the Sports Village and Hatfield Leisure Centre before you pay. Prices were listed in 2026 and can change.'
  WHEN 205 THEN 'Five places to play football in Hatfield, with addresses. Check prices and booking with each venue.'
END
WHERE site_id = 'site5' AND id IN (10, 135, 154, 205);
