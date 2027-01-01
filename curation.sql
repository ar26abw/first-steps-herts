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
-- The NRG and PureGym pictures look AI-made and show prices on the signs, so he
-- could take them for real photos (2.3a). The prices stay in the text.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We corrected the Sports Village address. The original post said College Lane Campus, but it is on de Havilland Campus. We also removed swimming from Hatfield Leisure Centre, because the pool is at Hatfield Swim Centre, a different building. We removed two gym pictures that looked computer-made.</p>'
  || REPLACE(
       REPLACE(content, 'College Lane Campus, Hatfield', 'de Havilland Campus, Hatfield'),
       'Gym equipment, swimming, and badminton court bookings',
       'Gym equipment and badminton court bookings')
WHERE site_id = 'site5' AND id = 154;

-- 2.3a
UPDATE posts SET content = REPLACE(REPLACE(content,
  '<figure class="wp-block-image size-large"><img src="site5/images/nrg-gym-hatfield-exterior-and-fitness-facilities-6af2105dd4636.png" alt="NRG Gym Hatfield sign, 24/7 access, memberships from £24.95 per month" class="wp-image-225"/></figure>', ''),
  '<figure class="wp-block-image size-large"><img src="site5/images/puregym-hatfield-gym-exterior-and-facilities-6af21f52bb855.png" alt="People entering PureGym Hatfield beside a TK Maxx store" class="wp-image-256"/></figure>', '')
WHERE site_id = 'site5' AND id = 154;

-- 2.3b Two posts disagree about where to hire boats at Stanborough Park. Better,
-- which runs the hire, says the North Lake (checked 31 December 2026). The
-- author's text is untouched.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> This post says rowing boats and pedalos are hired on the South Lake. Better, which runs the hire, says the boathouse is on the North Lake and opens in the warmer months.</p>'
  || content
WHERE site_id = 'site1' AND id = 1992;

-- 2.4 This post starts with a menu of 15 sports from the old blog and ends with
-- the writer's working notes ("SEO keywords"). Cut both and leave the authors'
-- list of venues as they wrote it.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We removed an old menu from the start of this post and working notes from the end. The list of venues is unchanged.</p>'
  || SUBSTR(content,
       INSTR(content, '<h2 class="wp-block-heading">1. Hatfield Football Academy</h2>'),
       INSTR(content, '<h2 class="wp-block-heading">Simple football ground diagram</h2>')
         - INSTR(content, '<h2 class="wp-block-heading">1. Hatfield Football Academy</h2>'))
WHERE site_id = 'site5' AND id = 205
  AND INSTR(content, '<h2 class="wp-block-heading">1. Hatfield Football Academy</h2>') > 0
  AND INSTR(content, '<h2 class="wp-block-heading">Simple football ground diagram</h2>') > 0;

-- 2.5 The dated events are over. Keep only the weekly campus walk, which has
-- no end date.
UPDATE posts SET content =
  '<p class="site-note"><strong>Note from this site:</strong> We removed the other events in this post because their dates have passed or they are not activities. Check that the walk is still running before you go.</p>'
  || SUBSTR(content, INSTR(content, '<h3 class="wp-block-heading">Campus Wellness Walk</h3>'))
WHERE site_id = 'site5' AND id = 135
  AND INSTR(content, '<h3 class="wp-block-heading">Campus Wellness Walk</h3>') > 0;


-- 2.6 Two map links lost their "&" signs when the blog was exported, so Google
-- Maps could not read them. Only the addresses behind the links change.
UPDATE posts SET content =
  REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(content,
    '?api=1andquery=', '?api=1&amp;query='),
    '?api=1andorigin=', '?api=1&amp;origin='),
    'anddestination=', '&amp;destination='),
    'andtravelmode=', '&amp;travelmode='),
    'andtransit_mode=', '&amp;transit_mode=')
WHERE site_id = 'site3' AND id = 307;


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


-- ============================================================
-- 5. TOPICS: organise posts by what Aayaz needs, not by blog
-- ============================================================
-- The starter filters listed 5 blogs and more than 30 categories. Aayaz does
-- not know the blogs, and 27 of the 101 public posts had no category, or only
-- "Uncategorized". Each topic below answers one of his needs in persona.md.

CREATE TABLE topics (
  topic_id    TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  description TEXT NOT NULL,
  sort_order  INTEGER NOT NULL,
  in_menu     INTEGER NOT NULL DEFAULT 1  -- 0 = small link, not a menu item
);

INSERT INTO topics (topic_id, name, description, sort_order, in_menu) VALUES
  ('start',   'Start here',      'New here? Try one of these first.', 1, 1),
  ('free',    'Free & low cost', 'Ways to get active for nothing, or without paying every month.', 2, 1),
  ('people',  'Meet people',     'Sessions, clubs and places to meet people. Ask a club if it is still taking new members.', 3, 1),
  ('sport',   'Try a sport',     'Football, badminton, climbing and more, from casual games to clubs.', 4, 1),
  ('gyms',    'Gyms & swimming', 'Gyms, pools and classes, and what to know before you pay.', 5, 1),
  ('walks',   'Walks & parks',   'Places to walk, run or sit outside, near campus or a bus or train ride away.', 6, 1),
  ('support', 'Need someone to talk to?', 'Support from the University, and small ways to handle stress.', 7, 0);

-- A post can be in more than one topic. position orders the "Start here" list.
CREATE TABLE post_topics (
  site_id  TEXT NOT NULL,
  post_id  INTEGER NOT NULL,
  topic_id TEXT NOT NULL REFERENCES topics (topic_id),
  position INTEGER,
  PRIMARY KEY (site_id, post_id, topic_id)
);

-- 5.1 Reuse the authors' categories and tags where they match a need.
CREATE TABLE topic_rules (term_name TEXT NOT NULL, topic_id TEXT NOT NULL);

INSERT INTO topic_rules (term_name, topic_id) VALUES
  ('Free Activities', 'free'), ('free fitness', 'free'), ('student budget', 'free'),
  ('parkrun', 'free'), ('Pay As You Go', 'free'), ('Student Discounts', 'free'),
  ('Active Students', 'people'), ('making friends', 'people'), ('student clubs', 'people'),
  ('Comets Badminton', 'people'), ('Herts Football', 'people'),
  ('Sports', 'sport'), ('Sports and Activities', 'sport'), ('Comets Badminton', 'sport'),
  ('Herts Football', 'sport'), ('Gosling Sports Park', 'sport'), ('Hatfield Leisure Centre', 'sport'),
  ('Gym and Fitness', 'gyms'), ('gym', 'gyms'), ('Hatfield Swim Centre', 'gyms'),
  ('Hertfordshire Sports Village', 'gyms'), ('Westminster Lodge Leisure Centre', 'gyms'),
  ('Gosling Sports Park', 'gyms'), ('Yoga and Pilates', 'gyms'),
  ('Pay As You Go', 'gyms'), ('Student Discounts', 'gyms'),
  ('Parks and Walking', 'walks'), ('Parks and Natures', 'walks'), ('Walks and Hikes', 'walks'),
  ('Cycling', 'walks'), ('Alban Way', 'walks'), ('Ellenbrook Fields', 'walks'),
  ('Stanborough Park', 'walks'), ('Verulamium Park', 'walks'),
  ('Student Wellbeing', 'support'), ('UH Student Wellbeing', 'support'),
  ('Mental Health and Mindfulness', 'support'), ('student mental health', 'support');

INSERT OR IGNORE INTO post_topics (site_id, post_id, topic_id)
SELECT p.site_id, p.id, r.topic_id
FROM posts p
JOIN post_terms pt ON pt.site_id = p.site_id AND pt.post_id = p.id
JOIN terms t ON t.site_id = pt.site_id AND t.term_id = pt.term_id AND t.kind = pt.kind
JOIN topic_rules r ON r.term_name = t.name
WHERE p.isPublic = 1;

