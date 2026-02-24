-- ============================================================
-- PlaceMe — Supabase Database Schema + Seed Data
-- Run this in your Supabase SQL Editor (SQL tab → New query)
-- ============================================================


-- ─────────────────────────────────────────────────────────────
-- 1. PROFILES (linked to auth.users via trigger)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.profiles (
  id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email       TEXT NOT NULL,
  full_name   TEXT NOT NULL,
  role        TEXT NOT NULL CHECK (role IN ('student', 'company')),
  avatar_url  TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Auto-create a profile row when a new user signs up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role, created_at, updated_at)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data ->> 'full_name', ''),
    COALESCE(NEW.raw_user_meta_data ->> 'role', 'student'),
    now(),
    now()
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ─────────────────────────────────────────────────────────────
-- 2. STUDENT PROFILES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.student_profiles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  full_name     TEXT NOT NULL,
  headline      TEXT,
  summary       TEXT,
  phone         TEXT,
  location      TEXT,
  avatar_url    TEXT,
  linkedin_url  TEXT,
  github_url    TEXT,
  portfolio_url TEXT,
  skills        JSONB DEFAULT '[]'::jsonb,
  certifications JSONB DEFAULT '[]'::jsonb,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);


-- ─────────────────────────────────────────────────────────────
-- 3. COMPANY PROFILES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.company_profiles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  company_name  TEXT NOT NULL,
  industry      TEXT,
  company_size  TEXT,
  description   TEXT,
  website       TEXT,
  logo_url      TEXT,
  location      TEXT,
  email         TEXT,
  phone         TEXT,
  linkedin_url  TEXT,
  culture       TEXT,
  benefits      JSONB DEFAULT '[]'::jsonb,
  gallery_urls  JSONB DEFAULT '[]'::jsonb,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);


-- ─────────────────────────────────────────────────────────────
-- 4. EDUCATIONS (child of student_profiles)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.educations (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id  UUID NOT NULL REFERENCES public.student_profiles(id) ON DELETE CASCADE,
  institution TEXT NOT NULL,
  degree      TEXT NOT NULL,
  field       TEXT NOT NULL,
  gpa         DOUBLE PRECISION,
  start_date  DATE NOT NULL,
  end_date    DATE,
  is_current  BOOLEAN NOT NULL DEFAULT false
);


-- ─────────────────────────────────────────────────────────────
-- 5. EXPERIENCES (child of student_profiles)
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.experiences (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id  UUID NOT NULL REFERENCES public.student_profiles(id) ON DELETE CASCADE,
  company     TEXT NOT NULL,
  title       TEXT NOT NULL,
  description TEXT,
  location    TEXT,
  start_date  DATE NOT NULL,
  end_date    DATE,
  is_current  BOOLEAN NOT NULL DEFAULT false
);


