-- ============================================================
-- MediaFlow - Supabase Database Setup
-- Run this in your Supabase SQL Editor
-- ============================================================

-- 1. Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. Profiles table (auto-linked to Supabase Auth)
CREATE TABLE IF NOT EXISTS public.profiles (
  id          UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  full_name   TEXT,
  username    TEXT UNIQUE,
  avatar_url  TEXT,
  preference_vector JSONB DEFAULT '{}',
  onboarded   BOOLEAN DEFAULT FALSE,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Content table
CREATE TABLE IF NOT EXISTS public.content (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  creator_id      UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  media_url       TEXT NOT NULL,
  media_type      TEXT CHECK (media_type IN ('image', 'video')) DEFAULT 'image',
  caption         TEXT DEFAULT '',
  category        TEXT DEFAULT '',
  tags            TEXT[] DEFAULT '{}',
  embedding_vector vector(512),
  like_count      INT DEFAULT 0,
  comment_count   INT DEFAULT 0,
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Interactions table
CREATE TABLE IF NOT EXISTS public.interactions (
  id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id               UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  content_id            UUID REFERENCES public.content(id) ON DELETE CASCADE,
  interaction_type      TEXT CHECK (interaction_type IN ('like','view','skip','share','comment')),
  watch_duration_seconds INT,
  created_at            TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Follows table
CREATE TABLE IF NOT EXISTS public.follows (
  follower_id  UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  following_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  PRIMARY KEY (follower_id, following_id)
);

-- 6. Comments table
CREATE TABLE IF NOT EXISTS public.comments (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  content_id  UUID REFERENCES public.content(id) ON DELETE CASCADE,
  comment_text TEXT NOT NULL,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- ROW LEVEL SECURITY
-- ============================================================

ALTER TABLE public.profiles   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.content    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.interactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.follows    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.comments   ENABLE ROW LEVEL SECURITY;

-- Profiles: users can read all, edit only their own
CREATE POLICY "profiles_select" ON public.profiles FOR SELECT USING (TRUE);
CREATE POLICY "profiles_insert" ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "profiles_update" ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Content: anyone can read, only creator can write
CREATE POLICY "content_select" ON public.content FOR SELECT USING (TRUE);
CREATE POLICY "content_insert" ON public.content FOR INSERT WITH CHECK (auth.uid() = creator_id);
CREATE POLICY "content_update" ON public.content FOR UPDATE USING (auth.uid() = creator_id);
CREATE POLICY "content_delete" ON public.content FOR DELETE USING (auth.uid() = creator_id);

-- Interactions: users manage their own
CREATE POLICY "interactions_select" ON public.interactions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "interactions_insert" ON public.interactions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "interactions_delete" ON public.interactions FOR DELETE USING (auth.uid() = user_id);

-- Follows: auth users
CREATE POLICY "follows_select" ON public.follows FOR SELECT USING (TRUE);
CREATE POLICY "follows_insert" ON public.follows FOR INSERT WITH CHECK (auth.uid() = follower_id);
CREATE POLICY "follows_delete" ON public.follows FOR DELETE USING (auth.uid() = follower_id);

-- Comments: read all, write own
CREATE POLICY "comments_select" ON public.comments FOR SELECT USING (TRUE);
CREATE POLICY "comments_insert" ON public.comments FOR INSERT WITH CHECK (auth.uid() = user_id);

-- ============================================================
-- TRIGGER: auto-create profile on user signup
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, username)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'full_name',
    LOWER(REPLACE(COALESCE(NEW.raw_user_meta_data->>'full_name', SPLIT_PART(NEW.email, '@', 1)), ' ', '_'))
    || '_' || SUBSTR(NEW.id::TEXT, 1, 4)
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================================
-- TRIGGER: update like_count on interactions
-- ============================================================

CREATE OR REPLACE FUNCTION public.update_like_count()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' AND NEW.interaction_type = 'like' THEN
    UPDATE public.content SET like_count = like_count + 1 WHERE id = NEW.content_id;
  ELSIF TG_OP = 'DELETE' AND OLD.interaction_type = 'like' THEN
    UPDATE public.content SET like_count = GREATEST(like_count - 1, 0) WHERE id = OLD.content_id;
  END IF;
  RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_like_change ON public.interactions;
CREATE TRIGGER on_like_change
  AFTER INSERT OR DELETE ON public.interactions
  FOR EACH ROW EXECUTE FUNCTION public.update_like_count();

-- ============================================================
-- STORAGE: Create media bucket
-- ============================================================

INSERT INTO storage.buckets (id, name, public)
VALUES ('media', 'media', TRUE)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "media_public_read" ON storage.objects
  FOR SELECT USING (bucket_id = 'media');

CREATE POLICY "media_auth_upload" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'media' AND auth.role() = 'authenticated');

CREATE POLICY "media_owner_delete" ON storage.objects
  FOR DELETE USING (bucket_id = 'media' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
