# Tilannevahti iOS

Suomen tilannekartta iPhonelle. SwiftUI, MapKit ja paikalliset alueilmoitukset. Vaatii iOS 17:n tai uudemman.

[Lataa Tilannevahti.ipa](https://github.com/zcvrdm77fr-dotcom/Tilannevahtiappi/releases/latest/download/Tilannevahti.ipa) · [Julkaisut ja tarkistussummat](https://github.com/zcvrdm77fr-dotcom/Tilannevahtiappi/releases)

## Asennus

1. Lataa IPA iPhonen Tiedostot-sovellukseen. Paketti vaatii allekirjoituksen omalla Apple-tilillä.
2. Asenna [AltStore Classic](https://faq.altstore.io/altstore-classic/your-altstore) sen ohjeilla. Avaa My Apps, paina pluspainiketta ja valitse lataamasi IPA. Pidä AltServer käynnissä. Ilmaisella tilillä allekirjoitus pitää uusia seitsemän päivän välein.
3. Avaa Tilannevahti ja napauta yläkulman kelloa. Valitse paikkakunta tai napauta karttaa, säädä säde ja valitse ilmoitettavat aiheet. Kytke Alueilmoitukset päälle, tallenna ja salli iOS-ilmoitukset.
4. Tarkista asetusten testi-ilmoituksella, että ilmoitukset näkyvät. Testi on paikallinen ja ajastettu kolmen sekunnin päähän. Se ei testaa taustahaun ajoitusta.

## Toiminta

Sovellus lukee poliisin RSS-syötettä ja Fintrafficin liikennetiedotteita puhelimesta suoraan. Sovellus tarkistaa uudet tiedot avautuessaan, viiden minuutin välein etualalla sekä iOS:n salliessa taustapäivityksen. Tarkista iPhonen Asetukset → Yleiset → Apin päivitys taustalla. Älä pakkosulje sovellusta. iOS voi jättää päivityksiä välistä tai viivästyttää niitä.

Asetusten tallennus aloittaa seurannan siitä hetkestä. Ilmoituksiin hyväksytään uudet, enintään vuorokauden ikäiset tiedotteet, joiden karttapiste on valitun säteen sisällä. Uudet tiedotteet yhdistetään yhteen ilmoitukseen hakukertaa kohti. Saman tunnisteen muutoksista ei lähetetä uutta ilmoitusta. Tapahtumalista ja ilmoitukset suodatetaan erikseen. Alue, suosikit ja ilmoitusten tunnisteet pysyvät puhelimessa. Sovellus ei tarvitse GPS-lupaa, kirjautumista tai omaa ilmoituspalvelinta.

Tämä on epävirallinen kooste. Automaattinen luokittelu ja paikannus voivat erehtyä. Poliisin tiedotteista mukaan otetaan ne, joiden otsikosta tunnistetaan yksi kunta ja aihe. Sijainti on kunnan keskipiste. Liikennetiedotteen tieosuuden tai alueen keskipiste on likimääräinen. Drooninäkymä näyttää julkaistuja tapauksia. Seuraa aina viranomaisten tiedotteita.

## Kehitys

macOS, Xcode 16 tai uudempi ja Node. Aja `node Tests/feeds.cjs`, `bash Tests/check.sh` ja `bash build.sh`. Valmis tiedosto on `out/Tilannevahti.ipa`. GitHub Actions kokoaa ja julkaisee version main-haaran päivityksestä.

[Alkuperäinen kartta ja jäsennys](https://github.com/zcvrdm77fr-dotcom/Tilannevahti). Sovellukseen sisältyy erikseen päivättyjä arkistotiedotteita sekä muokattu versio kartan jäsentimestä. [Poliisi](https://poliisi.fi/rss-syotteet), [Fintraffic / Digitraffic](https://www.digitraffic.fi/), [Tilastokeskus](https://geo.stat.fi/) ja [GeoNames](https://www.geonames.org/). Liikenneaineisto ja kuntapisteet [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Tietoja on rajattu, luokiteltu ja sijainteja yleistetty.
