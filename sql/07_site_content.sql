-- Additive migration: run once in Supabase SQL Editor before deploying.
-- Re-running is safe; existing editor changes are never overwritten by the seed.
begin;
create table if not exists public.site_content (
  key text primary key check (char_length(key) between 1 and 160),
  "group" text not null,
  label text not null,
  value text not null check (char_length(value) <= 10000),
  display_order integer not null default 0,
  updated_at timestamptz not null default now()
);
alter table public.site_content enable row level security;
revoke all on table public.site_content from public, anon, authenticated;
grant select, insert, update, delete on table public.site_content to service_role;

insert into public.site_content (key, "group", label, value, display_order) values
  ('shared.new_school_choice', 'shared', 'New School Choice', 'New School Choice', 1),
  ('home.title', 'home', 'Website title', 'New School Choice', 2),
  ('home.tagline', 'home', 'Homepage tagline', 'The Age of AI Requires a New School Choice: One That''s Faster, Cheaper, and Better.', 3),
  ('chapters.parent_chapters', 'chapters', 'Parent Chapters', 'Parent Chapters', 4),
  ('chapters.parent_chapter_launch_support', 'chapters', 'Parent chapter launch support', 'Parent chapter launch support', 5),
  ('chapters.start_your_chapter', 'chapters', 'Start your chapter', 'Start your chapter', 6),
  ('chapters.thanks_your_chapter_request_has_been_sent', 'chapters', 'Thanks — your chapter request has been sent.', 'Thanks — your chapter request has been sent.', 7),
  ('chapters.full_name', 'chapters', 'Full name', 'Full name', 8),
  ('chapters.email_address', 'chapters', 'Email address', 'Email address', 9),
  ('chapters.city_and_state', 'chapters', 'City and state', 'City and state', 10),
  ('chapters.school_or_school_district', 'chapters', 'School or school district', 'School or school district', 11),
  ('chapters.mailing_address', 'chapters', 'Mailing address', 'Mailing address', 12),
  ('chapters.we_ll_use_this_to_send_your_chapter_materials_and_new_school_choi', 'chapters', 'We’ll use this to send your chapter materials and New School…', 'We’ll use this to send your chapter materials and New School Choice materials.', 13),
  ('chapters.parent_resources', 'chapters', 'Parent resources', 'Parent resources', 14),
  ('chapters.parent_chapter_toolkit', 'chapters', 'Parent Chapter Toolkit', 'Parent Chapter Toolkit', 15),
  ('chapters.coming_soon', 'chapters', 'Coming Soon', 'Coming Soon', 16),
  ('chapters.parent_ai_checklist', 'chapters', 'Parent AI Checklist', 'Parent AI Checklist', 17),
  ('commentary.commentary_on_education_policy_at_the_federal_and_state_level', 'commentary', 'Commentary on education policy at the federal and state level.', 'Commentary on education policy at the federal and state level.', 18),
  ('commentary.commentary_sections', 'commentary', 'Commentary sections', 'Commentary sections', 19),
  ('commentary.all_commentary', 'commentary', 'All Commentary', 'All Commentary', 20),
  ('commentary.federal', 'commentary', 'Federal', 'Federal', 21),
  ('commentary.state', 'commentary', 'State', 'State', 22),
  ('commentary.by', 'commentary', 'By', 'By', 23),
  ('commentary.read_article', 'commentary', 'Read article', 'Read article', 24),
  ('commentary.see_all_commentary', 'commentary', 'See all commentary', 'See all commentary', 25),
  ('workforce.workforce', 'workforce', 'Workforce', 'Workforce', 26),
  ('workforce.education_and_technology_should_create_more_pathways_to_economic', 'workforce', 'Education and technology should create more pathways to econ…', 'Education and technology should create more pathways to economic opportunity and upward mobility.', 27),
  ('staff.staff', 'staff', 'Staff', 'Staff', 28),
  ('staff.julia_ruehl', 'staff', 'Julia Ruehl — name', 'Julia Ruehl', 29),
  ('staff.founder', 'staff', 'Founder', 'Founder', 30),
  ('staff.julia_ruehl_bio', 'staff', 'Julia Ruehl — biography', 'Julia Ruehl is the founder of New School Choice. She proudly served in the Trump administration at the U.S. Department of Education and is currently pursuing her Master’s of Science in Education at the University of Pennsylvania Graduate School of Education. Julia has also been a policy analyst at the America First Policy Institute and held fellowships at the Foundation for American Innovation and Alliance for a Better Future.', 31),
  ('staff.meri_khnkoyan', 'staff', 'Meri Khnkoyan — name', 'Meri Khnkoyan', 32),
  ('staff.research_assistant', 'staff', 'Research Assistant', 'Research Assistant', 33),
  ('staff.meri_khnkoyan_bio', 'staff', 'Meri Khnkoyan — biography', 'Meri Khnkoyan serves as a Research Assistant at New School Choice. She is a certified educational consultant who has advised hundreds of students on educational opportunities. As a mother, Meri has also personally navigated challenges within the Los Angeles public school system and brings a parent''s perspective to her work in education research.', 34),
  ('staff.colyn_ritter', 'staff', 'Colyn Ritter — name', 'Colyn Ritter', 35),
  ('staff.contributing_writer', 'staff', 'Contributing Writer', 'Contributing Writer', 36),
  ('staff.colyn_ritter_bio', 'staff', 'Colyn Ritter — biography', 'Colyn Ritter serves as a Contributing Writer at New School Choice. He brings experience in education policy and research through his work at EdChoice, where he focuses on education freedom and public opinion data. His work contributes to a broader understanding of policies that expand opportunities for students and families.', 37),
  ('staff.sharon_sedlar', 'staff', 'Sharon Sedlar — name', 'Sharon Sedlar', 38),
  ('staff.advisor', 'staff', 'Advisor', 'Advisor', 39),
  ('staff.sharon_sedlar_bio', 'staff', 'Sharon Sedlar — biography', 'Sharon Sedlar serves as an advisor to New School Choice. She is the founder of Pennsylvania Families for Education Choice, a nonprofit dedicated to advancing education freedom and parental rights. Sharon has testified before Congress and Pennsylvania lawmakers and has been featured by national organizations including the America First Policy Institute and American Federation for Children.', 40),
  ('press.press', 'press', 'Press', 'Press', 41),
  ('contact.contact', 'contact', 'Contact', 'Contact', 42),
  ('contact.use_the_form_for_partnership_media_school_or_general_inquiries', 'contact', 'Use the form for partnership, media, school, or general inquiries.', 'Use the form for partnership, media, school, or general inquiries.', 43),
  ('contact.thanks_for_reaching_out', 'contact', 'Thanks for reaching out.', 'Thanks for reaching out.', 44),
  ('contact.name', 'contact', 'Name', 'Name', 45),
  ('contact.email', 'contact', 'Email', 'Email', 46),
  ('contact.inquiry_type', 'contact', 'Inquiry type', 'Inquiry type', 47),
  ('contact.general', 'contact', 'General', 'General', 48),
  ('contact.partnership', 'contact', 'Partnership', 'Partnership', 49),
  ('contact.media', 'contact', 'Media', 'Media', 50),
  ('contact.school', 'contact', 'School', 'School', 51),
  ('contact.message', 'contact', 'Message', 'Message', 52),
  ('footer.footer_navigation', 'footer', 'Footer navigation', 'Footer navigation', 53),
  ('footer.commentary', 'footer', 'Commentary', 'Commentary', 54),
  ('footer.ai_in_education', 'footer', 'AI in Education', 'AI in Education', 55),
  ('footer.school_choice', 'footer', 'School Choice', 'School Choice', 56),
  ('footer.workforce', 'footer', 'Workforce', 'Workforce', 57),
  ('footer.staff', 'footer', 'Staff', 'Staff', 58),
  ('footer.press', 'footer', 'Press', 'Press', 59),
  ('footer.contact', 'footer', 'Contact', 'Contact', 60),
  ('footer.new_school_choice', 'footer', 'New School Choice', 'New School Choice', 61),
  ('footer.newschoolchoice_org', 'footer', 'newschoolchoice.org', 'newschoolchoice.org', 62),
  ('navigation.all_commentary', 'navigation', 'All Commentary', 'All Commentary', 63),
  ('navigation.primary_navigation', 'navigation', 'Primary navigation', 'Primary navigation', 64),
  ('navigation.staff', 'navigation', 'Staff', 'Staff', 65),
  ('navigation.press', 'navigation', 'Press', 'Press', 66),
  ('navigation.contact', 'navigation', 'Contact', 'Contact', 67),
  ('navigation.ask_new_school_choice', 'navigation', 'Ask New School Choice', 'Ask New School Choice', 68),
  ('navigation.toggle_navigation', 'navigation', 'Toggle navigation', 'Toggle navigation', 69),
  ('chapters.learn', 'chapters', 'Learn', 'Learn', 70),
  ('chapters.new_school_choice_provides_chapter_leaders_with_plain_language_br', 'chapters', 'New School Choice provides chapter leaders with plai…', 'New School Choice provides chapter leaders with plain-language briefings, discussion guides, webinars, and state/local updates explaining generative AI policies, classroom tools, student-data issues, and parental rights.', 71),
  ('chapters.connect', 'chapters', 'Connect', 'Connect', 72),
  ('chapters.parents_meet_periodically_to_compare_experiences_ask_questions_he', 'chapters', 'Parents meet periodically to compare experiences, as…', 'Parents meet periodically to compare experiences, ask questions, hear from educators or technology experts, and help one another navigate what their schools are doing.', 73),
  ('chapters.engage', 'chapters', 'Engage', 'Engage', 74),
  ('chapters.chapters_give_parents_practical_ways_to_participate_locally_quest', 'chapters', 'Chapters give parents practical ways to participate …', 'Chapters give parents practical ways to participate locally: questions to ask schools, guides for attending school-board meetings, policy explainers, and resources for communicating with administrators and other parents.', 75),
  ('chapters.unable_to_send_your_chapter_request_right_now', 'chapters', 'Unable to send your chapter request right now.', 'Unable to send your chapter request right now.', 76),
  ('chapters.sending', 'chapters', 'Sending…', 'Sending…', 77),
  ('chapters.submit_chapter_request', 'chapters', 'Submit chapter request', 'Submit chapter request', 78),
  ('contact.unable_to_send_your_inquiry_right_now', 'contact', 'Unable to send your inquiry right now.', 'Unable to send your inquiry right now.', 79),
  ('contact.sending', 'contact', 'Sending…', 'Sending…', 80),
  ('contact.send_inquiry', 'contact', 'Send inquiry', 'Send inquiry', 81),
  ('commentary.conservatives-ai-schools_title', 'commentary', 'conservatives ai schools — title', 'Conservatives Must Get it Right on A.I. in Schools', 82),
  ('commentary.conservatives-ai-schools_source', 'commentary', 'conservatives ai schools — source', 'RealClearEducation', 83),
  ('commentary.conservatives-ai-schools_date', 'commentary', 'conservatives ai schools — date', 'September 20, 2026', 84),
  ('commentary.conservatives-ai-schools_author', 'commentary', 'conservatives ai schools — author', 'Julia Ruehl', 85),
  ('commentary.education-freedom-tax-credit_title', 'commentary', 'education freedom tax credit — title', 'The Education Freedom Tax Credit Moves Forward; The Next Decision Belongs to the States', 86),
  ('commentary.education-freedom-tax-credit_source', 'commentary', 'education freedom tax credit — source', 'RealClearEducation', 87),
  ('commentary.education-freedom-tax-credit_date', 'commentary', 'education freedom tax credit — date', '', 88),
  ('commentary.education-freedom-tax-credit_author', 'commentary', 'education freedom tax credit — author', '', 89),
  ('commentary.federal_heading', 'commentary', 'Federal Commentary', 'Federal Commentary', 90),
  ('commentary.state_heading', 'commentary', 'State Commentary', 'State Commentary', 91),
  ('commentary.all_heading', 'commentary', 'Commentary', 'Commentary', 92),
  ('commentary.no_state_commentary_is_available_yet', 'commentary', 'No State commentary is available yet.', 'No State commentary is available yet.', 93),
  ('commentary.no_commentary_is_available_yet', 'commentary', 'No commentary is available yet.', 'No commentary is available yet.', 94),
  ('seo.commentary_title', 'seo', 'Commentary — browser title', 'Commentary', 95),
  ('seo.commentary_description', 'seo', 'Commentary — description', 'Commentary on federal and state education policy.', 96),
  ('seo.federal_title', 'seo', 'Federal Commentary — browser title', 'Federal Commentary', 97),
  ('seo.federal_description', 'seo', 'Federal Commentary — description', 'Federal education policy commentary from New School Choice.', 98),
  ('seo.state_title', 'seo', 'State Commentary — browser title', 'State Commentary', 99),
  ('seo.state_description', 'seo', 'State Commentary — description', 'State education policy commentary from New School Choice.', 100),
  ('seo.ai-education_title', 'seo', 'AI in Education — browser title', 'AI in Education', 101),
  ('seo.ai-education_description', 'seo', 'AI in Education — description', 'Explore the New Choice Map and AI and education policy records by state.', 102),
  ('seo.school-choice_title', 'seo', 'School Choice — browser title', 'School Choice', 103),
  ('seo.school-choice_description', 'seo', 'School Choice — description', 'Explore Universal School Choice policy records by state.', 104),
  ('seo.workforce_title', 'seo', 'Workforce — browser title', 'Workforce', 105),
  ('seo.workforce_description', 'seo', 'Workforce — description', 'Workforce policy area at New School Choice.', 106),
  ('seo.staff_title', 'seo', 'Staff — browser title', 'Staff', 107),
  ('seo.staff_description', 'seo', 'Staff — description', 'Meet the people behind New School Choice.', 108),
  ('seo.press_title', 'seo', 'Press — browser title', 'Press', 109),
  ('seo.press_description', 'seo', 'Press — description', 'Press | New School Choice.', 110),
  ('seo.contact_title', 'seo', 'Contact — browser title', 'Contact', 111),
  ('seo.contact_description', 'seo', 'Contact — description', 'Contact New School Choice about general, partnership, media, or school inquiries.', 112),
  ('seo.chapters_title', 'seo', 'Parent Chapters — browser title', 'Parent Chapters', 113),
  ('seo.chapters_description', 'seo', 'Parent Chapters — description', 'Legacy Parent Chapters resources.', 114),
  ('navigation.commentary', 'navigation', 'Commentary', 'Commentary', 115),
  ('navigation.policy_areas', 'navigation', 'Policy Areas', 'Policy Areas', 116),
  ('navigation.federal', 'navigation', 'Federal', 'Federal', 117),
  ('navigation.state', 'navigation', 'State', 'State', 118),
  ('navigation.ai_in_education', 'navigation', 'AI in Education', 'AI in Education', 119),
  ('navigation.school_choice', 'navigation', 'School Choice', 'School Choice', 120),
  ('navigation.workforce', 'navigation', 'Workforce', 'Workforce', 121),
  ('school-choice.policy_areas_school_choice', 'school-choice', 'Policy Areas / School Choice', 'Policy Areas / School Choice', 122),
  ('school-choice.school_choice', 'school-choice', 'School Choice', 'School Choice', 123),
  ('school-choice.school_choice_should_reach_more_families_through_greater_awarenes', 'school-choice', 'School choice should reach more families through greater awa…', 'School choice should reach more families through greater awareness of their options and full use of available state programs.', 124),
  ('ai-education.policy_areas_ai_in_education', 'ai-education', 'Policy Areas / AI in Education', 'Policy Areas / AI in Education', 125),
  ('ai-education.new_choice_map', 'ai-education', 'New Choice Map', 'New Choice Map', 126),
  ('ai-education.ai_belongs_in_classrooms_only_when_credible_evidence_shows_it_imp', 'ai-education', 'AI belongs in classrooms only when credible evidence shows i…', 'AI belongs in classrooms only when credible evidence shows it improves student learning.', 127),
  ('policy.policy_records', 'policy', 'Policy records', 'Policy records', 128),
  ('policy.clear_filters', 'policy', 'Clear filters', 'Clear filters', 129),
  ('policy.loading_policy_records', 'policy', 'Loading policy records', 'Loading policy records', 130),
  ('policy.no_records_match_these_filters', 'policy', 'No records match these filters.', 'No records match these filters.', 131),
  ('policy.try_another_state_or_clear_the_current_filters', 'policy', 'Try another state or clear the current filters.', 'Try another state or clear the current filters.', 132),
  ('policy.unable_to_load_policy_filters', 'policy', 'Unable to load policy filters.', 'Unable to load policy filters.', 133),
  ('policy.unable_to_load_policies', 'policy', 'Unable to load policies.', 'Unable to load policies.', 134),
  ('policy.loading', 'policy', 'Loading…', 'Loading…', 135),
  ('school-choice.coverage_heading', 'school-choice', 'Universal School Choice', 'Universal School Choice', 136),
  ('ai-education.coverage_heading', 'ai-education', 'Coverage is expanding.', 'Coverage is expanding.', 137),
  ('school-choice.coverage_description', 'school-choice', 'States without highlighted records do not have a record in t…', 'States without highlighted records do not have a record in the currently approved Universal School Choice dataset.', 138),
  ('ai-education.coverage_description', 'ai-education', 'States without highlighted records do not have a record in t…', 'States without highlighted records do not have a record in the currently approved policy dataset.', 139),
  ('school-choice.map_description', 'school-choice', 'Explore the national landscape of education freedom through …', 'Explore the national landscape of education freedom through an interactive map highlighting states that have enacted universal school choice policies.', 140),
  ('ai-education.map_description', 'ai-education', 'Explore the evolving landscape of AI governance in education…', 'Explore the evolving landscape of AI governance in education through an interactive map highlighting state policies regulating artificial intelligence in K–12 schools.', 141),
  ('policy.result_singular', 'policy', 'result', 'result', 142),
  ('policy.result_plural', 'policy', 'results', 'results', 143),
  ('policy.result_location_prefix', 'policy', 'in', 'in', 144),
  ('policy.policy_category', 'policy', 'Policy category', 'Policy category', 145),
  ('policy.all_categories', 'policy', 'All categories', 'All categories', 146),
  ('policy.policy_status', 'policy', 'Policy status', 'Policy status', 147),
  ('policy.all_statuses', 'policy', 'All statuses', 'All statuses', 148),
  ('policy.policy_categories', 'policy', 'Policy categories', 'Policy categories', 149),
  ('policy.detailed_status', 'policy', 'Detailed status', 'Detailed status', 150),
  ('policy.policy_type', 'policy', 'Policy type', 'Policy type', 151),
  ('policy.effective_date', 'policy', 'Effective date', 'Effective date', 152),
  ('policy.status_as_of', 'policy', 'Status as of', 'Status as of', 153),
  ('policy.last_updated', 'policy', 'Last updated', 'Last updated', 154),
  ('policy.implementation_timeline', 'policy', 'Implementation timeline', 'Implementation timeline', 155),
  ('policy.open_original_source', 'policy', 'Open original source ↗', 'Open original source ↗', 156),
  ('policy.date_missing', 'policy', 'Not specified', 'Not specified', 157),
  ('policy.interactive_map', 'policy', 'Interactive map', 'Interactive map', 158),
  ('policy.clear_state', 'policy', 'Clear state', 'Clear state', 159),
  ('policy.interactive_united_states_policy_map', 'policy', 'Interactive United States policy map', 'Interactive United States policy map', 160),
  ('policy.map_legend', 'policy', 'Map legend', 'Map legend', 161),
  ('policy.policy_information_available', 'policy', 'Policy information available', 'Policy information available', 162),
  ('policy.no_policy_record_currently_available', 'policy', 'No policy record currently available', 'No policy record currently available', 163),
  ('policy.selected', 'policy', 'Selected', 'Selected', 164),
  ('policy.all_states', 'policy', 'All states', 'All states', 165),
  ('policy.state_selected_suffix', 'policy', 'selected', 'selected', 166),
  ('chatbot.new_school_choice_virtual_assistant', 'chatbot', 'New School Choice virtual assistant', 'New School Choice virtual assistant', 167),
  ('chatbot.new_school_choice_assistant', 'chatbot', 'New School Choice Assistant', 'New School Choice Assistant', 168),
  ('chatbot.grounded_in_approved_new_school_choice_and_education_policy_sourc', 'chatbot', 'Grounded in approved New School Choice and education policy sources', 'Grounded in approved New School Choice and education policy sources', 169),
  ('chatbot.start_a_new_conversation', 'chatbot', 'Start a new conversation', 'Start a new conversation', 170),
  ('chatbot.new', 'chatbot', 'New', 'New', 171),
  ('chatbot.close_chat', 'chatbot', 'Close chat', 'Close chat', 172),
  ('chatbot.sources_used', 'chatbot', 'Sources used', 'Sources used', 173),
  ('chatbot.new_school_choice_assistant_is_thinking', 'chatbot', 'New School Choice Assistant is thinking', 'New School Choice Assistant is thinking', 174),
  ('chatbot.thinking', 'chatbot', 'Thinking', 'Thinking', 175),
  ('chatbot.ask_new_school_choice_a_question', 'chatbot', 'Ask New School Choice a question…', 'Ask New School Choice a question…', 176),
  ('chatbot.ask_new_school_choice_a_question_alt', 'chatbot', 'Ask New School Choice a question', 'Ask New School Choice a question', 177),
  ('chatbot.send_message', 'chatbot', 'Send message', 'Send message', 178),
  ('chatbot.ask_new_school_choice', 'chatbot', 'Ask New School Choice', 'Ask New School Choice', 179),
  ('chatbot.greeting', 'chatbot', 'Initial greeting', 'Hi! I’m the New School Choice Assistant. Ask me about New School Choice, the New Choice Map, or approved education policy sources.', 180),
  ('chatbot.unable_to_reach_the_assistant', 'chatbot', 'Unable to reach the assistant.', 'Unable to reach the assistant.', 181),
  ('chatbot.error_help', 'chatbot', 'Please use the New School Choice Contact page if you need he…', 'Please use the New School Choice Contact page if you need help right away.', 182),
  ('chatbot.close_new_school_choice_assistant', 'chatbot', 'Close New School Choice Assistant', 'Close New School Choice Assistant', 183),
  ('chatbot.open_new_school_choice_assistant', 'chatbot', 'Open New School Choice Assistant', 'Open New School Choice Assistant', 184),
  ('navigation.options_suffix', 'navigation', 'Dropdown accessibility suffix', 'options', 185),
  ('seo.social_image_alt', 'seo', 'Social preview image description', 'New School Choice gold shield with a book and flame on a blue background', 186)
