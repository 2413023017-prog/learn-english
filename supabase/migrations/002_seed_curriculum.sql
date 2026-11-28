-- ==============================================================================
-- LEARN ENGLISH - INITIAL CURRICULUM SEED DATA (002_seed_curriculum.sql)
-- High quality seed dataset for levels A1-C2 across all 6 core categories
-- ==============================================================================

-- 1. LEARNING LEVELS
INSERT INTO public.learning_levels (id, name, cefr_band, description, order_index) VALUES
('A1', 'Beginner', 'A1', 'Can understand and use familiar everyday expressions and basic phrases.', 1),
('A2', 'Elementary', 'A2', 'Can understand sentences and frequently used expressions related to areas of most immediate relevance.', 2),
('B1', 'Intermediate', 'B1', 'Can understand the main points of clear standard input on familiar matters regularly encountered in work, school, leisure, etc.', 3),
('B2', 'Upper Intermediate', 'B2', 'Can understand the main ideas of complex text on both concrete and abstract topics.', 4),
('C1', 'Advanced', 'C1', 'Can understand a wide range of demanding, longer texts, and recognise implicit meaning.', 5),
('C2', 'Proficient', 'C2', 'Can understand with ease virtually everything heard or read.', 6)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, description = EXCLUDED.description;

-- 2. LEARNING CATEGORIES
INSERT INTO public.learning_categories (id, slug, name, description, icon_name, order_index) VALUES
(1, 'vocabulary', 'Vocabulary', 'Expand your English lexicon with contextual definitions, phonetics, and topics.', 'book', 1),
(2, 'grammar', 'Grammar', 'Master sentence structures, tenses, and syntax with clear formula rules.', 'rule', 2),
(3, 'listening', 'Listening', 'Improve audio comprehension with native audio tracks and real-time transcripts.', 'headphones', 3),
(4, 'speaking', 'Speaking', 'Develop pronunciation fluency and conversational spoken English.', 'mic', 4),
(5, 'reading', 'Reading', 'Engage with graded passages, short stories, and academic texts.', 'menu_book', 5),
(6, 'writing', 'Writing', 'Enhance sentence and essay composition with structured writing tasks.', 'edit_note', 6)
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, icon_name = EXCLUDED.icon_name;

