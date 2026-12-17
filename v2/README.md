# Sanix AluExpert ERP — v2 (démo)

Version évoluée d'AluExpert, basée sur le socle ERP de 100 % INOX : Supabase (Postgres + RLS + Auth + Edge Functions),
ventes comptoir + ticket Z, caisse avec circuit de validation, achats / réceptions, dépôts & transferts, inventaires,
comptabilité SYSCOHADA révisée, portail client, site vitrine. L'application historique à la racine du dépôt reste intacte.

## Installation (projet Supabase dédié à la démo)
1. Créer un projet Supabase « AluExpert Démo » (ne jamais utiliser le projet de production).
2. SQL Editor : exécuter `sql/00_installation_complete.sql`, puis dans l'ordre `sql/demo/01_base.sql` … `06_portail_divers.sql`
   (le script 01 refuse de s'exécuter si la base contient déjà des clients/projets).
3. Déployer les Edge Functions de `supabase/functions` (`connexion` avec verify_jwt = false, `gestion-utilisateurs`, `fne-proxy`).
4. Copier `config.example.js` en `config.js` avec l'URL et la clé publishable du projet.
5. Déployer le dossier `v2/` (Vercel, dossier racine = `v2`).

## Comptes de démonstration (mot de passe : `Demo@2026`)
| Identifiant | E-mail | Rôle |
|---|---|---|
| demo | demo@aluexpert.ci | Direction |
| commercial | commercial@aluexpert.ci | Commercial |
| caisse | caisse@aluexpert.ci | Caissier |
| compta | compta@aluexpert.ci | Comptable |
| manager | manager@aluexpert.ci | Manager |

## Jeu de données (`sql/demo/`)
01 base (utilisateurs, clients, fournisseurs, catalogue, paramètres) · 02 stock & achats · 03 chantiers, devis, factures, paiements ·
04 caisse, comptoir, ticket Z · 05 comptabilité (69 écritures équilibrées) · 06 vitrine, invitations, journal de connexion.
Le jeu est généré via les fonctions métier de l'application (stock, ventes, réceptions…), donc cohérent de bout en bout.

## Mise à niveau (report des évolutions Beda Alu — déc. 2026)
Installation neuve : `00_installation_complete.sql` suffit pour le socle ; appliquer ensuite, dans l'ordre, les migrations ci-dessous (idempotentes).
Installation existante : n'exécuter que celles non encore appliquées.
1. Chantiers : `chantiers_materiel_commandes` (nouveau, à exécuter en premier), `projets_n_facture`, `projets_montant_marche`, `type_chantier`, `type_chantier_auto`, `type_chantier_regles_mots`, `caisse_type_chantier`
2. Caisse : `caisse_rattachement_auto`, `caisse_rattachement_auto_v2`, `caisse_rattachement_validation`, `caisse_transferts_historique`, `caisse_historiques_a_verifier`, `caisse_previsions`, `caisse_budgets`, `v_caisse_mensuel`, `v_caisse_sorties_mensuel`
3. Matériel / stock : `materiel_fournisseur`, `chantier_materiel_historique`, `recalcul_dates_paiement_materiel`, `mouvements_stock_modification`, `v_depenses_chantier`, `2026_12_11_consommations_stock_historiques`, `2026_12_11_imputation_stock_chantiers`
4. Factures : `modifications_facture`, `modifications_facture_annulation`, `modifications_facture_montant`
5. Validations : `validation_par_utilisateur`, `validation_durcissement`, `validations_temps_reel`
6. Comptabilité : `caisse_ventilation_syscohada`, `caisse_qualifier_motifs`, `caisse_ventiler_comptes`, `caisse_ventiler_confiance_haute`, `caisse_ventiler_vers`, `compta_agregats_serveur`, `compta_balance_tiers`, `compta_anciennete_tiers`, `compta_controles`, `compta_integrite`, `compta_audit`, `compta_visa`, `compta_revue_lots`, `compta_rls_durcir`, `compta_import_ventes`, `compta_reclasser_422`, `compta_reclasser_585`

Nouveautés front : pagination automatique (>1000 lignes), temps réel des validations, plafond de validation par utilisateur, stockage local chiffré, recherche Ctrl+K, onglets stock persistants, suivi chantier paginé, budget prévisionnel de caisse, comptabilité par étapes, import des ventes, relevés tiers. Service worker : cache après 4 s si connexion instable.
`scripts/import_fiches_suivi.py` : import des fiches de suivi chantier (outil de reprise, optionnel).

### Déploiement 100% INOX (déc. 2026)
Appliqué sur le projet Supabase de 100% INOX, sans toucher aux données : tables `chantier_materiel`, `commandes_chantier` + 44 migrations, en excluant les scripts de reprise de données (`compta_reclasser_422`, `compta_reclasser_585`, `recalcul_dates_paiement_materiel`) et la ligne de requalification en masse de `caisse_type_chantier.sql`.
Politiques d'accès des nouvelles tables limitées à `est_utilisateur_autorise()`.
