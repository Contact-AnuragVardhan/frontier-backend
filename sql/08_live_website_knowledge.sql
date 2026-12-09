-- Run after backend sql/07_site_content.sql and ingestion sql/01_vector_schema.sql.
-- Non-destructive: existing values, embeddings and policy records are preserved.
-- Fixed mapping mirrors the deployed React routes; editable values come only from site_content.
begin;
alter table public.site_content
    add column if not exists include_in_chatbot boolean not null default false;

-- Enable curated factual/editorial fields, not form errors, UI controls, or SEO duplicates.
update public.site_content set include_in_chatbot = true
where key in (
    'ai-education.ai_belongs_in_classrooms_only_when_credible_evidence_shows_it_imp',
    'ai-education.coverage_description',
    'ai-education.coverage_heading',
    'ai-education.map_description',
    'ai-education.new_choice_map',
    'chapters.chapters_give_parents_practical_ways_to_participate_locally_quest',
    'chapters.coming_soon',
    'chapters.connect',
    'chapters.engage',
    'chapters.learn',
    'chapters.new_school_choice_provides_chapter_leaders_with_plain_language_br',
    'chapters.parent_ai_checklist',
    'chapters.parent_chapter_launch_support',
    'chapters.parent_chapter_toolkit',
    'chapters.parent_chapters',
    'chapters.parents_meet_periodically_to_compare_experiences_ask_questions_he',
    'chapters.start_your_chapter',
    'chapters.we_ll_use_this_to_send_your_chapter_materials_and_new_school_choi',
    'commentary.all_heading',
    'commentary.commentary_on_education_policy_at_the_federal_and_state_level',
    'commentary.conservatives-ai-schools_author',
    'commentary.conservatives-ai-schools_date',
    'commentary.conservatives-ai-schools_source',
    'commentary.conservatives-ai-schools_title',
    'commentary.education-freedom-tax-credit_author',
    'commentary.education-freedom-tax-credit_date',
    'commentary.education-freedom-tax-credit_source',
    'commentary.education-freedom-tax-credit_title',
    'commentary.federal_heading',
    'commentary.no_state_commentary_is_available_yet',
    'commentary.state_heading',
    'contact.contact',
    'contact.general',
    'contact.media',
    'contact.partnership',
    'contact.school',
    'contact.use_the_form_for_partnership_media_school_or_general_inquiries',
    'footer.new_school_choice',
    'footer.newschoolchoice_org',
    'home.tagline',
    'home.title',
    'navigation.ai_in_education',
    'navigation.all_commentary',
    'navigation.commentary',
    'navigation.contact',
    'navigation.federal',
    'navigation.policy_areas',
    'navigation.press',
    'navigation.school_choice',
    'navigation.staff',
    'navigation.state',
    'navigation.workforce',
    'press.press',
    'school-choice.coverage_description',
    'school-choice.coverage_heading',
    'school-choice.map_description',
    'school-choice.school_choice',
    'school-choice.school_choice_should_reach_more_families_through_greater_awarenes',
    'shared.new_school_choice',
    'staff.advisor',
    'staff.colyn_ritter',
    'staff.colyn_ritter_bio',
    'staff.contributing_writer',
    'staff.founder',
    'staff.julia_ruehl',
    'staff.julia_ruehl_bio',
    'staff.meri_khnkoyan',
    'staff.meri_khnkoyan_bio',
    'staff.research_assistant',
    'staff.sharon_sedlar',
    'staff.sharon_sedlar_bio',
    'staff.staff',
    'workforce.education_and_technology_should_create_more_pathways_to_economic',
    'workforce.workforce'
) and not include_in_chatbot;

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
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.commentary', 'Commentary', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.policy_areas', 'Policy Areas', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.staff', 'Staff', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.contact', 'Contact', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.press', 'Press', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.all_commentary', 'All Commentary', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.federal', 'Federal', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.state', 'State', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.ai_in_education', 'Ai In Education', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.school_choice', 'School Choice', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
        ('navigation', 'Main navigation', 'https://newschoolchoice.org/', 'navigation.workforce', 'Workforce', '{"navigation_structure": "Commentary has all, federal and state views; Policy Areas has three links. The Parent Chapters legacy page is not a top-level navigation entry."}'::jsonb),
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
        ('commentary', 'Commentary', 'https://newschoolchoice.org/commentary', 'commentary.commentary_on_education_policy_at_the_federal_and_state_level', 'Description', '{"classification": "Both listed articles appear in the all and federal views; neither appears in the state view. Titles alone do not establish article contents."}'::jsonb),
        ('commentary', 'Commentary', 'https://newschoolchoice.org/commentary', 'commentary.all_heading', 'All heading', '{"classification": "Both listed articles appear in the all and federal views; neither appears in the state view. Titles alone do not establish article contents."}'::jsonb),
        ('commentary', 'Commentary', 'https://newschoolchoice.org/commentary', 'commentary.federal_heading', 'Federal heading', '{"classification": "Both listed articles appear in the all and federal views; neither appears in the state view. Titles alone do not establish article contents."}'::jsonb),
        ('commentary', 'Commentary', 'https://newschoolchoice.org/commentary', 'commentary.state_heading', 'State heading', '{"classification": "Both listed articles appear in the all and federal views; neither appears in the state view. Titles alone do not establish article contents."}'::jsonb),
        ('commentary', 'Commentary', 'https://newschoolchoice.org/commentary', 'commentary.no_state_commentary_is_available_yet', 'State empty message', '{"classification": "Both listed articles appear in the all and federal views; neither appears in the state view. Titles alone do not establish article contents."}'::jsonb),
        ('commentary-1', 'Commentary article 1', 'https://newschoolchoice.org/commentary/federal', 'commentary.conservatives-ai-schools_title', 'Title', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-1', 'Commentary article 1', 'https://newschoolchoice.org/commentary/federal', 'commentary.conservatives-ai-schools_source', 'Publisher', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-1', 'Commentary article 1', 'https://newschoolchoice.org/commentary/federal', 'commentary.conservatives-ai-schools_date', 'Date', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-1', 'Commentary article 1', 'https://newschoolchoice.org/commentary/federal', 'commentary.conservatives-ai-schools_author', 'Author', '{"article_url": "https://www.realcleareducation.com/articles/2026/09/20/conservatives_must_get_it_right_on_ai_in_schools_1207131.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-2', 'Commentary article 2', 'https://newschoolchoice.org/commentary/federal', 'commentary.education-freedom-tax-credit_title', 'Title', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-2', 'Commentary article 2', 'https://newschoolchoice.org/commentary/federal', 'commentary.education-freedom-tax-credit_source', 'Publisher', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-2', 'Commentary article 2', 'https://newschoolchoice.org/commentary/federal', 'commentary.education-freedom-tax-credit_date', 'Date', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('commentary-2', 'Commentary article 2', 'https://newschoolchoice.org/commentary/federal', 'commentary.education-freedom-tax-credit_author', 'Author', '{"article_url": "https://www.realcleareducation.com/articles/2026/10/04/the_education_freedom_tax_credit_moves_forward_the_next_decision_belongs_to_the_states_1209762.html", "classification": "Federal; also appears in All Commentary; not State Commentary."}'::jsonb),
        ('ai-education', 'AI in Education', 'https://newschoolchoice.org/policy-areas/ai-in-education', 'ai-education.new_choice_map', 'Page heading', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('ai-education', 'AI in Education', 'https://newschoolchoice.org/policy-areas/ai-in-education', 'ai-education.ai_belongs_in_classrooms_only_when_credible_evidence_shows_it_imp', 'Position statement', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('ai-education', 'AI in Education', 'https://newschoolchoice.org/policy-areas/ai-in-education', 'ai-education.map_description', 'Map description', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('ai-education', 'AI in Education', 'https://newschoolchoice.org/policy-areas/ai-in-education', 'ai-education.coverage_heading', 'Coverage heading', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('ai-education', 'AI in Education', 'https://newschoolchoice.org/policy-areas/ai-in-education', 'ai-education.coverage_description', 'Coverage explanation', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('school-choice', 'School Choice', 'https://newschoolchoice.org/policy-areas/school-choice', 'school-choice.school_choice', 'Page heading', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('school-choice', 'School Choice', 'https://newschoolchoice.org/policy-areas/school-choice', 'school-choice.school_choice_should_reach_more_families_through_greater_awarenes', 'Position statement', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('school-choice', 'School Choice', 'https://newschoolchoice.org/policy-areas/school-choice', 'school-choice.coverage_heading', 'Map heading', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('school-choice', 'School Choice', 'https://newschoolchoice.org/policy-areas/school-choice', 'school-choice.map_description', 'Map description', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('school-choice', 'School Choice', 'https://newschoolchoice.org/policy-areas/school-choice', 'school-choice.coverage_description', 'Coverage explanation', '{"policy_data": "State policy records are separate structured data, not inferred from this page."}'::jsonb),
        ('workforce', 'Workforce', 'https://newschoolchoice.org/policy-areas/workforce', 'workforce.workforce', 'Page heading', '{"scope": "The page does not provide separate Workforce policy records or research findings."}'::jsonb),
        ('workforce', 'Workforce', 'https://newschoolchoice.org/policy-areas/workforce', 'workforce.education_and_technology_should_create_more_pathways_to_economic', 'Position statement', '{"scope": "The page does not provide separate Workforce policy records or research findings."}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.contact', 'Page heading', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.use_the_form_for_partnership_media_school_or_general_inquiries', 'Contact instructions', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.general', 'General inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.partnership', 'Partnership inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.media', 'Media inquiry label', '{}'::jsonb),
        ('contact', 'Contact', 'https://newschoolchoice.org/contact', 'contact.school', 'School inquiry label', '{}'::jsonb),
        ('press', 'Press', 'https://newschoolchoice.org/press', 'press.press', 'Page heading', '{"scope": "The current page template contains a heading, not a list of press releases."}'::jsonb),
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
        ('footer', 'Website footer', 'https://newschoolchoice.org/', 'footer.newschoolchoice_org', 'Website label', '{}'::jsonb)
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

-- Keep superseded vector rows for rollback/audit, but exclude them before similarity ranking.
create or replace function public.match_frontier_knowledge(
    query_embedding extensions.vector(1536),
    match_threshold double precision default 0.30,
    match_count integer default 6,
    filter_source_key text default null
)
returns table (
    chunk_id bigint,
    source_id bigint,
    source_key text,
    source_title text,
    source_url text,
    document_url text,
    source_year integer,
    page_number integer,
    chunk_index integer,
    content text,
    metadata jsonb,
    similarity double precision
)
language sql
stable
set search_path = public, extensions
as $$
    select
        c.id,
        s.id,
        s.source_key,
        s.title,
        s.source_url,
        s.document_url,
        s.source_year,
        c.page_number,
        c.chunk_index,
        c.content,
        c.metadata,
        1 - (c.embedding <=> query_embedding)
    from public.frontier_knowledge_chunks c
    join public.frontier_knowledge_sources s on s.id = c.source_id
    where (filter_source_key is null or s.source_key = filter_source_key)
      and s.status = 'ready'
      and s.source_key not in ('frontier-about', 'frontier-edtech-map', 'frontier-overall-goal', 'new-school-choice-staff', 'new-school-choice-commentary', 'frontier-brief')
      and 1 - (c.embedding <=> query_embedding) >= match_threshold
    order by c.embedding <=> query_embedding
    limit greatest(match_count, 1);
$$;

commit;
