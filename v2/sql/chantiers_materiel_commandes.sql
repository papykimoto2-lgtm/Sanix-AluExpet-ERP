-- ============================================================================
-- Sanix AluExpert ERP — Matériel de chantier et commandes de chantier (suivi)
-- ============================================================================
-- À exécuter AVANT chantier_materiel_historique.sql et materiel_fournisseur.sql. Idempotent.
-- Accès restreint aux comptes autorisés (est_utilisateur_autorise), pas à tout compte authentifié.
-- ============================================================================
create table if not exists public.chantier_materiel (
  id uuid primary key default gen_random_uuid(),
  projet_id uuid not null references public.projets(id) on delete cascade,
  ordre integer not null default 0,
  quantite numeric,
  code_article text,
  designation text not null,
  fournisseur text,
  prix_unitaire numeric,
  montant numeric generated always as (coalesce(quantite,1) * coalesce(prix_unitaire,0)) stored,
  statut_paiement text,
  date_paiement date,
  livraison text,
  source text,
  created_at timestamptz not null default now()
);
create index if not exists chantier_materiel_projet_idx on public.chantier_materiel (projet_id, ordre);
alter table public.chantier_materiel enable row level security;
drop policy if exists acces_comptes_autorises on public.chantier_materiel;
create policy acces_comptes_autorises on public.chantier_materiel for all to authenticated
  using (public.est_utilisateur_autorise()) with check (public.est_utilisateur_autorise());

create table if not exists public.commandes_chantier (
  id uuid primary key default gen_random_uuid(),
  ordre integer not null,
  date_commande date not null,
  date_estimee boolean not null default false,
  categorie text,
  n_facture text,
  client text,
  designation text not null,
  montant numeric,
  avance numeric,
  reste numeric,
  mode_paiement text,
  source text,
  created_at timestamptz not null default now()
);
create index if not exists commandes_chantier_date_idx on public.commandes_chantier (date_commande);
create index if not exists commandes_chantier_client_idx on public.commandes_chantier (client);
alter table public.commandes_chantier enable row level security;
drop policy if exists acces_comptes_autorises on public.commandes_chantier;
create policy acces_comptes_autorises on public.commandes_chantier for all to authenticated
  using (public.est_utilisateur_autorise()) with check (public.est_utilisateur_autorise());
