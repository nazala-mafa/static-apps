# static

Kumpulan landing page (git submodule), disajikan nginx di belakang Traefik.
Daftar situs: [html/list-of-contents.md](html/list-of-contents.md).

Kebutuhan: Docker + Compose, git, make. Node tidak perlu (build di container).

## Instalasi lokal

    cp .env.example .env
    make install

Menjalankan nginx dan Traefik lokal (`docker-compose.traefik.yml`).
Buka `https://1.lp.localhost` (sertifikat self-signed), dashboard Traefik di
`http://localhost:8080`.

Perhatian: `make install` dan `make update` memindahkan submodule ke commit
terbaru di remote (detached HEAD), jadi commit dan push dulu pekerjaan di modul.

## Instalasi prod (VPS)

Memakai Traefik yang sudah berjalan di VPS; sertifikat diurus Traefik tersebut.
User harus masuk grup `docker`.

1. DNS: record A `*.lp.domainmu.com` -> IP VPS.
2. Clone dan atur:

       git clone <url-repo-ini> static && cd static
       cp .env.example .env

   Isi `.env`:

       COMPOSE_FILE=docker-compose.yml
       DOMAIN=lp.domainmu.com
       TRAEFIK_NETWORK=traefik
       TRAEFIK_ENTRYPOINT=websecure
       CERT_RESOLVER=le

   Sesuaikan tiga nilai terakhir dengan Traefik di VPS. Cek dengan:

       docker inspect traefik --format '{{json .Config.Cmd}} {{json .NetworkSettings.Networks}}'

   `CERT_RESOLVER` adalah `<nama>` di `--certificatesresolvers.<nama>...`.
   Kosongkan jika Traefik sudah punya sertifikat default/wildcard.

3. Jalankan:

       make install

Situs tersedia di `https://1.lp.domainmu.com` sampai `https://6.lp.domainmu.com`.

## Update

Jika ada perubahan, jalankan di VPS:

    make update

Perintah ini menarik repo ini dan commit terbaru di branch default tiap
submodule, lalu hanya build ulang modul yang berubah.

Submodule privat butuh kredensial git yang tersimpan di VPS.

## Menambah modul

Tambah submodule, volume dan label di `docker-compose.yml`, `server` di
`nginx/conf.d/landing.conf.template`, dan jika perlu build, masukkan ke
`BUILD_MODULES` di `Makefile`.
