# Publicar los datos en Zenodo (DOI)

El repositorio es privado, así que el depósito se sube a mano con las
exportaciones públicas de la web.

1. Desde el commit publicado: `bun run scripts/build-zenodo-deposit.ts`. Deja
   los archivos en `.tmp/zenodo-deposit/` y falla si la web no coincide con
   `docs/incident-registry-counts.json`.
2. En Zenodo, crea un depósito nuevo, sube todos los archivos y rellena los
   campos de abajo.
3. Revisa la vista previa y publica. El DOI queda registrado al publicar, y
   después no se pueden cambiar los archivos libremente: una actualización de
   los datos se publica con «New version», que recibe su propio DOI.
4. Añade el DOI a `CITATION.cff` (campo `doi`) y a la cita de `LICENSE-DATA.md`.

| Campo | Valor |
|---|---|
| Resource type | Dataset |
| Title | RegistroCiberVE: registro de incidentes de ciberseguridad en Venezuela |
| Publication date | La fecha de publicación |
| Creators | Bravo, Kevin |
| Description | El texto de `abstract` en `CITATION.cff`, más los límites de `DEPOSIT-README.md` |
| License | Creative Commons Attribution 4.0 International |
| Languages | Spanish |
| Version | El campo `version` de `CITATION.cff` |
| Keywords | Las de `CITATION.cff` |
| Related works | `https://registrociberve.com` |
