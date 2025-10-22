## Proje Kapsamı

Atlas, Türkiye'nin en çok kullanılan e-ticaret platformlarından biri. Milyonlarca aktif kullanıcısı bulunan bu platform, yıllar önce monolitik bir mimari ile geliştirilmişti. O dönemlerde kullanıcı sayısı düşük olduğu için sistem ihtiyaçları karşılayabiliyordu. Ancak son yıllarda artan trafik, yoğun kampanya dönemleri ve genişleyen ürün kataloğu, mevcut altyapının sınırlarını zorlamaya başladı.

Kampanya saatlerinde sistem yükü kaldıramıyor, kullanıcılar hata sayfalarıyla karşılaşıyor. Bazı istekler 5-7 saniye içinde yanıtlanıyor ve bu durum kullanıcı deneyimini olumsuz etkiliyor. Özellikle ödeme adımlarında yaşanan yavaşlık, sepet terk oranlarını ciddi şekilde artırıyor. Sistem ayrıca zaman zaman bot login girişleri tespit ediyor ve bu saldırılar, hem performans hem de güvenlik açısından tehdit oluşturuyor.

## Proje Kapsamı

Uygulamanın dağıtım süreçleri de çok uzun sürüyor. Küçük bir değişiklik yapmak bile saatler alıyor, bu da geliştirme ekiplerinin verimliliğini düşürüyor. Sorun çıktığında uygulamayı yeniden başlatmak ise uzun zaman alıyor, bu da operasyonel aksaklıklara yol açıyor. Legacy ortam nedeniyle kaynak artırımı hızlı yapılamıyor ve trafik dalgalanmalarında kullanıcılar etkileniyor. Ayrıca sistemin performansını anlık olarak izlemek mümkün değil; bu da sorunların tespitini ve çözümünü geciktiriyor.

Bunun yanında, platformda kullanıcı verileri işlendiği için KVKK ve GDPR gibi regülasyonlara uyum sağlanması gerekiyor. Fakat eski yapı bu gereksinimleri karşılamakta yetersiz kalıyor. Farklı geliştirme ekipleri (UI/UX, frontend, backend) kendi lokal ortamlarında bağımsız çalıştığı için versiyon karmaşası yaşanıyor, test süreçleri verimsiz ilerliyor ve uygulama yapıları arasında yedeklilik eksikliği büyük bir risk oluşturuyor.

## Projende Takabileceğin Şapkalar

### Planlama
Projenin maliyet ve efor planlamalarını yapar. Teknik ihtiyaçları önden analiz eder ve planlar.

### Analiz
Projedeki gereksinimleri belirler. Gereksinimleri analiz eder. Sistem için çözüm üretir ve tasarımını yapar.

### Operasyon
Sistemin altyapı ve platform operasyon işlemlerini gerçekleştirir.

### Geliştirme
Sistemde yer alan ürün/servis/platformun geliştirme fonksiyonunu gerçekleştirir.

## Bu Projede Hangi Şapkaları Neden Taktın?

En az iki şapka takmanız gerekir, ikiden fazla şapka takabilirsiniz. Sunum sırasında çözümlerini taktığın şapkanın dilinden anlatmanı istiyor olacağız.

- ☐ Planlamacı
- ☐ Operasyoncu
- ☐ Geliştirici
- ☐ Analist

## Projen için küçük bir planlama

### Proje aksiyonlarını belirle

1. Projedeki ihtiyacı anla
2. Hangi çözüm noktaları için hangi şapkaları takacağını belirle
3. Çözümünü geliştir
4. Sunumunu hazırla
5. Girdiğin rollere uygun bir dilde sunumunu gerçekleştir

**Not:** Seçtiğin rollerin proje puanına bir etkisi olmayacaktır. Senin kamp boyunca öğrendiklerini uygun rollerde aktarmanı ve yaratıcılığını kullanmanı istiyor olacağız.

#### Mimari Bileşenler
Yardımcı olması için kullanabileceğiniz bileşenlerden birkaç örnek teknolojiyi aşağıda paylaşıyoruz. Gerisi sizin hayal gücünüze kalıyor.

*Mevcut Mimari*\
User/Client->Load Balancer->[Uygulama->Database]

[Uygulama->Database] Server içerisinde ve şu servisleri içermekte:
Kullanıcı Servisi, Ödeme Servisi, Katalog Servisi

