# Yerel geliştirme ortamı

MySQL ve Next.js, `vtys` adlı Docker Compose grubu altında çalışır.
Next.js uygulaması (e-ticaret mağazası ve `/admin` yönetim paneli) `nextjs/` klasöründedir.

## Başlatma

Docker Desktop açıkken bu klasörde çalıştır. İlk kurulumda `.env` dosyası yoksa
önce örnekten oluştur:

```powershell
copy .env.example .env   # Linux/macOS: cp .env.example .env
docker compose up -d
```

İlk başlatmada MySQL şeması ve örnek veri yüklenir, Next.js bağımlılıkları
`npm ci` ile kurulur (birkaç dakika sürebilir). Kurulum bittiğinde:

- Mağaza: http://localhost:3002
- Yönetim paneli: http://localhost:3002/admin
- MySQL: `127.0.0.1:3307` (yerel 3306 portu kullanılamadığı için)
- Veritabanı ve kullanıcı: `vtys`
- Parolalar: yerel `.env` dosyasında (Git'e dahil edilmez).

Başka bir makinede ilk kurulum için parolaları `.env` içinde değiştir.

`Eticaret_032490035_032490017_032490050_032490058.sql` içindeki tablolar ve örnek veri, MySQL ilk kez başlatılırken (boş veri dizininde)
otomatik oluşturulur. Dosyanın Access sorguları bölümü blok yorumdadır, MySQL'de çalışmaz. Veritabanı daha önce başlatıldıysa bu adım tekrar çalışmaz;
şemayı elle yüklemek için:

```powershell
docker compose exec -T mysql sh -c 'mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE"' < Eticaret_032490035_032490017_032490050_032490058.sql
```

Şemayı sıfırdan kurmak için `docker compose down -v` ile verileri silip yeniden
başlatın.

Next.js konteynerinde MySQL adresi `mysql:3306` olur. `DB_HOST`, `DB_PORT`,
`DB_NAME`, `DB_USER`, `DB_PASSWORD` ortam değişkenleri hazırdır. Uygulama `mysql2`
ile bağlanır.

Kaynak dosyalar `nextjs/` klasöründedir; değişiklikler geliştirme sunucusuna
yansır. Bağımlılıklar, Next.js önbelleği ve MySQL verileri Docker volume'lerinde
tutulur. Bağımlılıklar ilk başlatmada `npm ci` ile kurulur. Bağımlılıklar
değiştiğinde `docker compose exec nextjs npm ci` komutunu çalıştır.

## Yönetim

```powershell
docker compose logs -f
docker compose stop
docker compose start
docker compose down
```

`docker compose down` veritabanını korur; `docker compose down -v` verileri de siler.

Next.js konteynerinde terminal açmak için:

```powershell
docker compose exec nextjs sh
```
