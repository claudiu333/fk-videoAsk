-- Candidate recordings are private; public bucket contains recruiter question videos only.
DROP POLICY IF EXISTS "Anyone can upload videos" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can view videos" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their own videos" ON storage.objects;
CREATE POLICY "Recruiters upload their question videos" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'videos' AND (storage.foldername(name))[1] = 'interviews' AND EXISTS (SELECT 1 FROM public.interviews i WHERE i.id::text = (storage.foldername(name))[2] AND i.recruiter_id = auth.uid()));
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types) VALUES ('candidate-videos','candidate-videos',false,52428800,ARRAY['video/webm','video/mp4']) ON CONFLICT (id) DO UPDATE SET public=false;
CREATE POLICY "Candidates upload private recordings" ON storage.objects FOR INSERT TO anon,authenticated WITH CHECK (bucket_id='candidate-videos' AND (storage.foldername(name))[1]='responses' AND EXISTS (SELECT 1 FROM public.interviews i WHERE i.id::text=(storage.foldername(name))[2]));
CREATE POLICY "Recruiter reads own candidate recordings" ON storage.objects FOR SELECT TO authenticated USING (bucket_id='candidate-videos' AND (storage.foldername(name))[1]='responses' AND EXISTS (SELECT 1 FROM public.interviews i WHERE i.id::text=(storage.foldername(name))[2] AND i.recruiter_id=auth.uid()));
