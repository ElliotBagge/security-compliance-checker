# AGENTS.md - Security Compliance Checker

## Projektbeskrivning

Security Compliance Checker är ett Bash-baserat
säkerhetsverktyg för Linux-system.

Verktyget ska automatisera grundläggande
säkerhetskontroller och presentera resultaten
som PASS, FAIL eller UNKNOWN.

## Kodstandard

AI-agenter som arbetar med projektet ska:

- Använda Bash som programmeringsspråk.
- Skriva tydlig och lättläst kod.
- Använda beskrivande namn på funktioner och variabler.
- Dela upp större funktioner i mindre delar.
- Kommentera kod som är svår att förstå.
- Använda tydliga felmeddelanden.
- Hantera fel med relevanta exit-koder.

## Säkerhetsregler

AI-agenter får inte:

- Ändra brandväggsregler automatiskt.
- Ändra SSH-konfiguration utan uttryckligt godkännande.
- Ta bort filer eller användarkonton.
- Köra destruktiva kommandon.
- Lägga in lösenord eller hemliga nycklar i koden.

Scriptet ska i första hand vara ett
verktyg för kontroll och rapportering.

## AI-användning

AI får användas för att:

- Förklara Bash-kommandon.
- Föreslå förbättringar.
- Hjälpa till med felsökning.
- Föreslå testfall.
- Granska kod.

Alla AI-förslag ska förstås och granskas
av projektets utvecklare innan de används.

## Testning

Innan ändringar läggs till i main ska:

- Scriptet köras i en kontrollerad testmiljö.
- Felhantering testas.
- Resultaten PASS, FAIL och UNKNOWN kontrolleras.
- Ändringarna dokumenteras i GitHub.
