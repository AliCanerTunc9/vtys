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
-- REFERANS BÜTÜNLÜĞÜ DENEMESİ (hata vermesi beklenir)
-- ----------------------------------------------------------------------------

-- Bu müşterinin SATIN_ALIR tablosunda satın alma kaydı olduğu için Access silmeye
-- izin vermez ("...ilişkili kayıtlar nedeniyle silinemiyor" benzeri bir uyarı verir).
DELETE FROM MUSTERI
WHERE kimlik_no = '12345678901';
