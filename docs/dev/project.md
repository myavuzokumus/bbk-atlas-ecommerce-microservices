#document.md bu dökümana göre Atlas E-ticaretin gereksinimlerini iyice analiz etmemiz gerekiyor ve dönüşüm planlarından bize uygun olanlarını seçip bunlara çözüm bulmamız gerekiyor. Şapkalardan ben analiz ve geliştirme seçiyorum çünkü bu alanlarda yetkinliklerim mevcut. Bu projeyi yapmak için 8 günümüz var dolayısıyla seçtiğimiz alanlarda en iyi kapsamlı çözüm mimarini oluşturup jürilere çalışan demo sunmamız gerekiyor.

Amacım olabildiğince yeni nesil açık kaynak teknolojiler kullanarak az maliyet ile yüksek performans elde etmek. Ve sorunu çözerken olabildiğince az kaynak ve tool kullanarak lightweight bir çözüm bulmak ve bilindik tooları kullanarak ileride bir yazılımcı gelince sisteme kolay adapte olabilmesini amaçlıyorum.

Yapmayı düşündüğüm mimarı sırasıyla şu şekilde:

- Cloudflare Load Balancer (DNS seviyesinde cluster çökmeye yönelik static websayfası oluşturularak trafiği "Bakım olduğunu gösteren." bir websiteye yönlendirecek. Flutter ile sağlanabilir yine bu.)
- Cloudflare Tunneling (Sunucu IP adresini arkaplanda saklayarak, gelen saldırıları engellemek.)
- Traeffic (Sunucu içi loadbalancer)
- Docker ile MicroService yapısı kurmak ve bu sayede her hizmete özel ayrılan kaynak ile daha yüksek performans
  - User Service (Mock)
  - Catalog Service (Mock)
  - Payment Service (Mock)
  - RabbitMQ - CouchBase (User Service için PostgreSQL, Catalog Service için MongoDB ve verileri cachelemek için Redis kullanmak yerine tek bir çözümle hepsini halletmek istedim.)
  - VictorialMetrics + Grafana (İzlemeye yönelik.)
- Flutter ile basit bir arayüz. Arayüz aracılığıyla diğer servislerin hizmetlerine erişebilmeyi sağlayacağız.
- Service'leri FastAPI ile geliştirmeyi öneriyorum ama bahsettiğim gibi çok basit bir yapı kurmak, amaç service'in olması ve mock veri sağlayabilmek.
- Service, arayüz arasında iletişim için RestAPI yerine GraphQL kullanmayı hedefliyorum. Bu sayede daha az trafik elde edebiliriz. Ek olarak her farklı işlem için yeni bir API oluşturmamıza gerek kalmaz.
- GitHub Action CI
- Draw.io/Mermaid (Sunum içerisinde oluşturacağım diyagram/akış yapıları) 

Sistemi sonrasından geliştirmeye yönelik yapılabilecek geliştirmeler: 
- K3S (Kubernetes yapısı kurularak ölçeklendirmeyi sağlamak)
- Kagent (Bu ölçeklendirme yapısını yönetebilecek AI Agent.)
- Terraform (Bu sayede sistemi bulut sağlayıcılara taşırken, hızlı bir işlem sağlayabiliriz.)
- ArgoCD

Geliştirme ortamım Windows Docker Desktop olacak fakat sonrasında sistemi ubuntu bulunan 2 node'a taşıyacağım. Domain adresi şu olması bekleniyor: atlas.sc-riber.com

Proje açıklamasında da belirtildiği üzere 5 dakika sunum, 5 dakika demo ve bu projeyi hazırlayabilmek için 8 günüm var. Demo'da yapılmasını düşündüğüm şeyler:

- Docker ile sunucuları ayağa kaldırmak.
- Sunucuya bağlantıyı sağlayabilmek.
- Sunucunun yapısının iyi sağlandığını gösterebilmek için stress test yapmak.
- Sunucu çökerse static oluşturduğumuz websitesine yönlendirmesini sağlamak.