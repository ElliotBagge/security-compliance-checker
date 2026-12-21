# Security Compliance Checker

## 1. Syfte och mål

Security Compliance Checker är ett säkerhetsverktyg
utvecklat i Bash för Linux-system.

Syftet är att automatisera grundläggande
säkerhetskontroller och hjälpa IT-administratörer
att identifiera möjliga säkerhetsbrister.

Verktyget ska kontrollera:

- Brandväggens status
- SSH-konfiguration
- Tillgängliga systemuppdateringar
- Filrättigheter

Resultaten ska presenteras som:

- PASS: Säkerhetskravet är uppfyllt
- FAIL: Säkerhetskravet är inte uppfyllt
- UNKNOWN: Kontrollen kunde inte genomföras

## 2. Projektstatus

Projektet är under utveckling.

Följande funktioner finns hittills:

- Visning av programmets namn
- Visning av datorns namn
- Grundläggande kontroll av UFW
- Testscript för brandväggsstatus