-- Species details for the 10 demo birds.
-- AI-DRAFTED TEXT: check against All About Birds (allaboutbirds.org) before relying on it.
-- The "In 2024 GBIF records" sentences come from our own GBIF download
-- (DOI 10.15468/dl.2t6j77); record counts show where and when people reported the bird,
-- not how many birds there are.
-- Safe to run more than once.
USE bird_distribution;

-- Flag the 10 birds that have full details
UPDATE species SET is_demo_species = 1 WHERE common_name IN
  ('Barn Swallow', 'Sandhill Crane', 'Snow Goose', 'Ruby-throated Hummingbird', 'Swainson''s Hawk',
   'Painted Bunting', 'Baltimore Oriole', 'Blackpoll Warbler', 'Purple Martin', 'Bobolink');

UPDATE species SET
  range_description = 'Breeds across almost all of the United States and Canada; spends the winter in Central and South America.',
  behaviors = 'Catches flying insects in the air and often skims low over fields and water. Builds a cup nest out of mud pellets under bridges, in barns and on other buildings. Often nests in loose colonies.',
  features = 'Small swallow with a deeply forked tail, a steel-blue back, a rusty-orange throat and forehead, and buff to orange underparts.',
  migration_pattern = 'Arrives in the southern states in March and April and reaches the northern states by May, then heads south again from August to September to winter in Central and South America. In 2024 GBIF records, reports peak in May nationwide and in April in Texas, and almost none are reported from November to February.',
  fun_facts = 'It is one of the most widespread swallows in the world. Long ago it nested in caves and on cliffs, but now nearly all of them nest on human-made structures such as barns and bridges.'
WHERE scientific_name = 'Hirundo rustica';

UPDATE species SET
  range_description = 'Breeds in the northern states, Canada and Alaska; winters in Texas, the Southwest, Florida and Mexico.',
  behaviors = 'Walks through fields and marshes eating grain, seeds, insects and small animals. Pairs perform a tall dancing display of bowing, leaping and wing-flapping. Stops in huge flocks on migration.',
  features = 'Very tall gray bird with long legs and neck, a red patch on the forehead and a long straight bill. Its wingspan is about 6 to 7 feet.',
  migration_pattern = 'Flocks leave the north in the fall and gather at wintering grounds in Texas, New Mexico, Florida and Mexico, then return north in late winter and spring. In 2024 GBIF records, about 85 percent of Texas reports fall between November and February, with almost none from April to August.',
  fun_facts = 'Its loud rattling call can be heard from a long way off. Fossils show that Sandhill Cranes have existed for millions of years, making them one of the oldest living bird species.'
WHERE scientific_name = 'Antigone canadensis';

UPDATE species SET
  range_description = 'Breeds on Arctic tundra in Canada, Alaska and Greenland; winters along the Gulf and Atlantic coasts, the Central Valley of California and parts of the interior.',
  behaviors = 'Travels and feeds in very large, noisy flocks. Grazes on grasses and grain in fields and marshes. Flies in V-shaped lines and wavering strings.',
  features = 'White goose with black wingtips and a pink bill. A dark morph, called the blue goose, has a gray-brown body and a white head.',
  migration_pattern = 'Nests in the Arctic in summer, then flies south in October and November to winter in the southern and coastal United States before heading back north in March and April. In 2024 GBIF records, reports are highest from November to March and nearly absent from May to September; in Texas, about 90 percent of reports are from November to February.',
  fun_facts = 'It comes in two color forms, white and dark, that used to be thought of as two separate species. Flocks can number in the thousands.'
WHERE scientific_name = 'Anser caerulescens';

UPDATE species SET
  range_description = 'Breeds across the eastern United States and southern Canada; winters in Mexico and Central America.',
  behaviors = 'Hovers in front of flowers to drink nectar and also eats small insects and spiders. Defends its feeders and flower patches aggressively. Builds a tiny cup nest on a branch.',
  features = 'Tiny, about 3 inches long. Metallic green back; males have a bright red throat, and females have a white throat.',
  migration_pattern = 'Arrives along the Gulf Coast in March and April, spreads north through the summer, and heads south from August to September. Many cross the Gulf of Mexico in one flight. In 2024 GBIF records, Texas shows two peaks, April for spring arrivals and September for fall departures.',
  fun_facts = 'It is the only hummingbird that regularly breeds in the eastern United States. It weighs about as much as a penny, yet some cross the Gulf of Mexico without stopping.'
WHERE scientific_name = 'Archilochus colubris';

UPDATE species SET
  range_description = 'Breeds on the Great Plains and in the western United States and Canada; winters mainly in Argentina and southern South America.',
  behaviors = 'Hunts rodents and insects, and often feeds on grasshoppers and other insects by walking on the ground in fields. Soars on rising warm air. Gathers in big flocks on migration.',
  features = 'Slim hawk with long pointed wings. Comes in light, dark and in-between color forms; most have a dark chest band and pale belly.',
  migration_pattern = 'Leaves the Great Plains in late summer and flies to Argentina, one of the longest migrations of any hawk, then returns north in spring. In 2024 GBIF records, reports start in March, peak in April and May, and almost disappear from November to February; Texas peaks sharply in April (about 43 percent of its reports).',
  fun_facts = 'Thousands of hawks can swirl together in flocks called kettles during migration. The round trip can be 12,000 miles or more.'
