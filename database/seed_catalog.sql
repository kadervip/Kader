-- KADER PREMIUM: starter catalog for movies, series, and anime
-- Run this script once in Supabase SQL Editor.
-- It adds published catalog metadata only; it does not add or invent watch links.

WITH catalog(title, category, description, release_year) AS (
  VALUES
    ('Inception', 'فيلم', 'فيلم خيال علمي عن الأحلام والواقع.', 2010),
    ('Interstellar', 'فيلم', 'رحلة خيال علمي لاستكشاف الفضاء والبحث عن مستقبل للبشرية.', 2014),
    ('The Martian', 'فيلم', 'قصة بقاء رائد فضاء يحاول العودة إلى الأرض.', 2015),
    ('Coco', 'فيلم', 'مغامرة عائلية موسيقية عن الأسرة والذكريات.', 2017),
    ('Paddington 2', 'فيلم', 'مغامرة عائلية كوميدية للدب بادينغتون.', 2017),
    ('Spider-Man: Into the Spider-Verse', 'فيلم', 'مغامرة رسوم متحركة عن عوالم سبايدرمان المتعددة.', 2018),
    ('Toy Story', 'فيلم', 'مغامرة رسوم متحركة عن ألعاب تنبض بالحياة.', 1995),
    ('Finding Nemo', 'فيلم', 'مغامرة عائلية في أعماق المحيط.', 2003),
    ('WALL-E', 'فيلم', 'قصة روبوت صغير في مغامرة فضائية مؤثرة.', 2008),
    ('How to Train Your Dragon', 'فيلم', 'مغامرة خيالية عن صداقة فتى وتنين.', 2010),
    ('The Lion King', 'فيلم', 'حكاية رسوم متحركة عن الشجاعة والعائلة.', 1994),
    ('Back to the Future', 'فيلم', 'مغامرة خيال علمي حول السفر عبر الزمن.', 1985),
    ('Jumanji: Welcome to the Jungle', 'فيلم', 'مغامرة كوميدية داخل لعبة غامضة.', 2017),
    ('Ready Player One', 'فيلم', 'مغامرة خيال علمي داخل عالم افتراضي.', 2018),
    ('Jurassic Park', 'فيلم', 'مغامرة خيال علمي في حديقة الديناصورات.', 1993),

    ('Wednesday', 'مسلسل', 'مسلسل غموض وفانتازيا يتابع مغامرات وينزداي.', 2022),
    ('One Piece (Live Action)', 'مسلسل', 'مغامرة بحرية عن طاقم يبحث عن الكنز الأسطوري.', 2023),
    ('Avatar: The Last Airbender', 'مسلسل', 'مغامرة فانتازيا عن فتى يسعى لإعادة التوازن للعالم.', 2024),
    ('Sherlock', 'مسلسل', 'قصص تحقيق معاصرة مستوحاة من شخصية شرلوك هولمز.', 2010),
    ('The Mandalorian', 'مسلسل', 'مغامرات في عالم حرب النجوم.', 2019),
    ('Loki', 'مسلسل', 'مغامرة خيال علمي وفانتازيا حول شخصية لوكي.', 2021),
    ('The Good Place', 'مسلسل', 'كوميديا خيالية عن الأخلاق والاختيارات.', 2016),
    ('Anne with an E', 'مسلسل', 'دراما عائلية عن فتاة خيالية ومغامراتها.', 2017),
    ('Sweet Tooth', 'مسلسل', 'مغامرة فانتازيا في عالم ما بعد تغير كبير.', 2021),
    ('Lost in Space', 'مسلسل', 'عائلة تواجه تحديات ومغامرات في الفضاء.', 2018),
    ('The Flash', 'مسلسل', 'مسلسل أبطال خارقين عن بطل يمتلك سرعة استثنائية.', 2014),
    ('The Dragon Prince', 'مسلسل', 'مغامرة رسوم متحركة في عالم سحري.', 2018),
    ('A Series of Unfortunate Events', 'مسلسل', 'مغامرات ثلاثة أشقاء في ظروف غامضة.', 2017),
    ('Young Sheldon', 'مسلسل', 'كوميديا عائلية عن طفولة شيلدون.', 2017),
    ('The Mysterious Benedict Society', 'مسلسل', 'مغامرة عائلية عن مجموعة أطفال أذكياء.', 2021),

    ('Naruto', 'أنمي', 'أنمي مغامرات عن نينجا يحلم بأن يصبح قائداً لقريته.', 2002),
    ('One Piece', 'أنمي', 'مغامرة قراصنة طويلة للعثور على الكنز الأسطوري.', 1999),
    ('Detective Conan', 'أنمي', 'أنمي تحقيقات وألغاز بوليسية.', 1996),
    ('Doraemon', 'أنمي', 'مغامرات عائلية مع روبوت آلي من المستقبل.', 1979),
    ('Dragon Ball Z', 'أنمي', 'أنمي مغامرات وقتال خيالي.', 1989),
    ('My Hero Academia', 'أنمي', 'قصة طلاب يتدربون ليصبحوا أبطالاً.', 2016),
    ('Haikyu!!', 'أنمي', 'أنمي رياضي عن فريق كرة طائرة مدرسي.', 2014),
    ('Dr. Stone', 'أنمي', 'مغامرة علمية لإعادة بناء الحضارة.', 2019),
    ('SPY x FAMILY', 'أنمي', 'كوميديا ومغامرة عن عائلة ذات أسرار.', 2022),
    ('Pokémon', 'أنمي', 'مغامرات مدربين ومخلوقات بوكيمون.', 1997),
    ('Fullmetal Alchemist: Brotherhood', 'أنمي', 'مغامرة فانتازيا عن شقيقين ورحلة بحثهما.', 2009),
    ('Hunter x Hunter', 'أنمي', 'مغامرة عن فتى يسعى ليصبح صياداً.', 2011),
    ('Demon Slayer', 'أنمي', 'مغامرة فانتازيا عن شاب يحمي عائلته.', 2019),
    ('Jujutsu Kaisen', 'أنمي', 'أنمي فانتازيا ومغامرة حول عالم اللعنات.', 2020),
    ('Frieren: Beyond Journey’s End', 'أنمي', 'رحلة فانتازيا هادئة بعد انتهاء مغامرة الأبطال.', 2023)
),
inserted AS (
  INSERT INTO public.movies (title, category, description, release_year, is_published)
  SELECT c.title, c.category, c.description, c.release_year, true
  FROM catalog c
  WHERE NOT EXISTS (
    SELECT 1
    FROM public.movies m
    WHERE lower(trim(m.title)) = lower(trim(c.title))
      AND coalesce(trim(m.category), '') = c.category
  )
  RETURNING id, title, category
)
SELECT category, count(*) AS added_count
FROM inserted
GROUP BY category
ORDER BY category;
