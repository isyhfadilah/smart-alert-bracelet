$path = Join-Path $PSScriptRoot 'presentasi-smart-alert.html'
$html = [IO.File]::ReadAllText($path)
$css = @'
<style>
.slide{padding:4.5% 5.5% 4.2%;gap:3%;font-size:1.18cqw;background:#f7f9fc}.slide h2{font-size:2.65cqw;max-width:24em;line-height:1.12}.slide-head{align-items:start}.head-note{font-size:.78em;max-width:28%;line-height:1.5}.card,.issue,.alg-card,.field,.result-item,.person,.limits-card{box-shadow:0 5px 18px #10243a05;border-color:#e0e7ee;border-radius:.8em}.content{overflow:hidden}.slide-foot{font-size:.65em;padding-top:.65em;border-top:1px solid #dbe4ec}.dark .slide-foot{border-color:#ffffff20}.architecture{min-height:17em;gap:1.1em}.arch-box{padding:.9em}.arch-box h3{font-size:.86em}.arch-box p{font-size:.74em}.arch-arrow .label{display:none}.diagram-frame{overflow:hidden;height:100%}.diagram-frame>a{display:flex;height:100%;min-height:0;justify-content:center}.diagram-frame img{max-height:100%;max-width:100%;object-fit:contain}.flowchart-img{height:100%;width:auto}.stat-grid{grid-template-rows:1fr auto}.goal-cards{gap:1em}.goal{min-height:12em}.flow-step{min-height:10em}.controls{bottom:8px}.hint{bottom:14px;font-size:10px}.code-layout{display:grid;grid-template-columns:1.35fr 1fr;gap:1.4em;height:100%;align-items:center}.code-block{margin:0;background:#10243a;color:#d8f4e8;border-radius:1em;padding:1.3em;font: .83em/1.65 Consolas,monospace;white-space:pre-wrap}.code-copy p{font-size:.85em;line-height:1.6;color:#526778}.requirement-table{width:100%;border-collapse:collapse;background:white;font-size:.84em}.requirement-table th,.requirement-table td{text-align:left;padding:.8em 1em;border-bottom:1px solid #e2e8ef}.requirement-table th{background:#10243a;color:white}.poster-new{display:grid;grid-template-columns:1fr 1.1fr 1.1fr;gap:1em;height:100%;min-height:0}.poster-new>div{min-height:0;padding:.9em;border:1px solid #dce4ec;border-radius:1em;background:white}.poster-new img{width:100%;height:85%;object-fit:contain}.photo-slot{border:1px dashed #91a8b8;border-radius:.6em;padding:.7em;margin-top:.8em;font-size:.72em;color:#607588}.poster-new p{font-size:.76em;line-height:1.5}.poster-new h3{font-size:.95em}.cover{background:radial-gradient(ellipse at 80% 40%,#234d67,#10243a 65%)!important}
</style>
'@
$html = $html.Replace('</head>', $css + '</head>')
$extra = @'
<section class="slide" data-title="Kebutuhan sistem">
<header class="slide-head"><div><div class="kicker">Kebutuhan sistem</div><h2>Komponen dipilih sesuai perannya</h2></div><p class="head-note">Perangkat keras, perangkat lunak, dan layanan cloud.</p></header>
<div class="content"><table class="requirement-table"><tr><th>Kategori</th><th>Komponen</th><th>Fungsi</th></tr><tr><td>Pengendali</td><td>ESP32 + Wi-Fi</td><td>Mengolah data dan mengirim status</td></tr><tr><td>Sensor</td><td>MPU-6050 · MAX30102</td><td>Membaca gerak dan detak jantung</td></tr><tr><td>Kontrol &amp; aktuator</td><td>Tombol · buzzer · LED</td><td>SOS, Cancel, dan peringatan lokal</td></tr><tr><td>Daya &amp; lokasi</td><td>Li-Po + TP4056 · GPS (rencana)</td><td>Sumber daya dan posisi perangkat</td></tr><tr><td>Pengembangan</td><td>Arduino/C++ · Wokwi</td><td>Pemrograman dan simulasi rangkaian</td></tr><tr><td>Cloud &amp; aplikasi</td><td>ThingSpeak · dashboard · Telegram</td><td>Pencatatan, pemantauan, dan rencana notifikasi</td></tr></table></div>
<footer class="slide-foot"><span>MAX30102, GPS, dan daya fisik masih memerlukan integrasi.</span><span class="section-name"></span></footer></section>
'@
$html = $html.Replace('      <section class="slide" data-title="Perangkat keras dan skematik">', $extra + '      <section class="slide" data-title="Perangkat keras dan skematik">')
$code = @'
<section class="slide" data-title="Kode inti pengiriman">
<header class="slide-head"><div><div class="kicker">Program inti · Write API Key</div><h2>Kirim data ESP32 ke ThingSpeak</h2></div><p class="head-note">Ringkasan pola pengiriman dari program laporan. Nilai kunci dirahasiakan.</p></header>
<div class="content code-layout"><pre class="code-block">ThingSpeak.setField(1, statusCode);
ThingSpeak.setField(2, bpm);
ThingSpeak.setField(4, latitude);
ThingSpeak.setField(5, longitude);

int httpCode = ThingSpeak.writeFields(
  channelID, writeAPIKey
);

if (httpCode == 200) {
  Serial.println("Data terkirim");
}</pre><div class="code-copy"><span class="tag mint">ESP32 → cloud</span><p><b>Write API Key</b> memberi akses untuk menulis data ke kanal.</p><p>Status menyatakan kondisi normal, darurat otomatis, atau SOS manual. BPM dan koordinat disertakan sebagai informasi pendukung.</p><p>Pengiriman berkala pada program diatur sekitar <b>20 detik</b>. Field baterai perlu dicocokkan dengan versi firmware lengkap.</p></div></div>
<footer class="slide-foot"><span>Cuplikan diringkas; konfigurasi Wi-Fi dan channel dilakukan sebelumnya.</span><span class="section-name"></span></footer></section>
<section class="slide" data-title="Kode inti pembacaan">
<header class="slide-head"><div><div class="kicker">Program inti · Read API Key</div><h2>Baca kembali data dari kanal</h2></div><p class="head-note">Contoh pelengkap untuk memenuhi brief; belum ditunjukkan sebagai hasil uji pada laporan.</p></header>
<div class="content code-layout"><pre class="code-block">float lastBpm = ThingSpeak.readFloatField(
  channelID,
  2,
  readAPIKey
);

int status = ThingSpeak.getLastReadStatus();
if (status == 200) {
  Serial.println(lastBpm);
}</pre><div class="code-copy"><span class="tag blue">Cloud → pembaca data</span><p><b>Read API Key</b> memberi akses membaca kanal privat; contoh mengambil BPM terakhir pada Field 2.</p><p><b>HTTP/HTTPS:</b> model permintaan dan respons digunakan untuk membaca atau menulis data kanal.</p><p><b>MQTT:</b> memakai model publish/subscribe melalui broker. Prototipe dalam laporan menggunakan jalur ThingSpeak melalui HTTP, belum menunjukkan implementasi MQTT.</p></div></div>
<footer class="slide-foot"><span>Contoh pembacaan memerlukan library ThingSpeak dan koneksi yang sudah diinisialisasi.</span><span class="section-name"></span></footer></section>
'@
$html = $html.Replace('      <section class="slide" data-title="Output dashboard">', $code + '      <section class="slide" data-title="Output dashboard">')
$poster = @'
<section class="slide" data-title="Infografis ringkas">
<header class="slide-head"><div><div class="kicker">Infografis proyek</div><h2>Smart Alert Bracelet</h2></div><p class="head-note">Gelang IoT untuk memantau indikasi jatuh dan mengirim peringatan.</p></header>
<div class="content poster-new"><div><h3>Gerak → BPM → alarm</h3><p>ESP32 memeriksa gerakan dan detak jantung. Alarm dapat dibatalkan; SOS manual menyediakan jalur permintaan bantuan.</p><p><b>Aisyah Nur Fadilah</b><br>2810011654</p><div class="photo-slot">Foto Aisyah belum tersedia</div><p style="margin-top:1em"><b>Frisco Thioris</b><br>2810010733</p><div class="photo-slot">Foto Frisco belum tersedia</div></div><div><h3>Flowchart</h3><img src="diagrams/Flowchart%20Smart%20Alert%20Bracelet.png" alt="Flowchart proyek"></div><div><h3>Skematik</h3><img src="diagrams/Skematik%20Smart%20Alert%20Bracelet.png" alt="Skematik proyek"></div></div>
<footer class="slide-foot"><span>Foto anggota perlu dilengkapi sebelum pengumpulan.</span><span class="section-name"></span></footer></section>
'@
$html=[regex]::Replace($html,'(?s)<section class="slide" data-title="Infografis ringkas">.*?</section>',$poster)
$html=$html.Replace('showSlide(0)})();','slides.forEach((s,i)=>{const foot=s.querySelector(".section-name");if(foot)foot.textContent=String(i+1).padStart(2,"0")+" / "+slides.length;});showSlide(0)})();')
[IO.File]::WriteAllText($path,$html,[Text.UTF8Encoding]::new($false))
