-- ==============================================================================
-- LEARN ENGLISH - INITIAL SCHEMA MIGRATION (001_initial_schema.sql)
-- Complete 3NF normalized schema for educational platform with RLS and triggers
-- ==============================================================================

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ------------------------------------------------------------------------------
-- 1. LEARNING LEVELS (CEFR A1 to C2)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.learning_levels (
    id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    cefr_band VARCHAR(20) NOT NULL,
    description TEXT,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 2. LEARNING CATEGORIES (6 core educational modules)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.learning_categories (
    id SERIAL PRIMARY KEY,
    slug VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon_name VARCHAR(50) NOT NULL,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 3. PROFILES (Extends Supabase auth.users)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT,
    full_name TEXT,
    avatar_url TEXT,
    learning_level_id VARCHAR(10) REFERENCES public.learning_levels(id) DEFAULT 'A1',
    preferred_language VARCHAR(10) DEFAULT 'id',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 4. LESSONS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.lessons (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_id INT NOT NULL REFERENCES public.learning_categories(id) ON DELETE CASCADE,
    level_id VARCHAR(10) NOT NULL REFERENCES public.learning_levels(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    estimated_minutes INT NOT NULL DEFAULT 10,
    order_index INT NOT NULL DEFAULT 0,
    is_published BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 5. LESSON CONTENTS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.lesson_contents (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
    section_type VARCHAR(50) NOT NULL, -- objective, explanation, formula, example, vocabulary, exercise, audio
    title VARCHAR(200) NOT NULL,
    body_markdown TEXT,
    structured_json JSONB,
    audio_url TEXT,
    order_index INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 6. VOCABULARY
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.vocabulary (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    word VARCHAR(100) NOT NULL,
    phonetic VARCHAR(100),
    part_of_speech VARCHAR(50) NOT NULL, -- noun, verb, adjective, adverb, preposition, etc.
    translation_id TEXT NOT NULL, -- Indonesian translation
    definition_en TEXT NOT NULL,
    definition_id TEXT,
    example_en TEXT NOT NULL,
    example_id TEXT,
    audio_url TEXT,
    topic VARCHAR(100) NOT NULL DEFAULT 'General',
    level_id VARCHAR(10) NOT NULL REFERENCES public.learning_levels(id) ON DELETE CASCADE,
    synonyms TEXT[] DEFAULT '{}',
    antonyms TEXT[] DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 7. USER VOCABULARY (Personal tracking & spaced repetition)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.user_vocabulary (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    vocabulary_id UUID NOT NULL REFERENCES public.vocabulary(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'learning', -- learning, mastered, reviewing
    is_favorite BOOLEAN NOT NULL DEFAULT false,
    review_count INT NOT NULL DEFAULT 0,
    last_reviewed_at TIMESTAMPTZ,
    next_review_at TIMESTAMPTZ DEFAULT NOW(),
    interval_days INT NOT NULL DEFAULT 1,
    ease_factor FLOAT NOT NULL DEFAULT 2.5,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, vocabulary_id)
);

-- ------------------------------------------------------------------------------
-- 8. FLASHCARDS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.flashcards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vocabulary_id UUID NOT NULL REFERENCES public.vocabulary(id) ON DELETE CASCADE,
    front_text TEXT NOT NULL,
    back_text TEXT NOT NULL,
    front_hint TEXT,
    example_sentence TEXT,
    category_tag VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 9. QUIZ QUESTIONS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.quiz_questions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lesson_id UUID REFERENCES public.lessons(id) ON DELETE SET NULL,
    category_id INT REFERENCES public.learning_categories(id) ON DELETE SET NULL,
    level_id VARCHAR(10) NOT NULL REFERENCES public.learning_levels(id) ON DELETE CASCADE,
    question_type VARCHAR(50) NOT NULL, -- multiple_choice, fill_blank, matching, sentence_order, true_false, translation
    prompt TEXT NOT NULL,
    explanation TEXT NOT NULL,
    points INT NOT NULL DEFAULT 10,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 10. QUIZ OPTIONS / ANSWERS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.quiz_options (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    question_id UUID NOT NULL REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
    option_text TEXT NOT NULL,
    is_correct BOOLEAN NOT NULL DEFAULT false,
    order_index INT NOT NULL DEFAULT 0,
    match_pair_key TEXT, -- For matching type questions
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 11. QUIZ ATTEMPTS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.quiz_attempts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    quiz_title VARCHAR(200) NOT NULL,
    category_id INT REFERENCES public.learning_categories(id) ON DELETE SET NULL,
    total_questions INT NOT NULL DEFAULT 0,
    correct_count INT NOT NULL DEFAULT 0,
    score_percentage FLOAT NOT NULL DEFAULT 0.0,
    duration_seconds INT NOT NULL DEFAULT 0,
    completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 12. QUIZ ANSWERS (Detailed user answers per question)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.quiz_answers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    attempt_id UUID NOT NULL REFERENCES public.quiz_attempts(id) ON DELETE CASCADE,
    question_id UUID NOT NULL REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
    user_answer TEXT NOT NULL,
    is_correct BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 13. USER LESSON PROGRESS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.user_lesson_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    lesson_id UUID NOT NULL REFERENCES public.lessons(id) ON DELETE CASCADE,
    status VARCHAR(30) NOT NULL DEFAULT 'in_progress', -- not_started, in_progress, completed
    progress_percentage FLOAT NOT NULL DEFAULT 0.0,
    completed_at TIMESTAMPTZ,
    last_accessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, lesson_id)
);

-- ------------------------------------------------------------------------------
-- 14. DAILY GOALS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.daily_goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    target_words_count INT NOT NULL DEFAULT 10,
    target_lessons_count INT NOT NULL DEFAULT 2,
    target_minutes INT NOT NULL DEFAULT 15,
    target_quizzes_count INT NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT true,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 15. DAILY ACTIVITIES (Validated learning events)
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.daily_activities (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    activity_date DATE NOT NULL DEFAULT CURRENT_DATE,
    activity_type VARCHAR(50) NOT NULL, -- vocabulary, lesson, quiz, practice, speaking, reading, writing
    reference_id UUID,
    duration_minutes INT NOT NULL DEFAULT 1,
    points_earned INT NOT NULL DEFAULT 5,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 16. LEARNING STREAKS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.learning_streaks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    current_streak INT NOT NULL DEFAULT 0,
    longest_streak INT NOT NULL DEFAULT 0,
    last_activity_date DATE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 17. AI CONVERSATIONS
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.ai_conversations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL DEFAULT 'Conversation',
    topic VARCHAR(100) DEFAULT 'General English',
    level_code VARCHAR(10) DEFAULT 'A1',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 18. AI MESSAGES
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.ai_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    conversation_id UUID NOT NULL REFERENCES public.ai_conversations(id) ON DELETE CASCADE,
    sender VARCHAR(20) NOT NULL, -- 'user' or 'assistant'
    content TEXT NOT NULL,
    metadata_json JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 19. TRANSLATION HISTORY
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.translation_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    source_lang VARCHAR(10) NOT NULL DEFAULT 'en',
    target_lang VARCHAR(10) NOT NULL DEFAULT 'id',
    source_text TEXT NOT NULL,
    translated_text TEXT NOT NULL,
    is_favorite BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 20. USER FAVORITES
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.user_favorites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    item_type VARCHAR(50) NOT NULL, -- lesson, vocabulary, flashcard, translation
    item_id UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, item_type, item_id)
);

-- ==============================================================================
-- INDEXES FOR MAXIMUM QUERY PERFORMANCE
-- ==============================================================================
CREATE INDEX IF NOT EXISTS idx_lessons_category_level ON public.lessons(category_id, level_id);
CREATE INDEX IF NOT EXISTS idx_vocabulary_topic_level ON public.vocabulary(topic, level_id);
CREATE INDEX IF NOT EXISTS idx_vocabulary_word ON public.vocabulary(word);
CREATE INDEX IF NOT EXISTS idx_user_vocab_user_id ON public.user_vocabulary(user_id, next_review_at);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_level ON public.quiz_questions(level_id, category_id);
CREATE INDEX IF NOT EXISTS idx_daily_activities_user_date ON public.daily_activities(user_id, activity_date);
CREATE INDEX IF NOT EXISTS idx_ai_messages_conv ON public.ai_messages(conversation_id, created_at);
CREATE INDEX IF NOT EXISTS idx_translation_history_user ON public.translation_history(user_id, created_at DESC);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ==============================================================================

-- Enable RLS on all tables
ALTER TABLE public.learning_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_contents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vocabulary ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_vocabulary ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.flashcards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_streaks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.translation_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_favorites ENABLE ROW LEVEL SECURITY;

-- 1. Public Read Tables (Educational Content)
CREATE POLICY "Public read learning_levels" ON public.learning_levels FOR SELECT USING (true);
CREATE POLICY "Public read learning_categories" ON public.learning_categories FOR SELECT USING (true);
CREATE POLICY "Public read lessons" ON public.lessons FOR SELECT USING (is_published = true);
CREATE POLICY "Public read lesson_contents" ON public.lesson_contents FOR SELECT USING (true);
CREATE POLICY "Public read vocabulary" ON public.vocabulary FOR SELECT USING (true);
CREATE POLICY "Public read flashcards" ON public.flashcards FOR SELECT USING (true);
CREATE POLICY "Public read quiz_questions" ON public.quiz_questions FOR SELECT USING (true);
CREATE POLICY "Public read quiz_options" ON public.quiz_options FOR SELECT USING (true);

-- 2. User Private Tables (Own data only)
CREATE POLICY "Users can manage own profile" ON public.profiles FOR ALL USING (auth.uid() = id);
CREATE POLICY "Users can manage own vocabulary" ON public.user_vocabulary FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own quiz attempts" ON public.quiz_attempts FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own quiz answers" ON public.quiz_answers FOR ALL USING (
    EXISTS (SELECT 1 FROM public.quiz_attempts WHERE quiz_attempts.id = quiz_answers.attempt_id AND quiz_attempts.user_id = auth.uid())
);
CREATE POLICY "Users can manage own lesson progress" ON public.user_lesson_progress FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own daily goals" ON public.daily_goals FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own daily activities" ON public.daily_activities FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own streaks" ON public.learning_streaks FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own ai conversations" ON public.ai_conversations FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own ai messages" ON public.ai_messages FOR ALL USING (
    EXISTS (SELECT 1 FROM public.ai_conversations WHERE ai_conversations.id = ai_messages.conversation_id AND ai_conversations.user_id = auth.uid())
);
CREATE POLICY "Users can manage own translation history" ON public.translation_history FOR ALL USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own favorites" ON public.user_favorites FOR ALL USING (auth.uid() = user_id);

-- ==============================================================================
-- AUTOMATIC TRIGGERS & FUNCTIONS
-- ==============================================================================

-- A. Auto-create Profile, Streak, and Daily Goals on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, avatar_url, learning_level_id, preferred_language)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
        NEW.raw_user_meta_data->>'avatar_url',
        COALESCE(NEW.raw_user_meta_data->>'learning_level_id', 'A1'),
        COALESCE(NEW.raw_user_meta_data->>'preferred_language', 'id')
    );

    INSERT INTO public.learning_streaks (user_id, current_streak, longest_streak, last_activity_date)
    VALUES (NEW.id, 0, 0, NULL);

    INSERT INTO public.daily_goals (user_id, target_words_count, target_lessons_count, target_minutes, target_quizzes_count)
    VALUES (NEW.id, 10, 2, 15, 1);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to execute on signup
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- B. Auto-update learning streak when daily activity is logged
CREATE OR REPLACE FUNCTION public.handle_activity_streak()
RETURNS TRIGGER AS $$
DECLARE
    streak_record RECORD;
    today_date DATE := CURRENT_DATE;
BEGIN
    SELECT * INTO streak_record FROM public.learning_streaks WHERE user_id = NEW.user_id;

    IF NOT FOUND THEN
        INSERT INTO public.learning_streaks (user_id, current_streak, longest_streak, last_activity_date)
        VALUES (NEW.user_id, 1, 1, today_date);
    ELSE
        -- If already logged activity today, do not increment streak again
        IF streak_record.last_activity_date = today_date THEN
            RETURN NEW;
        -- If consecutive day (yesterday was last activity)
        ELSIF streak_record.last_activity_date = today_date - INTERVAL '1 day' THEN
            UPDATE public.learning_streaks
            SET current_streak = current_streak + 1,
                longest_streak = GREATEST(longest_streak, current_streak + 1),
                last_activity_date = today_date,
                updated_at = NOW()
            WHERE user_id = NEW.user_id;
        -- Missed days: reset streak to 1
        ELSE
            UPDATE public.learning_streaks
            SET current_streak = 1,
                longest_streak = GREATEST(longest_streak, 1),
                last_activity_date = today_date,
                updated_at = NOW()
            WHERE user_id = NEW.user_id;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_activity_logged ON public.daily_activities;
CREATE TRIGGER on_activity_logged
    AFTER INSERT ON public.daily_activities
    FOR EACH ROW EXECUTE FUNCTION public.handle_activity_streak();
