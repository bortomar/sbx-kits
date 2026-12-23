## PHP LSP

Pro PHP soubory je k dispozici nástroj `LSP` (server Intelephense).

- Definice, reference, typy a symboly hledej přes `LSP` místo grepu. Grep nech na texty, YAML, Twig a XML.
- Diagnostika přichází sama po editaci `.php` souboru.
- Bez `vendor/` je index neúplný a hlásí falešné chyby - nejdřív `composer install`.
- `LSP` vynechává výsledky ze souborů, které git ignoruje (typicky `vendor/`). Třídy z knihoven hledej grepem ve `vendor/`.
- Vazby z konfigurace Symfony server nezná. Služby a routy zjisti přes `bin/console debug:container` a `bin/console debug:router`.
- Hledání implementací rozhraní je v Intelephense placená funkce, bez licence použij grep (`implements`, `extends`).
