-- Apply after 07_site_content.sql, 02_live_website_knowledge.sql, and 09_website_restructure.sql.
-- Find Choice and chatbot restoration. Preserve unrelated edits, policy rows and embeddings.
begin;
update public.site_content set label = 'Find Choice menu label', value = 'Find Choice', updated_at = now()
where key = 'navigation.nsc_map' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Find Choice footer link', value = 'Find Choice', updated_at = now()
where key = 'footer.nsc_map' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Find Choice page heading', value = 'Find Choice', updated_at = now()
where key = 'school-choice.school_choice' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Find Choice — browser title', value = 'Find Choice', updated_at = now()
where key = 'seo.school-choice_title' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Find Choice — description', value = 'School choice options may be available in your state. Navigate the map to see if your state offers education savings accounts and navigate to the application page.', updated_at = now()
where key = 'seo.school-choice_description' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Initial greeting', value = 'Hi! I’m the New School Choice Assistant. Ask me about our nonprofit, Find Choice, state school choice programs and education savings accounts, or our Op-Eds, Press Releases and donation page.', updated_at = now()
where key = 'chatbot.greeting' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
update public.site_content set label = 'Assistant subtitle', value = 'Grounded in current New School Choice information and approved school choice sources', updated_at = now()
where key = 'chatbot.grounded_in_approved_new_school_choice_and_education_policy_sourc' and not exists (select 1 from public.site_content where key = 'school-choice.find_choice_intro');
insert into public.site_content (key, "group", label, value, display_order, include_in_chatbot)
values ('school-choice.find_choice_intro', 'school-choice', 'Find Choice introduction above the map', 'School choice options may be available in your state. Navigate the map to see if your state offers education savings accounts and navigate to the application page.', 227, true)
on conflict (key) do nothing;
update public.site_content set include_in_chatbot = false where key = 'school-choice.school_choice_should_reach_more_families_through_greater_awarenes';
update public.site_content set include_in_chatbot = true where key = 'school-choice.find_choice_intro';