WHERE scientific_name = 'Buteo swainsoni';

UPDATE species SET
  range_description = 'Breeds in two areas, the south-central states (mainly Texas, Oklahoma and Louisiana) and the southeastern Atlantic coast; winters in Mexico and Central America (south-central birds) or in south Florida and the Caribbean (Atlantic coast birds).',
  behaviors = 'Often stays hidden in thick brush and sings from a perch. Eats seeds on the ground and insects in summer. Males defend territories with song.',
  features = 'Male is bright blue on the head, green on the back and red underneath. Female and young birds are plain lime green.',
  migration_pattern = 'South-central birds arrive in Texas in April and leave in late summer for Mexico and Central America. In 2024 GBIF records, Texas has more than half of all reports, and reports run from April to July with almost none from October to March.',
  fun_facts = 'It is often called the most colorful bird in North America. Males can be very aggressive toward other males.'
WHERE scientific_name = 'Passerina ciris';

UPDATE species SET
  range_description = 'Breeds across the eastern and central United States and southern Canada; winters in Central America, the Caribbean and northern South America.',
  behaviors = 'Feeds in treetops on caterpillars and other insects, ripe fruit and nectar. Visits feeders offering orange halves or grape jelly. Weaves a hanging pouch nest from grass and fibers.',
  features = 'Male is bright orange with a black head and wings and white wing bars. Female is yellow-orange to olive with white wing bars.',
  migration_pattern = 'Arrives in the Gulf states in April and moves north through May, then returns south from late summer. In 2024 GBIF records, May is the peak month nationwide (about 56 percent of reports), and Texas peaks in April, with a smaller bump in September.',
  fun_facts = 'It is named after the colors on the coat of arms of Lord Baltimore, and is the namesake of the Baltimore Orioles baseball team.'
WHERE scientific_name = 'Icterus galbula';

UPDATE species SET
  range_description = 'Breeds in the northern forests of Canada and Alaska; winters in northern South America.',
  behaviors = 'Gleans insects from leaves high in the trees. Sings a thin, high-pitched series of notes. Sticks mostly to treetops in northern spruce forests.',
  features = 'Small warbler. In spring the male has a black cap, white cheeks and streaked back; in fall both sexes are plain olive-yellow with faint streaks.',
  migration_pattern = 'Passes through the United States in spring (April to May) on the way to northern forests. In fall many fly out over the Atlantic Ocean from the Northeast toward South America. In 2024 GBIF records, reports peak in May (about 61 percent) with a second bump in September and October; Texas sees it mostly in April.',
  fun_facts = 'It makes one of the longest overwater flights of any small songbird. Before leaving, it can nearly double its body weight in fat.'
WHERE scientific_name = 'Setophaga striata';

UPDATE species SET
  range_description = 'Breeds across the eastern United States, parts of the West and southern Canada; winters in South America, mainly Brazil.',
  behaviors = 'Catches flying insects in the air, often high above the ground. Nests in colonies in birdhouses and gourds. Gathers in big groups before migration.',
  features = 'Largest swallow in North America. Males are glossy blue-black all over; females and young have a paler belly.',
  migration_pattern = 'Among the first swallows to return, arriving in the south in February and March and in the north by April and May. Leaves from late summer into September for Brazil. In 2024 GBIF records, reports peak in May and fade by October, with Texas the busiest state.',
  fun_facts = 'Eastern Purple Martins nest almost entirely in birdhouses that people put up for them. People have hung up gourds for martins for hundreds of years.'
WHERE scientific_name = 'Progne subis';

UPDATE species SET
  range_description = 'Breeds in northern grasslands and hayfields of the United States and southern Canada; winters in southern South America, including Argentina and Paraguay.',
  behaviors = 'Nests on the ground in tall grass and hayfields. Males sing a bubbly, tumbling song in flight. Flocks eat seeds and insects.',
  features = 'Breeding male is black underneath with a white back and a pale yellow patch on the back of the neck. Females and non-breeding birds are streaky tan and yellow-buff.',
  migration_pattern = 'Travels from the northern United States all the way to southern South America each fall, then returns in spring. In 2024 GBIF records, reports are concentrated in May and June (about two thirds), and in Texas almost all reports are in April and May as birds pass through.',
  fun_facts = 'Its round trip of up to about 12,000 miles is one of the longest of any songbird. Males look like they are wearing a tuxedo backwards, black in front and white behind.'
WHERE scientific_name = 'Dolichonyx oryzivorus';

-- Check: all 10 should show filled text
SELECT common_name,
       behaviors IS NOT NULL AS has_behaviors,
       features IS NOT NULL AS has_features,
       migration_pattern IS NOT NULL AS has_migration,
       fun_facts IS NOT NULL AS has_facts
FROM species WHERE is_demo_species = 1;
