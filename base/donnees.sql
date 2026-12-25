
update niveaux set id = md5('niveau' || code)::uuid;
delete from niveaux where code = 'M2';
insert into niveaux (id, code, libelle, type_semaine, ordre) values (md5('niveauL1 THIES')::uuid,'L1 THIES','LICENCE 1 THIES','LUN-SAM',20),(md5('niveauL1 ZIGUINCHOR')::uuid,'L1 ZIGUINCHOR','LICENCE 1 ZIGUINCHOR','LUN-SAM',21);
insert into profil_niveaux select p.id, n.id from profils p, niveaux n where p.role = 'ASSISTANT' and n.code in ('L1','L2','L1 THIES');
create temp table lun as select date_trunc('week', current_date)::date j;
insert into semestres (niveau_id, annee, nom, date_debut, date_fin, ordre)
 select n.id, a, 'SEMESTRE 1', case when code = 'L2' then j + 21 else j - 35 end, case when code = 'L2' then j + 124 else j + 40 end, 1
 from niveaux n, lun, (select case when extract(month from current_date) >= 8 then extract(year from current_date) || '-' || extract(year from current_date) + 1 else extract(year from current_date) - 1 || '-' || extract(year from current_date) end a) x;
insert into groupes (niveau_id, nom) select id, 'GROUPE A' from niveaux union all select id, 'GROUPE B' from niveaux where code = 'L1';
insert into profs (id, civilite, nom, prenom, jeton) select md5('prof' || nom)::uuid, c, nom, pre, md5('lien' || nom)::uuid from (values
 ('Mme','ADJOVI','CARINE'),('M.','MENSAH','DANIEL'),('Mme','KOUADIO','ESTELLE'),('M.','ZINSOU','MARC'),('Mme','BONI','ALINE'),('M.','AGBODJI','SERGE'),('Mme','TCHALLA','RUTH')) v(c, nom, pre);

delete from salles;
insert into salles (nom, lieu, capacite, equipement) values ('AMPHI A','BATIMENT 1',180,'Vidéoprojecteur, sonorisation'),('AMPHI B','BATIMENT 1',120,'Vidéoprojecteur'),('SALLE 11','BATIMENT 1',50,''),('SALLE 12','BATIMENT 1',50,''),
 ('SALLE 21','BATIMENT 2',60,'Vidéoprojecteur'),('SALLE INFORMATIQUE','BATIMENT 2',40,'40 ordinateurs'),('SALLE 1','THIES',60,''),('SALLE 2','THIES',45,''),('SALLE 1','ZIGUINCHOR',60,''),('SALLE 2','ZIGUINCHOR',45,'');

