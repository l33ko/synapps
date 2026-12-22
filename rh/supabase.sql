-- =============================================================
--  SynApps · MySynapse — espace des salariés de Synapsium : notes de frais, frais km, documents
--  SQL Editor > New query > coller > Run. Peut être relancé sans risque.
--
--  Principe : seules les adresses inscrites dans « frais_membres » ont accès.
--  Un salarié ne voit et ne modifie que ses demandes, tant qu'elles ne sont pas envoyées.
--  Les montants, les statuts et les versements sont décidés par la base (fonctions), jamais par la page.
--
--  Ensuite, une seule fois, inscrire l'administrateur (à adapter, ne pas enregistrer ici : le dépôt est public) :
--    insert into public.frais_membres (email, prenom, nom, role) values ('…', '…', '…', 'admin');
-- =============================================================

-- ---------- Tables ----------
create table if not exists public.frais_membres (
  id      uuid primary key default gen_random_uuid(),
  email   text not null unique check (email = lower(btrim(email)) and email like '%_@_%._%' and char_length(email) < 200),
  prenom  text not null default '' check (char_length(prenom) < 80),
  nom     text not null default '' check (char_length(nom) < 80),
  role    text not null default 'salarie' check (role in ('salarie', 'admin')),
  actif   boolean not null default true,
  cree_le timestamptz not null default now()
);

create table if not exists public.frais_reglages (
  id         boolean primary key default true check (id),
  itineraire text not null default 'fastest' check (itineraire in ('shortest', 'fastest'))   -- trajet de référence : le plus rapide ou le plus court
);
insert into public.frais_reglages (id) values (true) on conflict do nothing;

-- Barème kilométrique des voitures. taux = { "3": [a, b, c, d], …, "7": […] } :
-- jusqu'à 5 000 km : d × a ; de 5 001 à 20 000 km : d × b + c ; au-delà : d × d4. Électrique : + 20 %.
create table if not exists public.frais_bareme (
  annee int primary key check (annee between 2020 and 2100),
  taux  jsonb not null
);
insert into public.frais_bareme (annee, taux)
select a, '{"3":[0.529,0.316,1065,0.370],"4":[0.606,0.340,1330,0.407],"5":[0.636,0.357,1395,0.427],"6":[0.665,0.374,1457,0.447],"7":[0.697,0.394,1515,0.470]}'::jsonb
from unnest(array[2026, 2027]) a on conflict do nothing;

create table if not exists public.frais_versements (
  id         uuid primary key default gen_random_uuid(),
  numero     bigint generated always as identity,
  membre     uuid not null references public.frais_membres(id),
  type       text not null check (type in ('ndf', 'km')),
  verse_le   date not null,
  total      numeric(10,2) not null,
  exporte_le timestamptz,                                   -- justificatifs récupérés pour la comptabilité
  cree_le    timestamptz not null default now()
);

create table if not exists public.frais_demandes (
  id           uuid primary key default gen_random_uuid(),
  membre       uuid not null references public.frais_membres(id),
  type         text not null check (type in ('ndf', 'km')),
  mois         date,                                        -- 1er jour du mois, frais km seulement
  statut       text not null default 'brouillon' check (statut in ('brouillon', 'envoyee', 'a_corriger', 'validee', 'refusee', 'remboursee')),
  vehicule_id  uuid,
  vehicule     jsonb,                                       -- copie du véhicule au moment de l'envoi
  taux         jsonb,                                       -- copie du barème appliqué
  cumul_avant  numeric(10,1),
  total_km     numeric(10,1),
  total        numeric(10,2),
  certifie_par text,
  envoyee_le   timestamptz,
  commentaire  text,
  decidee_le   timestamptz,
  versement_id uuid references public.frais_versements(id),
  a_notifier   boolean not null default false,
  cree_le      timestamptz not null default now(),
  check ((type = 'km') = (mois is not null)),
  check (mois is null or extract(day from mois) = 1)
);
-- un seul relevé km par mois, une seule note de frais en préparation à la fois
create unique index if not exists frais_un_releve_par_mois on public.frais_demandes (membre, mois) where type = 'km' and statut <> 'refusee';
create unique index if not exists frais_une_note_en_cours on public.frais_demandes (membre) where type = 'ndf' and statut = 'brouillon';
create index if not exists frais_demandes_versement on public.frais_demandes (versement_id);

