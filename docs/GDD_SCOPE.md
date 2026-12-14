# Aetherion — zakres pierwszej wersji

## Filary
- Autorskie uniwersum Aetherion i energia Eterium.
- Pięć ras: Terranie, Varkari, Elarianie, Sylvari, Noctari.
- Mobilne sterowanie dotykowe, kamera top-down i czytelna walka.
- Najpierw offline PvE; multiplayer dopiero po ustabilizowaniu gry.

## Pierwszy pionowy wycinek
- Wybór rasy, start w Kamiennym Kręgu.
- Ruch, atak podstawowy, technika obszarowa i Przebudzenie Rdzenia.
- Przeciwnicy, HP, XP, poziomy, złoto i drop.
- Zadanie startowe, NPC, ekwipunek, mikstury i zapis lokalny.
- Testowy build Android przez GitHub Actions.

## Poza zakresem pierwszego wycinka
Serwer, konta online, gildie, czat, handel między graczami, otwarte PvP, pełna mapa planetarna, ekonomia online i wojny gildii. To będą osobne etapy.

## Zasady projektu
Nie kopiujemy nazw, postaci, światów, muzyki ani assetów z istniejących marek. Nie deklarujemy działającego builda bez potwierdzenia w GitHub Actions i testu na urządzeniu.

## Przebudzenie Rdzenia — tożsamość pięciu ras
Aktywacja Przebudzenia zachowuje wspólny koszt i czas działania, ale otrzymuje własną oprawę dla każdej rasy:
- **Terranie:** złoty kompas rdzenia i cztery ostre odłamki energii.
- **Varkari:** żarowa paleta oraz dwie smugi przypominające kły.
- **Elarianie:** lodowo-cyjanowy blask i osiem promieni kryształu.
- **Sylvari:** zielony sygnet żywego liścia i pięć motywów liści.
- **Noctari:** księżycowo-fioletowa poświata i trzy gwiezdne znaki.

Efekty korzystają z istniejącego atlasu herbów ras i są rysowane bezpośrednio przy postaci. Ten etap zmienia wyłącznie czytelność wizualną Przebudzenia; nie zmienia obrażeń, kosztu Eterium ani czasu trwania.


## Ataki podstawowe — sygnatura pięciu ras

Podstawowe cięcie korzysta z osobnego, oryginalnego atlasu SVG `assets/aetherion_race_attack_glyphs.svg`. Każda rasa ma własny motyw i paletę:
- **Terranie:** złote, kompasowe odłamki ostrza.
- **Varkari:** podwójny żarowy ślad i kły płomienia.
- **Elarianie:** lodowe ostrze z kryształowymi fasetami.
- **Sylvari:** żywa winorośl i liściasty ślad cięcia.
- **Noctari:** księżycowy sierp i gwiezdne iskry.

Atlas jest renderowany przy celu ataku, obracany zgodnie z kierunkiem postaci i skalowany w czasie animacji uderzenia. Koszt, obrażenia, zasięg i czas odnowienia ataku pozostają bez zmian. Test regresji sprawdza pięć komórek atlasu, widoczną zawartość, unikalność palet i bezpieczne indeksowanie.


## Broń rasowa — widoczna sygnatura ataku

Podczas animacji ataku podstawowego postać pokazuje osobną, oryginalną broń dobraną do rasy z atlasu SVG `assets/aetherion_race_weapons.svg`:
- **Terranie:** szerokie Słoneczne Ostrze z kompasowym pommel i złotym fullerem.
- **Varkari:** podwójny Żarłoczny Glaive o dwóch płomiennych kłach.
- **Elarianie:** pryzmatyczna włócznia z lodowym grotem.
- **Sylvari:** żywy liściasty glaive opleciony pnączem.
- **Noctari:** sierp Zasłoniętego Księżyca z gwiezdnym sygnetem.

Broń jest rysowana w warstwie zależnej od kierunku postaci, aby przy ruchu ku górze pozostawała za sylwetką, a w pozostałych kierunkach była czytelna na pierwszym planie. Jej obrót i skala są powiązane z istniejącym 0,24-sekundowym oknem ataku. Etap nie zmienia statystyk, zasięgu, kosztu ani czasu odnowienia ataku. Test regresji sprawdza pięć komórek atlasu, widoczność i rozróżnialność palet.


## Licznik zadań i statystyka łowów — zapis v8
- Łączna liczba pokonanych przeciwników (kills) jest statystyką postaci i nie jest zerowana przy rozpoczęciu zadania.
- Pierwsze zadanie łowieckie korzysta z osobnego licznika (quest_kills), ograniczonego do celu 5/5; po ukończeniu nie rośnie dalej.
- Zapis v8 utrwala oba liczniki niezależnie.
- Migracja zapisów v1–v7 odtwarza postęp aktywnego pierwszego zadania ze starego pola kills, jeśli zapis nie zawiera jeszcze quest_kills; pozostałe etapy zaczynają z licznikiem celu 0.
- Starsze zapisy nie przechowywały oddzielnej historii łowów sprzed zadania; ich pole kills jest jedyną dostępną wartością bazową, więc wcześniejszej łącznej liczby pokonań nie da się odtworzyć wstecz.
- Test regresji sprawdza rozpoczęcie zadania bez utraty statystyki, ukończenie celu, HUD, migrację v7 oraz zapis/odczyt v8.


