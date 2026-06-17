BEGIN;

WITH seed_users(email, telephone, nom, role, description, localisation) AS (
  VALUES
    ('admin1@fellaha.com', '+212666666661', 'Admin Principal', 'ADMIN', 'Administration FELLah', 'Casablanca'),
    ('admin2@fellaha.com', '+212666666662', 'Admin Support', 'ADMIN', 'Support dashboard', 'Rabat'),
    ('client@fellaha.com', '+212666666663', 'Client Demo', 'CLIENT', 'Acheteur demo', 'Agadir'),
    ('client.rabat@fellaha.com', '+212666666665', 'Nadia El Fassi', 'CLIENT', 'Restaurant bio et commandes régulières', 'Rabat'),
    ('client.casa@fellaha.com', '+212666666666', 'Youssef Benali', 'CLIENT', 'Acheteur de produits frais pour famille', 'Casablanca'),
    ('fellah@fellaha.com', '+212666666664', 'Fellah Demo', 'FELLAH', 'Producteur local demo', 'Souss-Massa, Agadir'),
    ('fellah.atlas@fellaha.com', '+212666666667', 'Coopérative Atlas', 'FELLAH', 'Coopérative de producteurs de pommes, miel et noix', 'Azrou, Fès-Meknès'),
    ('fellah.doukkala@fellaha.com', '+212666666668', 'Ferme Doukkala', 'FELLAH', 'Maraîchage raisonné et produits laitiers fermiers', 'El Jadida, Casablanca-Settat')
),
password_seed AS (
  SELECT COALESCE(
    (SELECT mot_de_passe_hash FROM utilisateur WHERE email = 'client@fellaha.com' LIMIT 1),
    '$2a$10$zeHwZ9EA1so24EEwqsxbv.TOINfOtW8kKWDA9RCDCNa4sslmL0tSm'
  ) AS hash
)
INSERT INTO utilisateur (
  email, telephone, nom, role, description, localisation, actif, date_creation, mot_de_passe_hash
)
SELECT
  u.email, u.telephone, u.nom, u.role, u.description, u.localisation, true,
  CASE WHEN u.role = 'ADMIN' THEN now() - interval '35 days' ELSE now() - interval '10 days' END,
  p.hash
FROM seed_users u
CROSS JOIN password_seed p
ON CONFLICT (email) DO UPDATE SET
  telephone = EXCLUDED.telephone,
  nom = EXCLUDED.nom,
  role = EXCLUDED.role,
  description = EXCLUDED.description,
  localisation = EXCLUDED.localisation,
  actif = true;

INSERT INTO categorie (nom, icone)
VALUES
  ('Légumes', '🥕'),
  ('Fruits', '🍊'),
  ('Aromatiques', '🌿'),
  ('Huiles', '🫒'),
  ('Miel', '🍯'),
  ('Céréales', '🌾'),
  ('Produits laitiers', '🧀')
ON CONFLICT (nom) DO UPDATE SET icone = EXCLUDED.icone;

WITH seed_products(nom, description, prix, unite, quantite, statut, fellah_email, categorie_nom, age_days) AS (
  VALUES
    ('Tomates cerises', 'Tomates cerises fraîches produites à Agadir.', 18.00, 'KG', 120, 'ACTIF', 'fellah@fellaha.com', 'Légumes', 6),
    ('Oranges locales', 'Oranges de saison, douces et juteuses.', 12.00, 'KG', 200, 'ACTIF', 'fellah@fellaha.com', 'Fruits', 8),
    ('Menthe fraîche', 'Bottes de menthe fraîche pour thé et cuisine.', 4.00, 'BOTTE', 80, 'ACTIF', 'fellah@fellaha.com', 'Aromatiques', 5),
    ('Pommes de montagne', 'Pommes croquantes cultivées dans les vergers d''Azrou.', 16.00, 'KG', 180, 'ACTIF', 'fellah.atlas@fellaha.com', 'Fruits', 12),
    ('Miel de thym', 'Miel naturel de thym récolté en montagne.', 95.00, 'UNITE', 45, 'ACTIF', 'fellah.atlas@fellaha.com', 'Miel', 20),
    ('Noix décortiquées', 'Noix de l''Atlas triées à la main.', 70.00, 'KG', 60, 'ACTIF', 'fellah.atlas@fellaha.com', 'Fruits', 15),
    ('Pommes de terre nouvelles', 'Pommes de terre nouvelles de Doukkala.', 7.50, 'KG', 450, 'ACTIF', 'fellah.doukkala@fellaha.com', 'Légumes', 3),
    ('Lait fermier', 'Lait frais pasteurisé, livraison le matin.', 9.00, 'LITRE', 120, 'ACTIF', 'fellah.doukkala@fellaha.com', 'Produits laitiers', 4),
    ('Huile d''olive extra vierge', 'Huile d''olive pressée à froid, bouteille 1L.', 85.00, 'LITRE', 75, 'ACTIF', 'fellah@fellaha.com', 'Huiles', 24),
    ('Couscous de blé dur', 'Couscous artisanal roulé à la main.', 28.00, 'KG', 95, 'ACTIF', 'fellah.doukkala@fellaha.com', 'Céréales', 18),
    ('Coriandre fraîche', 'Bottes de coriandre fraîchement coupées.', 3.50, 'BOTTE', 0, 'EPUISE', 'fellah@fellaha.com', 'Aromatiques', 2)
),
resolved AS (
  SELECT sp.*, u.id AS fellah_id, c.id AS categorie_id
  FROM seed_products sp
  JOIN utilisateur u ON u.email = sp.fellah_email
  JOIN categorie c ON c.nom = sp.categorie_nom
),
updated AS (
  UPDATE produit p
  SET description = r.description,
      prix = r.prix,
      unite = r.unite,
      quantite_disponible = r.quantite,
      statut = r.statut,
      fellah_id = r.fellah_id,
      categorie_id = r.categorie_id
  FROM resolved r
  WHERE lower(p.nom) = lower(r.nom)
  RETURNING p.nom
)
INSERT INTO produit (
  nom, description, prix, unite, quantite_disponible, statut, fellah_id, categorie_id, date_creation
)
SELECT r.nom, r.description, r.prix, r.unite, r.quantite, r.statut, r.fellah_id, r.categorie_id,
       now() - (r.age_days || ' days')::interval