-- ─────────────────────────────────────────────────────────────
-- 6. JOB POSTINGS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.job_postings (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id       UUID NOT NULL REFERENCES public.company_profiles(id) ON DELETE CASCADE,
  company_name     TEXT NOT NULL,
  company_logo_url TEXT,
  title            TEXT NOT NULL,
  description      TEXT NOT NULL,
  location         TEXT,
  job_type         TEXT NOT NULL CHECK (job_type IN ('full-time','part-time','internship','contract')),
  experience_level TEXT NOT NULL CHECK (experience_level IN ('entry','mid','senior','lead')),
  salary_min       DOUBLE PRECISION,
  salary_max       DOUBLE PRECISION,
  salary_currency  TEXT NOT NULL DEFAULT 'INR',
  requirements     JSONB DEFAULT '[]'::jsonb,
  skills           JSONB DEFAULT '[]'::jsonb,
  benefits         JSONB DEFAULT '[]'::jsonb,
  is_active        BOOLEAN NOT NULL DEFAULT true,
  deadline         TIMESTAMPTZ,
  applicant_count  INTEGER NOT NULL DEFAULT 0,
  view_count       INTEGER NOT NULL DEFAULT 0,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- ─────────────────────────────────────────────────────────────
-- 7. APPLICATIONS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.applications (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  job_id           UUID NOT NULL REFERENCES public.job_postings(id) ON DELETE CASCADE,
  student_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  job_title        TEXT NOT NULL DEFAULT '',
  company_name     TEXT NOT NULL DEFAULT '',
  company_logo_url TEXT,
  student_name     TEXT NOT NULL DEFAULT '',
  resume_url       TEXT,
  cover_letter     TEXT,
  status           TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','reviewed','shortlisted','rejected','hired')),
  applied_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(job_id, student_id)
);


-- ─────────────────────────────────────────────────────────────
-- 8. MESSAGES
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.messages (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id   UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  receiver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content     TEXT NOT NULL,
  is_read     BOOLEAN NOT NULL DEFAULT false,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_messages_sender   ON public.messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_receiver ON public.messages(receiver_id);


-- ─────────────────────────────────────────────────────────────
-- 9. BOOKMARKS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.bookmarks (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  job_id     UUID NOT NULL REFERENCES public.job_postings(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(user_id, job_id)
);


-- ─────────────────────────────────────────────────────────────
-- 10. NOTIFICATIONS
-- ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.notifications (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title       TEXT NOT NULL,
  body        TEXT NOT NULL,
  type        TEXT NOT NULL DEFAULT 'general',
  is_read     BOOLEAN NOT NULL DEFAULT false,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- ─────────────────────────────────────────────────────────────
-- 11. INDEXES for performance
-- ─────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_job_postings_company ON public.job_postings(company_id);
CREATE INDEX IF NOT EXISTS idx_job_postings_active  ON public.job_postings(is_active);
CREATE INDEX IF NOT EXISTS idx_applications_job     ON public.applications(job_id);
CREATE INDEX IF NOT EXISTS idx_applications_student ON public.applications(student_id);
CREATE INDEX IF NOT EXISTS idx_bookmarks_user       ON public.bookmarks(user_id);


-- ─────────────────────────────────────────────────────────────
-- 12. ROW LEVEL SECURITY (RLS)
-- ─────────────────────────────────────────────────────────────
ALTER TABLE public.profiles          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_profiles  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.company_profiles  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.educations        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.experiences       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.job_postings      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.applications      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookmarks         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications     ENABLE ROW LEVEL SECURITY;

-- Profiles: users can read all, update own
CREATE POLICY "profiles_select_all"  ON public.profiles FOR SELECT USING (true);
CREATE POLICY "profiles_update_own"  ON public.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "profiles_insert_own"  ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- Student profiles: read all, owner can update
CREATE POLICY "student_profiles_select" ON public.student_profiles FOR SELECT USING (true);
CREATE POLICY "student_profiles_insert" ON public.student_profiles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "student_profiles_update" ON public.student_profiles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "student_profiles_delete" ON public.student_profiles FOR DELETE USING (auth.uid() = user_id);

-- Company profiles: read all, owner can update
CREATE POLICY "company_profiles_select" ON public.company_profiles FOR SELECT USING (true);
CREATE POLICY "company_profiles_insert" ON public.company_profiles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "company_profiles_update" ON public.company_profiles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "company_profiles_delete" ON public.company_profiles FOR DELETE USING (auth.uid() = user_id);

-- Educations & Experiences: owner via student_profile
CREATE POLICY "educations_select" ON public.educations FOR SELECT USING (true);
CREATE POLICY "educations_modify" ON public.educations FOR ALL USING (
  EXISTS (SELECT 1 FROM public.student_profiles sp WHERE sp.id = profile_id AND sp.user_id = auth.uid())
);

CREATE POLICY "experiences_select" ON public.experiences FOR SELECT USING (true);
CREATE POLICY "experiences_modify" ON public.experiences FOR ALL USING (
  EXISTS (SELECT 1 FROM public.student_profiles sp WHERE sp.id = profile_id AND sp.user_id = auth.uid())
);

-- Job postings: anyone can read, company owner can create/update/delete
CREATE POLICY "job_postings_select" ON public.job_postings FOR SELECT USING (true);
CREATE POLICY "job_postings_insert" ON public.job_postings FOR INSERT WITH CHECK (
  EXISTS (SELECT 1 FROM public.company_profiles cp WHERE cp.id = company_id AND cp.user_id = auth.uid())
);
CREATE POLICY "job_postings_update" ON public.job_postings FOR UPDATE USING (
  EXISTS (SELECT 1 FROM public.company_profiles cp WHERE cp.id = company_id AND cp.user_id = auth.uid())
);
CREATE POLICY "job_postings_delete" ON public.job_postings FOR DELETE USING (
  EXISTS (SELECT 1 FROM public.company_profiles cp WHERE cp.id = company_id AND cp.user_id = auth.uid())
);

-- Applications: student can create own, company can view for their jobs
CREATE POLICY "applications_select" ON public.applications FOR SELECT USING (true);
CREATE POLICY "applications_insert" ON public.applications FOR INSERT WITH CHECK (auth.uid() = student_id);
CREATE POLICY "applications_update" ON public.applications FOR UPDATE USING (true);

-- Messages: sender or receiver can read
CREATE POLICY "messages_select" ON public.messages FOR SELECT USING (
  auth.uid() = sender_id OR auth.uid() = receiver_id
);
CREATE POLICY "messages_insert" ON public.messages FOR INSERT WITH CHECK (auth.uid() = sender_id);
CREATE POLICY "messages_update" ON public.messages FOR UPDATE USING (auth.uid() = receiver_id);

-- Bookmarks: own only
CREATE POLICY "bookmarks_select" ON public.bookmarks FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "bookmarks_insert" ON public.bookmarks FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "bookmarks_delete" ON public.bookmarks FOR DELETE USING (auth.uid() = user_id);

-- Notifications: own only
CREATE POLICY "notifications_select" ON public.notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "notifications_update" ON public.notifications FOR UPDATE USING (auth.uid() = user_id);


-- ─────────────────────────────────────────────────────────────
-- 13. STORAGE BUCKET for documents/resumes
-- ─────────────────────────────────────────────────────────────
INSERT INTO storage.buckets (id, name, public) VALUES ('documents', 'documents', true)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "documents_upload" ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'documents' AND auth.role() = 'authenticated');
CREATE POLICY "documents_read"   ON storage.objects FOR SELECT
  USING (bucket_id = 'documents');


-- ─────────────────────────────────────────────────────────────
-- 14. REALTIME — enable for messages table
-- ─────────────────────────────────────────────────────────────
ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;


-- ============================================================
-- ██████  SEED DATA  ██████
-- ============================================================
-- We insert fake rows into auth.users first (satisfying the FK),
-- which auto-creates profiles via the trigger, then we insert
-- company_profiles and job_postings.
-- ============================================================

DO $$
DECLARE
  company1_id UUID := 'a1111111-1111-1111-1111-111111111111';
  company2_id UUID := 'a2222222-2222-2222-2222-222222222222';
  company3_id UUID := 'a3333333-3333-3333-3333-333333333333';
  company4_id UUID := 'a4444444-4444-4444-4444-444444444444';
  company5_id UUID := 'a5555555-5555-5555-5555-555555555555';
  company6_id UUID := 'a6666666-6666-6666-6666-666666666666';
  cp1_id UUID; cp2_id UUID; cp3_id UUID; cp4_id UUID; cp5_id UUID; cp6_id UUID;
BEGIN

-- ─── Step 1: Create fake auth.users entries ───
-- The on_auth_user_created trigger will auto-create profiles rows
INSERT INTO auth.users (
  id, instance_id, aud, role, email,
  encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data,
  created_at, updated_at, confirmation_token
) VALUES
(company1_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'hr@techcorp.in', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"TechCorp India","role":"company"}'::jsonb,
 now(), now(), ''),
(company2_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'careers@zerodha.com', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"Zerodha","role":"company"}'::jsonb,
 now(), now(), ''),
(company3_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'jobs@freshworks.com', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"Freshworks","role":"company"}'::jsonb,
 now(), now(), ''),
