-- Türkçe karakterlerin doğru kaydedilmesi için istemci karakter seti.
SET NAMES utf8mb4;

-- ============================================================================
-- BÖLÜM 1 – MySQL ŞEMASI
-- Docker'da MySQL ilk kez başlatılırken (boş veri dizininde) bu bölüm çalışır.
-- ============================================================================

CREATE TABLE urun (
    urun_no BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    marka VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    teknik_ozellikler TEXT,
    birim_fiyati DECIMAL(12, 2) NOT NULL,
    garanti_suresi_ay SMALLINT UNSIGNED,
    stok_miktari INT UNSIGNED NOT NULL,
    PRIMARY KEY (urun_no),
    CONSTRAINT chk_urun_birim_fiyati CHECK (birim_fiyati >= 0)
);

CREATE TABLE sirket (
    sirket_no BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    ad VARCHAR(150) NOT NULL,
    adres VARCHAR(255),
    PRIMARY KEY (sirket_no)
);

-- Çok değerli nitelik: bir şirketin birden fazla telefon numarası olabilir.
CREATE TABLE sirket_telefon (
    sirket_no BIGINT UNSIGNED NOT NULL,
    telefon_no VARCHAR(32) NOT NULL,
    PRIMARY KEY (sirket_no, telefon_no),
    CONSTRAINT fk_sirket_telefon_sirket FOREIGN KEY (sirket_no) REFERENCES sirket (sirket_no) ON DELETE CASCADE
);

CREATE TABLE musteri (
    kimlik_no VARCHAR(32) NOT NULL,
    ad VARCHAR(150) NOT NULL,
    adres VARCHAR(255),
    PRIMARY KEY (kimlik_no)
);

-- Çok değerli nitelik: bir müşterinin birden fazla telefon numarası olabilir.
CREATE TABLE musteri_telefon (
    kimlik_no VARCHAR(32) NOT NULL,
    telefon_no VARCHAR(32) NOT NULL,
    PRIMARY KEY (kimlik_no, telefon_no),
    CONSTRAINT fk_musteri_telefon_musteri FOREIGN KEY (kimlik_no) REFERENCES musteri (kimlik_no) ON DELETE CASCADE
);

CREATE TABLE fatura (
    fatura_no BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tutar DECIMAL(12, 2) NOT NULL,
    tarih DATE NOT NULL,
    PRIMARY KEY (fatura_no),
    CONSTRAINT chk_fatura_tutar CHECK (tutar >= 0)
);


CREATE TABLE satar (
    sirket_no BIGINT UNSIGNED NOT NULL,
    urun_no BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (sirket_no, urun_no),
    CONSTRAINT fk_satar_sirket FOREIGN KEY (sirket_no) REFERENCES sirket (sirket_no) ON DELETE CASCADE,
    CONSTRAINT fk_satar_urun FOREIGN KEY (urun_no) REFERENCES urun (urun_no) ON DELETE CASCADE
);


CREATE TABLE satin_alir (
    urun_no BIGINT UNSIGNED NOT NULL,
    kimlik_no VARCHAR(32) NOT NULL,
    fatura_no BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (urun_no, kimlik_no),
    CONSTRAINT fk_satin_alir_urun FOREIGN KEY (urun_no) REFERENCES urun (urun_no) ON DELETE CASCADE,
    CONSTRAINT fk_satin_alir_musteri FOREIGN KEY (kimlik_no) REFERENCES musteri (kimlik_no) ON DELETE CASCADE,
    CONSTRAINT fk_satin_alir_fatura FOREIGN KEY (fatura_no) REFERENCES fatura (fatura_no) ON DELETE CASCADE
);

-- ----------------------------------------------------------------------------
-- ÖRNEK VERİ (seed)
-- Bölüm 2'deki sorgularla uyumludur: S1 (Bursa), U1 (Logitech), U2 (müşteri
-- 34567890123), U3 (fatura 1003), D1–D3 (şirket 1, ürün 5), referans bütünlüğü
-- denemesi (müşteri 12345678901).
-- ----------------------------------------------------------------------------