FROM resolved r
WHERE NOT EXISTS (SELECT 1 FROM updated u WHERE lower(u.nom) = lower(r.nom));

WITH seed_orders(numero, client_email, fellah_email, statut, adresse, ville, produit_nom, quantite, age_days) AS (
  VALUES
    ('CMD-DEMO-001', 'client@fellaha.com', 'fellah@fellaha.com', 'EN_ATTENTE', 'Quartier Talborjt, rue 12', 'Agadir', 'Tomates cerises', 2, 0),
    ('CMD-DEMO-002', 'client@fellaha.com', 'fellah@fellaha.com', 'ACCEPTEE', 'Avenue Hassan II', 'Agadir', 'Oranges locales', 3, 1),
    ('CMD-DEMO-003', 'client.rabat@fellaha.com', 'fellah.atlas@fellaha.com', 'LIVREE', 'Hay Riad, avenue Annakhil', 'Rabat', 'Miel de thym', 1, 2),
    ('CMD-DEMO-004', 'client.casa@fellaha.com', 'fellah.doukkala@fellaha.com', 'EXPEDIEE', 'Maarif, rue Socrate', 'Casablanca', 'Pommes de terre nouvelles', 8, 3),
    ('CMD-DEMO-005', 'client.rabat@fellaha.com', 'fellah@fellaha.com', 'ANNULEE', 'Agdal, rue Oued Sebou', 'Rabat', 'Huile d''olive extra vierge', 1, 4),
    ('CMD-DEMO-006', 'client.casa@fellaha.com', 'fellah.atlas@fellaha.com', 'ACCEPTEE', 'Ain Diab, boulevard de l''Océan', 'Casablanca', 'Pommes de montagne', 5, 5),
    ('CMD-DEMO-007', 'client@fellaha.com', 'fellah.doukkala@fellaha.com', 'LIVREE', 'Quartier Dakhla', 'Agadir', 'Lait fermier', 6, 7),
    ('CMD-DEMO-008', 'client.rabat@fellaha.com', 'fellah.doukkala@fellaha.com', 'REFUSEE', 'Souissi, rue des Zaers', 'Rabat', 'Couscous de blé dur', 2, 9),
    ('CMD-DEMO-009', 'client.casa@fellaha.com', 'fellah@fellaha.com', 'LIVREE', 'Sidi Maarouf', 'Casablanca', 'Menthe fraîche', 8, 11),
    ('CMD-DEMO-010', 'client@fellaha.com', 'fellah.atlas@fellaha.com', 'EN_ATTENTE', 'Cité Suisse', 'Agadir', 'Noix décortiquées', 1, 15),
    ('CMD-DEMO-011', 'client.rabat@fellaha.com', 'fellah@fellaha.com', 'LIVREE', 'Avenue Mohammed V', 'Rabat', 'Tomates cerises', 4, 20),
    ('CMD-DEMO-012', 'client.casa@fellaha.com', 'fellah.doukkala@fellaha.com', 'ACCEPTEE', 'Bourgogne', 'Casablanca', 'Pommes de terre nouvelles', 12, 27)
),
resolved AS (
  SELECT so.*,
         c.id AS client_id,
         f.id AS fellah_id,
         p.id AS produit_id,
         p.prix AS prix_unitaire,
         p.prix * so.quantite AS total,
         now() - (so.age_days || ' days')::interval AS created_at
  FROM seed_orders so
  JOIN utilisateur c ON c.email = so.client_email
  JOIN utilisateur f ON f.email = so.fellah_email
  JOIN produit p ON lower(p.nom) = lower(so.produit_nom)
),
upserted AS (
  INSERT INTO commande (
    numero, client_id, fellah_id, statut, adresse_livraison, ville_livraison,
    montant_total, date_creation, date_acceptation, date_livraison, motif_refus
  )
  SELECT numero, client_id, fellah_id, statut, adresse, ville, total, created_at,
         CASE WHEN statut IN ('ACCEPTEE', 'EXPEDIEE', 'LIVREE') THEN created_at + interval '4 hours' ELSE NULL END,
         CASE WHEN statut = 'LIVREE' THEN created_at + interval '1 day' ELSE NULL END,
         CASE WHEN statut = 'REFUSEE' THEN 'Stock insuffisant pour cette commande demo' ELSE NULL END
  FROM resolved
  ON CONFLICT (numero) DO UPDATE SET
    client_id = EXCLUDED.client_id,
    fellah_id = EXCLUDED.fellah_id,
    statut = EXCLUDED.statut,
    adresse_livraison = EXCLUDED.adresse_livraison,
    ville_livraison = EXCLUDED.ville_livraison,
    montant_total = EXCLUDED.montant_total,
    date_acceptation = EXCLUDED.date_acceptation,
    date_livraison = EXCLUDED.date_livraison,
    motif_refus = EXCLUDED.motif_refus
  RETURNING id, numero
),
deleted_lines AS (
  DELETE FROM ligne_commande lc
  USING upserted u
  WHERE lc.commande_id = u.id
)
INSERT INTO ligne_commande (commande_id, produit_id, quantite, prix_unitaire, sous_total)
SELECT u.id, r.produit_id, r.quantite, r.prix_unitaire, r.total
FROM resolved r
JOIN upserted u ON u.numero = r.numero;