create temp table d (niv text, grp text, mod text, prof text, fil text, vol int, eff int, k int, deb time, fin time, salle text, lieu text);
insert into d values
 ('L1','GROUPE A','INTRODUCTION AU DROIT','ADJOVI','CG-BAF, MC, TL-CI',30,140,0,'08:00','11:00','AMPHI A','BATIMENT 1'),
 ('L1','GROUPE A','COMPTABILITE GENERALE','MENSAH','CG-BAF',30,48,0,'11:00','14:00','SALLE 11','BATIMENT 1'),
 ('L1','GROUPE A','MARKETING FONDAMENTAL','KOUADIO','MC',30,44,0,'11:00','14:00','SALLE 12','BATIMENT 1'),
 ('L1','GROUPE A','LOGISTIQUE','AGBODJI','TL-CI',30,48,0,'11:00','14:00','SALLE 21','BATIMENT 2'),
 ('L1','GROUPE A','ANGLAIS DES AFFAIRES','BONI','CG-BAF, MC, TL-CI',30,140,2,'08:00','11:00','AMPHI A','BATIMENT 1'),
 ('L1','GROUPE A','INFORMATIQUE DE GESTION','ZINSOU','CG-BAF',20,40,3,'08:00','10:00','SALLE INFORMATIQUE','BATIMENT 2'),
 ('L1','GROUPE A','TECHNIQUES DE COMMUNICATION','KOUADIO','MC',20,44,3,'08:00','10:00','SALLE 12','BATIMENT 1'),
 ('L1','GROUPE A','ECONOMIE GENERALE','TCHALLA','TL-CI',20,48,3,'08:00','10:00','SALLE 21','BATIMENT 2'),
 ('L1','GROUPE B','INTRODUCTION AU DROIT','ADJOVI','TL-CI',30,52,1,'08:00','11:00','SALLE 21','BATIMENT 2'),
 ('L1','GROUPE B','ECONOMIE GENERALE','TCHALLA','TL-CI',20,52,2,'11:00','13:00','SALLE 21','BATIMENT 2'),
 ('L1','GROUPE B','ANGLAIS DES AFFAIRES','BONI','TL-CI',30,52,4,'08:00','11:00','SALLE 21','BATIMENT 2'),
 ('L3','GROUPE A','CREATION D''ENTREPRISE','MENSAH','CG-BAF, MC',30,90,1,'17:00','20:00','AMPHI B','BATIMENT 1'),
 ('L3','GROUPE A','DROIT DU TRAVAIL','ADJOVI','CG-BAF, MC',20,90,2,'17:00','19:00','AMPHI B','BATIMENT 1'),
 ('L3','GROUPE A','ETUDES DE MARCHE','KOUADIO','MC',30,42,3,'17:00','20:00','SALLE 12','BATIMENT 1'),
 ('M1','GROUPE A','GESTION DE PROJET','ZINSOU','TC',20,60,5,'09:00','14:00','AMPHI B','BATIMENT 1'),
 ('M1','GROUPE A','MANAGEMENT STRATEGIQUE','TCHALLA','TC',20,60,6,'09:00','14:00','AMPHI B','BATIMENT 1'),
 ('L1 THIES','GROUPE A','INTRODUCTION AU DROIT','AGBODJI','CG-BAF',30,38,3,'08:00','11:00','SALLE 1','THIES'),
 ('L1 THIES','GROUPE A','ANGLAIS DES AFFAIRES','BONI','CG-BAF',30,38,3,'11:00','14:00','SALLE 1','THIES'),
 ('L1 ZIGUINCHOR','GROUPE A','COMPTABILITE GENERALE','MENSAH','CG-BAF',30,35,4,'08:00','11:00','SALLE 1','ZIGUINCHOR'),
 ('L1 ZIGUINCHOR','GROUPE A','ANGLAIS DES AFFAIRES','BONI','CG-BAF',30,35,5,'08:00','11:00','SALLE 1','ZIGUINCHOR');
insert into d (niv, grp, mod, prof, fil, vol, eff) values
 ('L2','GROUPE A','FISCALITE DES ENTREPRISES','MENSAH','CG-BAF',30,46),('L2','GROUPE A','FISCALITE DES ENTREPRISES','MENSAH','TL-CI',20,40),
 ('L2','GROUPE A','COMPTABILITE ANALYTIQUE','MENSAH','CG-BAF',30,46),('L2','GROUPE A','MARKETING DIGITAL','KOUADIO','MC',30,38),('L2','GROUPE A','COMMUNICATION DE CRISE','KOUADIO','MC',20,38),
 ('L2','GROUPE A','GESTION DES STOCKS','AGBODJI','TL-CI',30,40),('L2','GROUPE A','STATISTIQUES','ZINSOU','CG-BAF',20,46),('L2','GROUPE A','STATISTIQUES','ZINSOU','TL-CI',20,40),
 ('L2','GROUPE A','ANGLAIS PROFESSIONNEL','BONI','CG-BAF',30,46),('L2','GROUPE A','ANGLAIS PROFESSIONNEL','BONI','MC',30,38),('L2','GROUPE A','ANGLAIS PROFESSIONNEL','BONI','TL-CI',30,40);
insert into modules (id, intitule, volume_defaut) select md5('module' || mod)::uuid, mod, max(vol) from d group by mod;
insert into affectations (id, semestre_id, groupe_id, module_id, prof_id, filieres, volume, heures_seance, effectif)
 select md5(niv || grp || mod || fil)::uuid, s.id, g.id, m.id, p.id, fil, vol, coalesce(extract(epoch from d.fin - deb) / 3600, 3), eff
 from d join niveaux n on n.code = niv join semestres s on s.niveau_id = n.id join groupes g on g.niveau_id = n.id and g.nom = grp join modules m on m.intitule = mod join profs p on p.nom = prof;
insert into creneaux (affectation_id, jour, debut, fin, salle_id, publie)
 select md5(niv || grp || mod || fil)::uuid, j - 35 + k + 7 * i, deb, d.fin, r.id, true
 from d cross join lun join salles r on r.nom = salle and r.lieu = d.lieu, lateral generate_series(0, ceil(vol / (extract(epoch from d.fin - deb) / 3600))::int - 1) i where deb is not null;

create temp table e as select c.id, c.jour, m.intitule as mod, c.affectation_id, c.salle_id, lun.j from creneaux c join lun on true join affectations a on a.id = c.affectation_id join modules m on m.id = a.module_id
  join groupes g on g.id = a.groupe_id and g.nom = 'GROUPE A' join niveaux n on n.id = g.niveau_id and n.code = 'L1';