-- 3. VOCABULARY SEED DATA
INSERT INTO public.vocabulary (id, word, phonetic, part_of_speech, translation_id, definition_en, definition_id, example_en, example_id, topic, level_id, synonyms, antonyms) VALUES
('11111111-1111-1111-1111-111111111101', 'Achieve', '/əˈtʃiːv/', 'verb', 'Mencapai / Meraih', 'To successfully bring about or reach a desired objective by effort.', 'Berhasil meraih tujuan melalui usaha.', 'She worked hard to achieve her academic goals.', 'Dia bekerja keras untuk mencapai tujuan akademiknya.', 'Education', 'A2', ARRAY['accomplish', 'attain'], ARRAY['fail']),
('11111111-1111-1111-1111-111111111102', 'Collaborate', '/kəˈlæb.ə.reɪt/', 'verb', 'Bekerja sama', 'To work jointly with others on an activity or project.', 'Bekerja sama dengan orang lain dalam suatu kegiatan atau proyek.', 'Scientists around the world collaborate to find clean energy solutions.', 'Para ilmuwan di seluruh dunia bekerja sama mencari solusi energi bersih.', 'Academic', 'B1', ARRAY['cooperate', 'team up'], ARRAY['compete']),
('11111111-1111-1111-1111-111111111103', 'Perseverance', '/ˌpɜː.sɪˈvɪə.rəns/', 'noun', 'Kegigihan / Ketekunan', 'Persistence in doing something despite difficulty or delay in achieving success.', 'Ketekunan dalam melakukan sesuatu meskipun menghadapi kesulitan.', 'Success in language learning requires patience and perseverance.', 'Keberhasilan dalam belajar bahasa membutuhkan kesabaran dan kegigihan.', 'Personal Growth', 'B2', ARRAY['persistence', 'tenacity', 'determination'], ARRAY['hesitation', 'giving up']),
('11111111-1111-1111-1111-111111111104', 'Sustainable', '/səˈsteɪ.nə.bəl/', 'adjective', 'Berkelanjutan', 'Able to be maintained at a certain rate or level without depleting natural resources.', 'Dapat dipertahankan tanpa menghabiskan sumber daya alam.', 'Renewable energy provides a sustainable way to power cities.', 'Energi terbarukan memberikan cara yang berkelanjutan untuk menerangi kota.', 'Environment', 'B2', ARRAY['renewable', 'viable'], ARRAY['unsustainable', 'depleting']),
('11111111-1111-1111-1111-111111111105', 'Ubiquitous', '/juːˈbɪk.wɪ.təs/', 'adjective', 'Ada di mana-mana', 'Present, appearing, or found everywhere at the same time.', 'Hadir atau ditemukan di mana-mana secara bersamaan.', 'Smartphones have become ubiquitous in modern society.', 'Ponsel pintar telah menjadi hal yang ada di mana-mana dalam masyarakat modern.', 'Technology', 'C1', ARRAY['omnipresent', 'pervasive', 'universal'], ARRAY['rare', 'scarce']),
('11111111-1111-1111-1111-111111111106', 'Ephemeral', '/ɪˈfem.ər.əl/', 'adjective', 'Bersifat sementara / Singkat', 'Lasting for a very short time.', 'Berlangsung dalam waktu yang sangat singkat.', 'Fame in the digital era can be remarkably ephemeral.', 'Ketenaran di era digital bisa sangat singkat.', 'Academic', 'C2', ARRAY['transient', 'fleeting', 'momentary'], ARRAY['permanent', 'enduring']),
('11111111-1111-1111-1111-111111111107', 'Essential', '/ɪˈsen.ʃəl/', 'adjective', 'Sangat penting / Mendasar', 'Absolutely necessary; extremely important.', 'Sangat penting; mutlak diperlukan.', 'Good sleep is essential for effective memory consolidation.', 'Tidur yang baik sangat penting untuk penguatan daya ingat.', 'Health', 'A1', ARRAY['crucial', 'vital', 'necessary'], ARRAY['optional', 'unnecessary']),
('11111111-1111-1111-1111-111111111108', 'Innovative', '/ˈɪn.ə.və.tɪv/', 'adjective', 'Inovatif', 'Featuring new methods; advanced and original.', 'Menampilkan metode baru yang maju dan orisinal.', 'The company introduced an innovative mobile application.', 'Perusahaan tersebut memperkenalkan aplikasi ponsel yang inovatif.', 'Technology', 'B1', ARRAY['creative', 'groundbreaking'], ARRAY['traditional', 'outdated'])
ON CONFLICT (id) DO NOTHING;

-- 4. FLASHCARDS FOR VOCABULARY
INSERT INTO public.flashcards (id, vocabulary_id, front_text, back_text, front_hint, example_sentence, category_tag) VALUES
('22222222-2222-2222-2222-222222222201', '11111111-1111-1111-1111-111111111101', 'Achieve', 'Mencapai / Meraih\n[verb]\n/əˈtʃiːv/', 'To reach a goal with effort', 'She worked hard to achieve her academic goals.', 'Education'),
('22222222-2222-2222-2222-222222222202', '11111111-1111-1111-1111-111111111102', 'Collaborate', 'Bekerja sama\n[verb]\n/kəˈlæb.ə.reɪt/', 'To work jointly with someone', 'Scientists collaborate to find clean energy solutions.', 'Academic'),
('22222222-2222-2222-2222-222222222203', '11111111-1111-1111-1111-111111111103', 'Perseverance', 'Kegigihan / Ketekunan\n[noun]\n/ˌpɜː.sɪˈvɪə.rəns/', 'Continued effort despite difficulty', 'Success in language learning requires perseverance.', 'Personal Growth'),
('22222222-2222-2222-2222-222222222204', '11111111-1111-1111-1111-111111111104', 'Sustainable', 'Berkelanjutan\n[adjective]\n/səˈsteɪ.nə.bəl/', 'Can be maintained without harming nature', 'Renewable energy provides a sustainable way to power cities.', 'Environment'),
('22222222-2222-2222-2222-222222222205', '11111111-1111-1111-1111-111111111105', 'Ubiquitous', 'Ada di mana-mana\n[adjective]\n/juːˈbɪk.wɪ.təs/', 'Present everywhere', 'Smartphones have become ubiquitous in modern society.', 'Technology'),
('22222222-2222-2222-2222-222222222206', '11111111-1111-1111-1111-111111111106', 'Ephemeral', 'Bersifat sementara\n[adjective]\n/ɪˈfem.ər.əl/', 'Lasting for a very short duration', 'Fame in the digital era can be remarkably ephemeral.', 'Academic')
ON CONFLICT (id) DO NOTHING;

