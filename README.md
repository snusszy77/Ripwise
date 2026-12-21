# Repwise — natív iOS forrásprojekt

A projekt SwiftUI-ban készült, natív iPhone alkalmazásnak. Nem weboldal, nem PWA és nem Capacitor-wrapper.

## Tartalom

- Dashboard és heti edzésösszesítő
- Hát–tricepsz–oldalsó delta, mell–bicepsz és láb edzéstervek
- Gyakorlatok hozzáadása, szerkesztése és törlése
- Alapérték: 3 sorozat, 4–8 ismétlés
- Sorozatonkénti súly/ismétlés rögzítés, teljesített sorozatok jelölése
- Előző edzés súlyának előtöltése
- Edzésnapló és edzésvolumen grafikon
- Top súlyrekordok
- Napi kalóriacél és ételbejegyzések
- Helyi adatmentés a készüléken (UserDefaults)
- Sötét graphite/lime felület, animált progress indikátorok

## Projekt megnyitása

1. Nyisd meg a `Repwise.xcodeproj` fájlt Xcode-ban.
2. Válaszd ki az iPhone szimulátort vagy a csatlakoztatott iPhone-t.
3. A szimulátoros futtatáshoz nem kell Apple-fiók. Valódi iPhone-ra telepítéshez azonban Apple által elfogadott aláírás kell.

## Fontos iOS telepítési korlát

Ez a ZIP a teljes szerkeszthető forráskódot és Xcode-projektet tartalmazza; **nem tartalmaz aláírt `.ipa` fájlt**. Az iOS nem telepít aláíratlan alkalmazást. Fizikai iPhone-ra telepítéshez az alkalmazást érvényes Apple-fejlesztői aláírással kell ellátni. A projekt elkészítése és az aláírás két külön lépés.

## Adattárolás

Az adatok egyelőre helyben, az alkalmazás saját `UserDefaults` tárhelyén maradnak. Nincs felhőszinkron, fiók vagy külső szerver.