(company4_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'hr@razorpay.com', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"Razorpay","role":"company"}'::jsonb,
 now(), now(), ''),
(company5_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'recruit@swiggy.com', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"Swiggy","role":"company"}'::jsonb,
 now(), now(), ''),
(company6_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
 'people@cred.club', crypt('SeedPassword123!', gen_salt('bf')), now(),
 '{"provider":"email","providers":["email"]}'::jsonb,
 '{"full_name":"CRED","role":"company"}'::jsonb,
 now(), now(), '')
ON CONFLICT (id) DO NOTHING;

-- ─── Step 2: Create company_profiles ───
-- (profiles were auto-created by trigger in Step 1)
INSERT INTO public.company_profiles (id, user_id, company_name, industry, company_size, description, website, location, email, phone, culture, benefits) VALUES
(
  gen_random_uuid(), company1_id,
  'TechCorp India', 'Information Technology', '500-1000',
  'TechCorp is a leading Indian IT services company specializing in cloud solutions, enterprise software, and AI-driven analytics. We partner with Fortune 500 clients to deliver digital transformation at scale.',
  'https://techcorp.in', 'Bangalore, Karnataka',
  'hr@techcorp.in', '+91 80 4567 8900',
  'We foster innovation through hackathons, open-source Fridays, and a flat hierarchy. Every engineer has a voice.',
  '["Health Insurance","Stock Options","Remote Work","Learning Budget ₹50K/yr","Free Meals","Gym Membership"]'::jsonb
),
(
  gen_random_uuid(), company2_id,
  'Zerodha', 'Fintech', '1000-5000',
  'India''s largest stock broker by volume. Zerodha pioneered discount broking and built the Kite trading platform used by 10M+ investors. We are bootstrapped, profitable, and engineer-driven.',
  'https://zerodha.com', 'Bangalore, Karnataka',
  'careers@zerodha.com', '+91 80 4040 2020',
  'Small focused teams, no meetings culture, deep work blocks. We believe in craftsmanship over speed.',
  '["Competitive Salary","ESOP","Unlimited Sick Leave","Work From Anywhere","Annual Retreat","Book Allowance"]'::jsonb
),
(
  gen_random_uuid(), company3_id,
  'Freshworks', 'SaaS', '5000+',
  'Freshworks builds beautifully simple SaaS products that transform how businesses engage with customers and employees. NASDAQ listed (FRSH), serving 60K+ companies worldwide including Honda, Bridgestone, and Pearson.',
  'https://freshworks.com', 'Chennai, Tamil Nadu',
  'jobs@freshworks.com', '+91 44 6607 8900',
  'Customer obsession, ownership mindset, and continuous learning. We celebrate wins with Friday demos and ship fast.',
  '["Health + Dental Insurance","RSU","Hybrid Work","Parental Leave 6 months","Tuition Reimbursement","Home Office Setup ₹40K"]'::jsonb
),
(
  gen_random_uuid(), company4_id,
  'Razorpay', 'Fintech', '1000-5000',
  'Razorpay is India''s leading full-stack payments gateway handling $60B+ in annual TPV. From payments to banking to lending, Razorpay powers the financial backbone of 8M+ businesses.',
  'https://razorpay.com', 'Bangalore, Karnataka',
  'hr@razorpay.com', '+91 80 4681 2345',
  'Move fast without breaking things. Blameless postmortems, 20% time for side projects, and design sprints every quarter.',
  '["Insurance Family Cover","ESOP","Flexible Hours","Mental Health Support","Hackathon Awards","Relocation Bonus"]'::jsonb
),
(
  gen_random_uuid(), company5_id,
  'Swiggy', 'Food Tech / Delivery', '5000+',
  'Swiggy is India''s leading on-demand delivery platform — food, groceries, and more in 500+ cities. From hyperlocal logistics to Instamart quick commerce, we''re redefining convenience for 50M+ users.',
  'https://swiggy.com', 'Bangalore, Karnataka',
  'recruit@swiggy.com', '+91 80 6817 3400',
  'Hustle culture balanced with wellness days. Cross-functional pods, demo days, and a strong data-driven decision culture.',
  '["Health Insurance","ESOP","Swiggy Credits ₹5K/month","Hybrid Work","Paid Sabbatical","Learning Budget"]'::jsonb
),
(
  gen_random_uuid(), company6_id,
  'CRED', 'Fintech', '500-1000',
  'CRED is a members-only credit card management platform trusted by 30M+ premium users. We reward responsible financial behavior and build products at the intersection of design and finance.',
  'https://cred.club', 'Bangalore, Karnataka',
  'people@cred.club', '+91 80 4720 1000',
  'Design excellence, craft-driven engineering, and no nonsense meetings. We hire senior-heavy teams that own end-to-end.',
  '["Premium Insurance","ESOP","Remote Flexible","Annual Offsite Abroad","MacBook Pro","Unlimited PTO"]'::jsonb
)
ON CONFLICT DO NOTHING;


