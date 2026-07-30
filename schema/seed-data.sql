-- ============================================================
-- SEED DATA — example values to unblock testing
-- Run this in Supabase SQL Editor
-- Replace anything marked REPLACE_ME before using with a real shop
-- ============================================================

-- ---------- SERVICES ----------
INSERT INTO services (shop_id, name, price_eur, duration_min, is_addon, active)
VALUES
  ((SELECT id FROM shops LIMIT 1), 'Classic Haircut', 25.00, 30, false, true),
  ((SELECT id FROM shops LIMIT 1), 'Fade', 30.00, 30, false, true),
  ((SELECT id FROM shops LIMIT 1), 'Beard Trim', 15.00, 15, false, true),
  ((SELECT id FROM shops LIMIT 1), 'Haircut + Beard Combo', 38.00, 45, false, true),
  ((SELECT id FROM shops LIMIT 1), 'Kids Haircut', 18.00, 25, false, true),
  ((SELECT id FROM shops LIMIT 1), 'Hair Wash + Styling', 8.00, 10, true, true);

-- ---------- BARBERS ----------
-- IMPORTANT: replace 'REPLACE_ME_calendar_id' with the real Calendar ID from
-- your Google Calendar setup (Calendar Settings → Integrate calendar → Calendar ID,
-- looks like an email address, e.g. abc123@group.calendar.google.com)
INSERT INTO barbers (shop_id, name, specialties, calendar_id, active)
VALUES
  ((SELECT id FROM shops LIMIT 1), 'Deniz', ARRAY['fades','classic cuts'], 'deutschmitdigga@gmail.com', true),
  ((SELECT id FROM shops LIMIT 1), 'Omar', ARRAY['beard trim'], 'deutschmitdigga@gmail.com', true),
  ((SELECT id FROM shops LIMIT 1), 'Lukas', ARRAY['kids cuts','styling'], 'deutschmitdigga@gmail.com', true);

-- ---------- FAQ ENTRIES ----------
INSERT INTO faq_entries (shop_id, question, answer, category)
VALUES
  ((SELECT id FROM shops LIMIT 1), 'What payment methods do you accept?', 'We accept cash, EC-Karte, and all major credit cards. Contactless payment is also available.', 'payment'),
  ((SELECT id FROM shops LIMIT 1), 'Do you offer a student discount?', 'Yes, students get 10% off with a valid student ID, Monday to Thursday.', 'pricing'),
  ((SELECT id FROM shops LIMIT 1), 'Is the shop wheelchair accessible?', 'Yes, we have a step-free entrance and an accessible chair station.', 'access'),
  ((SELECT id FROM shops LIMIT 1), 'What hair products do you use?', 'We use American Crew and Reuzel products for styling, and Wahl professional clippers.', 'products'),
  ((SELECT id FROM shops LIMIT 1), 'Do you sell gift cards?', 'Yes, gift cards are available in-store starting from 20 euros.', 'gift_cards'),
  ((SELECT id FROM shops LIMIT 1), 'Do I need to book in advance?', 'Walk-ins are welcome, but booking ahead guarantees your preferred time and barber.', 'booking'),
  ((SELECT id FROM shops LIMIT 1), 'Do you cut children''s hair?', 'Yes, Lukas specializes in kids'' haircuts, starting from age 3.', 'services'),
  ((SELECT id FROM shops LIMIT 1), 'Is there parking nearby?', 'Free street parking is available after 18:00, and there is a paid parking garage 2 minutes away.', 'parking'),
  ((SELECT id FROM shops LIMIT 1), 'What are your opening hours?', 'We are open Monday to Friday 9:00-19:00, Saturday 9:00-16:00, and closed on Sunday.', 'hours'),
  ((SELECT id FROM shops LIMIT 1), 'Can I cancel or reschedule my appointment?', 'Yes, just call or message us at least 2 hours before your appointment.', 'booking');

-- ---------- VERIFY ----------
-- Run these after the inserts above to confirm everything landed correctly
SELECT 'services' as table_name, count(*) FROM services
UNION ALL
SELECT 'barbers', count(*) FROM barbers
UNION ALL
SELECT 'faq_entries', count(*) FROM faq_entries;