create table if not exists public.frais_vehicules (
  id              uuid primary key default gen_random_uuid(),
  membre          uuid not null references public.frais_membres(id),
  marque          text not null check (char_length(btrim(marque)) between 1 and 80),
  cv              int  not null check (cv between 1 and 60),
  electrique      boolean not null default false,
  carte_grise     text check (char_length(carte_grise) < 300),
  carte_grise_nom text check (char_length(carte_grise_nom) < 200),
  cree_le         timestamptz not null default now()
);
create index if not exists frais_vehicules_membre on public.frais_vehicules (membre);

create table if not exists public.frais_trajets (
  id         uuid primary key default gen_random_uuid(),
  membre     uuid not null references public.frais_membres(id),
  depart     text not null check (char_length(btrim(depart)) between 3 and 200),
  arrivee    text not null check (char_length(btrim(arrivee)) between 3 and 200),
  motif      text not null check (char_length(btrim(motif)) between 2 and 120),
  ar         boolean not null default true,
  km_propose numeric(7,1),                                  -- distance calculée (aller-retour compris), vide si le calcul a échoué
  km         numeric(7,1) not null check (km > 0 and km < 3000),
  ecart      text check (char_length(ecart) < 300),
  cree_le    timestamptz not null default now()
);
create index if not exists frais_trajets_membre on public.frais_trajets (membre);

create table if not exists public.frais_depenses (
  id               uuid primary key default gen_random_uuid(),
  demande_id       uuid not null references public.frais_demandes(id) on delete cascade,
  jour             date not null,
  categorie        text not null,                            -- liste contrôlée plus bas (frais_depenses_categorie_check)
  description      text not null default '' check (char_length(description) < 300),
  client           text not null default '' check (char_length(client) < 120),
  montant          numeric(10,2) not null check (montant >= 0 and montant < 100000),
  justificatif     text check (char_length(justificatif) < 300),
  justificatif_nom text check (char_length(justificatif_nom) < 200),
  cree_le          timestamptz not null default now()
);
create index if not exists frais_depenses_demande on public.frais_depenses (demande_id);
create unique index if not exists frais_depenses_justificatif on public.frais_depenses (justificatif);   -- un justificatif ne sert qu'une fois

create table if not exists public.frais_jours (
  demande_id uuid not null references public.frais_demandes(id) on delete cascade,
  jour       date not null,
  trajet_id  uuid,                                          -- sans clé étrangère : supprimer un trajet ne touche pas aux jours déjà déclarés
  depart     text not null check (char_length(depart) between 3 and 200),
  arrivee    text not null check (char_length(arrivee) between 3 and 200),
  motif      text not null check (char_length(motif) between 2 and 120),
  ar         boolean not null default true,
  km_propose numeric(7,1),
  km         numeric(7,1) not null check (km > 0 and km < 3000),
  ecart      text check (char_length(ecart) < 300),
  montant    numeric(10,2),
  primary key (demande_id, jour)
);

-- Liste des catégories. Pour la changer : adapter la correspondance et la liste, puis relancer tout le script.
drop trigger if exists frais_verrou on public.frais_depenses;        -- recréé plus bas
alter table public.frais_depenses drop constraint if exists frais_depenses_categorie_check;
update public.frais_depenses set categorie = case categorie when 'Repas' then 'Repas d’affaires' else 'Autres' end where categorie in ('Repas', 'Hébergement', 'Autre');
alter table public.frais_depenses add constraint frais_depenses_categorie_check check (categorie in ('Repas d’affaires', 'Transport', 'Matériel', 'Abonnement', 'Cadeaux clients', 'Autres'));

-- ---------- Qui suis-je ? ----------
create or replace function public.frais_mon_id() returns uuid
language sql stable security definer set search_path = '' as $$
  select m.id from public.frais_membres m join auth.users u on lower(u.email) = m.email
  where u.id = auth.uid() and u.email_confirmed_at is not null and m.actif
