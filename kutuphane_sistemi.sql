
--   Hazırlayan: Yusuf Eren Aykurt




-- 1. VERİTABANI OLUŞTURMA


CREATE DATABASE IF NOT EXISTS kutuphane_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_turkish_ci;

USE kutuphane_db;



-- DDL - TABLO OLUŞTURMA (CREATE TABLE)



-- TABLO 1: KITAP

CREATE TABLE Kitap (
    kitap_id        INT             NOT NULL AUTO_INCREMENT,
    isbn            VARCHAR(20)     NOT NULL UNIQUE,
    baslik          VARCHAR(255)    NOT NULL,
    yazar           VARCHAR(150)    NOT NULL,
    yayinevi        VARCHAR(150),
    yayin_yili      YEAR,
    kategori        VARCHAR(100),
    toplam_adet     INT             NOT NULL DEFAULT 1,
    mevcut_adet     INT             NOT NULL DEFAULT 1,
    raf_no          VARCHAR(20),
    CONSTRAINT pk_kitap       PRIMARY KEY (kitap_id),
    CONSTRAINT chk_adet       CHECK (mevcut_adet >= 0),
    CONSTRAINT chk_toplam     CHECK (toplam_adet >= 1)
);


-- TABLO 2: OGRENCI

CREATE TABLE Ogrenci (
    ogrenci_id      INT             NOT NULL AUTO_INCREMENT,
    ogrenci_no      VARCHAR(20)     NOT NULL UNIQUE,
    ad              VARCHAR(100)    NOT NULL,
    soyad           VARCHAR(100)    NOT NULL,
    email           VARCHAR(150)    UNIQUE,
    telefon         VARCHAR(20),
    bolum           VARCHAR(150),
    kayit_tarihi    DATE            NOT NULL DEFAULT (CURRENT_DATE),
    aktif_mi        TINYINT(1)      NOT NULL DEFAULT 1,
    CONSTRAINT pk_ogrenci PRIMARY KEY (ogrenci_id)
);


-- TABLO 3: GOREVLI

CREATE TABLE Gorevli (
    gorevli_id      INT             NOT NULL AUTO_INCREMENT,
    sicil_no        VARCHAR(20)     NOT NULL UNIQUE,
    ad              VARCHAR(100)    NOT NULL,
    soyad           VARCHAR(100)    NOT NULL,
    email           VARCHAR(150)    UNIQUE,
    telefon         VARCHAR(20),
    pozisyon        VARCHAR(100)    NOT NULL DEFAULT 'Kütüphane Görevlisi',
    ise_baslama     DATE            NOT NULL,
    aktif_mi        TINYINT(1)      NOT NULL DEFAULT 1,
    CONSTRAINT pk_gorevli PRIMARY KEY (gorevli_id)
);


-- TABLO 4: ODUNC_ALMA

CREATE TABLE Odunc_Alma (
    odunc_id        INT             NOT NULL AUTO_INCREMENT,
    ogrenci_id      INT             NOT NULL,
    kitap_id        INT             NOT NULL,
    gorevli_id      INT             NOT NULL,
    odunc_tarihi    DATE            NOT NULL DEFAULT (CURRENT_DATE),
    son_iade_tarihi DATE            NOT NULL,
    durum           ENUM('Ödünçte','İade Edildi','Gecikmiş') NOT NULL DEFAULT 'Ödünçte',
    CONSTRAINT pk_odunc        PRIMARY KEY (odunc_id),
    CONSTRAINT fk_odunc_ogr    FOREIGN KEY (ogrenci_id)  REFERENCES Ogrenci(ogrenci_id),
    CONSTRAINT fk_odunc_kitap  FOREIGN KEY (kitap_id)    REFERENCES Kitap(kitap_id),
    CONSTRAINT fk_odunc_grev   FOREIGN KEY (gorevli_id)  REFERENCES Gorevli(gorevli_id),
    CONSTRAINT chk_iade_tarihi CHECK (son_iade_tarihi > odunc_tarihi)
);


-- TABLO 5: IADE

CREATE TABLE Iade (
    iade_id         INT             NOT NULL AUTO_INCREMENT,
    odunc_id        INT             NOT NULL UNIQUE,
    gorevli_id      INT             NOT NULL,
    iade_tarihi     DATE            NOT NULL DEFAULT (CURRENT_DATE),
    kitap_durumu    ENUM('İyi','Hasarlı','Kayıp') NOT NULL DEFAULT 'İyi',
    notlar          VARCHAR(255),
    CONSTRAINT pk_iade         PRIMARY KEY (iade_id),
    CONSTRAINT fk_iade_odunc   FOREIGN KEY (odunc_id)   REFERENCES Odunc_Alma(odunc_id),
    CONSTRAINT fk_iade_gorevli FOREIGN KEY (gorevli_id) REFERENCES Gorevli(gorevli_id)
);