create or replace function public.get_live_website_knowledge()
returns table (
    chunk_id text, source_id text, source_key text, source_title text,
    source_url text, document_url text, source_year integer, page_number integer,
    chunk_index integer, content text, metadata jsonb, similarity double precision
)
language sql stable security invoker set search_path = ''
as $$
    with mapping(section_key, title, url, field_key, field_name, structure) as (
        values
        ('home', 'Homepage', 'https://newschoolchoice.org/', 'home.title', 'Website title', '{"historical_name_note": "AI Choice / AIChoice.org and Frontier Education Project refer to earlier organizational material, not proof of the current brand. Prior approved material used the legal name New School Choice, Inc.; the current website fields do not independently establish legal registration."}'::jsonb),
        ('home', 'Homepage', 'https://newschoolchoice.org/', 'shared.new_school_choice', 'Brand name', '{"historical_name_note": "AI Choice / AIChoice.org and Frontier Education Project refer to earlier organizational material, not proof of the current brand. Prior approved material used the legal name New School Choice, Inc.; the current website fields do not independently establish legal registration."}'::jsonb),
        ('home', 'Homepage', 'https://newschoolchoice.org/', 'home.tagline', 'Homepage statement', '{"historical_name_note": "AI Choice / AIChoice.org and Frontier Education Project refer to earlier organizational material, not proof of the current brand. Prior approved material used the legal name New School Choice, Inc.; the current website fields do not independently establish legal registration."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.staff', 'Staff', '{"navigation_structure": "Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.contact', 'Contact', '{"navigation_structure": "Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.press', 'Press', '{"navigation_structure": "Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('staff', 'Staff page', 'https://newschoolchoice.org/staff', 'staff.staff', 'Page heading', '{}'::jsonb),
        ('staff-1', 'Staff profile 1', 'https://newschoolchoice.org/staff', 'staff.julia_ruehl', 'Name', '{}'::jsonb),
        ('staff-1', 'Staff profile 1', 'https://newschoolchoice.org/staff', 'staff.founder', 'Role', '{}'::jsonb),
        ('staff-1', 'Staff profile 1', 'https://newschoolchoice.org/staff', 'staff.julia_ruehl_bio', 'Biography', '{}'::jsonb),
        ('staff-2', 'Staff profile 2', 'https://newschoolchoice.org/staff', 'staff.meri_khnkoyan', 'Name', '{}'::jsonb),
        ('staff-2', 'Staff profile 2', 'https://newschoolchoice.org/staff', 'staff.research_assistant', 'Role', '{}'::jsonb),
        ('staff-2', 'Staff profile 2', 'https://newschoolchoice.org/staff', 'staff.meri_khnkoyan_bio', 'Biography', '{}'::jsonb),
        ('staff-3', 'Staff profile 3', 'https://newschoolchoice.org/staff', 'staff.colyn_ritter', 'Name', '{}'::jsonb),
        ('staff-3', 'Staff profile 3', 'https://newschoolchoice.org/staff', 'staff.contributing_writer', 'Role', '{}'::jsonb),
        ('staff-3', 'Staff profile 3', 'https://newschoolchoice.org/staff', 'staff.colyn_ritter_bio', 'Biography', '{}'::jsonb),
        ('staff-4', 'Staff profile 4', 'https://newschoolchoice.org/staff', 'staff.sharon_sedlar', 'Name', '{}'::jsonb),
        ('staff-4', 'Staff profile 4', 'https://newschoolchoice.org/staff', 'staff.advisor', 'Role', '{}'::jsonb),
        ('staff-4', 'Staff profile 4', 'https://newschoolchoice.org/staff', 'staff.sharon_sedlar_bio', 'Biography', '{}'::jsonb),
        ('op-eds-1', 'Op-Ed article 1', 'https://newschoolchoice.org/press/op-eds', 'commentary.conservatives-ai-schools_title', 'Title', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-1', 'Op-Ed article 1', 'https://newschoolchoice.org/press/op-eds', 'commentary.conservatives-ai-schools_source', 'Publisher', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-1', 'Op-Ed article 1', 'https://newschoolchoice.org/press/op-eds', 'commentary.conservatives-ai-schools_date', 'Date', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-1', 'Op-Ed article 1', 'https://newschoolchoice.org/press/op-eds', 'commentary.conservatives-ai-schools_author', 'Author', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-2', 'Op-Ed article 2', 'https://newschoolchoice.org/press/op-eds', 'commentary.education-freedom-tax-credit_title', 'Title', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-2', 'Op-Ed article 2', 'https://newschoolchoice.org/press/op-eds', 'commentary.education-freedom-tax-credit_source', 'Publisher', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-2', 'Op-Ed article 2', 'https://newschoolchoice.org/press/op-eds', 'commentary.education-freedom-tax-credit_date', 'Date', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('op-eds-2', 'Op-Ed article 2', 'https://newschoolchoice.org/press/op-eds', 'commentary.education-freedom-tax-credit_author', 'Author', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Op-Eds; title and link do not establish article contents."}'::jsonb),
        ('school-choice', 'Find Choice', 'https://newschoolchoice.org/find-choice', 'school-choice.school_choice', 'Page heading', '{"policy_data": "Find Choice displays the Universal School Choice dataset. It is not a complete ESA directory; policy records are separate structured data. A source link is not necessarily a direct application page. Do not infer individual eligibility or application availability."}'::jsonb),
        ('school-choice', 'Find Choice', 'https://newschoolchoice.org/find-choice', 'school-choice.find_choice_intro', 'Introduction above the map', '{"policy_data": "Find Choice displays the Universal School Choice dataset. It is not a complete ESA directory; policy records are separate structured data. A source link is not necessarily a direct application page. Do not infer individual eligibility or application availability."}'::jsonb),
        ('school-choice', 'Find Choice', 'https://newschoolchoice.org/find-choice', 'school-choice.coverage_heading', 'Map heading', '{"policy_data": "Find Choice displays the Universal School Choice dataset. It is not a complete ESA directory; policy records are separate structured data. A source link is not necessarily a direct application page. Do not infer individual eligibility or application availability."}'::jsonb),
        ('school-choice', 'Find Choice', 'https://newschoolchoice.org/find-choice', 'school-choice.map_description', 'Map description', '{"policy_data": "Find Choice displays the Universal School Choice dataset. It is not a complete ESA directory; policy records are separate structured data. A source link is not necessarily a direct application page. Do not infer individual eligibility or application availability."}'::jsonb),
        ('school-choice', 'Find Choice', 'https://newschoolchoice.org/find-choice', 'school-choice.coverage_description', 'Coverage explanation', '{"policy_data": "Find Choice displays the Universal School Choice dataset. It is not a complete ESA directory; policy records are separate structured data. A source link is not necessarily a direct application page. Do not infer individual eligibility or application availability."}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.contact', 'Page heading', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.use_the_form_for_partnership_media_school_or_general_inquiries', 'Contact instructions', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.general', 'General inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.partnership', 'Partnership inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.media', 'Media inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.school', 'School inquiry label', '{}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.parent_chapters', 'Page heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.parent_chapter_launch_support', 'Launch support heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.learn', 'Learn heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.new_school_choice_provides_chapter_leaders_with_plain_language_br', 'Learn description', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.connect', 'Connect heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.parents_meet_periodically_to_compare_experiences_ask_questions_he', 'Connect description', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.engage', 'Engage heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.chapters_give_parents_practical_ways_to_participate_locally_quest', 'Engage description', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.parent_chapter_toolkit', 'Toolkit label', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.parent_ai_checklist', 'Checklist label', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.coming_soon', 'Resource availability label', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.start_your_chapter', 'Chapter request heading', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('chapters', 'Parent Chapters (legacy page)', 'https://newschoolchoice.org/parent-chapters', 'chapters.we_ll_use_this_to_send_your_chapter_materials_and_new_school_choi', 'Materials description', '{"availability": "A legacy page and request form exist. Published text alone does not verify an operational chapter program or resource availability beyond the displayed status."}'::jsonb),
        ('footer', 'Website footer', 'https://newschoolchoice.org/', 'footer.new_school_choice', 'Organization label', '{}'::jsonb),
        ('footer', 'Website footer', 'https://newschoolchoice.org/', 'footer.newschoolchoice_org', 'Website label', '{}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.op_eds', 'Op-Eds menu label', '{"navigation_structure":"Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.press_releases', 'Press Releases menu label', '{"navigation_structure":"Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.nsc_map', 'Find Choice menu label', '{"navigation_structure":"Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.donate', 'Donate menu label', '{"navigation_structure":"Press has Op-Eds and Press Releases; Find Choice links directly to the School Choice map. Donate is a separate page. The chatbot is available. Parent Chapters remains a legacy direct-access page."}'::jsonb),
        ('op-eds', 'Op-Eds', 'https://newschoolchoice.org/press/op-eds', 'press.op_eds_heading', 'Op-Eds heading', '{"scope":"Existing articles are listed under Op-Eds; article bodies are not supplied."}'::jsonb),
        ('op-eds', 'Op-Eds', 'https://newschoolchoice.org/press/op-eds', 'press.op_eds_description', 'Op-Eds description', '{"scope":"Existing articles are listed under Op-Eds; article bodies are not supplied."}'::jsonb),
        ('press-releases', 'Press Releases', 'https://newschoolchoice.org/press/press-releases', 'press.releases_heading', 'Press Releases heading', '{"scope":"No press release articles are currently configured."}'::jsonb),
        ('press-releases', 'Press Releases', 'https://newschoolchoice.org/press/press-releases', 'press.releases_description', 'Press Releases description', '{"scope":"No press release articles are currently configured."}'::jsonb),
        ('press-releases', 'Press Releases', 'https://newschoolchoice.org/press/press-releases', 'press.releases_empty', 'Press Releases empty message', '{"scope":"No press release articles are currently configured."}'::jsonb),
        ('donate', 'Donate', 'https://newschoolchoice.org/donate', 'donate.heading', 'Donate page title', '{"scope":"Donation page describes fundraising purposes; actual payment availability depends on the externally configured hosted portal. Do not claim payments are available or provide banking details."}'::jsonb),
        ('donate', 'Donate', 'https://newschoolchoice.org/donate', 'donate.statement', 'Donation statement', '{"scope":"Donation page describes fundraising purposes; actual payment availability depends on the externally configured hosted portal. Do not claim payments are available or provide banking details."}'::jsonb),
        ('donate', 'Donate', 'https://newschoolchoice.org/donate', 'donate.description', 'Donation description', '{"scope":"Donation page describes fundraising purposes; actual payment availability depends on the externally configured hosted portal. Do not claim payments are available or provide banking details."}'::jsonb),
        ('footer', 'Website footer', 'https://newschoolchoice.org/', 'footer.nsc_map', 'Find Choice footer link', '{}'::jsonb),
        ('footer', 'Website footer', 'https://newschoolchoice.org/', 'footer.donate', 'Donate footer link', '{}'::jsonb)
    )
    select 'website:' || m.section_key,
           'website:' || m.section_key,
           'live-website-' || m.section_key,
           'Website — ' || m.title,
           m.url, null::text, null::integer, null::integer, 0,
           jsonb_build_object(
               'published_fields', jsonb_object_agg(m.field_name, sc.value),
               'fixed_site_structure', m.structure
           )::text,
           jsonb_build_object('provenance', 'admin_published_website',
                              'current', true, 'updated_at', max(sc.updated_at)),
           null::double precision
    from mapping m
    join public.site_content sc on sc.key = m.field_key
    where sc.include_in_chatbot
    group by m.section_key, m.title, m.url, m.structure
    order by m.section_key;
$$;
revoke all on function public.get_live_website_knowledge() from public, anon, authenticated;
grant execute on function public.get_live_website_knowledge() to service_role;
commit;
