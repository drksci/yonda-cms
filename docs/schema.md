# Directus & PostGIS Data Model

The Yonda CMS couples PostgreSQL and PostGIS with Directus Headless CMS.

## Spatial Tables

- `wayfarer_articles`: Contains coordinate geometries (`Point` & `Polygon`), geohashes, and multi-language narrative variants.
- `organizations`: Partition tenants (local councils, land councils, commercial trail sponsors).
- `voice_profiles`: Configurations for voice synthesis models and cloned elder audio profiles.