-- ─── Step 3: Create job_postings ───
-- We need the company_profile IDs for the FK, so we grab them
SELECT id INTO cp1_id FROM public.company_profiles WHERE user_id = company1_id LIMIT 1;
SELECT id INTO cp2_id FROM public.company_profiles WHERE user_id = company2_id LIMIT 1;
SELECT id INTO cp3_id FROM public.company_profiles WHERE user_id = company3_id LIMIT 1;
SELECT id INTO cp4_id FROM public.company_profiles WHERE user_id = company4_id LIMIT 1;
SELECT id INTO cp5_id FROM public.company_profiles WHERE user_id = company5_id LIMIT 1;
SELECT id INTO cp6_id FROM public.company_profiles WHERE user_id = company6_id LIMIT 1;


INSERT INTO public.job_postings (company_id, company_name, title, description, location, job_type, experience_level, salary_min, salary_max, salary_currency, requirements, skills, benefits, is_active, deadline, applicant_count, view_count) VALUES

-- TechCorp jobs
(cp1_id, 'TechCorp India', 'Flutter Developer',
 'Build and maintain our cross-platform mobile apps using Flutter/Dart. Collaborate with product and design teams to ship pixel-perfect UIs with smooth animations. You''ll work on both consumer and enterprise apps.',
 'Bangalore', 'full-time', 'mid',
 800000, 1500000, 'INR',
 '["2+ years of Flutter experience","Published app on Play Store or App Store","Understanding of state management (Provider/Riverpod/Bloc)","REST API integration experience"]'::jsonb,
 '["Flutter","Dart","Firebase","REST APIs","Git","CI/CD"]'::jsonb,
 '["Health Insurance","Remote Work","Learning Budget"]'::jsonb,
 true, now() + interval '30 days', 12, 156),