-- TABLO 6: CEZA

CREATE TABLE Ceza (
    ceza_id         INT             NOT NULL AUTO_INCREMENT,
    odunc_id        INT             NOT NULL,
    ogrenci_id      INT             NOT NULL,
    ceza_turu       ENUM('Gecikme','Hasar','Kayıp') NOT NULL,
    gun_sayisi      INT             DEFAULT 0,
    ceza_tutari     DECIMAL(8,2)    NOT NULL DEFAULT 0.00,
    odeme_durumu    ENUM('Ödenmedi','Kısmen Ödendi','Ödendi') NOT NULL DEFAULT 'Ödenmedi',
    olusturma_tarihi DATE           NOT NULL DEFAULT (CURRENT_DATE),
    odeme_tarihi    DATE,
    CONSTRAINT pk_ceza         PRIMARY KEY (ceza_id),
    CONSTRAINT fk_ceza_odunc   FOREIGN KEY (odunc_id)   REFERENCES Odunc_Alma(odunc_id),
    CONSTRAINT fk_ceza_ogr     FOREIGN KEY (ogrenci_id) REFERENCES Ogrenci(ogrenci_id)
);


-- DDL - İNDEKS OLUŞTURMA (CREATE INDEX)


CREATE INDEX idx_kitap_yazar    ON Kitap(yazar);
CREATE INDEX idx_kitap_kategori ON Kitap(kategori);
CREATE INDEX idx_odunc_tarih    ON Odunc_Alma(odunc_tarihi);
CREATE INDEX idx_odunc_durum    ON Odunc_Alma(durum);
CREATE INDEX idx_ceza_odeme     ON Ceza(odeme_durumu);



-- DML - VERİ EKLEME (INSERT)



-- KITAP Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Kitap (isbn, baslik, yazar, yayinevi, yayin_yili, kategori, toplam_adet, mevcut_adet, raf_no)
VALUES
    ('978-975-263-084-2', 'Tutunamayanlar',              'Oğuz Atay',              'İletişim Yayınları',   1971, 'Roman',          3, 3, 'A-12'),
    ('978-975-510-428-7', 'İnce Memed',                  'Yaşar Kemal',            'Yapı Kredi Yayınları', 1955, 'Roman',          4, 4, 'A-15'),
    ('978-975-468-657-1', 'Kürk Mantolu Madonna',        'Sabahattin Ali',         'Yapı Kredi Yayınları', 1943, 'Roman',          5, 5, 'A-08'),
    ('978-975-342-108-4', 'Nutuk',                       'Mustafa Kemal Atatürk',  'Öğün Yayınları',       1927, 'Tarih',          2, 2, 'B-01'),
    ('978-975-289-476-3', 'Veri Tabanı Sistemleri',      'Ramez Elmasri',          'Pearson',              2015, 'Bilişim',        3, 3, 'C-04'),
    ('978-975-534-219-8', 'Yapay Zekaya Giriş',          'Stuart Russell',         'Nobel Akademik',       2020, 'Bilişim',        2, 2, 'C-06'),
    ('978-975-376-183-5', 'Matematik Analiz',            'Walter Rudin',           'McGraw-Hill',          2019, 'Matematik',      4, 4, 'D-11'),
    ('978-975-121-042-6', 'Sherlock Holmes',             'Arthur Conan Doyle',     'Can Yayınları',        1892, 'Polisiye',       6, 6, 'E-03');


-- OGRENCI Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Ogrenci (ogrenci_no, ad, soyad, email, telefon, bolum, kayit_tarihi)
VALUES
    ('2021001', 'Ayşe',    'Kaya',     'ayse.kaya@uni.edu.tr',     '0532 111 22 33', 'Bilgisayar Mühendisliği', '2021-09-15'),
    ('2021002', 'Mehmet',  'Demir',    'mehmet.demir@uni.edu.tr',  '0533 222 33 44', 'Elektrik Mühendisliği',   '2021-09-15'),
    ('2020003', 'Zeynep',  'Çelik',    'zeynep.celik@uni.edu.tr',  '0534 333 44 55', 'Türk Dili ve Edebiyatı',  '2020-09-14'),
    ('2022004', 'Ali',     'Şahin',    'ali.sahin@uni.edu.tr',     '0535 444 55 66', 'Matematik',               '2022-09-12'),
    ('2020005', 'Fatma',   'Yıldız',   'fatma.yildiz@uni.edu.tr',  '0536 555 66 77', 'Tarih',                   '2020-09-14'),
    ('2023006', 'Can',     'Öztürk',   'can.ozturk@uni.edu.tr',    '0537 666 77 88', 'Bilgisayar Mühendisliği', '2023-09-11'),
    ('2019007', 'Selin',   'Arslan',   'selin.arslan@uni.edu.tr',  '0538 777 88 99', 'Fizik',                   '2019-09-16');