WITH seed_reviews(client_email, produit_nom, note, commentaire) AS (
  VALUES
    ('client@fellaha.com', 'Tomates cerises', 5, 'Très fraîches, parfaites pour la salade.'),
    ('client.rabat@fellaha.com', 'Miel de thym', 5, 'Excellent miel, goût authentique.'),
    ('client.casa@fellaha.com', 'Pommes de terre nouvelles', 4, 'Bon calibre et livraison rapide.'),
    ('client@fellaha.com', 'Lait fermier', 4, 'Produit frais, emballage correct.'),
    ('client.rabat@fellaha.com', 'Huile d''olive extra vierge', 5, 'Très bonne huile d''olive.'),
    ('client.casa@fellaha.com', 'Pommes de montagne', 4, 'Pommes croquantes et bien conservées.')
)
INSERT INTO avis_produit (client_id, produit_id, note, commentaire, date_creation)
SELECT u.id, p.id, r.note, r.commentaire, now() - interval '3 days'
FROM seed_reviews r
JOIN utilisateur u ON u.email = r.client_email
JOIN produit p ON lower(p.nom) = lower(r.produit_nom)
ON CONFLICT (client_id, produit_id) DO UPDATE SET
  note = EXCLUDED.note,
  commentaire = EXCLUDED.commentaire;

DELETE FROM notification_admin
WHERE titre IN ('Nouvelle commande client', 'Commande expédiée', 'Commande livrée', 'Stock à surveiller');

INSERT INTO notification_admin (type, titre, message, ref_id, lu, date_creation)
VALUES
  ('ORDER', 'Nouvelle commande client', 'CMD-DEMO-001 attend la validation du fellah.', (SELECT id FROM commande WHERE numero = 'CMD-DEMO-001'), false, now() - interval '2 hours'),
  ('ORDER', 'Commande expédiée', 'CMD-DEMO-004 est en cours de livraison vers Casablanca.', (SELECT id FROM commande WHERE numero = 'CMD-DEMO-004'), false, now() - interval '6 hours'),
  ('ORDER', 'Commande livrée', 'CMD-DEMO-003 a été livrée avec succès.', (SELECT id FROM commande WHERE numero = 'CMD-DEMO-003'), true, now() - interval '18 hours'),
  ('REPORT', 'Stock à surveiller', 'Coriandre fraîche est épuisée et doit être réapprovisionnée.', (SELECT id FROM produit WHERE nom = 'Coriandre fraîche'), false, now() - interval '1 day');

COMMIT;
