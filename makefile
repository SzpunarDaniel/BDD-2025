creation :
	psql projetbd -c "\i tables.sql"
peuplement :
	./insert.sh
requete :
	psql projetbd -c "\i requetes.sql"

all : setup peuplement requete

presentation :
	EXECUTE evenement_a_venir(1);
	EXECUTE all_match;
	EXECUTE evenement_moins_trentre_ans;
	EXECUTE moyenne_tranche_age;
	EXECUTE evenement_prix_inferieur;
	EXECUTE presque_capacite_max;
	EXECUTE meilleur_rapport;
	EXECUTE fantome;
	EXECUTE interesse_meme_tag_a;
	EXECUTE interesse_meme_tag_b;
	EXECUTE nb_date_naissance_a;
	EXECUTE nb_date_naissance_b;
	EXECUTE distance(1,5);
	EXECUTE resumer;
	EXECUTE match_parfait(Alice_23);
	EXECUTE rencontres_manquees;
	EXECUTE classement_tag;
	EXECUTE top_match;
	EXECUTE lieu_max_accessibles;
	EXECUTE discussion;