#### Kullanabileceğin altyapı bileşenler:
- Fiziksel Sunucu
- VMware (Sanallaştırma Ortamı)
- Openshift (Kubernetes)
- RHEV (Sanallaştırma Ortamı)
- Hyper-V (Sanallaştırma Ortamı)
- Docker (Container)

#### Ara Katman Bileşenleri
- Uygulama Sunucusu (Backend)
- Veritabanı Sunucusu
- Web Sunucu (Frontend)
- Postgreq SQL, MongdoDB,
- SQL Server, Oracle
- LMS
- Ngnix, Kafka, Redis vb.

#### Bulut Hizmet Modelleri
- Hosting
- IaaS
- PaaS
- SaaS

#### Kullanabileceğin İşletim Sistemleri
- Linux (Centos, Ubuntu)
- Windows Servers
- Unix (Solarix, AIX, HP-UX vb.)

#### Network ve Güvenlik Bileşenleri
- Firewall
- Load Balancer
- OTP
- SSLVPN
- 2 Factor Auth

## Dönüşüm Planı

1. Yoğun kampanya dönemlerinde artan trafik nedeniyle sistem yükü kaldıramıyor, hata oranları yükseliyor.
2. API yanıt süreleri uzuyor, özellikle ödeme adımlarında kullanıcı deneyimi olumsuz etkileniyor.
3. Platformda zaman zaman bot login girişleri tespit ediliyor, güvenlik zafiyetleri oluşuyor.
4. Artan lisans maliyetleri proje bütçesini zorlamaya başladı.
5. Legacy altyapı nedeniyle anlık kaynak arttırımı yapılamıyor, performans düşüyor.
6. Canlı sistem performansı monitörize edilemiyor, sorunları geç tespit ediliyor.
7. Geliştirme ekipleri arasındaki bağımsız local çalışmalardan dolayı versiyon karmaşası yaşanıyor.
8. Deployment süreçleri uzun sürüyor, uygulama restart süreçleri çok uzun sürüyor.
9. Yüksek erişilebilirlik sağlanamıyor, kampanya dönemlerinde erişim kesintileri yaşanıyor.
10. Yoğun kampanya dönemlerinde artan trafik nedeniyle sistem yükü kaldıramıyor, hata oranları yükseliyor.
11. KVKK ve GDPR gibi regülasyonlar mevcut altyapıda tam uyumlu değil.
12. Test süreçleri yetersiz, hatalar canlı ortama taşınabiliyor.
13. Yedeklilik eksikliği nedeniyle sistem hatalarında tüm platform etkileniyor.
14. DevOps ve SRE süreçleri uygulanmıyor, Operasyonel verimlilik düşük.

### Proje Değerlendirme Kriterleri
#### Mevcut Durum Analizi
- Çalışma alanına hakimiyet ve teknik/mesleki bilgi (alanında uzmanlık)
- Mevcut durum değerlendirmesi (Modelin avantaj ve dezavantajları)
- Mevcut süreçleri farklı açılardan değerlendirebilme ve iyileştirilmesine odaklanmak

#### Strateji Oluşturma
- Uygulama, iş akış modeli oluşturmak (Teknoloji yöntem-ürün-süreç-teknik-sistem vb.)
- Hizmet modeli mimari kurgusu (Modellenmiş hali)

#### Hayata Geçirme
- Bulut Bilişimciler platformunda;
- Kullanılacak ürünlerin kurulumu ve konfigürasyonu
- Uygulamanın geliştirilmesi

#### Temsil/Sunum
- Sunum esnasında komisyon üyeleri ile etkili iletişim kurmak, kendini açık ve net ifade edebilmek
- Konuya hakimiyet
- Strateji ve önerileri etkin bir akışta/içerikte aktarma
- Sunum zamanını etkin şekilde kullanmak
- Soruları etkin şekilde cevaplamak
- Sunum kalitesi (sunum tasarımı, görsellik, akıcılık vs.)

## Dikkat Edilmesi Gerekenler

- **Sunum Süresi:** 10 dakika
- **Soru Cevap Süresi:** 5 dakika
- **Sunum Sayfa Sayısı:** En Fazla 5 Sayfa (kendinizi tanıtma, sunum kapağı vb hariçtir) ve Prototip