-- 5.2 Take out posts that a tag put in the wrong place.
-- Needs a group of friends already, which Aayaz does not have yet.
DELETE FROM post_topics WHERE site_id = 'site4' AND post_id = 436 AND topic_id = 'people';
-- Climbing was tagged with its building, so it landed under gyms.
DELETE FROM post_topics WHERE site_id = 'site4' AND post_id = 421 AND topic_id = 'gyms';
-- Swimming belongs with the pools, not with team sports.
DELETE FROM post_topics WHERE site_id = 'site3' AND post_id = 484 AND topic_id = 'sport';

-- 5.3 Place by hand the posts whose tags are missing or say too little.
INSERT OR IGNORE INTO post_topics (site_id, post_id, topic_id) VALUES
  ('site1', 2537, 'free'), ('site1', 1156, 'free'), ('site1', 62, 'free'),
  ('site3', 256, 'free'), ('site3', 310, 'free'), ('site3', 480, 'free'), ('site3', 486, 'free'),
  ('site4', 433, 'free'), ('site5', 10, 'free'), ('site5', 135, 'free'),

  ('site1', 2537, 'people'), ('site1', 1189, 'people'), ('site1', 2211, 'people'),
  ('site1', 2221, 'people'), ('site3', 478, 'people'), ('site3', 490, 'people'),
  ('site5', 10, 'people'), ('site5', 135, 'people'),

  ('site2', 65, 'sport'), ('site2', 66, 'sport'), ('site2', 232, 'sport'),
  ('site3', 285, 'sport'), ('site3', 308, 'sport'), ('site3', 310, 'sport'), ('site3', 312, 'sport'),
  ('site4', 277, 'sport'), ('site4', 283, 'sport'), ('site4', 403, 'sport'),
  ('site4', 409, 'sport'), ('site4', 421, 'sport'), ('site5', 10, 'sport'), ('site5', 205, 'sport'),

  ('site1', 54, 'gyms'), ('site1', 62, 'gyms'), ('site1', 84, 'gyms'), ('site1', 2524, 'gyms'),
  ('site2', 232, 'gyms'), ('site3', 290, 'gyms'), ('site3', 297, 'gyms'), ('site3', 299, 'gyms'),
  ('site3', 303, 'gyms'), ('site3', 305, 'gyms'), ('site3', 307, 'gyms'), ('site3', 312, 'gyms'),

  ('site1', 1076, 'walks'), ('site1', 1104, 'walks'), ('site1', 1144, 'walks'), ('site1', 1992, 'walks'),
  ('site2', 65, 'walks'), ('site2', 66, 'walks'), ('site2', 232, 'walks'),
  ('site3', 256, 'walks'), ('site3', 265, 'walks'), ('site3', 267, 'walks'), ('site3', 275, 'walks'),
  ('site3', 277, 'walks'), ('site3', 279, 'walks'), ('site3', 281, 'walks'), ('site3', 283, 'walks'),
  ('site3', 285, 'walks'), ('site3', 287, 'walks'), ('site4', 439, 'walks'),
  ('site5', 135, 'walks'), ('site5', 182, 'walks');

-- 5.4 "Start here" is a short list chosen and ordered by hand.
INSERT INTO post_topics (site_id, post_id, topic_id, position) VALUES
  ('site1', 2537, 'start', 1),  -- free sessions, no experience needed
  ('site4', 427,  'start', 2),  -- meet people, with no need to come every week
  ('site5', 135,  'start', 3),  -- a free walk on campus
  ('site3', 256,  'start', 4),  -- free walks near both campuses
  ('site4', 291,  'start', 5),  -- try a gym without a contract
  ('site3', 476,  'start', 6);  -- what to expect in a first gym week


-- ============================================================
-- 6. LABELS: answer "Is it free? Is it for beginners? Where is it?"
-- ============================================================
CREATE TABLE labels (
  label_id   TEXT PRIMARY KEY,
  kind       TEXT NOT NULL,  -- 'need' or 'town'
  name       TEXT NOT NULL,
  sort_order INTEGER NOT NULL
);

INSERT INTO labels (label_id, kind, name, sort_order) VALUES
  ('free',          'need', 'Free', 1),
  ('beginner',      'need', 'Beginner-friendly', 2),
  ('no-commitment', 'need', 'No commitment', 3),
  ('hatfield',      'town', 'Hatfield', 1),
  ('welwyn',        'town', 'Welwyn Garden City', 2),
  ('st-albans',     'town', 'St Albans', 3),
  ('hertford',      'town', 'Near Hertford', 4);

CREATE TABLE post_labels (
  site_id  TEXT NOT NULL,
  post_id  INTEGER NOT NULL,
  label_id TEXT NOT NULL REFERENCES labels (label_id),
  PRIMARY KEY (site_id, post_id, label_id)
);

-- 6.1 Reuse tags that name a town, a place in that town, or a level.
CREATE TABLE label_rules (term_name TEXT NOT NULL, label_id TEXT NOT NULL);

INSERT INTO label_rules (term_name, label_id) VALUES
  ('Free Activities', 'free'), ('Beginner', 'beginner'), ('beginners', 'beginner'),
  ('Hatfield', 'hatfield'), ('Ellenbrook Fields', 'hatfield'), ('Hatfield Swim Centre', 'hatfield'),
  ('Hatfield Leisure Centre', 'hatfield'), ('Hertfordshire Sports Village', 'hatfield'),
  ('Sports Village', 'hatfield'), ('Oval Gym', 'hatfield'), ('MUGA', 'hatfield'),
  ('Active Students', 'hatfield'), ('Herts Football', 'hatfield'), ('Alban Way', 'hatfield'),
  ('Welwyn Garden City', 'welwyn'), ('Stanborough Park', 'welwyn'),
  ('Gosling Sports Park', 'welwyn'), ('Sherrardspark Wood', 'welwyn'),
  ('St Albans', 'st-albans'), ('Verulamium Park', 'st-albans'),
  ('Westminster Lodge Leisure Centre', 'st-albans'), ('Alban Way', 'st-albans'),
  ('Hertford', 'hertford');

INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id)
SELECT p.site_id, p.id, r.label_id
FROM posts p
JOIN post_terms pt ON pt.site_id = p.site_id AND pt.post_id = p.id
JOIN terms t ON t.site_id = pt.site_id AND t.term_id = pt.term_id AND t.kind = pt.kind
JOIN label_rules r ON r.term_name = t.name
WHERE p.isPublic = 1;

-- 6.2 One blog tagged advice about paying and support as "Beginner". Those are
-- not activities, so the label would mean nothing to him.
DELETE FROM post_labels
WHERE label_id = 'beginner' AND site_id = 'site4' AND post_id IN (288, 291, 292, 442, 451, 454);

-- 6.3 Free: only when the post says the main activity costs nothing. Searching
-- for the word does not work: it also finds "traffic-free", "free weights" and
-- "gluten-free". Posts that mix free and paid things do not get the label.
INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id) VALUES
  ('site1', 2537, 'free'), ('site3', 256, 'free'), ('site3', 275, 'free'), ('site3', 279, 'free'),
  ('site3', 281, 'free'), ('site3', 285, 'free'), ('site3', 287, 'free'), ('site3', 310, 'free'),
  ('site3', 461, 'free'), ('site3', 468, 'free'), ('site3', 470, 'free'), ('site3', 490, 'free'),
  ('site4', 263, 'free'), ('site4', 276, 'free'), ('site4', 288, 'free'), ('site4', 403, 'free'),
  ('site4', 406, 'free'), ('site5', 135, 'free');

