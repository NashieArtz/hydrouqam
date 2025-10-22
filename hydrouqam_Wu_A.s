# TP1 - Contrôleur du barrage HydroUQAM
# Nadia Belblidia-Guerroumi (groupe 011)
# Ange WU WUXA90340201
#
# Ce programme permet de contrôler le degré
# d'ouverture de 8 portes d'un barrage
# avec avertissement d'un débit trop bas
# ou trop élevé

.data
	# Appels système RARS
	.eqv printInt, 1
	.eqv printString, 4
	.eqv readInt, 5
	.eqv readString, 8
	.eqv exit, 10
	.eqv printChar, 11
	.eqv readChar, 12
	.eqv printHex, 34

	# Littéraux de l'interface		
st_depart: 
	.string "état initial des portes: "
st_debit: 
	.string " débit: "
st_porte: 
	.string "Numéro de porte [1..8]: "
st_valeur: 
	.string "Valeur [0:fermée à 15:ouverte]: "
st_errvaleur: 
	.string "La valeur doit être entière, positive et inférieure à 16\n"
st_errseuil: 
	.string "impossible: sous le débit seuil\n"
st_errcritique: 
	.string "attention : le débit critique va être atteint\n"
	
saut_ligne:
	.string "\n"


.text

# Initialisation des portes sur s0

	li s0, 0x80808080
	#li s0, 0x00000000
	#li s0, 0xFFFFFFFF
		
	# Affichage de l'état initial des portes
	la a0, st_depart
	li a7, printString
	ecall
	
	# Affichage des portes en HEX	
	mv a0, s0		
	li a7, printHex
	ecall
	la a0, saut_ligne
	li a7, printString
	ecall
	
	
# Boucle principale d'affichage
affichage:

	# Affichage du choix du numéro de porte
	la a0, st_porte
	li a7, printString
	ecall
	
	li a7, readInt
	ecall

	mv s1, a0		# Sauvegarder le numéro de la porte dans s1

	
	# Vérifie que l'input est entre 1 et 8
	li t0, 8
	blez s1, fin
	bgt s1, t0, fin
	
	# Affichage du choix valeur de la porte
	la a0, st_valeur
	li a7, printString
	ecall
	
	li a7, readInt
	ecall
	
	mv s2, a0			# Sauvegarder la valeur de la porte dans s2
	
	
	# Vérifie que l'input est entre 0 et 15
	li t0, 15
	bltz s2, erreur
	bgt s2, t0, erreur
	
	
	# Recherche de la porte par du décalage
	addi t0, s1, -1 		# Index de la porte
	slli t1, t0, 2			
	
	# Masque permettant de mofidier des bits spécifiques
	li a1, 0xF			
	sll t2, a1, t1			# Décalage vers la gauche de t1-fois égal aux bits de la porte
	not t4, t2			# Masque inverse
	
	# Copie et insertion des bits
	mv s3, s0			
	and s3, s3, t4			# Effacer les bits voulus
	sll t5, s2, t1			# Valeur à insérer décalée vers la gauche
	or s3, s3, t5			# Insérer les nouveaux bits
	
	
	# Calculer la somme des portes
	li s4, 0			# Somme
	li t1, 8			# Représentation des 8 portes
	mv t0, s3			
	
# Logique de la somme
loop_somme:
	and t2, t0, a1			# Extraire les 4 bits de poids faibles
	add s4, s4, t2			
	srli t0, t0, 4			# Décalage vers la droite de 4 bits
	addi t1, t1, -1 		
	bnez t1, loop_somme 		# if(compteur == 0)
	
	
	# Vérifier si la somme est entre 24 et 96
	li t0, 24
	li t1, 96
	ble s4, t0, erreur_seuil
	bge s4, t1, erreur_crit

	mv s0, s3			# Mise à jour de s0		


# Affichage final
affichage_debit:

	# Affiche les portes en HEX
	mv a0, s0
	li a7, printHex
	ecall
	
	# Affiche du débit
	la a0, st_debit
	li a7, printString
	ecall
	
	mv a0, s4
	li a7, printInt
	ecall
	
	la a0, saut_ligne
	li a7, printString
	ecall

	j affichage

		
# Zone des erreurs
erreur_seuil:
	la a0, st_errseuil
	li a7, printString
	ecall
	j affichage

erreur_crit:
	la a0, st_errcritique
	li a7, printString
	ecall

	j affichage_debit
	
erreur:
	la a0, st_errvaleur
	li a7, printString
	ecall
	j affichage
	
	
# Fin du programme
fin:
	li a7, exit
	ecall
	