$$;
create or replace function public.frais_est_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.frais_membres m where m.id = public.frais_mon_id() and m.role = 'admin')
$$;
-- la demande est à moi et encore modifiable
create or replace function public.frais_modifiable(p_demande uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.frais_demandes d where d.id = p_demande and d.membre = public.frais_mon_id() and d.statut in ('brouillon', 'a_corriger'))
$$;
-- fichier rattaché à une demande envoyée ou à un véhicule : il ne peut plus être supprimé
create or replace function public.frais_fichier_verrouille(p_nom text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.frais_depenses e join public.frais_demandes d on d.id = e.demande_id
                 where e.justificatif = p_nom and d.statut not in ('brouillon', 'a_corriger'))
      or exists (select 1 from public.frais_vehicules v where v.carte_grise = p_nom)
      or exists (select 1 from public.frais_demandes d where d.vehicule ->> 'carte_grise' = p_nom)
$$;
-- fichier que l'administrateur peut ouvrir : carte grise, ou justificatif d'une demande envoyée (pas d'un brouillon)
create or replace function public.frais_fichier_transmis(p_nom text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.frais_depenses e join public.frais_demandes d on d.id = e.demande_id where e.justificatif = p_nom and d.statut <> 'brouillon')
      or exists (select 1 from public.frais_vehicules v where v.carte_grise = p_nom)
      or exists (select 1 from public.frais_demandes d where d.vehicule ->> 'carte_grise' = p_nom)
$$;
-- une ligne ne peut pas changer pendant que sa demande part : on attend la fin de l'envoi, puis on refuse
create or replace function public.frais_verrou_ligne() returns trigger
language plpgsql security definer set search_path = '' as $$
declare s text;
begin
  select statut into s from public.frais_demandes where id = coalesce(new.demande_id, old.demande_id) for share;
  if s is null and tg_op = 'DELETE' then return old; end if;          -- brouillon supprimé avec ses lignes
  if s is null or s not in ('brouillon', 'a_corriger') then raise exception 'Cette demande est déjà envoyée.'; end if;
  return coalesce(new, old);
end $$;
drop trigger if exists frais_verrou on public.frais_depenses;
create trigger frais_verrou before insert or update or delete on public.frais_depenses for each row execute function public.frais_verrou_ligne();
drop trigger if exists frais_verrou on public.frais_jours;
create trigger frais_verrou before insert or update or delete on public.frais_jours for each row execute function public.frais_verrou_ligne();
revoke all on function public.frais_verrou_ligne() from public, anon, authenticated;

alter table public.frais_demandes  alter column membre set default public.frais_mon_id();
alter table public.frais_vehicules alter column membre set default public.frais_mon_id();
alter table public.frais_trajets   alter column membre set default public.frais_mon_id();

-- ---------- Droits ----------
do $$
declare t text;
begin
  foreach t in array array['membres','reglages','bareme','versements','demandes','vehicules','trajets','depenses','jours'] loop
    execute format('alter table public.frais_%I enable row level security', t);
    execute format('revoke all on public.frais_%I from anon, authenticated', t);
    execute format('grant select on public.frais_%I to authenticated', t);
  end loop;
end $$;
grant insert (email, prenom, nom, role), update (email, prenom, nom, role, actif) on public.frais_membres to authenticated;
grant update (itineraire) on public.frais_reglages to authenticated;
grant insert, update on public.frais_bareme to authenticated;
grant update (exporte_le) on public.frais_versements to authenticated;
grant insert (type, mois, vehicule_id), update (vehicule_id), delete on public.frais_demandes to authenticated;
grant insert (marque, cv, electrique, carte_grise, carte_grise_nom), update (marque, cv, electrique, carte_grise, carte_grise_nom) on public.frais_vehicules to authenticated;
grant insert (depart, arrivee, motif, ar, km_propose, km, ecart), update (depart, arrivee, motif, ar, km_propose, km, ecart), delete on public.frais_trajets to authenticated;
grant insert (demande_id, jour, categorie, description, client, montant, justificatif, justificatif_nom),
      update (jour, categorie, description, client, montant, justificatif, justificatif_nom), delete on public.frais_depenses to authenticated;
grant insert (demande_id, jour, trajet_id, depart, arrivee, motif, ar, km_propose, km, ecart),
      update (trajet_id, depart, arrivee, motif, ar, km_propose, km, ecart), delete on public.frais_jours to authenticated;

do $$
declare p record;
begin
  for p in select policyname, tablename from pg_policies where schemaname = 'public' and tablename like 'frais\_%' loop
    execute format('drop policy %I on public.%I', p.policyname, p.tablename);
  end loop;
end $$;

create policy "voir"     on public.frais_membres for select to authenticated using (id = (select public.frais_mon_id()) or (select public.frais_est_admin()));
create policy "inscrire" on public.frais_membres for insert to authenticated with check ((select public.frais_est_admin()));
-- un administrateur ne peut pas se retirer ses propres droits
create policy "modifier" on public.frais_membres for update to authenticated using ((select public.frais_est_admin()))
  with check (id <> (select public.frais_mon_id()) or (actif and role = 'admin'));

create policy "voir"     on public.frais_reglages for select to authenticated using ((select public.frais_mon_id()) is not null);
create policy "modifier" on public.frais_reglages for update to authenticated using ((select public.frais_est_admin()));
create policy "voir"     on public.frais_bareme for select to authenticated using ((select public.frais_mon_id()) is not null);
create policy "ajouter"  on public.frais_bareme for insert to authenticated with check ((select public.frais_est_admin()));
create policy "modifier" on public.frais_bareme for update to authenticated using ((select public.frais_est_admin()));

create policy "voir"     on public.frais_versements for select to authenticated using (membre = (select public.frais_mon_id()) or (select public.frais_est_admin()));
create policy "exporter" on public.frais_versements for update to authenticated using ((select public.frais_est_admin()));

create policy "voir"      on public.frais_demandes for select to authenticated using (membre = (select public.frais_mon_id()) or (statut <> 'brouillon' and (select public.frais_est_admin())));
create policy "creer"     on public.frais_demandes for insert to authenticated with check (membre = (select public.frais_mon_id()) and statut = 'brouillon');
create policy "modifier"  on public.frais_demandes for update to authenticated using (membre = (select public.frais_mon_id()) and statut in ('brouillon', 'a_corriger'));
create policy "supprimer" on public.frais_demandes for delete to authenticated using (membre = (select public.frais_mon_id()) and statut = 'brouillon');

create policy "voir"     on public.frais_vehicules for select to authenticated using (membre = (select public.frais_mon_id()) or (select public.frais_est_admin()));
create policy "creer"    on public.frais_vehicules for insert to authenticated with check (membre = (select public.frais_mon_id()) and (carte_grise is null or carte_grise like (select auth.uid())::text || '/%'));
create policy "modifier" on public.frais_vehicules for update to authenticated using (membre = (select public.frais_mon_id()))
  with check (membre = (select public.frais_mon_id()) and (carte_grise is null or carte_grise like (select auth.uid())::text || '/%'));

create policy "a moi" on public.frais_trajets for all to authenticated using (membre = (select public.frais_mon_id())) with check (membre = (select public.frais_mon_id()));

-- lignes : visibles si la demande l'est (les règles de frais_demandes s'appliquent), modifiables tant qu'elle n'est pas envoyée
create policy "voir"      on public.frais_depenses for select to authenticated using (exists (select 1 from public.frais_demandes d where d.id = demande_id));
create policy "ajouter"   on public.frais_depenses for insert to authenticated with check (public.frais_modifiable(demande_id) and (justificatif is null or justificatif like (select auth.uid())::text || '/%'));
create policy "modifier"  on public.frais_depenses for update to authenticated using (public.frais_modifiable(demande_id)) with check (justificatif is null or justificatif like (select auth.uid())::text || '/%');
create policy "supprimer" on public.frais_depenses for delete to authenticated using (public.frais_modifiable(demande_id));
create policy "voir"      on public.frais_jours for select to authenticated using (exists (select 1 from public.frais_demandes d where d.id = demande_id));
create policy "ajouter"   on public.frais_jours for insert to authenticated with check (public.frais_modifiable(demande_id));
create policy "modifier"  on public.frais_jours for update to authenticated using (public.frais_modifiable(demande_id));
create policy "supprimer" on public.frais_jours for delete to authenticated using (public.frais_modifiable(demande_id));