update creneaux set statut = 'DEPROGRAMME', motif = 'professeur en déplacement' where id = (select id from e where mod = 'COMPTABILITE GENERALE' and jour = j + 7);
insert into creneaux (affectation_id, jour, debut, fin, salle_id, type, publie) select affectation_id, j + 12, '08:00', '11:00', salle_id, 'RATTRAPAGE', true from e where mod = 'COMPTABILITE GENERALE' and jour = j + 7;
update creneaux set jour_initial = jour, debut_initial = debut, jour = jour + 2, debut = '14:00', fin = '17:00' where id = (select id from e where mod = 'ANGLAIS DES AFFAIRES' and jour = j + 9);
update creneaux set type = 'EVALUATION' where id = (select id from e where mod = 'INFORMATIQUE DE GESTION' and jour = j + 10);
update creneaux set type = 'EXAMEN' where id = (select id from e where mod = 'INTRODUCTION AU DROIT' and jour = j + 28);
drop table e;

insert into disponibilites (prof_id, plages, note, par_prof) select md5('prof' || nom)::uuid, p::jsonb, note, true from (values
 ('MENSAH','[{"j":2,"d":"08:00","f":"17:00"},{"j":3,"d":"08:00","f":"14:00"}]','Pas de cours le vendredi à Dakar.'),
 ('KOUADIO','[{"j":1,"d":"08:00","f":"14:00"},{"j":4,"d":"08:00","f":"14:00"}]',''),
 ('ZINSOU','[{"j":0,"d":"08:00","f":"17:00"},{"j":4,"d":"11:00","f":"17:00"}]',''),
 ('BONI','[{"j":0,"d":"08:00","f":"17:00"},{"j":1,"d":"08:00","f":"17:00"}]','')) v(nom, p, note);

create temp table c (mod text, i int, contenu text, objectif text);
insert into c values
 ('INTRODUCTION AU DROIT',0,'Présentation du cours. Définition et caractères de la règle de droit.','Distinguer la règle de droit des autres règles.'),('INTRODUCTION AU DROIT',1,'Les sources du droit : loi, coutume, jurisprudence.','Classer les sources du droit.'),('INTRODUCTION AU DROIT',2,'La hiérarchie des normes. Exercice d''application.','Appliquer la hiérarchie des normes.'),('INTRODUCTION AU DROIT',3,'L''organisation judiciaire.','Identifier la juridiction compétente.'),('INTRODUCTION AU DROIT',4,'Les droits subjectifs et leur preuve.','Connaître les modes de preuve.'),
 ('COMPTABILITE GENERALE',0,'Rôle de la comptabilité. Notion de patrimoine.','Comprendre le patrimoine de l''entreprise.'),('COMPTABILITE GENERALE',1,'Le bilan : actif et passif.','Dresser un bilan simple.'),('COMPTABILITE GENERALE',2,'Les comptes et la partie double.','Passer une écriture équilibrée.'),('COMPTABILITE GENERALE',3,'Le compte de résultat.','Déterminer le résultat.'),('COMPTABILITE GENERALE',4,'Le journal et le grand livre. Travaux dirigés.','Tenir un journal.'),
 ('MARKETING FONDAMENTAL',0,'Naissance et évolution du marketing.','Situer le rôle du marketing.'),('MARKETING FONDAMENTAL',1,'L''étude de marché : méthodes et sources.','Préparer un questionnaire.'),('MARKETING FONDAMENTAL',2,'Le comportement du consommateur.','Expliquer une décision d''achat.'),('MARKETING FONDAMENTAL',3,'Segmentation, ciblage et positionnement.','Segmenter un marché.'),('MARKETING FONDAMENTAL',4,'Le produit et la marque.','Construire une fiche produit.'),
 ('LOGISTIQUE',0,'Définition et enjeux de la logistique.','Décrire une chaîne logistique.'),('LOGISTIQUE',1,'','Cours annulé'),('LOGISTIQUE',2,'Les flux physiques et les flux d''information.','Représenter les flux d''une entreprise.'),('LOGISTIQUE',3,'','Cours annulé'),('LOGISTIQUE',4,'L''entreposage.','Organiser un entrepôt.'),
 ('ANGLAIS DES AFFAIRES',0,'Se présenter et présenter son entreprise.','S''exprimer deux minutes sans notes.'),('ANGLAIS DES AFFAIRES',1,'Le vocabulaire de la réunion.','Participer à une réunion.'),('ANGLAIS DES AFFAIRES',2,'Rédiger un courrier électronique professionnel.','Écrire un message clair.'),('ANGLAIS DES AFFAIRES',3,'L''entretien téléphonique. Jeux de rôle.','Prendre un rendez-vous.'),('ANGLAIS DES AFFAIRES',4,'Présenter des chiffres.','Commenter un graphique.'),
 ('INFORMATIQUE DE GESTION',0,'Prise en main du tableur.','Saisir et mettre en forme.'),('INFORMATIQUE DE GESTION',1,'Les formules et les références.','Utiliser une référence absolue.'),('INFORMATIQUE DE GESTION',2,'Les fonctions logiques.','Écrire une condition.'),('INFORMATIQUE DE GESTION',3,'Les tableaux croisés.','Résumer une liste.'),('INFORMATIQUE DE GESTION',4,'Travaux pratiques notés.','Évaluer les acquis.'),
 ('TECHNIQUES DE COMMUNICATION',0,'Le schéma de la communication.','Repérer les obstacles.'),('TECHNIQUES DE COMMUNICATION',1,'La prise de parole.','Structurer un exposé.'),('TECHNIQUES DE COMMUNICATION',2,'L''écoute active.','Reformuler un propos.'),('TECHNIQUES DE COMMUNICATION',3,'Le compte rendu.','Rédiger un compte rendu.'),('TECHNIQUES DE COMMUNICATION',4,'La note de service.','Rédiger une note.'),
 ('ECONOMIE GENERALE',0,'Objet de la science économique.','Définir les agents économiques.'),('ECONOMIE GENERALE',1,'Le circuit économique.','Lire un circuit.'),('ECONOMIE GENERALE',2,'L''offre et la demande.','Trouver un prix d''équilibre.'),('ECONOMIE GENERALE',3,'La production.','Calculer une productivité.'),('ECONOMIE GENERALE',4,'La monnaie et le financement.','Distinguer les financements.');