INSERT INTO urun (urun_no, marka, model, teknik_ozellikler, birim_fiyati, garanti_suresi_ay, stok_miktari) VALUES
    (1, 'Logitech', 'MX Master 3S', 'Kablosuz mouse, 8000 DPI, Bluetooth', 3499.00, 24, 25),
    (2, 'Logitech', 'K380', 'Çok cihazlı Bluetooth klavye', 1299.00, 24, 40),
    (3, 'Samsung', 'Galaxy S24', '8 GB RAM, 256 GB depolama, 6.2" ekran', 32999.00, 24, 15),
    (4, 'Lenovo', 'IdeaPad 3', 'Ryzen 5, 16 GB RAM, 512 GB SSD, 15.6" ekran', 18499.00, 24, 10),
    (5, 'Sony', 'WH-1000XM5', 'Gürültü engelleyici kablosuz kulaklık', 10999.00, 24, 8);

INSERT INTO sirket (sirket_no, ad, adres) VALUES
    (1, 'Bursa Teknoloji A.Ş.', 'Nilüfer, Bursa'),
    (2, 'Anadolu Bilişim Ltd. Şti.', 'Çankaya, Ankara'),
    (3, 'Mega Elektronik A.Ş.', 'Şişli, İstanbul');

INSERT INTO sirket_telefon (sirket_no, telefon_no) VALUES
    (1, '0224 111 11 11'),
    (1, '0224 111 11 12'),
    (2, '0312 222 22 22'),
    (3, '0212 333 33 33');

INSERT INTO musteri (kimlik_no, ad, adres) VALUES
    ('12345678901', 'Ahmet Yılmaz', 'Osmangazi, Bursa'),
    ('23456789012', 'Ayşe Demir', 'Çankaya, Ankara'),
    ('34567890123', 'Mehmet Kaya', 'Kadıköy, İstanbul'),
    ('45678901234', 'Zeynep Arslan', 'Nilüfer, Bursa');

INSERT INTO musteri_telefon (kimlik_no, telefon_no) VALUES
    ('12345678901', '0532 111 22 33'),
    ('12345678901', '0224 555 66 77'),
    ('23456789012', '0533 222 33 44'),
    ('34567890123', '0541 333 44 55'),
    ('45678901234', '0505 444 55 66');

-- Fatura tutarı = faturadaki ürünlerin birim fiyatları toplamı (S4 ile doğrulanır).
INSERT INTO fatura (fatura_no, tutar, tarih) VALUES
    (1001, 19798.00, '2026-10-05'),
    (1002, 32999.00, '2026-10-18'),
    (1003, 4798.00, '2026-11-02'),
    (1004, 3499.00, '2026-11-20');

INSERT INTO satar (sirket_no, urun_no) VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (2, 4),
    (3, 1),
    (3, 4),
    (3, 5);

INSERT INTO satin_alir (urun_no, kimlik_no, fatura_no) VALUES
    (4, '12345678901', 1001),
    (2, '12345678901', 1001),
    (3, '23456789012', 1002),
    (1, '34567890123', 1003),
    (2, '34567890123', 1003),
    (1, '12345678901', 1004);