-- 6.4 Beginner-friendly: the text welcomes beginners, but the tag was missing
-- or said "Moderate".
INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id) VALUES
  ('site1', 54, 'beginner'), ('site1', 1181, 'beginner'), ('site1', 1189, 'beginner'),
  ('site1', 2537, 'beginner'), ('site3', 461, 'beginner'), ('site3', 488, 'beginner'),
  ('site4', 276, 'beginner'), ('site4', 403, 'beginner'), ('site4', 409, 'beginner'),
  ('site4', 421, 'beginner'), ('site5', 10, 'beginner');

-- 6.5 No commitment: turn up or pay once. Gyms that advertise "no contract" are
-- left out, because some charge a joining fee, which is one of his worries.
INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id) VALUES
  ('site1', 2537, 'no-commitment'), ('site4', 283, 'no-commitment'), ('site4', 291, 'no-commitment'),
  ('site4', 427, 'no-commitment'), ('site4', 451, 'no-commitment');

-- 6.6 Towns for posts with no town or place tag.
INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id) VALUES
  ('site1', 1076, 'hatfield'), ('site2', 232, 'hatfield'), ('site3', 256, 'hatfield'),
  ('site3', 265, 'hatfield'), ('site3', 267, 'hatfield'), ('site3', 275, 'hatfield'),
  ('site3', 279, 'hatfield'), ('site3', 290, 'hatfield'), ('site3', 297, 'hatfield'),
  ('site3', 299, 'hatfield'), ('site3', 305, 'hatfield'), ('site3', 307, 'hatfield'),
  ('site3', 308, 'hatfield'), ('site3', 310, 'hatfield'), ('site3', 312, 'hatfield'),
  ('site3', 482, 'hatfield'), ('site3', 488, 'hatfield'), ('site5', 10, 'hatfield'),
  ('site5', 135, 'hatfield'), ('site5', 154, 'hatfield'), ('site5', 205, 'hatfield'),
  ('site2', 65, 'welwyn'), ('site3', 277, 'welwyn'), ('site3', 281, 'welwyn'),
  ('site3', 285, 'welwyn'), ('site3', 303, 'welwyn'),
  ('site2', 66, 'st-albans'), ('site3', 287, 'st-albans'),
  ('site3', 283, 'hertford');

-- 6.6b Found while reading every post for the facts in section 8: these welcome
-- beginners or are free, but nothing had marked them. Active Students is free
-- according to site1/2537, and the two posts here are about the same sessions.
INSERT OR IGNORE INTO post_labels (site_id, post_id, label_id) VALUES
  ('site1', 1185, 'beginner'), ('site1', 2524, 'beginner'), ('site3', 478, 'beginner'),
  ('site3', 482, 'beginner'), ('site3', 484, 'beginner'), ('site3', 490, 'beginner'),
  ('site4', 279, 'beginner'), ('site4', 285, 'beginner'), ('site4', 286, 'beginner'),
  ('site4', 424, 'beginner'), ('site4', 436, 'beginner'),
  ('site4', 283, 'free'), ('site4', 427, 'free'), ('site4', 439, 'free');

-- 6.7 Everything labelled free also belongs under "Free & low cost". Free walks,
-- runs and parks were only under "Walks & parks", so someone looking for free
-- things missed them. Support services are free too, but keep their own link.
INSERT OR IGNORE INTO post_topics (site_id, post_id, topic_id)
SELECT l.site_id, l.post_id, 'free'
FROM post_labels l
WHERE l.label_id = 'free'
  AND NOT EXISTS (
    SELECT 1 FROM post_topics t
    WHERE t.site_id = l.site_id AND t.post_id = l.post_id AND t.topic_id = 'support'
  );


-- ============================================================
-- 7. PLACES: one card per place, with its guides inside
-- ============================================================
-- Stanborough Park and Verulamium Park each had five cards. Aayaz wants to
-- decide about a place once, not compare five cards about the same park. No
-- guide is hidden: each one is listed inside its place.
--
-- The summaries are our words, and their facts come from the posts.
--
-- A photo is used only if its caption says it shows the real place, and the
-- credit is shown with it. Hatfield Swim Centre has none, because its post says
-- the picture is a different pool. The uncredited hill photo in site3/265 does
-- not look like Ellenbrook Fields, so the captioned one from site3/275 is used.

CREATE TABLE places (
  place_id   TEXT PRIMARY KEY,
  name       TEXT NOT NULL,
  summary    TEXT NOT NULL,
  sort_order INTEGER NOT NULL,
  photo      TEXT,
  credit     TEXT
);

INSERT INTO places (place_id, name, summary, sort_order) VALUES
  ('ellenbrook',        'Ellenbrook Fields', 'Free, mostly flat open space beside de Havilland campus, for a walk or an easy run.', 1),
  ('alban-way',         'The Alban Way', 'A free, flat path between Hatfield and St Albans with no traffic. Turn back whenever you like.', 2),
  ('stanborough',       'Stanborough Park', 'Two lakes with long paths, plus seasonal boats and water sports. Uno buses from Hatfield serve the road beside it.', 3),
  ('verulamium',        'Verulamium Park', 'Free park in St Albans with a lake and Roman remains. The Uno 602 bus is a common link from Hatfield.', 4),
  ('sports-village',    'Hertfordshire Sports Village', 'The University''s sports centre on de Havilland campus: gym, pool, climbing wall, courts and pitches. Check prices before you go.', 5),
  ('swim-centre',       'Hatfield Swim Centre', 'The town''s main public pool, with a gym and classes. Reach it by local bus from College Lane.', 6),
  ('leisure-centre',    'Hatfield Leisure Centre', 'Badminton courts by the hour, a gym and a sports hall on Travellers Lane. It has no pool.', 7),
  ('gosling',           'Gosling Sports Park', 'A large sports centre in Welwyn Garden City with a gym, courts and an athletics track. Some activities need booking.', 8),
  ('westminster-lodge', 'Westminster Lodge', 'Pools, a gym and classes beside Verulamium Park in St Albans. Book ahead for busy times.', 9);

UPDATE places SET photo = 'site3/images/ellenbrook-recreation-ground.jpg', credit = 'Nigel Cox, CC BY-SA 2.0' WHERE place_id = 'ellenbrook';
UPDATE places SET photo = 'site3/images/stanborough-park.jpg', credit = 'Cmglee, CC BY-SA 4.0' WHERE place_id = 'stanborough';
UPDATE places SET photo = 'site3/images/verulamium-park.jpg', credit = 'Peter S, CC BY-SA 2.0' WHERE place_id = 'verulamium';
UPDATE places SET photo = 'site3/images/herts-sports-village.jpg', credit = 'GualdimG, CC BY-SA 4.0' WHERE place_id = 'sports-village';
UPDATE places SET photo = 'site3/images/hatfield-leisure-centre.jpg', credit = 'Robin Hall, CC BY-SA 2.0' WHERE place_id = 'leisure-centre';

-- own_card = 0: the post is only about this place, so it moves inside its card.
-- own_card = 1: the post covers several places or one activity, so it keeps its
-- own card and is also listed inside each place.
CREATE TABLE post_places (
  site_id  TEXT NOT NULL,
  post_id  INTEGER NOT NULL,
  place_id TEXT NOT NULL REFERENCES places (place_id),
  own_card INTEGER NOT NULL,
  position INTEGER NOT NULL,  -- order inside the place, most useful first
  PRIMARY KEY (site_id, post_id, place_id)
);