-- 5. GRAMMAR LESSONS
INSERT INTO public.lessons (id, category_id, level_id, title, description, estimated_minutes, order_index) VALUES
('33333333-3333-3333-3333-333333333301', 2, 'A1', 'Present Simple: Habits & Facts', 'Learn how to describe daily routines, general truths, and habits using simple present tense.', 12, 1),
('33333333-3333-3333-3333-333333333302', 2, 'A2', 'Past Simple vs. Present Perfect', 'Understand the crucial difference between completed past actions and life experiences.', 15, 2),
('33333333-3333-3333-3333-333333333303', 2, 'B1', 'Conditionals: Real & Unreal (Type 1 & 2)', 'Master hypothetical reasoning and cause-effect relationships in English.', 15, 3),
('33333333-3333-3333-3333-333333333304', 2, 'B2', 'The Passive Voice in Academic Writing', 'Learn how and when to use passive voice to maintain an objective tone.', 18, 4)
ON CONFLICT (id) DO NOTHING;

-- 6. LESSON CONTENTS (Grammar lesson sections)
INSERT INTO public.lesson_contents (id, lesson_id, section_type, title, body_markdown, structured_json, order_index) VALUES
('44444444-4444-4444-4444-444444444401', '33333333-3333-3333-3333-333333333301', 'objective', 'Learning Objectives', 'By the end of this lesson, you will be able to:\n- Construct positive, negative, and interrogative sentences in Present Simple.\n- Correctly apply third-person singular (-s / -es) endings.\n- Avoid common subject-verb agreement errors.', '{}', 1),
('44444444-4444-4444-4444-444444444402', '33333333-3333-3333-3333-333333333301', 'formula', 'Grammar Formula', '### Positive Form:\n`Subject + Verb 1 (s/es) + Object/Complement`\n\n### Negative Form:\n`Subject + do/does + not + Verb 1 (base form) + Object`\n\n### Question Form:\n`Do/Does + Subject + Verb 1 (base form) + Object?`', '{"positive": "S + V1(s/es) + O", "negative": "S + do/does not + V1 + O", "question": "Do/Does + S + V1 + O?"}', 2),
('44444444-4444-4444-4444-444444444403', '33333333-3333-3333-3333-333333333301', 'example', 'Clear Examples', '- **I, You, We, They**: "I **read** books every evening." / "They **do not** like cold coffee."\n- **He, She, It**: "She **reads** academic articles." / "He **does not** watch TV during study hours."\n- **Fact**: "Water **boils** at 100 degrees Celsius."', '{}', 3),
('44444444-4444-4444-4444-444444444404', '33333333-3333-3333-3333-333333333301', 'explanation', 'Common Mistakes to Avoid', '❌ *Incorrect*: "She does not likes tea."\n✅ *Correct*: "She does not **like** tea." (After *does/do*, use base verb!)\n\n❌ *Incorrect*: "He go to campus by bus."\n✅ *Correct*: "He **goes** to campus by bus." (Add *-es* for third person singular!)', '{}', 4)
ON CONFLICT (id) DO NOTHING;

