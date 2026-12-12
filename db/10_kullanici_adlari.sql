-- Unvanla kayıtlı hesaplara (yönetici ve garaj amirleri) gerçek ad soyad verilir. Veriler silinmez.
UPDATE kullanici SET ad_soyad = 'Tuncay Er' WHERE kullanici_adi = 'admin' AND ad_soyad = 'Sistem Yöneticisi';
UPDATE kullanici SET ad_soyad = 'Serdar Kaplan' WHERE kullanici_adi = 'balgat' AND ad_soyad = 'Balgat Garaj Amiri';
UPDATE kullanici SET ad_soyad = 'Gülay Ekinci' WHERE kullanici_adi = 'mithatpasa' AND ad_soyad = 'Mithatpaşa Garaj Amiri';
UPDATE kullanici SET ad_soyad = 'Orhan Demirtaş' WHERE kullanici_adi = 'batikent' AND ad_soyad = 'Batıkent Garaj Amiri';