-- GOREVLI Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Gorevli (sicil_no, ad, soyad, email, telefon, pozisyon, ise_baslama)
VALUES
    ('G001', 'Hüseyin',  'Koç',      'huseyin.koc@kutuphane.gov.tr',    '0312 100 10 01', 'Kütüphane Müdürü',     '2010-03-01'),
    ('G002', 'Nur',      'Erdoğan',  'nur.erdogan@kutuphane.gov.tr',    '0312 100 10 02', 'Kütüphane Görevlisi',  '2015-06-15'),
    ('G003', 'Kadir',    'Yılmaz',   'kadir.yilmaz@kutuphane.gov.tr',   '0312 100 10 03', 'Kütüphane Görevlisi',  '2018-01-20'),
    ('G004', 'Emine',    'Aktaş',    'emine.aktas@kutuphane.gov.tr',    '0312 100 10 04', 'Kataloglama Uzmanı',   '2016-09-05'),
    ('G005', 'Tarık',    'Güneş',    'tarik.gunes@kutuphane.gov.tr',    '0312 100 10 05', 'Kütüphane Görevlisi',  '2021-04-10');


-- ODUNC_ALMA Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Odunc_Alma (ogrenci_id, kitap_id, gorevli_id, odunc_tarihi, son_iade_tarihi, durum)
VALUES
    (1, 3, 2, '2024-03-01', '2024-03-15', 'İade Edildi'),
    (2, 5, 3, '2024-03-05', '2024-03-19', 'İade Edildi'),
    (3, 1, 2, '2024-03-10', '2024-03-24', 'Gecikmiş'),
    (4, 7, 4, '2024-03-12', '2024-03-26', 'Ödünçte'),
    (5, 2, 3, '2024-02-20', '2024-03-06', 'Gecikmiş'),
    (6, 6, 5, '2024-03-15', '2024-03-29', 'Ödünçte'),
    (1, 8, 2, '2024-03-18', '2024-04-01', 'Ödünçte');

-- Ödünç verilen kitapların mevcut_adet'ini güncelle
UPDATE Kitap SET mevcut_adet = mevcut_adet - 1 WHERE kitap_id IN (7, 6, 8);

-- IADE Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Iade (odunc_id, gorevli_id, iade_tarihi, kitap_durumu, notlar)
VALUES
    (1, 2, '2024-03-14', 'İyi',     'Zamanında iade edildi.'),
    (2, 3, '2024-03-19', 'İyi',     'Zamanında iade edildi.'),
    (3, 2, '2024-03-30', 'İyi',     '6 gün gecikmeli iade.'),
    (5, 4, '2024-03-20', 'Hasarlı', 'Kitabın kapağı yıpranmış.'),
    (4, 3, '2024-04-01', 'İyi',     'Zamanında iade edildi.');

-- İade edilen kitapların mevcut_adet'ini güncelle
UPDATE Kitap SET mevcut_adet = mevcut_adet + 1 WHERE kitap_id = 7;

-- İade durumlarını güncelle
UPDATE Odunc_Alma SET durum = 'İade Edildi' WHERE odunc_id IN (3, 4, 5);


-- CEZA Tablosuna INSERT (min. 5 kayıt)

INSERT INTO Ceza (odunc_id, ogrenci_id, ceza_turu, gun_sayisi, ceza_tutari, odeme_durumu, olusturma_tarihi)
VALUES
    (3, 3, 'Gecikme', 6,   12.00, 'Ödendi',          '2024-03-30'),
    (5, 5, 'Gecikme', 14,  28.00, 'Ödenmedi',         '2024-03-20'),
    (5, 5, 'Hasar',   0,   50.00, 'Kısmen Ödendi',    '2024-03-20'),
    (2, 2, 'Gecikme', 0,    0.00, 'Ödendi',           '2024-03-19'),
    (1, 1, 'Gecikme', 0,    0.00, 'Ödendi',           '2024-03-14');

-- Ödenen cezanın ödeme tarihini güncelle
UPDATE Ceza SET odeme_tarihi = '2024-03-30' WHERE ceza_id = 1;
UPDATE Ceza SET odeme_tarihi = '2024-03-14' WHERE ceza_id = 5;



-- DML - VERİ GÜNCELLEME (UPDATE)


-- Öğrencinin bölümünü güncelle
UPDATE Ogrenci
SET bolum = 'Yazılım Mühendisliği'
WHERE ogrenci_no = '2021001';

-- Kitabın mevcut adetini güncelle (yeni kopya alındı)
UPDATE Kitap
SET toplam_adet = toplam_adet + 1,
    mevcut_adet = mevcut_adet + 1