-- ---------- Calcul des indemnités ----------
-- montant dû pour d km parcourus sur l'année, au barème donné
create or replace function public.frais_indemnite(d numeric, p_cv int, p_elec boolean, p_taux jsonb) returns numeric
language sql immutable set search_path = '' as $$
  select (case when d <= 5000 then d * (t ->> 0)::numeric
               when d <= 20000 then d * (t ->> 1)::numeric + (t ->> 2)::numeric
               else d * (t ->> 3)::numeric end) * (case when p_elec then 1.2 else 1 end)
  from (select p_taux -> least(7, greatest(3, p_cv))::text as t) x
$$;

-- ---------- Envoi par le salarié ----------
create or replace function public.frais_envoyer(p_demande uuid, p_certifie boolean) returns public.frais_demandes
language plpgsql security definer set search_path = '' as $$
declare
  moi public.frais_membres; d public.frais_demandes; v public.frais_vehicules; b jsonb; n int;
  avant numeric := 0; cumul numeric; deja numeric := 0; du numeric; j record;
  aujourdhui date := (now() at time zone 'Europe/Paris')::date;
begin
  select * into moi from public.frais_membres where id = public.frais_mon_id() for update;   -- un envoi à la fois par salarié
  if moi.id is null then raise exception 'Accès refusé.'; end if;
  select * into d from public.frais_demandes where id = p_demande and membre = moi.id for update;
  if d.id is null then raise exception 'Demande introuvable.'; end if;
  if d.statut not in ('brouillon', 'a_corriger') then raise exception 'Cette demande est déjà envoyée.'; end if;
  if p_certifie is not true then raise exception 'Cochez la case de certification avant d’envoyer.'; end if;

  if d.type = 'ndf' then
    select count(*), coalesce(sum(montant), 0) into n, d.total from public.frais_depenses where demande_id = d.id;
    if n = 0 then raise exception 'La note de frais est vide.'; end if;
    if exists (select 1 from public.frais_depenses e where e.demande_id = d.id and (e.justificatif is null or not exists
        (select 1 from storage.objects o where o.bucket_id = 'frais-justificatifs' and o.name = e.justificatif)))
      then raise exception 'Il manque un justificatif.'; end if;
    if exists (select 1 from public.frais_depenses where demande_id = d.id and (montant <= 0 or jour > aujourdhui))
      then raise exception 'Une dépense est incomplète : vérifiez la date et le montant.'; end if;
    if exists (select 1 from public.frais_depenses where demande_id = d.id and categorie = 'Repas d’affaires' and btrim(client) = '')
      then raise exception 'Indiquez le nom du client pour chaque repas.'; end if;
  else
    select count(*) into n from public.frais_jours where demande_id = d.id;
    if n = 0 then raise exception 'Aucun jour de trajet n’est coché.'; end if;
    if exists (select 1 from public.frais_jours where demande_id = d.id and (date_trunc('month', jour)::date <> d.mois or jour > aujourdhui))
      then raise exception 'Un jour de trajet est hors du mois ou dans le futur.'; end if;
    if exists (select 1 from public.frais_jours where demande_id = d.id and km_propose is not null and km <> km_propose and btrim(coalesce(ecart, '')) = '')
      then raise exception 'Indiquez pourquoi la distance a été modifiée.'; end if;
    select * into v from public.frais_vehicules where id = d.vehicule_id and membre = moi.id;
    if v.id is null then raise exception 'Ajoutez votre véhicule.'; end if;
    if v.carte_grise is null or not exists (select 1 from storage.objects o where o.bucket_id = 'frais-justificatifs' and o.name = v.carte_grise)
      then raise exception 'Ajoutez la carte grise du véhicule.'; end if;
    select taux into b from public.frais_bareme where annee <= extract(year from d.mois) order by annee desc limit 1;
    if b is null then raise exception 'Aucun barème pour cette année.'; end if;
    -- km déjà déclarés cette année avec ce véhicule (demandes envoyées, hors refus et corrections en cours)
    select coalesce(sum(total_km), 0) into avant from public.frais_demandes
      where membre = moi.id and type = 'km' and id <> d.id and vehicule_id = v.id
        and extract(year from mois) = extract(year from d.mois) and statut in ('envoyee', 'validee', 'remboursee');
    cumul := avant;
    -- arrondi sur le cumul : la somme des jours est toujours égale au total
    for j in select jour, km from public.frais_jours where demande_id = d.id order by jour loop
      cumul := cumul + j.km;
      du := round(public.frais_indemnite(cumul, v.cv, v.electrique, b) - public.frais_indemnite(avant, v.cv, v.electrique, b), 2);
      update public.frais_jours set montant = du - deja where demande_id = d.id and jour = j.jour;
      deja := du;
    end loop;
    d.total := deja; d.total_km := cumul - avant; d.cumul_avant := avant; d.taux := b;
    d.vehicule := jsonb_build_object('marque', v.marque, 'cv', v.cv, 'electrique', v.electrique, 'carte_grise', v.carte_grise, 'carte_grise_nom', v.carte_grise_nom);
  end if;

  update public.frais_demandes set statut = 'envoyee', total = d.total, total_km = d.total_km, cumul_avant = d.cumul_avant, taux = d.taux, vehicule = d.vehicule,
    certifie_par = btrim(moi.prenom || ' ' || moi.nom), envoyee_le = now(), commentaire = null, decidee_le = null, a_notifier = true
    where id = d.id returning * into d;
  return d;