## Dziennik zadań — rozdział I
- Przycisk DZIENNIK otwiera osobny panel dostępny podczas gry.
- Panel pokazuje aktualny etap rozdziału I, nazwę celu i właściwy postęp polowania 0–5.
- Po zmianie etapu opis automatycznie odzwierciedla powrót do Kronikarza, badanie Wschodnich Ruin, walkę ze Strażnikiem Rdzenia lub ukończenie rozdziału.
- Dziennik prezentuje nagrody przypisane do trzech głównych etapów; nie przyznaje ich ponownie i nie zastępuje istniejącej logiki questów.
- Test regresji sprawdza widok dla etapów 0, 1, 2, 3, 5 i 6.


## Trwałość trzech sanktuariów — rozszerzona regresja
- Test integracyjny przechodzi przez Kryptę Kryształów, Sanktuarium Korzeni i Sanktuarium Burzowego Kryształu, zapisując stan każdej instancji przed powrotem do świata.
- Po ponownym wczytaniu sprawdza osobno pozycje gracza, HP bossów, flagi pokonania strażników i odebrania reliktów.
- Łupy są weryfikowane według nazwy przedmiotu, dokładnej pozycji i pozostałego czasu życia, a nie tylko liczby wpisów.
- Stan zwykłego przeciwnika w każdym sanktuarium jest sprawdzany niezależnie przez HP i pozycję; stan przeciwnika i łupu świata zewnętrznego pozostaje odizolowany.
- Test nie zmienia mechaniki rozgrywki ani formatu zapisu v8.


## Trwałość ekwipunku — regresja świeżej instancji
- Osobny test tworzy wyposażoną postać, zapisuje ekwipunek, materiały, mikstury, broń i pancerz, a następnie zwalnia obiekt gry i odtwarza dane w nowej instancji.
- Test weryfikuje dokładne ilości przedmiotów, listę posiadanego wyposażenia, oba sloty, bieżące HP/Eterium oraz statystyki pochodne rasy i przedmiotów.
- Nieprawidłowy przedmiot przypisany do obcego slotu jest odrzucany; poprawny pancerz pozostaje wyposażony, a odrzucona broń nie dodaje statystyk.
- Test działa na istniejącym schemacie zapisu v8 i jest uruchamiany w Android GitHub Actions.


## Walidacja własności wyposażenia przy odczycie
- W zapisach zawierających pole owned_gear przedmiot w slocie jest odtwarzany tylko wtedy, gdy znajduje się na liście posiadanych przedmiotów i jego typ slotu jest zgodny.
- Nieprawidłowe lub nieposiadane wyposażenie wraca do bezpiecznego wyposażenia startowego i nie dodaje bonusów statystyk.
- Zapisy sprzed wprowadzenia owned_gear zachowują kompatybilność migracji: poprawnie przypisany przedmiot zapisany w slocie zostaje zachowany i dodany do odtworzonej listy posiadania.
- Test świeżej instancji obejmuje próbę przyznania nieposiadanej broni przez ręczną modyfikację pola equipment.


## Rzadkość wyposażenia — fundament prezentacji
- Katalog rzadkości definiuje pięć uporządkowanych poziomów: Pospolity, Niepospolity, Rzadki, Epicki i Legendarny.
- Każdy istniejący przedmiot wyposażenia ma jawne przypisanie rzadkości; wyposażenie startowe jest pospolite, a dwa przedmioty wytwarzane w obecnym rzemiośle są rzadkie.
- Plecak pokazuje poziom rzadkości obok nazwy przedmiotu i stosuje przypisany kolor tekstu; szczegóły przedmiotu pokazują również jego rzadkość.
- Test regresji sprawdza kompletność pięciu poziomów, ich kolejność, przypisania wszystkich aktualnych przedmiotów i rozróżnienie kolorów.
- Ten etap nie dodaje jeszcze losowych statystyk, dropów epickich/legendarnych ani nowych receptur; poziomy te stanowią katalog do kolejnych etapów.


## Unikalne nagrody trzech sanktuariów
- Matriarcha Geody przyznaje epicką broń Rozszczepienie Geody (+11 ataku).
- Strażnik Splotu przyznaje epicki Pancerz Żywego Splotu (+7 obrony, +55 maksymalnego HP).
- Władca Burzowego Kryształu przyznaje legendarną broń Korona Nawałnicy (+16 ataku, +2 obrony, +20 maksymalnego HP).
- Nagrody trafiają bezpośrednio na listę posiadanego wyposażenia po pokonaniu właściwego bossa; nie są losowane i nie mogą zostać przyznane drugi raz tej samej postaci.
- Przedmioty korzystają z istniejących slotów, bonusów statystyk, prezentacji rzadkości i zapisu owned_gear w schemacie v8.
- Test regresji sprawdza metadane, slot, statystyki, rzadkość oraz idempotencję przyznania. Nie deklaruje jeszcze dedykowanych sprite'ów ani losowego systemu dropu.
