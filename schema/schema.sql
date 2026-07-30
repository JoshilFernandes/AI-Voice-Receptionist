-- ============================================================
-- BARBER ECOSYSTEM - CORE DATABASE SCHEMA
-- Target: Postgres (Supabase EU region recommended for GDPR)
-- Multi-tenant ready: every table has shop_id so ONE n8n
-- instance + ONE database can serve MULTIPLE barbershops later.
-- ============================================================

-- ---------- SHOPS (multi-tenant root) ----------
CREATE TABLE shops (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            TEXT NOT NULL,
    whatsapp_number TEXT,
    instagram_handle TEXT,
    phone_number    TEXT,
    address         TEXT,
    opening_hours   JSONB,          -- {"mon": ["09:00-18:00"], "tue": [...], "sun": []}
    parking_info    TEXT,
    timezone        TEXT DEFAULT 'Europe/Berlin',
    created_at      TIMESTAMPTZ DEFAULT now()
);

-- ---------- BARBERS (staff) ----------
CREATE TABLE barbers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    name            TEXT NOT NULL,
    specialties     TEXT[],          -- e.g. {'fade','beard','kids'}
    calendar_id     TEXT,            -- Google Calendar ID or Cal.com user id
    active          BOOLEAN DEFAULT true,
    created_at      TIMESTAMPTZ DEFAULT now()
);

-- ---------- LEAVE / SCHEDULE REQUESTS (Employee Schedule Agent) ----------
CREATE TABLE barber_leave (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    barber_id       UUID REFERENCES barbers(id),
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    status          TEXT DEFAULT 'pending', -- pending / approved / rejected
    requested_at    TIMESTAMPTZ DEFAULT now(),
    approved_at     TIMESTAMPTZ
);

-- ---------- SERVICES (haircut types, pricing) ----------
CREATE TABLE services (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    name            TEXT NOT NULL,           -- 'Fade', 'Beard Trim', 'Kids Cut'
    price_eur       NUMERIC(6,2) NOT NULL,
    duration_min    INTEGER NOT NULL,
    is_addon        BOOLEAN DEFAULT false,   -- true for upsell items (hair wash, styling)
    active           BOOLEAN DEFAULT true
);

-- ---------- CUSTOMERS ----------
CREATE TABLE customers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    name            TEXT,
    phone           TEXT,             -- WhatsApp / call identity, unique per shop
    email           TEXT,
    instagram_handle TEXT,
    preferred_barber_id UUID REFERENCES barbers(id),
    birthday        DATE,
    marketing_consent BOOLEAN DEFAULT false,   -- REQUIRED for WA/email marketing (DSGVO)
    consent_given_at TIMESTAMPTZ,
    first_visit_at  TIMESTAMPTZ,
    last_visit_at   TIMESTAMPTZ,
    total_visits    INTEGER DEFAULT 0,
    loyalty_points  INTEGER DEFAULT 0,
    created_at      TIMESTAMPTZ DEFAULT now(),
    UNIQUE(shop_id, phone)
);

-- ---------- BOOKINGS ----------
CREATE TABLE bookings (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    customer_id     UUID REFERENCES customers(id),
    barber_id       UUID REFERENCES barbers(id),
    service_id      UUID REFERENCES services(id),
    addon_ids       UUID[],                  -- upsell items attached
    start_time      TIMESTAMPTZ NOT NULL,
    end_time        TIMESTAMPTZ NOT NULL,
    status          TEXT DEFAULT 'confirmed', -- confirmed / cancelled / completed / no_show
    source_channel  TEXT,                    -- whatsapp / instagram / phone / web
    calendar_event_id TEXT,                  -- external calendar ref (Cal.com/Google)
    reminder_24h_sent BOOLEAN DEFAULT false,
    reminder_2h_sent  BOOLEAN DEFAULT false,
    review_request_sent BOOLEAN DEFAULT false,
    created_at      TIMESTAMPTZ DEFAULT now()
);

-- ---------- CONVERSATIONS (unified inbox: WhatsApp/IG/Web/Missed Call) ----------
CREATE TABLE conversations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    customer_id     UUID REFERENCES customers(id),
    channel         TEXT NOT NULL,           -- whatsapp / instagram / phone / web
    direction       TEXT NOT NULL,           -- inbound / outbound
    message_text    TEXT,
    intent_detected TEXT,                    -- booking / faq / complaint / other
    handled_by      TEXT DEFAULT 'ai',       -- ai / human
    created_at      TIMESTAMPTZ DEFAULT now()
);

-- ---------- REVIEWS ----------
CREATE TABLE reviews (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    customer_id     UUID REFERENCES customers(id),
    platform        TEXT,                    -- google / facebook
    rating          INTEGER,
    review_text     TEXT,
    ai_draft_reply  TEXT,
    owner_approved  BOOLEAN DEFAULT false,
    posted_reply    TEXT,
    received_at     TIMESTAMPTZ DEFAULT now()
);

-- ---------- INVENTORY (Inventory Agent) ----------
CREATE TABLE inventory (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    item_name       TEXT NOT NULL,          -- 'Hair Wax', 'Shampoo', 'Razors'
    quantity        NUMERIC,
    unit            TEXT,                    -- 'bottles', 'pcs'
    low_stock_threshold NUMERIC,
    last_alert_at   TIMESTAMPTZ
);

-- ---------- FAQ KNOWLEDGE BASE (for AI Receptionist RAG) ----------
CREATE TABLE faq_entries (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    shop_id         UUID REFERENCES shops(id),
    question        TEXT NOT NULL,
    answer          TEXT NOT NULL,
    category        TEXT,                   -- pricing / hours / parking / access / payment
    embedding       VECTOR(1536)             -- requires pgvector extension
);

-- ============================================================
-- USEFUL INDEXES
-- ============================================================
CREATE INDEX idx_bookings_start_time ON bookings(shop_id, start_time);
CREATE INDEX idx_bookings_customer ON bookings(customer_id);
CREATE INDEX idx_customers_phone ON customers(shop_id, phone);
CREATE INDEX idx_conversations_customer ON conversations(customer_id, created_at);

-- ============================================================
-- EXAMPLE SEED DATA (for testing the Booking Agent locally)
-- ============================================================
INSERT INTO shops (name, whatsapp_number, address, opening_hours, timezone)
VALUES ('Kiezkraft Barber Berlin', '+4915112345678', 'Musterstr. 1, 10115 Berlin',
        '{"mon":["09:00-19:00"],"tue":["09:00-19:00"],"wed":["09:00-19:00"],
          "thu":["09:00-19:00"],"fri":["09:00-19:00"],"sat":["09:00-16:00"],"sun":[]}',
        'Europe/Berlin');