end $$;

-- ---------- Décisions de l'administrateur ----------
create or replace function public.frais_decider(p_demande uuid, p_statut text, p_commentaire text default null) returns public.frais_demandes
language plpgsql security definer set search_path = '' as $$
declare d public.frais_demandes;
begin
  if not public.frais_est_admin() then raise exception 'Accès refusé.'; end if;
  select * into d from public.frais_demandes where id = p_demande for update;
  if d.id is null then raise exception 'Demande introuvable.'; end if;
  if not ((d.statut = 'envoyee' and p_statut in ('validee', 'refusee', 'a_corriger')) or (d.statut = 'validee' and p_statut in ('envoyee', 'a_corriger')))
    then raise exception 'Cette demande a changé entre-temps. Rechargez la page.'; end if;
  if p_statut in ('refusee', 'a_corriger') and btrim(coalesce(p_commentaire, '')) = '' then raise exception 'Expliquez votre décision au salarié.'; end if;
  update public.frais_demandes set statut = p_statut, commentaire = nullif(left(btrim(coalesce(p_commentaire, '')), 1000), ''), decidee_le = now(),
    a_notifier = (p_statut <> 'envoyee') where id = d.id returning * into d;
  return d;
end $$;

-- Un versement règle une ou plusieurs notes de frais d'un même salarié, ou un seul relevé km.
create or replace function public.frais_verser(p_demandes uuid[], p_date date) returns public.frais_versements
language plpgsql security definer set search_path = '' as $$
declare v public.frais_versements; n int; nm int; nt int; t text; m uuid; s numeric;
begin
  if not public.frais_est_admin() then raise exception 'Accès refusé.'; end if;
  if p_date is null or p_date < date '2020-01-01' or p_date > current_date + 60 then raise exception 'Indiquez la date du versement.'; end if;
  perform 1 from public.frais_demandes where id = any (p_demandes) order by id for update;
  select count(*), count(distinct membre), count(distinct type), min(type), min(membre::text)::uuid, sum(total) into n, nm, nt, t, m, s
    from public.frais_demandes where id = any (p_demandes) and statut = 'validee';
  if n = 0 or n <> (select count(distinct x) from unnest(p_demandes) x) then raise exception 'Une demande n’est plus à verser. Rechargez la page.'; end if;
  if nm > 1 or nt > 1 then raise exception 'Un versement concerne un seul salarié et un seul type de demande.'; end if;
  if t = 'km' and n > 1 then raise exception 'Un versement de frais km correspond à un seul relevé.'; end if;
  insert into public.frais_versements (membre, type, verse_le, total) values (m, t, p_date, s) returning * into v;
  update public.frais_demandes set statut = 'remboursee', versement_id = v.id, a_notifier = true where id = any (p_demandes);
  return v;
