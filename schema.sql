-- Yonda Multi-Tenant Geo-CMS Schema
-- Enables PostGIS for spatial bounding queries

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";

-- 1. Organizations (Tenants)
CREATE TABLE IF NOT EXISTS organizations (
    id VARCHAR(64) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    tenant_type VARCHAR(32) NOT NULL DEFAULT 'community', -- 'council', 'indigenous_council', 'commercial', 'community'
    verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Wayfarer POI & Story Articles
CREATE TABLE IF NOT EXISTS wayfarer_articles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id VARCHAR(64) REFERENCES organizations(id) ON DELETE SET NULL,
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL UNIQUE,
    status VARCHAR(32) NOT NULL DEFAULT 'draft', -- 'draft', 'under_review', 'published', 'archived'
    source_type VARCHAR(32) NOT NULL DEFAULT 'community', -- 'verified_curator', 'ai_generated', 'community'
    
    -- Geospatial coordinates
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    geom GEOMETRY(Point, 4326),
    trigger_radius_meters REAL DEFAULT 350.0,
    geohash VARCHAR(12),
    
    -- Content & Themes
    themes TEXT[] NOT NULL DEFAULT '{}', -- ['indigenous_lore', 'history', 'spooky', 'culinary']
    narrative_short TEXT,
    narrative_long TEXT,
    audience_mode VARCHAR(32) DEFAULT 'family', -- 'family', 'couple', 'mature'
    tourist_variant VARCHAR(32) DEFAULT 'local', -- 'local', 'foreign_tourist'
    language_code VARCHAR(10) DEFAULT 'en-AU',
    
    -- Pluggable Audio Routing
    voice_engine VARCHAR(32) DEFAULT 'native_tts', -- 'native_tts', 'eleven_labs'
    voice_id VARCHAR(100) DEFAULT 'en-au-x-local',
    ambience_track VARCHAR(64) DEFAULT 'none',
    
    upvotes INT DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Spatial index for sub-millisecond bounding box lookups
CREATE INDEX IF NOT EXISTS idx_wayfarer_geom ON wayfarer_articles USING GIST(geom);
CREATE INDEX IF NOT EXISTS idx_wayfarer_coords ON wayfarer_articles (latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_wayfarer_geohash ON wayfarer_articles (geohash);
CREATE INDEX IF NOT EXISTS idx_wayfarer_status_tenant ON wayfarer_articles (status, tenant_id);