(cp1_id, 'TechCorp India', 'Backend Engineer (Node.js)',
 'Design and implement scalable microservices powering our SaaS platform. Own the full lifecycle from architecture to deployment on AWS. Handle 10K+ requests/second with sub-100ms latency.',
 'Bangalore', 'full-time', 'senior',
 1500000, 2800000, 'INR',
 '["5+ years backend development","Strong Node.js and TypeScript","Experience with PostgreSQL and Redis","Microservices architecture","AWS/GCP cloud infrastructure"]'::jsonb,
 '["Node.js","TypeScript","PostgreSQL","Redis","AWS","Docker","Kubernetes"]'::jsonb,
 '["Stock Options","Flexible Hours","Free Meals"]'::jsonb,
 true, now() + interval '21 days', 8, 98),

-- Zerodha jobs
(cp2_id, 'Zerodha', 'Systems Engineer (Go)',
 'Join our core trading systems team to build ultra-low-latency matching engines and market data processors. Work on systems processing millions of orders daily with 99.99% uptime.',
 'Bangalore', 'full-time', 'senior',
 2000000, 4000000, 'INR',
 '["Strong systems programming in Go or C++","Understanding of financial markets","Experience with low-latency processing","Linux systems expertise"]'::jsonb,
 '["Go","C++","Linux","Kafka","gRPC","Low-latency Systems"]'::jsonb,
 '["ESOP","Work From Anywhere","No Meetings Culture"]'::jsonb,
 true, now() + interval '45 days', 5, 210),