end $$;

create or replace function public.frais_annuler_versement(p_versement uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.frais_est_admin() then raise exception 'Accès refusé.'; end if;
  perform 1 from public.frais_versements where id = p_versement for update;
  if not found then raise exception 'Ce versement n’existe plus. Rechargez la page.'; end if;
  update public.frais_demandes set statut = 'validee', versement_id = null, a_notifier = false where versement_id = p_versement;
  delete from public.frais_versements where id = p_versement;
end $$;

-- fonctions réservées aux personnes connectées (chacune vérifie ensuite les droits)
do $$
declare f text;
begin
  foreach f in array array['frais_mon_id()', 'frais_est_admin()', 'frais_modifiable(uuid)', 'frais_fichier_verrouille(text)', 'frais_fichier_transmis(text)', 'frais_indemnite(numeric, int, boolean, jsonb)',
      'frais_envoyer(uuid, boolean)', 'frais_decider(uuid, text, text)', 'frais_verser(uuid[], date)', 'frais_annuler_versement(uuid)'] loop
    execute 'revoke all on function public.' || f || ' from public, anon';
    execute 'grant execute on function public.' || f || ' to authenticated, service_role';
  end loop;
end $$;

-- ---------- Justificatifs (stockage privé, 10 Mo par fichier) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('frais-justificatifs', 'frais-justificatifs', false, 10485760, array['image/jpeg', 'application/pdf'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "frais : deposer" on storage.objects;
drop policy if exists "frais : voir" on storage.objects;
drop policy if exists "frais : supprimer" on storage.objects;
create policy "frais : deposer" on storage.objects for insert to authenticated
  with check (bucket_id = 'frais-justificatifs' and (storage.foldername(name))[1] = (select auth.uid())::text and (select public.frais_mon_id()) is not null);
create policy "frais : voir" on storage.objects for select to authenticated
  using (bucket_id = 'frais-justificatifs' and (((storage.foldername(name))[1] = (select auth.uid())::text and (select public.frais_mon_id()) is not null) or ((select public.frais_est_admin()) and public.frais_fichier_transmis(name))));
create policy "frais : supprimer" on storage.objects for delete to authenticated
  using (bucket_id = 'frais-justificatifs' and (storage.foldername(name))[1] = (select auth.uid())::text and not public.frais_fichier_verrouille(name));

-- ---------- Documents confidentiels (suivi et bulletins de paie) ----------
-- Déposés par l'administrateur, visibles uniquement par leur destinataire et par lui.
-- Un seul suivi par salarié (le nouveau remplace l'ancien), un seul bulletin par mois.
create table if not exists public.frais_documents (
  id         uuid primary key default gen_random_uuid(),
  membre     uuid not null references public.frais_membres(id),
  type       text not null check (type in ('suivi', 'bulletin')),
  mois       date check (mois = date_trunc('month', mois)::date),
  fichier    text not null unique check (char_length(fichier) < 200),
  nom        text not null default '' check (char_length(nom) < 200),
  depose_le  timestamptz not null default now(),
  lu_le      timestamptz,
  a_notifier boolean not null default true,
  check ((type = 'bulletin') = (mois is not null))
);
create unique index if not exists frais_documents_suivi    on public.frais_documents (membre) where type = 'suivi';
create unique index if not exists frais_documents_bulletin on public.frais_documents (membre, mois) where type = 'bulletin';

-- lecture seule : les écritures passent toutes par les fonctions ci-dessous
alter table public.frais_documents enable row level security;
revoke all on public.frais_documents from anon, authenticated;
grant select on public.frais_documents to authenticated;
drop policy if exists "voir" on public.frais_documents;
create policy "voir" on public.frais_documents for select to authenticated using (membre = (select public.frais_mon_id()) or (select public.frais_est_admin()));

-- le fichier est déjà dans le stockage, dans le dossier du salarié ; renvoie { document, ancien } (ancien = fichier remplacé, à effacer)
create or replace function public.frais_deposer_document(p_membre uuid, p_type text, p_mois date, p_fichier text, p_nom text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare d public.frais_documents; v_ancien text;
begin
  if not public.frais_est_admin() then raise exception 'Accès refusé.'; end if;
  -- verrou sur le salarié : deux dépôts en même temps passent l'un après l'autre
  perform 1 from public.frais_membres where id = p_membre and role = 'salarie' and actif for update;
  if not found then raise exception 'Ce salarié n’a pas d’accès actif.'; end if;
  if coalesce(p_type, '') not in ('suivi', 'bulletin') then raise exception 'Type de document inconnu.'; end if;
  if p_type = 'bulletin' and (p_mois is null or p_mois < date '2020-01-01' or p_mois > current_date + 62) then raise exception 'Choisissez le mois du bulletin.'; end if;
  if p_fichier is null or split_part(p_fichier, '/', 1) <> p_membre::text
     or (p_type = 'bulletin' and p_fichier !~ '\.pdf$') or (p_type = 'suivi' and p_fichier !~ '\.(png|jpg)$')
     or not exists (select 1 from storage.objects o where o.bucket_id = 'frais-documents' and o.name = p_fichier)
    then raise exception 'Le fichier n’a pas été reçu. Recommencez.'; end if;
  delete from public.frais_documents where membre = p_membre and type = p_type and mois is not distinct from (case when p_type = 'bulletin' then date_trunc('month', p_mois)::date end)
    returning fichier into v_ancien;
  insert into public.frais_documents (membre, type, mois, fichier, nom)
    values (p_membre, p_type, case when p_type = 'bulletin' then date_trunc('month', p_mois)::date end, p_fichier, left(coalesce(p_nom, ''), 190)) returning * into d;
  return jsonb_build_object('document', to_jsonb(d), 'ancien', v_ancien);
end $$;

-- retire un document ; renvoie son fichier, que la page efface ensuite du stockage
create or replace function public.frais_retirer_document(p_document uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare f text;
begin
  if not public.frais_est_admin() then raise exception 'Accès refusé.'; end if;
  delete from public.frais_documents where id = p_document returning fichier into f;
  if f is null then raise exception 'Ce document n’existe plus. Rechargez la page.'; end if;
  return f;
end $$;

-- le salarié a ouvert son document
create or replace function public.frais_document_lu(p_document uuid) returns void
language sql security definer set search_path = '' as $$
  update public.frais_documents set lu_le = now() where id = p_document and membre = public.frais_mon_id() and lu_le is null
$$;

do $$
declare f text;
begin
  foreach f in array array['frais_deposer_document(uuid, text, date, text, text)', 'frais_retirer_document(uuid)', 'frais_document_lu(uuid)'] loop
    execute 'revoke all on function public.' || f || ' from public, anon';
    execute 'grant execute on function public.' || f || ' to authenticated, service_role';
  end loop;
end $$;

-- stockage privé, séparé des justificatifs
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('frais-documents', 'frais-documents', false, 10485760, array['application/pdf', 'image/png', 'image/jpeg'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "frais documents : deposer" on storage.objects;
drop policy if exists "frais documents : voir" on storage.objects;
drop policy if exists "frais documents : supprimer" on storage.objects;
create policy "frais documents : deposer" on storage.objects for insert to authenticated
  with check (bucket_id = 'frais-documents' and (select public.frais_est_admin()));
-- le salarié n'ouvre un fichier que si la table le lui attribue (les règles de frais_documents s'appliquent aussi ici)
create policy "frais documents : voir" on storage.objects for select to authenticated
  using (bucket_id = 'frais-documents' and ((select public.frais_est_admin())
    or exists (select 1 from public.frais_documents d where d.fichier = objects.name and d.membre = (select public.frais_mon_id()))));
-- un document encore en ligne ne peut pas être effacé par erreur : il faut d'abord le retirer
create policy "frais documents : supprimer" on storage.objects for delete to authenticated
  using (bucket_id = 'frais-documents' and (select public.frais_est_admin()) and not exists (select 1 from public.frais_documents d where d.fichier = objects.name));

-- ---------- Vérification automatique des justificatifs (notes de frais) ----------
-- L'Edge Function « frais-verifier » lit chaque justificatif et range ici ce qu'elle y a lu.
-- La comparaison avec la saisie du salarié se fait dans la page de l'administrateur, à 1 € près.
-- Lecture réservée à l'administrateur ; seule la fonction (clé serveur) écrit.
create table if not exists public.frais_verifs (
  depense_id   uuid primary key references public.frais_depenses(id) on delete cascade,
  justificatif text not null check (char_length(justificatif) < 300),   -- le fichier lu : un nouveau justificatif relance la lecture
  lisible      boolean not null,
  montant_lu   numeric(10,2) check (montant_lu >= 0 and montant_lu < 1000000),
  devise       text check (char_length(devise) <= 3),
  date_lue     date,
  commercant   text not null default '' check (char_length(commercant) < 120),
  remarque     text not null default '' check (char_length(remarque) < 300),
  verifie_le   timestamptz not null default now()
);
alter table public.frais_verifs enable row level security;
revoke all on public.frais_verifs from anon, authenticated;
grant select on public.frais_verifs to authenticated;
drop policy if exists "admin" on public.frais_verifs;
create policy "admin" on public.frais_verifs for select to authenticated using ((select public.frais_est_admin()));

notify pgrst, 'reload schema';