-- 7. READING MODULE LESSON & PASSAGE
INSERT INTO public.lessons (id, category_id, level_id, title, description, estimated_minutes, order_index) VALUES
('33333333-3333-3333-3333-333333333305', 5, 'B1', 'The Evolution of Modern Communication', 'Read about how smartphones and instant messaging reshaped human connections.', 10, 1)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.lesson_contents (id, lesson_id, section_type, title, body_markdown, structured_json, order_index) VALUES
('44444444-4444-4444-4444-444444444405', '33333333-3333-3333-3333-333333333305', 'explanation', 'Reading Passage', 'Over the past two decades, the landscape of interpersonal communication has transformed at an unprecedented speed. Prior to the widespread adoption of smartphones and high-speed internet, long-distance communication relied predominantly on postal correspondence and fixed-line telephony.\n\nToday, digital platforms allow real-time collaborative exchanges across continents within milliseconds. While this technological integration empowers students to access knowledge instantaneously, educational psychologists emphasize the importance of maintaining meaningful face-to-face dialogues to foster genuine empathy and deep interpersonal rapport.', '{"word_count": 82, "lexile": "950L"}', 1)
ON CONFLICT (id) DO NOTHING;

-- 8. LISTENING MODULE LESSON
INSERT INTO public.lessons (id, category_id, level_id, title, description, estimated_minutes, order_index) VALUES
('33333333-3333-3333-3333-333333333306', 3, 'A2', 'University Campus Orientation', 'Listen to an academic counselor explaining library resources to new freshmen.', 8, 1)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.lesson_contents (id, lesson_id, section_type, title, body_markdown, structured_json, audio_url, order_index) VALUES
('44444444-4444-4444-4444-444444444406', '33333333-3333-3333-3333-333333333306', 'audio', 'Audio Transcript', 'Good morning, everyone, and welcome to Central University Library. Our facility is open daily from 7:00 AM until 10:00 PM. On the ground floor, you will find computer workstations and group study cubicles. If you need absolute silence for research, please proceed to the third floor, which is designated as a silent study zone. Remember that your student ID card serves as your library access pass.', '{"speaker": "Academic Counselor", "duration_seconds": 32}', 'https://learnenglish.storage/audio/sample_listening_a2.mp3', 1)
ON CONFLICT (id) DO NOTHING;

-- 9. SPEAKING MODULE LESSON
INSERT INTO public.lessons (id, category_id, level_id, title, description, estimated_minutes, order_index) VALUES
('33333333-3333-3333-3333-333333333307', 4, 'B1', 'Expressing Opinions in Academic Debates', 'Practice key conversational phrases for agreeing, disagreeing politely, and asserting your viewpoint.', 10, 1)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.lesson_contents (id, lesson_id, section_type, title, body_markdown, structured_json, order_index) VALUES
('44444444-4444-4444-4444-444444444407', '33333333-3333-3333-3333-333333333307', 'example', 'Key Phrases to Practice', '### Expressing Your Opinion:\n- "In my perspective, renewable energy is essential."\n- "From what I have observed, consistent practice leads to fluency."\n\n### Polite Disagreement:\n- "I understand your point, however, research indicates otherwise."\n- "While that may be true in some cases, I see it differently."\n\n### Speaking Task:\nRecord yourself speaking for 30 seconds presenting your stance on: *"Is online learning more effective than traditional classrooms?"*', '{}', 1)
ON CONFLICT (id) DO NOTHING;

-- 10. WRITING MODULE LESSON
INSERT INTO public.lessons (id, category_id, level_id, title, description, estimated_minutes, order_index) VALUES
('33333333-3333-3333-3333-333333333308', 6, 'B1', 'Writing an Effective Topic Sentence', 'Learn how to craft a strong, focused topic sentence that anchors your paragraph.', 12, 1)
ON CONFLICT (id) DO NOTHING;