insert into seances (affectation_id, semaine, jour, type, heures, contenu, objectif, obs_prof, obs_classe, presents, effectif, prof_le)
 select a.id, j - 35 + 7 * i, j - 35 + 7 * i + k, case when contenu = '' then 'ANNULE' when i = 0 then 'PRISE DE CONTACT' when contenu like '%noté%' then 'EVALUATION' else 'COURS' end, case when contenu = '' then 0 else a.heures_seance end,
  coalesce(nullif(contenu, ''), 'COURS ANNULE'), case when contenu = '' then '' else objectif end, 'NEANT', 'NEANT', case when contenu <> '' then a.effectif - 4 - (i * 3 + k * 5) % 9 end, case when contenu <> '' then a.effectif end, case when contenu <> '' then now() - interval '7 days' * (5 - i) end
 from c cross join lun join d on d.mod = c.mod and d.niv = 'L1' and d.grp = 'GROUPE A' join affectations a on a.id = md5('L1' || 'GROUPE A' || c.mod || d.fil)::uuid;
insert into semaines (niveau_id, semaine, statut) select md5('niveauL1')::uuid, j - 35 + 7 * i, case when i < 3 then 'VERIFIEE' when i = 3 then 'A_CORRIGER' else 'SOUMISE' end from lun, generate_series(0, 4) i;
update semaines set commentaire = 'Préciser le motif de l''annulation du cours de logistique.' where statut = 'A_CORRIGER';
insert into exercices (affectation_id, type, titre, consigne, echeance, par_prof) select md5('L1' || 'GROUPE A' || m || f)::uuid, t, ti, co, current_date + e, true from (values
 ('COMPTABILITE GENERALE','CG-BAF','DEVOIR','Dresser le bilan d''une petite entreprise','Travail individuel, à rendre en début de séance.',6),('ANGLAIS DES AFFAIRES','CG-BAF, MC, TL-CI','EXERCICE','Écrire un message de prise de rendez-vous','Dix lignes au maximum.',9),('INTRODUCTION AU DROIT','CG-BAF, MC, TL-CI','DEVOIR','Commenter une décision de justice','Par groupes de trois.',13),
 ('COMPTABILITE GENERALE','CG-BAF','EXERCICE','Classer dix opérations en charges et produits','Entraînement, sans note.',null),('INTRODUCTION AU DROIT','CG-BAF, MC, TL-CI','SUPPORT','Plan du cours','Les six chapitres du module.',null)) v(m, f, t, ti, co, e);
drop table d, c, lun;
update profils set email = split_part(email, '@', 1) || '@votre-ecole.example';