-- 7.1 Matched by reading each post, not by searching for the name.
-- Ellenbrook Recreation Ground (site3/275) stays separate: it is a play area
-- with its own address on Ellenbrook Lane, not the open fields.
INSERT INTO post_places (site_id, post_id, place_id, own_card, position) VALUES
  ('site3', 277, 'stanborough', 0, 1), ('site1', 1087, 'stanborough', 0, 2),
  ('site4', 277, 'stanborough', 0, 3), ('site4', 409, 'stanborough', 0, 4),
  ('site1', 1992, 'stanborough', 0, 5),

  ('site3', 287, 'verulamium', 0, 1), ('site3', 470, 'verulamium', 0, 2),
  ('site4', 412, 'verulamium', 0, 3), ('site4', 278, 'verulamium', 0, 4),
  ('site1', 1904, 'verulamium', 0, 5),

  ('site4', 263, 'ellenbrook', 0, 1), ('site4', 403, 'ellenbrook', 0, 2),
  ('site3', 265, 'ellenbrook', 0, 3), ('site1', 1985, 'ellenbrook', 0, 4),

  ('site4', 276, 'alban-way', 0, 1), ('site4', 406, 'alban-way', 0, 2),
  ('site1', 1966, 'alban-way', 0, 3),

  ('site3', 305, 'swim-centre', 0, 1), ('site4', 418, 'swim-centre', 0, 2),
  ('site4', 280, 'swim-centre', 0, 3),

  ('site3', 307, 'sports-village', 0, 1), ('site4', 281, 'sports-village', 0, 2),
  ('site4', 421, 'sports-village', 0, 3), ('site3', 488, 'sports-village', 0, 4),
  ('site3', 308, 'sports-village', 0, 5),

  ('site3', 312, 'leisure-centre', 0, 1), ('site4', 285, 'leisure-centre', 0, 2),
  ('site4', 433, 'leisure-centre', 0, 3),

  ('site4', 279, 'gosling', 0, 1), ('site4', 415, 'gosling', 0, 2),

  ('site4', 282, 'westminster-lodge', 0, 1), ('site4', 424, 'westminster-lodge', 0, 2);

-- 7.2 Guides that compare places or cover more than one.
INSERT INTO post_places (site_id, post_id, place_id, own_card, position) VALUES
  ('site3', 490, 'stanborough', 1, 1), ('site3', 461, 'stanborough', 1, 2),
  ('site3', 450, 'stanborough', 1, 3), ('site2', 65, 'stanborough', 1, 4),
  ('site5', 182, 'stanborough', 1, 5),

  ('site2', 66, 'verulamium', 1, 1), ('site5', 182, 'verulamium', 1, 2),

  ('site3', 256, 'ellenbrook', 1, 1), ('site3', 461, 'ellenbrook', 1, 2),
  ('site3', 450, 'ellenbrook', 1, 3), ('site5', 182, 'ellenbrook', 1, 4),

  ('site3', 461, 'alban-way', 1, 1), ('site3', 256, 'alban-way', 1, 2),
  ('site1', 1185, 'alban-way', 1, 3), ('site1', 1076, 'alban-way', 1, 4),

  ('site3', 484, 'swim-centre', 1, 1), ('site1', 84, 'swim-centre', 1, 2),

  ('site3', 455, 'sports-village', 1, 1), ('site1', 2524, 'sports-village', 1, 2),
  ('site3', 484, 'sports-village', 1, 3), ('site3', 478, 'sports-village', 1, 4),
  ('site3', 486, 'sports-village', 1, 5), ('site4', 286, 'sports-village', 1, 6),
  ('site5', 154, 'sports-village', 1, 7), ('site1', 2211, 'sports-village', 1, 8),

  ('site5', 154, 'leisure-centre', 1, 1), ('site1', 84, 'leisure-centre', 1, 2),

  ('site2', 65, 'gosling', 1, 1),

  ('site2', 66, 'westminster-lodge', 1, 1);

-- 7.3 Which card each public post belongs to. The page counts and filters
-- cards, so a place appears once even when several of its guides match.
CREATE VIEW card_posts AS
SELECT p.site_id, p.id AS post_id, pp.place_id,
  COALESCE('place:' || pp.place_id, p.site_id || '/' || p.id) AS card_id
FROM posts p
LEFT JOIN post_places pp
  ON pp.site_id = p.site_id AND pp.post_id = p.id AND pp.own_card = 0
WHERE p.isPublic = 1;

-- 7.4 A menu item that lists every place.
INSERT INTO topics (topic_id, name, description, sort_order, in_menu) VALUES
  ('places', 'Places', 'Parks, paths and sports centres, each with all its guides together.', 8, 1);

INSERT INTO post_topics (site_id, post_id, topic_id)
SELECT site_id, post_id, 'places' FROM post_places WHERE own_card = 0;


-- ============================================================
-- 8. FACTS: can he afford it, reach it and go alone?
-- ============================================================
-- Shown first when a card is opened. Every public post was read for these. The
-- answer is our short wording, and quote is the author's sentence it rests on,
-- so each fact can be checked against its post ("…" joins two sentences).
--
-- No answer (NULL) means we looked and no post says, so the page tells him to
-- check before he goes. No row means the question does not fit, such as how to
-- travel to a list of discount tips.
--
-- A fact may come from another post about the same thing: the cycling card needs
-- a bike, and a different post says the campus lends them free.
CREATE TABLE facts (
  card_id TEXT NOT NULL,  -- as in card_posts
  kind    TEXT NOT NULL CHECK (kind IN ('cost', 'travel', 'beginner', 'alone')),
  answer  TEXT,
  site_id TEXT,
  post_id INTEGER,
  quote   TEXT,
  PRIMARY KEY (card_id, kind),
  CHECK ((answer IS NULL) = (quote IS NULL) AND (answer IS NULL) = (post_id IS NULL))
);