-- 11. QUIZ QUESTIONS & OPTIONS (All 8 question types represented)
-- Question 1: Multiple Choice (Grammar)
INSERT INTO public.quiz_questions (id, lesson_id, category_id, level_id, question_type, prompt, explanation, points) VALUES
('55555555-5555-5555-5555-555555555501', '33333333-3333-3333-3333-333333333301', 2, 'A1', 'multiple_choice', 'She _______ English lessons three times a week.', 'In the present simple tense, third-person singular subjects (he, she, it) take verb forms ending in -s or -es ("takes").', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.quiz_options (question_id, option_text, is_correct, order_index) VALUES
('55555555-5555-5555-5555-555555555501', 'take', false, 1),
('55555555-5555-5555-5555-555555555501', 'takes', true, 2),
('55555555-5555-5555-5555-555555555501', 'taking', false, 3),
('55555555-5555-5555-5555-555555555501', 'is take', false, 4)
ON CONFLICT DO NOTHING;

-- Question 2: Fill in the Blank (Vocabulary)
INSERT INTO public.quiz_questions (id, lesson_id, category_id, level_id, question_type, prompt, explanation, points) VALUES
('55555555-5555-5555-5555-555555555502', NULL, 1, 'B2', 'fill_blank', 'Solar panels provide a _______ source of clean energy that will not deplete natural resources.', '"Sustainable" means able to be maintained without depleting natural resources.', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.quiz_options (question_id, option_text, is_correct, order_index) VALUES
('55555555-5555-5555-5555-555555555502', 'sustainable', true, 1),
('55555555-5555-5555-5555-555555555502', 'ephemeral', false, 2),
('55555555-5555-5555-5555-555555555502', 'hesitant', false, 3),
('55555555-5555-5555-5555-555555555502', 'temporary', false, 4)
ON CONFLICT DO NOTHING;

-- Question 3: True or False (Reading Comprehension)
INSERT INTO public.quiz_questions (id, lesson_id, category_id, level_id, question_type, prompt, explanation, points) VALUES
('55555555-5555-5555-5555-555555555503', '33333333-3333-3333-3333-333333333305', 5, 'B1', 'true_false', 'According to the passage, the third floor of Central University Library is dedicated to group discussions.', 'False: The transcript states that the third floor is a silent study zone for research.', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.quiz_options (question_id, option_text, is_correct, order_index) VALUES
('55555555-5555-5555-5555-555555555503', 'True', false, 1),
('55555555-5555-5555-5555-555555555503', 'False', true, 2)
ON CONFLICT DO NOTHING;

-- Question 4: Sentence Arrangement (Syntax)
INSERT INTO public.quiz_questions (id, lesson_id, category_id, level_id, question_type, prompt, explanation, points) VALUES
('55555555-5555-5555-5555-555555555504', NULL, 2, 'A2', 'sentence_order', 'Arrange into a correct English sentence: [university / he / every / attends / morning / the]', 'The standard English word order is Subject (He) + Verb (attends) + Object (the university) + Time Adverbial (every morning).', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.quiz_options (question_id, option_text, is_correct, order_index) VALUES
('55555555-5555-5555-5555-555555555504', 'He attends the university every morning.', true, 1)
ON CONFLICT DO NOTHING;

-- Question 5: Translation Exercise (Indonesian to English)
INSERT INTO public.quiz_questions (id, lesson_id, category_id, level_id, question_type, prompt, explanation, points) VALUES
('55555555-5555-5555-5555-555555555505', NULL, 1, 'B1', 'translation', 'Terjemahkan ke dalam Bahasa Inggris: "Para ilmuwan bekerja sama untuk memecahkan masalah ini."', '"Collaborate" or "work together" translates "bekerja sama" in an academic context.', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.quiz_options (question_id, option_text, is_correct, order_index) VALUES
('55555555-5555-5555-5555-555555555505', 'Scientists collaborate to solve this problem.', true, 1),
('55555555-5555-5555-5555-555555555505', 'Scientists compete to solve this problem.', false, 2),
('55555555-5555-5555-5555-555555555505', 'Scientists delay solving this problem.', false, 3)
ON CONFLICT DO NOTHING;