(cp2_id, 'Zerodha', 'Product Designer',
 'Design intuitive trading experiences for Kite, Console, and Varsity. Simplify complex financial workflows into delightful interfaces used by millions of retail investors.',
 'Bangalore', 'full-time', 'mid',
 1200000, 2200000, 'INR',
 '["3+ years product design experience","Strong Figma portfolio","Understanding of design systems","User research experience"]'::jsonb,
 '["Figma","Design Systems","User Research","Prototyping","Typography"]'::jsonb,
 '["Annual Retreat","Book Allowance","Unlimited Sick Leave"]'::jsonb,
 true, now() + interval '30 days', 15, 180),

-- Freshworks jobs
(cp3_id, 'Freshworks', 'Full Stack Developer (React + Rails)',
 'Build features for Freshdesk, our flagship customer support platform. Own full-stack features from database to UI, serving enterprise customers with millions of support tickets.',
 'Chennai', 'full-time', 'mid',
 1000000, 2000000, 'INR',
 '["3+ years full-stack experience","React.js proficiency","Ruby on Rails backend","PostgreSQL / MySQL","Agile/Scrum experience"]'::jsonb,
 '["React","Ruby on Rails","PostgreSQL","Redis","JavaScript","HTML/CSS"]'::jsonb,
 '["RSU","Hybrid Work","Parental Leave 6 months"]'::jsonb,
 true, now() + interval '20 days', 22, 340),

(cp3_id, 'Freshworks', 'Data Science Intern',
 'Join our AI/ML team to build intelligent features like auto-categorization, sentiment analysis, and predictive customer health scoring. Work with real production data at scale.',
 'Chennai', 'internship', 'entry',
 25000, 40000, 'INR',
 '["Currently pursuing B.Tech/M.Tech or MS in CS/Data Science","Python proficiency","Basic ML knowledge (sklearn, pandas)","Strong analytical thinking"]'::jsonb,
 '["Python","Pandas","scikit-learn","SQL","Jupyter","Statistics"]'::jsonb,
 '["Pre-placement offer","Mentorship","Free Lunch"]'::jsonb,
 true, now() + interval '15 days', 45, 520),

-- Razorpay jobs
(cp4_id, 'Razorpay', 'Android Developer (Kotlin)',
 'Build and enhance the Razorpay checkout SDK used by 8M+ merchants. Optimize for every Android version, ensure PCI DSS compliance, and deliver smooth payment experiences.',
 'Bangalore', 'full-time', 'mid',
 1200000, 2400000, 'INR',
 '["3+ years Android development","Kotlin expertise","SDK development experience","Understanding of payment security","Performance optimization"]'::jsonb,
 '["Kotlin","Android SDK","Jetpack Compose","Coroutines","CI/CD","Security"]'::jsonb,
 '["ESOP","Mental Health Support","Flexible Hours"]'::jsonb,
 true, now() + interval '25 days', 18, 275),

(cp4_id, 'Razorpay', 'DevOps / SRE',
 'Ensure 99.999% uptime for India''s payment infrastructure. Build deployment pipelines, monitoring systems, and incident response automation. On-call rotation with blameless postmortems.',
 'Bangalore', 'full-time', 'senior',
 1800000, 3500000, 'INR',
 '["5+ years DevOps/SRE experience","Kubernetes & Terraform","Observability (Prometheus, Grafana, ELK)","Incident management","Scripting in Python or Go"]'::jsonb,
 '["Kubernetes","Terraform","AWS","Docker","Prometheus","Grafana","Python"]'::jsonb,
 '["Relocation Bonus","Hackathon Awards","Insurance Family Cover"]'::jsonb,
 true, now() + interval '30 days', 7, 145),

