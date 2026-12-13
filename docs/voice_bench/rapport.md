# Rapport du banc d’essai de transcription

Généré le 2026-12-13T21:24:34.891410Z.

Voix : Fish Audio `s3-pro-free`. Transcription : Deepgram Nova-3 (`language=fr`, `numerals=true`, keyterms).

Ce score mesure Deepgram + mots-clés + lecteur de nombres, **pas** la voix réelle de l’utilisatrice (voir #50). Les phrases `control` n’ont pas servi à régler le parseur.

## Score global

| | |
| --- | --- |
| Phrases d’entraînement | 36 |
| Compris du premier coup | **94 %** (34/36) |
| Phrases de contrôle | 10 |
| Contrôle (jamais utilisées pour régler le parseur) | **90 %** (9/10) |

## Par type d’hésitation

| Type | Score |
| --- | --- |
| clean | 100 % |
| correction | 100 % |
| filler | 67 % |
| hard_numbers | 100 % |
| hesitation | 100 % |
| incomplete | 50 % |
| long_pause | 100 % |
| repetition | 100 % |

## Phrases mal comprises

| Id | Type | Prononcé | Compris | Écarts |
| --- | --- | --- | --- | --- |
| p08 | incomplete | Vendu piment | vent du piment | action |
| p23 | filler | Alors, prix de l'huile, voilà | alors pris de l'huile voilà | action |
| c09 | control | Vendu sel | vent du sel | action |

## Détail

| Id | Type | Prononcé | Compris | OK |
| --- | --- | --- | --- | --- |
| p01 | clean | Nouveau produit piment sec | nouveau produit piment sec | oui |
| p02 | clean | Vendu trois sachets de piment à deux cents | vendu 3 sachets de piment à 200 | oui |
| p03 | hesitation | Euh… vendu trois sachets de… de piment | vendu 3 sachets de de piment | oui |
| p04 | filler | Bon, le piment passe à deux cent vingt-cinq, hein | bon le piment passe à 225 hein | oui |
| p05 | repetition | Reçu dix, dix mesures de gingembre | reçu 10 10 mesures de gingembre | oui |
| p06 | correction | Vendu trois… non, quatre sachets de piment | vendu 3 non 4 sachets de piment | oui |
| p07 | long_pause | Crédit Maman Afi… … deux mille | crédit maman afi 2000 | oui |
| p08 | incomplete | Vendu piment | vent du piment | non |
| p09 | hard_numbers | Le cube passe à soixante-quinze | le cube passe à 75 | oui |
| p10 | hard_numbers | Le poivre passe à quatre-vingt-quinze | le poivre passe à 95 | oui |
| p11 | hard_numbers | Crédit Tante Koffi mille cinq cents | crédit tante koffi 1500 | oui |
| p12 | clean | Prix du piment | prix du piment | oui |
| p13 | clean | Évolution du piment | évolution du piment | oui |
| p14 | clean | Stock d'huile | stock d'huile | oui |
| p15 | clean | Maman Afi a payé cinq cents | maman afi a payé 500 | oui |
| p16 | clean | Qui me doit | qui me doit | oui |
| p17 | clean | Point du jour | point du jour | oui |
| p18 | clean | Annule | annule | oui |
| p19 | clean | Reçu dix mesures de gingembre | reçu 10 mesures de gingembre | oui |
| p20 | clean | Nouveau produit soumbala | nouveau produit sumbala | oui |
| p21 | clean | Vendu deux kilos d'oignon à trois cents | vendu 2 kilos d'oignons à 300 | oui |
| p22 | hesitation | Euh… stock d'ail | hum stock d'ail | oui |
| p23 | filler | Alors, prix de l'huile, voilà | alors pris de l'huile voilà | non |
| p24 | repetition | Reçu cinq, cinq tas de sel | reçu 5 5 tas de sel | oui |
| p25 | correction | Le sel passe à cent… non, cent cinquante | le sel passe à 100 non 150 | oui |
| p26 | long_pause | Crédit Madame Adjovi… … trois mille | crédit madame adjovi 3000 | oui |
| p27 | incomplete | Vendu huile | vendu huile | oui |
| p28 | clean | Tante Koffi a payé deux mille | tante koffi a payé 2000 | oui |
| p29 | clean | Qui me doit encore | qui me doit encore | oui |
| p30 | clean | Faire le point | faire le point | oui |
| p31 | clean | Non, annule | non annule | oui |
| p32 | clean | Évolution de l'ail | évolution de l'ail | oui |
| p33 | clean | Vendu un sachet de cube à cinquante | vendu un sachet cube à 50 | oui |
| p34 | hesitation | Euh… Maman Afi a payé… cinq cents | hum maman afi a payé 500 | oui |
| p35 | filler | Bon, reçu vingt mesures de soumbala, hein | bon reçu 20 mesures de soumbala un | oui |
| p36 | hard_numbers | Le gingembre passe à deux cent vingt-cinq | le gingembre passe à 225 | oui |
| c01 | control | Nouveau produit cube | nouveau produit cube | oui |
| c02 | control | Vendu six sachets d'ail à cinquante | vendu 6 sachets d'ail à 50 | oui |
| c03 | control | Stock du poivre | stocke du poivre | oui |
| c04 | control | Prix du sel | prix du sel | oui |
| c05 | control | Reçu quatre mesures de piment | reçu 4 mesures de piment | oui |
| c06 | control | Crédit Tante Koffi deux mille cinq cents | crédit tante koffi 2500 | oui |
| c07 | control | Madame Adjovi a payé mille | madame adjovi a payé 1000 | oui |
| c08 | control | Évolution du gingembre | évolution du gingembre | oui |
| c09 | control | Vendu sel | vent du sel | non |
| c10 | control | L'huile passe à trois cent cinquante | l'huile passe à 350 | oui |