WHERE isbn = '978-975-263-084-2';

-- Görevlinin pozisyonunu güncelle
UPDATE Gorevli
SET pozisyon = 'Kıdemli Kütüphane Görevlisi'
WHERE sicil_no = 'G002';

-- Gecikmiş ödüncü güncelle
UPDATE Odunc_Alma
SET durum = 'Gecikmiş'
WHERE son_iade_tarihi < CURRENT_DATE AND durum = 'Ödünçte';

-- Ceza tutarını güncelle (hasar bedeli revize edildi)
UPDATE Ceza
SET ceza_tutari = 75.00
WHERE ceza_id = 3 AND ceza_turu = 'Hasar';



-- DML - VERİ SİLME (DELETE)


-- Test/hatalı girilen ceza kaydını sil 
DELETE FROM Ceza
WHERE ceza_tutari = 0.00
  AND odeme_durumu = 'Ödendi'
  AND ceza_turu = 'Gecikme';

-- Pasif öğrenci kaydı sil
-- NOT: Gerçek sistemde soft-delete tercih edilir 
UPDATE Ogrenci
SET aktif_mi = 0
WHERE ogrenci_no = '2019007';



-- YARDIMCI SORGULAR (SELECT - Kontrol Amaçlı)


-- Tüm tabloları listele
SELECT 'Kitap'        AS tablo, COUNT(*) AS kayit_sayisi FROM Kitap
UNION ALL
SELECT 'Ogrenci',     COUNT(*) FROM Ogrenci
UNION ALL
SELECT 'Gorevli',     COUNT(*) FROM Gorevli
UNION ALL
SELECT 'Odunc_Alma',  COUNT(*) FROM Odunc_Alma
UNION ALL
SELECT 'Iade',        COUNT(*) FROM Iade
UNION ALL
SELECT 'Ceza',        COUNT(*) FROM Ceza;

-- Şu an ödünçte olan kitaplar
SELECT o.ad, o.soyad, k.baslik, k.yazar,
       oa.odunc_tarihi, oa.son_iade_tarihi, oa.durum
FROM Odunc_Alma oa
JOIN Ogrenci o  ON oa.ogrenci_id = o.ogrenci_id
JOIN Kitap   k  ON oa.kitap_id   = k.kitap_id
WHERE oa.durum IN ('Ödünçte', 'Gecikmiş')
ORDER BY oa.son_iade_tarihi;

-- Ödenmemiş cezalar
SELECT o.ad, o.soyad, c.ceza_turu, c.gun_sayisi,
       c.ceza_tutari, c.odeme_durumu
FROM Ceza c
JOIN Ogrenci o ON c.ogrenci_id = o.ogrenci_id
WHERE c.odeme_durumu != 'Ödendi'
ORDER BY c.ceza_tutari DESC;

-- Kategoriye göre kitap sayısı
SELECT kategori, COUNT(*) AS kitap_sayisi, SUM(toplam_adet) AS toplam_kopya
FROM Kitap
GROUP BY kategori
ORDER BY toplam_kopya DESC;



-- DDL - GÖRÜNÜM (VIEW) OLUŞTURMA


-- Aktif ödünçleri gösteren görünüm
CREATE OR REPLACE VIEW v_aktif_oduncler AS
SELECT
    oa.odunc_id,
    CONCAT(o.ad, ' ', o.soyad)  AS ogrenci_adi,
    o.ogrenci_no,
    k.baslik                    AS kitap_adi,
    k.isbn,
    oa.odunc_tarihi,
    oa.son_iade_tarihi,
    DATEDIFF(CURRENT_DATE, oa.son_iade_tarihi) AS gecikme_gunu,
    oa.durum
FROM Odunc_Alma oa
JOIN Ogrenci o ON oa.ogrenci_id = o.ogrenci_id
JOIN Kitap   k ON oa.kitap_id   = k.kitap_id
WHERE oa.durum IN ('Ödünçte', 'Gecikmiş');

-- Öğrenci ceza özeti görünümü
CREATE OR REPLACE VIEW v_ogrenci_ceza_ozeti AS
SELECT
    o.ogrenci_no,
    CONCAT(o.ad, ' ', o.soyad)  AS ogrenci_adi,
    o.bolum,
    COUNT(c.ceza_id)             AS toplam_ceza,
    SUM(c.ceza_tutari)           AS toplam_tutar,
    SUM(CASE WHEN c.odeme_durumu = 'Ödenmedi' THEN c.ceza_tutari ELSE 0 END) AS odenmemis_tutar
FROM Ogrenci o
LEFT JOIN Ceza c ON o.ogrenci_id = c.ogrenci_id
GROUP BY o.ogrenci_id, o.ogrenci_no, o.ad, o.soyad, o.bolum;

