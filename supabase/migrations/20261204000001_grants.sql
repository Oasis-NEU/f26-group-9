-- Table/function privileges for the API roles.
-- Newer Supabase projects no longer grant these automatically on new objects
-- in public, so every request failed with "permission denied". RLS (…04_rls.sql)
-- still decides which rows each role sees; these grants only let it ask.

-- Public, read-only data (guests and members)
grant select on
  public.locations, public.programs, public.program_locations, public.location_summaries,
  public.reviews, public.review_ratings, public.review_photos,
  public.location_category_scores, public.location_scores
to anon, authenticated;

-- Member-only data (RLS limits each to the user's own rows, or admins)
grant select on public.profiles, public.review_reports to authenticated;
grant select, insert, delete on public.user_locations to authenticated;
grant insert, update, delete on public.reviews, public.review_ratings to authenticated;
grant insert, delete on public.review_photos to authenticated;
grant usage on all sequences in schema public to authenticated;

-- Functions used by the app and inside RLS policies
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.search_locations(text) to anon, authenticated;

-- Backend (moderation + summaries) uses the service role key
grant all on all tables in schema public to service_role;
grant all on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;