-- ============================================================================
-- BÖLÜM 2 – ACCESS SORGULARI (MySQL'de ÇALIŞTIRILMAZ)
-- Aşağıdaki bölüm, MySQL tarafından yok sayılması için blok yorum içine alınmıştır.
-- Access'te kullanırken sadece aradaki ifadeleri (yorum işaretleri hariç) tek tek yapıştırın.
-- ============================================================================
/*
-- ============================================================================
-- Eticaret_032490035_032490017_032490050_032490058.accdb için SELECT / UPDATE / DELETE sorguları
-- (MS Access SQL sözdizimi: ANSI-89 modu)
-- ============================================================================
-- Kullanım: Oluştur > Sorgu Tasarımı > SQL Görünümü ekranına her seferinde TEK bir
-- ifade yapıştırıp Çalıştır'a basın. Access SQL görünümü tek seferde tek komut
-- çalıştırır ve "--" yorum satırlarını kabul etmez; bu yüzden yalnızca ifadeleri
-- (noktalı virgüle kadar olan kısmı) yapıştırın.
--
-- Sırayla çalıştırın: önce SELECT sorguları (başlangıç verisi), sonra UPDATE ve
-- DELETE sorguları. UPDATE/DELETE sorguları veriyi kalıcı olarak değiştirir.
--
-- MySQL sürümünden farklar:
--   * LIKE için joker karakter * işaretidir ( % değil ).
--   * Birden fazla JOIN içeren sorgularda birleştirmeler parantez içine alınır.
--   * GROUP_CONCAT yoktur; bu yüzden S1'de her telefon ayrı satırda listelenir.
--   * Tablo adları veritabanındaki gibi büyük harflidir.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- SELECT SORGULARI
-- ----------------------------------------------------------------------------

-- S1 – Bursa'da oturan müşteriler ve telefonları
SELECT M.kimlik_no, M.ad, T.telefon_no
FROM MUSTERI AS M
    LEFT JOIN MUSTERI_TELEFON AS T ON T.kimlik_no = M.kimlik_no
WHERE M.adres LIKE '*Bursa*'
ORDER BY M.ad, T.telefon_no;

-- S2 – Fatura detayları (dört tablonun birleştirilmesi)
SELECT F.fatura_no, F.tarih, M.ad AS musteri, U.marka, U.model, U.birim_fiyati
FROM ((SATIN_ALIR AS SA
    INNER JOIN MUSTERI AS M ON SA.kimlik_no = M.kimlik_no)
    INNER JOIN URUN AS U ON SA.urun_no = U.urun_no)
    INNER JOIN FATURA AS F ON SA.fatura_no = F.fatura_no
ORDER BY F.fatura_no, U.urun_no;

-- S3 – Her şirketin sattığı ürün sayısı
SELECT S.ad AS sirket, COUNT(ST.urun_no) AS urun_sayisi
FROM SIRKET AS S
    INNER JOIN SATAR AS ST ON S.sirket_no = ST.sirket_no
GROUP BY S.sirket_no, S.ad
ORDER BY COUNT(ST.urun_no) DESC, S.ad;

-- S4 – Türetilmiş fatura tutarının hesaplanması ve kayıtlı tutarla karşılaştırılması
SELECT F.fatura_no, F.tutar AS kayitli_tutar,
       SUM(U.birim_fiyati) AS hesaplanan_tutar
FROM (FATURA AS F
    INNER JOIN SATIN_ALIR AS SA ON F.fatura_no = SA.fatura_no)
    INNER JOIN URUN AS U ON SA.urun_no = U.urun_no
GROUP BY F.fatura_no, F.tutar
ORDER BY F.fatura_no;


-- ----------------------------------------------------------------------------
-- UPDATE SORGULARI
-- ----------------------------------------------------------------------------

-- U1 – Logitech ürünlerine %10 zam
UPDATE URUN
SET birim_fiyati = birim_fiyati * 1.10
WHERE marka = 'Logitech';

-- U2 – Müşteri adresi ve telefonunun güncellenmesi (iki ayrı komut, ayrı ayrı çalıştırın)
-- U2a: adres MUSTERI tablosunda tutulur
UPDATE MUSTERI
SET adres = 'Ataşehir, İstanbul'
WHERE kimlik_no = '34567890123';

-- U2b: telefon MUSTERI_TELEFON tablosunda tutulur
UPDATE MUSTERI_TELEFON
SET telefon_no = '0555 333 44 55'
WHERE kimlik_no = '34567890123' AND telefon_no = '0541 333 44 55';

-- U3 – 1003 numaralı faturada satılan ürünlerin stoktan düşülmesi
UPDATE URUN
SET stok_miktari = stok_miktari - 1
WHERE urun_no IN (SELECT urun_no FROM SATIN_ALIR
                  WHERE fatura_no = 1003);


-- ----------------------------------------------------------------------------
-- DELETE SORGULARI
-- ----------------------------------------------------------------------------

-- D1 – Şirketin bir telefon numarasının silinmesi
DELETE FROM SIRKET_TELEFON
WHERE sirket_no = 1 AND telefon_no = '0224 111 11 12';

-- D2 – Satıştan kaldırılan ürünün şirket eşleşmelerinin silinmesi
DELETE FROM SATAR
WHERE urun_no = 5;

-- D3 – Hiç satılmamış ve satıcısı kalmamış ürünlerin silinmesi
-- (D2'den sonra çalıştırılmalıdır; aksi hâlde 5 numaralı ürün SATAR'da kayıtlı olduğu için silinmez)
DELETE FROM URUN
WHERE urun_no NOT IN (SELECT urun_no FROM SATIN_ALIR)
  AND urun_no NOT IN (SELECT urun_no FROM SATAR);


-- ----------------------------------------------------------------------------
-- REFERANS BÜTÜNLÜĞÜ / ON DELETE CASCADE DENEMESİ
-- ----------------------------------------------------------------------------

-- İlişkiler "İlgili Kayıtları Art Arda Sil" (ON DELETE CASCADE) ile tanımlıdır:
-- bu müşteri silinince SATIN_ALIR ve MUSTERI_TELEFON tablolarındaki kayıtları da
-- otomatik silinir; FATURA kayıtları kalır.
DELETE FROM MUSTERI
WHERE kimlik_no = '12345678901';
*/