INSERT INTO facts (card_id, kind, answer, site_id, post_id, quote) VALUES
  ('place:stanborough', 'cost', 'Free to enter. Check prices for boats and water sports.',
    'site5', 182, 'Free park entry'),
  ('place:stanborough', 'travel', 'Uno buses from Hatfield. Allow 20 to 35 minutes from College Lane.',
    'site3', 277, 'Uno buses between Hatfield and Welwyn Garden City serve the Stanborough Road corridor … From College Lane allow roughly 20–35 minutes'),
  ('place:stanborough', 'beginner', 'Yes, for paddleboarding. The lake is calm and sheltered.',
    'site4', 409, 'The lake is calm and sheltered, which makes it beginner friendly'),
  ('place:stanborough', 'alone', 'For paddleboarding, a guide suggests going with a friend.',
    'site4', 409, 'Go with a friend, it is much more fun when you both fall in'),

  ('place:verulamium', 'cost', 'Free to enter. Museum tickets are extra.',
    'site3', 287, 'park entry is free … museum tickets apply'),
  ('place:verulamium', 'travel', 'Bus from Hatfield to St Albans, often the Uno 602, then walk.',
    'site3', 287, 'Bus from Hatfield to St Albans (Uno 602 is a common link), then walk'),
  ('place:verulamium', 'beginner', 'Yes. A guide to walking here says it suits everyone.',
    'site4', 412, 'Level: Everyone'),
  ('place:verulamium', 'alone', NULL, NULL, NULL, NULL),

  ('place:ellenbrook', 'cost', 'Free.',
    'site4', 263, 'It’s free to visit'),
  ('place:ellenbrook', 'travel', 'Walk from de Havilland. From College Lane, take the shuttle or a short bus first.',
    'site3', 256, 'Ellenbrook Fields and the Alban Way are walkable from de Havilland; from College Lane use the shuttle or a short bus or bike hop'),
  ('place:ellenbrook', 'beginner', 'Yes. Mostly flat, so it suits all fitness levels.',
    'site4', 263, 'Paths are mostly flat, so it suits all fitness levels'),
  ('place:ellenbrook', 'alone', NULL, NULL, NULL, NULL),

  ('place:alban-way', 'cost', 'Free.',
    'site4', 406, 'The Alban Way is a lovely, free route'),
  ('place:alban-way', 'travel', 'Walk from de Havilland. From College Lane, take the shuttle or a short bus first.',
    'site3', 256, 'Ellenbrook Fields and the Alban Way are walkable from de Havilland; from College Lane use the shuttle or a short bus or bike hop'),
  ('place:alban-way', 'beginner', 'Yes. It is flat and has no traffic.',
    'site4', 276, 'Flat and traffic-free, so it is great for beginners and cyclists'),
  ('place:alban-way', 'alone', NULL, NULL, NULL, NULL),

  ('place:swim-centre', 'cost', 'No long contract, but the guides do not give prices.',
    'site4', 280, 'Flexible options with no long contract'),
  ('place:swim-centre', 'travel', 'Local bus from College Lane towards The Galleria, then walk to Lemsford Road.',
    'site3', 305, 'From College Lane, take a local bus towards The Galleria / town centre and walk to Lemsford Road'),
  ('place:swim-centre', 'beginner', 'Yes. Lanes are split by speed, so you can stay in the slow one.',
    'site4', 418, 'Expect lane swimming sessions split by speed, so you can stay in the slow lane without feeling rushed'),
  ('place:swim-centre', 'alone', NULL, NULL, NULL, NULL),

  ('place:sports-village', 'cost', 'Membership or pay as you go. Check current prices.',
    'site2', 232, 'with membership and pay-as-you-go options'),
  ('place:sports-village', 'travel', 'On de Havilland campus. The shuttle from College Lane is free with your student ID.',
    'site1', 2524, 'a regular free shuttle bus between College Lane and de Havilland. All you need to do is show your student ID'),
  ('place:sports-village', 'beginner', 'Yes, for climbing. You usually need an induction or taster first.',
    'site4', 421, 'beginners are welcome. You will usually need an induction or taster session first'),
  ('place:sports-village', 'alone', 'For climbing, a guide suggests going with a friend.',
    'site4', 421, 'Go with a friend so you can take turns'),

  ('place:leisure-centre', 'cost', 'Pay as you go, a day pass or membership. Check current prices.',
    'site3', 312, 'Membership, pay-as-you-go, and day-pass options are listed by the operator'),
  ('place:leisure-centre', 'travel', NULL, NULL, NULL, NULL),
  ('place:leisure-centre', 'beginner', 'Yes, for badminton. You do not need to be an expert.',
    'site4', 285, 'a good way to enjoy sport without needing to be an expert'),
  ('place:leisure-centre', 'alone', 'The badminton guides are about booking a court with friends.',
    'site4', 285, 'a handy place to book a badminton court with friends'),

  ('place:gosling', 'cost', 'Some sessions may be expensive. Check prices first.',
    'site4', 279, 'some sessions may be expensive'),
  ('place:gosling', 'travel', NULL, NULL, NULL, NULL),
  ('place:gosling', 'beginner', 'Yes. Activities suit beginners and experienced players.',
    'site4', 279, 'suitable for beginners as well as experienced sports players'),
  ('place:gosling', 'alone', 'The guides suggest it for groups of friends.',
    'site4', 279, 'Great for groups of friends wanting to try new sports'),

  ('place:westminster-lodge', 'cost', NULL, NULL, NULL, NULL),
  ('place:westminster-lodge', 'travel', NULL, NULL, NULL, NULL),
  ('place:westminster-lodge', 'beginner', 'Yes. The fitness classes suit beginners.',
    'site4', 424, 'Level: Beginner to intermediate'),
  ('place:westminster-lodge', 'alone', NULL, NULL, NULL, NULL),

  ('site1/54', 'beginner', 'Yes. It is for people joining their first gym.',
    'site1', 54, 'Every regular gym-goer started as a beginner'),

  ('site1/1076', 'travel', 'Local buses link Hatfield with Welwyn Garden City and St Albans.',
    'site1', 1076, 'local buses connect the town with Welwyn Garden City and St Albans'),

  ('site1/1104', 'cost', 'Ticketed. Check current prices.',
    'site3', 267, 'The park and gardens are ticketed and open seasonally'),
  ('site1/1104', 'travel', 'By bus or on foot from the University. It is close to Hatfield station.',
    'site1', 1104, 'The estate is close to Hatfield railway station … within reach of the University by bus or on foot'),
  ('site1/1104', 'alone', NULL, NULL, NULL, NULL),

  ('site1/1181', 'cost', 'Walking is free. Check for parking charges.',
    'site1', 1181, 'A walk is free, flexible and good for your body and mind'),
  ('site1/1181', 'travel', 'Most are easy to reach by train or bus.',
    'site1', 1181, 'most are easy to reach by train or bus'),
  ('site1/1181', 'beginner', 'Yes. Three of the walks are flat.',
    'site1', 1181, 'All three are flat and friendly, so they suit beginners'),
  ('site1/1181', 'alone', 'Take a friend, or tell someone where you are going.',
    'site1', 1181, 'A friend, or let someone know where you’re going'),

  ('site1/1185', 'cost', 'You need a bike. The campus scheme lends one free for 2 hours.',
    'site1', 2537, 'The Active Ride scheme offers free bike hire for 2 hours'),
  ('site1/1185', 'travel', 'The Alban Way starts in Hatfield, so it is near the University.',
    'site1', 1185, 'The Alban Way follows a former railway line between Hatfield and St Albans, so it’s a good first ride for students living near the University'),
  ('site1/1185', 'beginner', 'Yes. Start with a short, flat ride.',
    'site1', 1185, 'Start with a short ride on a flat route'),
  ('site1/1185', 'alone', NULL, NULL, NULL, NULL),

  ('site1/1189', 'cost', 'parkrun is free. Many courts are pay as you go.',
    'site1', 1189, 'parkrun holds free, weekly timed 5k events … Many local leisure centres and community courts offer pay-as-you-go sessions'),
  ('site1/1189', 'beginner', 'Yes. You do not need to be an expert.',
    'site1', 1189, 'you don’t need to be an expert to take part'),
  ('site1/1189', 'alone', 'The post says not to worry about being the newest person.',
    'site1', 1189, 'Don’t worry about being the newest person, because most clubs are glad to see new faces'),

  ('site1/2211', 'cost', NULL, NULL, NULL, NULL),
  ('site1/2211', 'travel', 'Inside the Sports Village on de Havilland campus.',
    'site1', 2211, 'Café Sport is located at Herts Sports Village on Mosquito Way'),

  ('site1/2221', 'cost', NULL, NULL, NULL, NULL),
  ('site1/2221', 'travel', 'On de Havilland campus, opposite the Weston Auditorium.',
    'site1', 2221, 'a relaxed café on the de Havilland campus, opposite the Weston Auditorium'),

  ('site1/2524', 'cost', NULL, NULL, NULL, NULL),
  ('site1/2524', 'travel', 'On both campuses. The shuttle between them is free with your student ID.',
    'site1', 2524, 'a regular free shuttle bus between College Lane and de Havilland. All you need to do is show your student ID'),
  ('site1/2524', 'beginner', 'Yes. The sports clubs take complete beginners.',
    'site1', 2524, 'complete beginners who simply want to try something new and make friends'),
  ('site1/2524', 'alone', 'The post says the gyms suit solo sessions. It does not say about the clubs.',
    'site1', 2524, 'Whether you prefer focused solo sessions or the buzz of group exercise'),

  ('site1/2537', 'cost', 'Free, with no sign-up fee.',
    'site1', 2537, 'free, friendly and inclusive activities open to everyone, with no sign-up fees'),
  ('site1/2537', 'travel', 'Sessions run on both campuses.',
    'site1', 2537, 'social fitness sessions across both campuses'),
  ('site1/2537', 'beginner', 'Yes. Made for complete beginners as well as regular players.',
    'site1', 2537, 'these sessions are designed for complete beginners as well as regular players'),
  ('site1/2537', 'alone', 'You can just turn up. The post also suggests going with a flatmate.',
    'site1', 2537, 'You can just turn up when it suits you … Go with a flatmate or coursemate'),

  ('site2/65', 'cost', 'parkrun is free. Some activities at Gosling need payment.',
    'site2', 65, 'a free weekly 5K … Some activities require booking or payment'),
  ('site2/65', 'travel', NULL, NULL, NULL, NULL),
  ('site2/65', 'beginner', NULL, NULL, NULL, NULL),
  ('site2/65', 'alone', NULL, NULL, NULL, NULL),

  ('site2/66', 'cost', 'Verulamium Park is free to enter. Check prices for the sports centres.',
    'site3', 287, 'park entry is free'),
  ('site2/66', 'travel', NULL, NULL, NULL, NULL),
  ('site2/66', 'beginner', NULL, NULL, NULL, NULL),
  ('site2/66', 'alone', NULL, NULL, NULL, NULL),

  ('site2/232', 'cost', 'The Sports Village has membership and pay as you go. Check gym prices.',
    'site2', 232, 'with membership and pay-as-you-go options'),
  ('site2/232', 'travel', NULL, NULL, NULL, NULL),
  ('site2/232', 'beginner', NULL, NULL, NULL, NULL),
  ('site2/232', 'alone', NULL, NULL, NULL, NULL),

  ('site3/256', 'cost', 'Free, except Hatfield Park, which is ticketed.',
    'site3', 256, 'Walking is free, flexible and easy with friends … Hatfield Park woodland walks — ticketed'),
  ('site3/256', 'travel', 'Walk from de Havilland. From College Lane, take the shuttle or a short bus first.',
    'site3', 256, 'Ellenbrook Fields and the Alban Way are walkable from de Havilland; from College Lane use the shuttle or a short bus or bike hop'),
  ('site3/256', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/256', 'alone', NULL, NULL, NULL, NULL),

  ('site3/267', 'cost', 'Ticketed. Check current prices.',
    'site3', 267, 'The park and gardens are ticketed and open seasonally'),
  ('site3/267', 'travel', 'By bus or on foot from the University. It is close to Hatfield station.',
    'site1', 1104, 'The estate is close to Hatfield railway station … within reach of the University by bus or on foot'),
  ('site3/267', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/267', 'alone', NULL, NULL, NULL, NULL),

  ('site3/275', 'cost', 'Free.',
    'site3', 275, 'It is free, local and low-pressure'),
  ('site3/275', 'travel', 'Short walk from de Havilland. From College Lane, about 10 to 20 minutes by bus or bike.',
    'site3', 275, 'From de Havilland campus it is a short walk or bike ride along Ellenbrook Lane. From College Lane, take a bus towards Ellenbrook / St Albans Road or cycle via local roads — typically 10–20 minutes'),
  ('site3/275', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/275', 'alone', NULL, NULL, NULL, NULL),

  ('site3/279', 'cost', 'Free.',
    'site3', 279, 'It is free, close and low-effort'),
  ('site3/279', 'travel', 'Short bus ride from College Lane.',
    'site3', 279, 'From College Lane it is a short bus ride or a longer walk/cycle across town'),
  ('site3/279', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/279', 'alone', NULL, NULL, NULL, NULL),

  ('site3/281', 'cost', 'Free.',
    'site3', 281, 'It is free, peaceful and dense woodland'),
  ('site3/281', 'travel', 'Bus or train to Welwyn Garden City, then walk. Allow 25 to 40 minutes before the walk.',
    'site3', 281, 'Travel to Welwyn Garden City by Uno bus or train from Hatfield, then walk into the wood … the journey is typically 25–40 minutes plus a walk into the trees'),
  ('site3/281', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/281', 'alone', NULL, NULL, NULL, NULL),

  ('site3/283', 'cost', 'Parking is charged. The post does not say if entry is free.',
    'site3', 283, 'Parking is pay-and-display'),
  ('site3/283', 'travel', 'Train to Hertford North, then about 1 km on foot. Allow a longer trip.',
    'site3', 283, 'trains to Hertford North leave a walk of about 1 km … From College Lane allow a longer trip'),
  ('site3/283', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/283', 'alone', NULL, NULL, NULL, NULL),

  ('site3/285', 'cost', 'Free to enter, with no membership fee for casual use.',
    'site3', 285, 'one free-to-enter site … without a membership fee for casual park use'),
  ('site3/285', 'travel', 'Bus or train to Welwyn Garden City, then a local bus. Allow half an hour or more.',
    'site3', 285, 'Go to Welwyn Garden City by Uno bus or train from Hatfield, then continue to Beehive Lane in the south of the town (bike or local bus) … Expect around half an hour or more from College Lane'),
  ('site3/285', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/285', 'alone', NULL, NULL, NULL, NULL),

  ('site3/290', 'cost', 'Included in some student memberships. Check prices and joining fees.',
    'site3', 290, 'Access is included in Oval, Duo Gym and All Inclusive student memberships'),
  ('site3/290', 'travel', 'On College Lane campus. Take the shuttle from de Havilland.',
    'site3', 290, 'The Oval is on College Lane. From de Havilland, use the university shuttle'),
  ('site3/290', 'beginner', 'Watch the induction video before your first visit.',
    'site3', 290, 'Watch the induction video before your first visit'),
  ('site3/290', 'alone', NULL, NULL, NULL, NULL),

  ('site3/297', 'cost', 'From £20.99 a month off-peak, plus a £15 joining fee, when listed in 2026. No contract.',
    'site5', 154, 'Off-Peak £20.99/month … each plus a £15 joining fee. All plans are no contract'),
  ('site3/297', 'travel', 'Inside the Galleria. Take a local bus from College Lane.',
    'site3', 305, 'From College Lane, take a local bus towards The Galleria'),
  ('site3/297', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/297', 'alone', NULL, NULL, NULL, NULL),

  ('site3/299', 'cost', 'From £24.95 a month plus a £2.99 joining fee, or day passes from £7.99, when listed in 2026.',
    'site5', 154, 'From £24.95 per month, plus a £2.99 joining fee … Day passes are also available from £7.99'),
  ('site3/299', 'travel', 'On Beaconsfield Road. The post gives no route.',
    'site3', 299, 'Beaconsfield Court, Beaconsfield Road, Hatfield'),
  ('site3/299', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/299', 'alone', NULL, NULL, NULL, NULL),

  ('site3/303', 'cost', 'No contract. Check current prices.',
    'site3', 303, 'flexible, no-contract training'),
  ('site3/303', 'travel', 'Uno bus to Welwyn Garden City, then a short walk.',
    'site3', 303, 'Uno buses towards Welwyn Garden City (for example the 653 corridor) stop near the town centre; the Howard Centre is a short walk from the bus station'),
  ('site3/303', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/303', 'alone', NULL, NULL, NULL, NULL),

  ('site3/310', 'cost', 'The court is free for students. The 3G pitch costs extra.',
    'site3', 310, 'The College Lane MUGA is listed as free for students. 3G pitch hire is separately charged'),
  ('site3/310', 'travel', 'On College Lane campus.',
    'site3', 310, 'College Lane Campus, University of Hertfordshire, Hatfield'),
  ('site3/310', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/310', 'alone', NULL, NULL, NULL, NULL),

  ('site3/450', 'cost', 'Ellenbrook Fields is free. Hatfield Park is ticketed.',
    'site3', 450, 'It is free to enter and ideal for a long stroll … Entry is ticketed for the gardens, park and woodland walks'),
  ('site3/450', 'travel', 'Ellenbrook Fields is next to de Havilland campus. Trains and buses serve the area around Stanborough Park.',
    'site3', 450, 'next to the de Havilland campus … trains to Welwyn Garden City and local buses also serve the area'),
  ('site3/450', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/450', 'alone', NULL, NULL, NULL, NULL),

  ('site3/455', 'cost', 'Student memberships are sold for both gyms. Students can hire the outdoor court (MUGA) for free.',
    'site3', 455, 'student plans are sold through sport.herts.ac.uk … Students can also hire the MUGA at the Oval for free'),
  ('site3/455', 'travel', 'One on each campus. Use the shuttle between them.',
    'site3', 455, 'if you train at the Sports Village from College Lane, use the university Park and Ride / shuttle where available'),
  ('site3/455', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/455', 'alone', NULL, NULL, NULL, NULL),

  ('site3/458', 'cost', 'The walks and parkrun are free.',
    'site3', 458, 'Ellenbrook Fields, Roe Hill Park, Howe Dell Woods and the Alban Way cost nothing to use … it is free, and you can walk, jog or run'),

  ('site3/461', 'cost', 'Free.',
    'site3', 461, 'Easy, free, and a proper break from campus'),
  ('site3/461', 'travel', 'Join the Alban Way at Ellenbrook Lane in Hatfield.',
    'site3', 461, 'You can join it at points such as Ellenbrook Lane in Hatfield'),
  ('site3/461', 'beginner', 'Yes. The Alban Way is mostly flat and paved.',
    'site3', 461, 'The surface is mostly flat and paved, so it suits beginners'),
  ('site3/461', 'alone', NULL, NULL, NULL, NULL),

  ('site3/468', 'cost', 'Free.',
    'site3', 468, 'Both are free to enter'),
  ('site3/468', 'travel', 'For Sherrardspark Wood, take a train to Welwyn Garden City and walk in. No route is given for Heartwood Forest.',
    'site3', 468, 'You can reach it by train to Welwyn Garden City and walking in'),
  ('site3/468', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/468', 'alone', NULL, NULL, NULL, NULL),

  ('site3/472', 'cost', 'Parking is charged. The post does not say if entry is free.',
    'site3', 472, 'Parking charges apply'),
  ('site3/472', 'travel', 'Train to Hertford North, then about 1 km on foot. Allow a longer trip.',
    'site3', 283, 'trains to Hertford North leave a walk of about 1 km … From College Lane allow a longer trip'),
  ('site3/472', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/472', 'alone', NULL, NULL, NULL, NULL),

  ('site3/474', 'cost', NULL, NULL, NULL, NULL),

  ('site3/476', 'beginner', 'Yes. Start with two or three short visits.',
    'site3', 476, 'Aim for two or three short visits of 30–40 minutes'),
  ('site3/476', 'alone', 'Yes. The post expects solo visits, or go with a flatmate if it helps.',
    'site3', 476, 'after the first few solo visits … Go with a flatmate if that helps you turn up'),

  ('site3/478', 'cost', 'Included in many student memberships. Check your plan.',
    'site3', 478, 'many student memberships include group exercise'),
  ('site3/478', 'travel', 'At the Sports Village on de Havilland campus.',
    'site3', 478, 'Hertfordshire Sports Village on the de Havilland campus runs a large class programme'),
  ('site3/478', 'beginner', 'Yes. You can go at your own level.',
    'site3', 478, 'You do not need to keep up with the fittest person in the room'),
  ('site3/478', 'alone', 'You join a group with a coach. Introduce yourself if you are new.',
    'site3', 478, 'a coach and a room full of people working at their own level … introduce yourself to the instructor if you are new'),

  ('site3/480', 'cost', 'No equipment to buy.',
    'site3', 480, 'it needs no equipment'),
  ('site3/480', 'travel', 'In your own room or kitchen.',
    'site3', 480, 'A short bodyweight session in your room or kitchen still counts'),

  ('site3/482', 'cost', 'Free tasters at the start of term, then a paid membership.',
    'site3', 482, 'Look for free taster sessions at the start of term, then buy the relevant Club Sport membership'),
  ('site3/482', 'travel', 'Teams train on campus.',
    'site3', 482, 'teams that train on campus'),
  ('site3/482', 'beginner', 'Yes. Clubs are not only for experienced athletes.',
    'site3', 482, 'Clubs are open to a range of abilities, not only experienced athletes'),
  ('site3/482', 'alone', NULL, NULL, NULL, NULL),

  ('site3/484', 'cost', 'The Sports Village sells student swim memberships. Check prices for both pools.',
    'site3', 484, 'Student swim-only and wider memberships are available'),
  ('site3/484', 'travel', 'One pool is on de Havilland campus. The other is on Lemsford Road in Hatfield.',
    'site3', 484, 'The Sports Village on the de Havilland campus has a 25-metre, eight-lane deck-level pool … Hatfield Swim Centre on Lemsford Road'),
  ('site3/484', 'beginner', 'Yes. Start in a slower lane.',
    'site3', 484, 'If you are new to lane swimming, start in a slower lane'),
  ('site3/484', 'alone', NULL, NULL, NULL, NULL),

  ('site3/486', 'cost', 'Students can often use the College Lane court for free. Check the booking rules.',
    'site3', 486, 'students can often hire the MUGA at the Oval for free'),
  ('site3/486', 'travel', 'There are pitches on both campuses.',
    'site3', 486, 'new-generation astro pitches on the de Havilland campus. On College Lane, students can often hire the MUGA'),
  ('site3/486', 'beginner', NULL, NULL, NULL, NULL),
  ('site3/486', 'alone', 'You need a group. The post suggests asking your flat or course.',
    'site3', 486, 'Message your flat or course group midweek'),

  ('site3/490', 'cost', 'Free. Register online first.',
    'site3', 490, 'parkrun is a free, timed 5k every Saturday morning … Register once for free at parkrun.org.uk'),
  ('site3/490', 'travel', NULL, NULL, NULL, NULL),
  ('site3/490', 'beginner', 'Yes. You can walk, and a volunteer always finishes last.',
    'site3', 490, 'You can walk, jog or run, and a volunteer tail walker means nobody finishes last'),
  ('site3/490', 'alone', NULL, NULL, NULL, NULL),

  ('site3/494', 'travel', 'The team is in the Hutton Hub on College Lane.',
    'site3', 494, 'The team is based in the Hutton Hub on College Lane'),

  ('site4/283', 'cost', 'Free, with no sign-up fee.',
    'site1', 2537, 'free, friendly and inclusive activities open to everyone, with no sign-up fees'),
  ('site4/283', 'travel', 'Sessions run on both campuses.',
    'site1', 2537, 'social fitness sessions across both campuses'),
  ('site4/283', 'beginner', 'Yes. No experience needed.',
    'site4', 283, 'There is no pressure and no experience needed'),
  ('site4/283', 'alone', 'Yes. You just turn up and meet new people.',
    'site4', 283, 'You just turn up, have fun and meet new people'),

  ('site4/284', 'cost', NULL, NULL, NULL, NULL),
  ('site4/284', 'travel', NULL, NULL, NULL, NULL),
  ('site4/284', 'beginner', 'Some experience helps.',
    'site4', 430, 'Level: Some experience helps'),
  ('site4/284', 'alone', 'You play doubles with new people. Contact the club first.',
    'site4', 430, 'Contact the club before your first visit … Be ready to play doubles with new people'),

  ('site4/286', 'cost', NULL, NULL, NULL, NULL),
  ('site4/286', 'travel', 'Pitches are at the Sports Village on de Havilland campus.',
    'site3', 486, 'Hertfordshire Sports Village has outdoor grounds and new-generation astro pitches on the de Havilland campus'),
  ('site4/286', 'beginner', 'Yes. There are options for every level.',
    'site4', 286, 'Options for every level, from beginner to competitive'),
  ('site4/286', 'alone', 'You can join a team or a student session, or book a pitch with friends.',
    'site4', 286, 'You can join a University team, play casually through student sessions, or book a pitch with friends'),

  ('site4/287', 'beginner', 'Yes. Even a short walk helps.',
    'site4', 287, 'Even short bursts of movement can lift your mood'),

  ('site4/288', 'cost', 'Free for Herts students.',
    'site4', 288, 'Support is free and confidential for UH students'),

  ('site4/289', 'cost', NULL, NULL, NULL, NULL),
  ('site4/289', 'travel', 'Classes are at the Sports Village and local leisure centres.',
    'site4', 289, 'Classes available at the Hertfordshire Sports Village and local leisure centres'),
  ('site4/289', 'beginner', 'Yes. Classes suit complete beginners.',
    'site4', 289, 'Classes suit all levels, including complete beginners'),
  ('site4/289', 'alone', NULL, NULL, NULL, NULL),

  ('site4/290', 'cost', 'Free, with no membership needed.',
    'site4', 290, 'Parks and trails near campus are free all year round … No membership or equipment needed'),
  ('site4/290', 'beginner', 'Yes. The author tagged it for beginners.',
    'site4', 290, 'tag: Beginner'),

  ('site4/291', 'cost', 'You pay for each visit, with no monthly fee.',
    'site4', 291, 'with no monthly fee … Only pay for the sessions you use'),

  ('site4/292', 'cost', 'Many gyms charge students less. Bring your student ID.',
    'site4', 292, 'Many gyms and sports centres near the University offer cheaper memberships for students, so always bring your student ID'),

  ('site4/427', 'cost', 'Free, with no sign-up fee.',
    'site1', 2537, 'free, friendly and inclusive activities open to everyone, with no sign-up fees'),
  ('site4/427', 'travel', 'Sessions run on both campuses.',
    'site1', 2537, 'social fitness sessions across both campuses'),
  ('site4/427', 'beginner', 'Yes. Lots of people are trying it for the first time.',
    'site4', 427, 'lots of people are trying something for the first time'),
  ('site4/427', 'alone', 'You can go alone. Bring a flatmate if you feel nervous.',
    'site4', 427, 'Bring a flatmate if you feel nervous going alone'),

  ('site4/430', 'cost', NULL, NULL, NULL, NULL),
  ('site4/430', 'travel', NULL, NULL, NULL, NULL),
  ('site4/430', 'beginner', 'Some experience helps.',
    'site4', 430, 'Level: Some experience helps'),
  ('site4/430', 'alone', 'You play doubles with new people. Contact the club first.',
    'site4', 430, 'Contact the club before your first visit … Be ready to play doubles with new people'),

  ('site4/436', 'cost', 'You split the cost of the pitch.',
    'site4', 436, 'Split the pitch cost between everyone'),
  ('site4/436', 'travel', NULL, NULL, NULL, NULL),
  ('site4/436', 'beginner', 'Yes. Mixed abilities are fine.',
    'site4', 436, 'It is casual, so mixed abilities are completely fine'),
  ('site4/436', 'alone', 'You need a group. The post is about booking a pitch with flatmates.',
    'site4', 436, 'Booking a five-a-side pitch with flatmates'),

  ('site4/439', 'cost', 'Free. Ellenbrook Fields and the Alban Way cost nothing to use.',
    'site3', 458, 'Ellenbrook Fields, Roe Hill Park, Howe Dell Woods and the Alban Way cost nothing to use'),
  ('site4/439', 'travel', 'Both are close to campus.',
    'site4', 439, 'Places like Ellenbrook Fields and the Alban Way are close to campus'),
  ('site4/439', 'beginner', 'Yes. It suits everyone.',
    'site4', 439, 'Level: Everyone'),
  ('site4/439', 'alone', 'The post suggests walking with a friend.',
    'site4', 439, 'Walk with a friend'),

  ('site4/445', 'cost', NULL, NULL, NULL, NULL),
  ('site4/445', 'travel', 'Classes are at the Sports Village and local leisure centres.',
    'site4', 289, 'Classes available at the Hertfordshire Sports Village and local leisure centres'),
  ('site4/445', 'beginner', 'Yes. Instructors usually offer easier versions of each pose.',
    'site4', 445, 'Instructors usually offer easier versions of each pose'),
  ('site4/445', 'alone', NULL, NULL, NULL, NULL),

  ('site4/448', 'cost', 'Free.',
    'site4', 448, 'Expect fresh air, a bit of effort and zero cost'),
  ('site4/448', 'beginner', 'Yes. It suits everyone.',
    'site4', 448, 'Level: Everyone'),

  ('site4/451', 'cost', 'You pay for each visit. Going often may cost more than a membership.',
    'site4', 451, 'you pay for each visit and there is nothing to cancel. If you end up going several times a week, a monthly membership may work out cheaper'),

  ('site4/454', 'cost', 'Most local gyms have a student price. Bring your student ID.',
    'site4', 454, 'Expect most local gyms and leisure centres to offer some kind of student or concession price'),

  ('site5/10', 'cost', 'Free or low cost.',
    'site5', 10, 'Free / Low-cost student sessions'),
  ('site5/10', 'travel', NULL, NULL, NULL, NULL),
  ('site5/10', 'beginner', 'Yes. Open to all skill levels.',
    'site5', 10, 'Beginner friendly – open to all skill levels'),
  ('site5/10', 'alone', NULL, NULL, NULL, NULL),

  ('site5/135', 'cost', 'Free.',
    'site5', 135, 'Cost: Free'),
  ('site5/135', 'travel', 'Meet outside the Forum on College Lane campus.',
    'site5', 135, 'Outside the Forum, College Lane Campus'),
  ('site5/135', 'beginner', NULL, NULL, NULL, NULL),
  ('site5/135', 'alone', NULL, NULL, NULL, NULL),

  ('site5/154', 'cost', 'From £20.99 a month off-peak, plus a joining fee, when listed in 2026. NRG has day passes from £7.99.',
    'site5', 154, 'Off-Peak £20.99/month … each plus a £15 joining fee … Day passes are also available from £7.99'),

  ('site5/182', 'cost', 'Ellenbrook Fields and Stanborough Park are free to enter. Check the others.',
    'site5', 182, 'Cost: Free Best For: Outdoor walking … Cost: Free park entry'),
  ('site5/182', 'travel', 'Ellenbrook Fields is a 10-minute walk from de Havilland. Stanborough Park is a short Uno bus ride.',
    'site5', 182, '10-minute walk from de Havilland campus … Short ride on the Uno Bus from campus'),
  ('site5/182', 'beginner', NULL, NULL, NULL, NULL),
  ('site5/182', 'alone', NULL, NULL, NULL, NULL),

  ('site5/205', 'cost', NULL, NULL, NULL, NULL),
  ('site5/205', 'travel', NULL, NULL, NULL, NULL),
  ('site5/205', 'beginner', NULL, NULL, NULL, NULL),
  ('site5/205', 'alone', 'The first pitch is best for friends and small teams, the post says.',
    'site5', 205, 'Best for: Friends, small teams and football leagues');
