-- Uruchom ten skrypt w bazie sklep_test, nie w sklep_prod.

-- 1. Indeksy dla filtrowania i laczenia tabel
CREATE INDEX IF NOT EXISTS idx_zamowienia_data_zam ON zamowienia (data_zam);
CREATE INDEX IF NOT EXISTS idx_zamowienia_kwota ON zamowienia (kwota);
CREATE INDEX IF NOT EXISTS idx_zamowienia_klient_id ON zamowienia (klient_id);
CREATE INDEX IF NOT EXISTS idx_klienci_miasto ON klienci (miasto);

-- 2. Aktualizacja statystyk tabel
ANALYZE klienci;
ANALYZE zamowienia;

-- 3. Zakres dat jest polotwarty, wiec obejmuje caly 2025 rok
EXPLAIN ANALYZE
SELECT id, klient_id, kwota, data_zam
FROM zamowienia
WHERE data_zam >= TIMESTAMP '2025-01-01 00:00:00'
	AND data_zam < TIMESTAMP '2026-01-01 00:00:00'
	AND kwota > 400;

-- 4. Agregacja po LEFT JOIN zachowuje klientow bez zamowien
EXPLAIN ANALYZE
SELECT k.email,
			 COUNT(z.id) AS ile_zamowien
FROM klienci k
LEFT JOIN zamowienia z ON z.klient_id = k.id
WHERE k.miasto = 'Rzeszów'
GROUP BY k.id, k.email;