on conflict (key) do nothing;

-- Atomic update: only previously seeded fields may be changed.
-- SECURITY INVOKER + restricted EXECUTE means ordinary Supabase users cannot use this RPC.
create or replace function public.update_site_content(p_updates jsonb)
returns setof public.site_content
language plpgsql
security invoker
set search_path = ''
as $$
declare
  expected integer;
  affected integer;
begin
  if p_updates is null or jsonb_typeof(p_updates) <> 'array' then
    raise exception 'Invalid updates' using errcode = '22023';
  end if;
  expected := jsonb_array_length(p_updates);
  if expected < 1 or expected > 300 then
    raise exception 'Invalid update count' using errcode = '22023';
  end if;
  if exists (select 1 from jsonb_array_elements(p_updates) as x(item)
             where jsonb_typeof(item) <> 'object'
                or jsonb_typeof(item->'key') is distinct from 'string'
                or jsonb_typeof(item->'value') is distinct from 'string'
                or char_length(item->>'key') not between 1 and 160
                or char_length(item->>'value') > 10000)
     or (select count(distinct item->>'key') from jsonb_array_elements(p_updates) as x(item)) <> expected then
    raise exception 'Invalid or duplicate field' using errcode = '22023';
  end if;
  return query
    update public.site_content as sc
       set value = x.item->>'value', updated_at = now()
      from jsonb_array_elements(p_updates) as x(item)
     where sc.key = x.item->>'key'
    returning sc.*;
  get diagnostics affected = row_count;
  if affected <> expected then
    raise exception 'Unknown content field' using errcode = '22023';
  end if;
end;
$$;
revoke all on function public.update_site_content(jsonb) from public, anon, authenticated;
grant execute on function public.update_site_content(jsonb) to service_role;
commit;
