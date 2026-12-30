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
- Kontroll av UFW:s tillgänglighet och status
- Kontroll av SSH-inställningen PermitRootLogin
- Felhantering för saknade verktyg och misslyckade kontroller
- Stöd för --help och --version
- Hantering av ogiltiga argument
- Separata testscript för brandvägg och SSH
- Kontroll av tillgängliga systemuppdateringar via APT
- Rapportering av PASS, FAIL och UNKNOWN för systemuppdateringar
- Kontroll av filrättigheter för /etc/passwd, /etc/shadow och /etc/group
- Kontroll av att viktiga systemfiler ägs av root
- Identifiering av osäkra skrivrättigheter
- Kontroll av att övriga användare inte kan läsa /etc/shadow
- Felhantering om filer saknas eller inte kan kontrolleras

## 3. Användning och flaggor

Security Compliance Checker kan köras från
terminalen i en Linux-miljö.

### Kör säkerhetskontrollerna

```bash
bash security_checker.sh
```

### Visa hjälp

```bash
bash security_checker.sh --help
```

### Visa version

```bash
bash security_checker.sh --version
```

### Ogiltiga argument

```bash
bash security_checker.sh --test
```

Programmet visar ett felmeddelande och avslutas med exit-kod 1.

## 4. Statushantering och exitkoder

Security Compliance Checker använder en gemensam
statushantering för att sammanfatta resultaten från
alla säkerhetskontroller.

Funktionen update_status() uppdaterar variabeln
overall_status beroende på kontrollernas resultat.

Programmet använder följande exitkoder:

- 0 (PASS): Alla säkerhetskontroller är godkända.
- 1 (FAIL): Minst en säkerhetskontroll har upptäckt ett problem.
- 2 (UNKNOWN): Minst en kontroll kunde inte genomföras
  och inga FAIL-resultat har registrerats.

FAIL har högst prioritet, följt av UNKNOWN och PASS.

Exitkoderna gör det möjligt att använda skriptet
i automatiserade säkerhetskontroller och andra
administrativa verktyg.

## 5. Testning

Följande tester har genomförts:

- Bash-syntax kontrollerad med bash -n.
- Skriptet har körts i Kali Linux.
- Kontroll av systemuppdateringar identifierade
  174 tillgängliga uppdateringar och rapporterade FAIL.
- Skriptet avslutades med exitkod 1 när
  säkerhetsproblem upptäcktes.
- Filrättigheter för /etc/passwd, /etc/shadow
  och /etc/group har kontrollerats.

Samtliga tre exitkoder har verifierats:

- Exitkod 0 (PASS): Godkänd i isolerat test av statuslogiken.
- Exitkod 1 (FAIL): Godkänd vid körning av hela skriptet.
- Exitkod 2 (UNKNOWN): Godkänd i isolerat test av statuslogiken.

Fullständiga integrationstester av PASS och UNKNOWN
återstår.

## Testmiljö

Security Compliance Checker har utvecklats och testats i Kali Linux.

Skriptet är endast verifierat i denna miljö och har inte testats
på andra Linux-distributioner.

Funktionalitet och kompatibilitet med andra Linux-miljöer
kan därför inte garanteras.

## Skärmdump från testkörning

Följande skärmdump visar Security Compliance Checker
vid körning i Kali Linux.

Skriptet visar resultaten från säkerhetskontrollerna
som PASS, FAIL och UNKNOWN.

![Testkörning av Security Compliance Checker i Kali Linux](security_checker_test.png)