-- Swiggy jobs
(cp5_id, 'Swiggy', 'ML Engineer — Recommendations',
 'Build the recommendation engine behind what 50M users see on their home feed. Work on real-time personalization, search ranking, and collaborative filtering at massive scale.',
 'Bangalore', 'full-time', 'senior',
 2200000, 4200000, 'INR',
 '["4+ years ML experience","Deep learning (PyTorch/TensorFlow)","Recommendation systems experience","Big data processing (Spark)","A/B testing and experimentation"]'::jsonb,
 '["Python","PyTorch","Spark","Kafka","Feature Engineering","MLOps"]'::jsonb,
 '["Swiggy Credits ₹5K/month","Paid Sabbatical","ESOP"]'::jsonb,
 true, now() + interval '20 days', 10, 190),

(cp5_id, 'Swiggy', 'Frontend Engineer (React)',
 'Build the Swiggy web experience and internal tools used by thousands of restaurant partners. Ship fast, measure impact, and iterate based on A/B test results.',
 'Bangalore', 'full-time', 'entry',
 600000, 1200000, 'INR',
 '["1+ years React experience","JavaScript/TypeScript proficiency","CSS expertise","Performance optimization awareness"]'::jsonb,
 '["React","TypeScript","Next.js","CSS","Jest","Webpack"]'::jsonb,
 '["Learning Budget","Hybrid Work","Health Insurance"]'::jsonb,
 true, now() + interval '18 days', 30, 410),

-- CRED jobs
(cp6_id, 'CRED', 'iOS Engineer (Swift)',
 'Craft the premium CRED iOS experience obsessing over every animation frame, every micro-interaction. Build features used by India''s most creditworthy 30M users.',
 'Bangalore', 'full-time', 'senior',
 2500000, 4500000, 'INR',
 '["5+ years iOS development","Swift expertise","UIKit + SwiftUI","Core Animation mastery","App Store launch experience"]'::jsonb,
 '["Swift","SwiftUI","UIKit","Core Animation","Combine","XCTest"]'::jsonb,
 '["MacBook Pro","Unlimited PTO","Annual Offsite Abroad"]'::jsonb,
 true, now() + interval '35 days', 6, 320),

(cp6_id, 'CRED', 'Backend Engineer (Java/Spring)',
 'Build the financial products backbone — credit score tracking, bill payments, and reward systems. Work on distributed systems handling sensitive financial data at scale.',
 'Bangalore', 'full-time', 'mid',
 1500000, 3000000, 'INR',
 '["3+ years Java/Spring Boot","Microservices architecture","PostgreSQL + NoSQL","Event-driven systems (Kafka)","API design best practices"]'::jsonb,
 '["Java","Spring Boot","PostgreSQL","Kafka","Redis","Docker","gRPC"]'::jsonb,
 '["Premium Insurance","ESOP","Remote Flexible"]'::jsonb,
 true, now() + interval '28 days', 14, 250),

(cp6_id, 'CRED', 'Product Design Intern',
 'Join CRED''s design team known for award-winning aesthetics. Work on real features, learn from senior designers, and contribute to the most visually polished fintech app in India.',
 'Bangalore', 'internship', 'entry',
 30000, 50000, 'INR',
 '["Currently pursuing design degree","Figma proficiency","Strong visual design sense","Portfolio with 3+ projects"]'::jsonb,
 '["Figma","Visual Design","Interaction Design","Prototyping","Design Thinking"]'::jsonb,
 '["MacBook Pro","Mentorship","Pre-placement Offer","Swag Kit"]'::jsonb,
 true, now() + interval '14 days', 50, 680);

END $$;


-- ============================================================
-- Done! You now have:
--   •  10 tables with proper indexes and RLS policies
--   •  6 companies (TechCorp, Zerodha, Freshworks, Razorpay, Swiggy, CRED)
--   •  13 diverse job postings across the companies
--   •  Storage bucket for resume uploads
--   •  Realtime enabled for messages
-- ============================================================
