#let proposal-pengajuan(
  title: [],
  short-title: none,
  subtitle: [],
  doc-type: [PROPOSAL PENGAJUAN TOPIK FINAL PROJECT],
  module-code: [FP RSBP],
  course: [],
  lecturer: [],
  members: (),
  department: [],
  faculty: [],
  institution: [],
  year: [],
  city: [],
  logo-path: none,
  body,
) = {
  let hdr-title = if short-title != none { short-title } else { title }

  // Pengaturan kertas A4 standar penulisan ilmiah Indonesia
  set page(
    paper: "a4",
    margin: (left: 2.5cm, right: 2cm, top: 2.5cm, bottom: 2.5cm),
    header: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        set text(size: 8.5pt, font: ("Liberation Serif", "DejaVu Serif"), fill: black)
        grid(
          columns: (1fr, auto),
          align(left)[#module-code: #hdr-title],
          align(right)[5025241135 / 5025241148 / 5025241184],
        )
        v(-0.3em)
        line(length: 100%, stroke: 0.4pt + black)
      }
    },
    footer: context {
      let page-num = counter(page).get().first()
      if page-num > 1 {
        set text(size: 8.5pt, font: ("Liberation Serif", "DejaVu Serif"), fill: black)
        line(length: 100%, stroke: 0.4pt + black)
        v(0.3em)
        let total-page = counter(page).final().first()
        grid(
          columns: (1fr, auto),
          align(left)[Departemen Teknik Informatika FTEIC ITS],
          align(right)[Halaman #page-num dari #total-page],
        )
      }
    },
  )

  // Tipografi monokrom hitam di atas putih
  set text(
    font: ("Liberation Serif", "DejaVu Serif"),
    size: 10.5pt,
    fill: black,
    lang: "id",
  )

  set par(
    justify: true,
    leading: 0.68em,
    first-line-indent: 1.5em,
  )

  // Penomoran Bab Romawi dan Subbab Desimal
  set heading(numbering: (..nums) => {
    let pos = nums.pos()
    if pos.len() == 1 {
      none
    } else {
      numbering("1.1", ..pos)
    }
  })

  show heading: set text(font: ("Liberation Serif", "DejaVu Serif"), fill: black)

  show heading.where(level: 1): it => block(width: 100%, above: 1.45em, below: 0.9em)[
    #set align(center)
    #set par(first-line-indent: 0pt)
    #set text(size: 12.8pt, weight: "bold")
    #if it.numbering != none [
      BAB #context counter(heading).display("I") \
    ]
    #upper(it.body)
  ]

  show heading.where(level: 2): it => block(above: 1.05em, below: 0.5em)[
    #set par(first-line-indent: 0pt)
    #set text(size: 11pt, weight: "bold")
    #it
  ]

  show heading.where(level: 3): it => block(above: 0.9em, below: 0.4em)[
    #set par(first-line-indent: 0pt)
    #set text(size: 10.5pt, weight: "bold")
    #it
  ]

  // Keterangan tabel di atas (sesuai kaidah penulisan ilmiah Indonesia)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => [
    #set text(size: 9.2pt, fill: black)
    #set par(first-line-indent: 0pt, justify: false)
    #text(weight: "bold")[#it.supplement #context it.counter.display(it.numbering).] #it.body
    #v(0.25em)
  ]

  show table: set text(size: 8.6pt, fill: black)
  show table.header: set text(weight: "bold")
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 0.52em)

  // Blok kode polos monokrom tanpa latar belakang berwarna
  show raw.where(block: true): it => block(
    breakable: false,
    width: 100%,
    fill: none,
    inset: (x: 9pt, y: 7pt),
    stroke: 0.45pt + black,
  )[
    #set par(first-line-indent: 0pt, justify: false)
    #set text(font: ("DejaVu Sans Mono", "Liberation Mono"), size: 7.9pt, fill: black)
    #it
  ]

  show raw.where(block: false): it => text(
    font: ("DejaVu Sans Mono", "Liberation Mono"),
    size: 0.87em,
    fill: black,
    it,
  )

  // ==========================================
  // HALAMAN SAMPUL PROPOSAL PENGAJUAN TOPIK
  // ==========================================
  align(center)[
    #set par(first-line-indent: 0pt)
    #v(0.4cm)
    #text(size: 13.5pt, weight: "bold")[#upper(doc-type)] \
    #v(0.2cm)
    #text(size: 12pt, weight: "bold")[#upper(course)] \
    #v(0.9cm)
    #text(size: 14pt, weight: "bold")[#upper(title)] \
    #if subtitle != [] [
      #v(0.35cm)
      #text(size: 10.8pt, style: "italic")[#subtitle] \
    ]

    #v(1.7cm)
    #if logo-path != none [
      #image(logo-path, width: 108pt)
    ] else [
      #v(3.4cm)
    ]
    #v(1.7cm)

    #text(size: 10.8pt)[Diajukan oleh:] \
    #v(0.3cm)
    #for m in members [
      #text(size: 11.2pt, weight: "bold")[#m.name] \
      #text(size: 10.2pt)[NRP. #m.nrp] \
      #v(0.1cm)
    ]

    #v(0.9cm)
    #text(size: 10.8pt)[Dosen Pengampu:] \
    #v(0.1cm)
    #text(size: 11pt, weight: "bold")[#lecturer] \

    #v(1.5cm)
    #text(size: 11pt, weight: "bold")[#upper(department)] \
    #text(size: 11pt, weight: "bold")[#upper(faculty)] \
    #text(size: 11.5pt, weight: "bold")[#upper(institution)] \
    #text(size: 10.8pt, weight: "bold")[#upper(city)] \
    #text(size: 10.8pt, weight: "bold")[#year]
  ]

  pagebreak()

  body
}

#show: proposal-pengajuan.with(
  title: [Rekomendasi Jalur Karier dan Analisis Kesenjangan Keterampilan Berbasis Knowledge Graph ESCO dan Neo4j Graph Data Science],
  short-title: [Rekomendasi Jalur Karier (ESCO Knowledge Graph)],
  subtitle: [Career Path Recommendation and Skill Gap Analysis Using ESCO v1.2.1 Knowledge Graph],
  doc-type: [PROPOSAL PENGAJUAN TOPIK FINAL PROJECT],
  module-code: [FP RSBP],
  course: [Rekayasa Sistem Berbasis Pengetahuan - Kelas A],
  lecturer: [Dr. Ir. Adhatus Solichah A., S.Kom., M.Sc.],
  members: (
    (name: [Farikh Muhammad Fauzan], nrp: [5025241135]),
    (name: [Muhammad Zaky Zein], nrp: [5025241148]),
    (name: [Naufaldi Faqih Abimanyu], nrp: [5025241184]),
  ),
  department: [Departemen Teknik Informatika],
  faculty: [Fakultas Teknologi Elektro dan Informatika Cerdas],
  institution: [Institut Teknologi Sepuluh Nopember],
  city: [Surabaya],
  year: [2026],
  logo-path: "res/its-logo.png",
)

#set table(
  inset: (x: 5pt, y: 3.5pt),
  stroke: (x, y) => if y == 0 {
    (top: 0.8pt + black, bottom: 0.6pt + black)
  } else {
    (bottom: 0.35pt + luma(180))
  },
)

#heading(level: 1, numbering: none)[Ringkasan Pengajuan Topik]

Proposal ini diajukan untuk mengusulkan topik Final Project mata kuliah Rekayasa Sistem Berbasis Pengetahuan (RSBP) berupa perancangan sistem rekomendasi jalur karier dan analisis kesenjangan keterampilan (_skill gap analysis_) bagi mahasiswa Informatika. Melalui proyek akhir ini, tim pengusul berencana memodelkan klasifikasi _European Skills, Competences, Qualifications and Occupations_ (ESCO) versi 1.2.1 berbahasa Inggris format CSV ke dalam basis data graf Neo4j dan menganalisisnya menggunakan Neo4j _Graph Data Science_ (GDS). Arsip ESCO v1.2.1 memuat 3.043 entitas pekerjaan, 13.960 entitas keterampilan dan pengetahuan, 126.051 relasi `REQUIRES_SKILL` (67.600 bertipe `essential` dan 58.451 bertipe `optional`), 3.648 relasi hierarki pekerjaan, 20.819 relasi hierarki keterampilan, serta 5.818 relasi keterkaitan antarketerampilan.

Rancangan skema graf membedakan bobot kebutuhan wajib (`1,0`) dari pelengkap (`0,5`), mempertahankan entitas kelompok induk `ISCOGroup` serta `SkillGroup`, dan mengevaluasi subgraf rumpun teknologi informasi dan komunikasi (ISCO kelompok `25xx` dan `35xx`) yang mencakup 97 pekerjaan, 1.158 keterampilan unik, dan 5.959 relasi kompetensi beserta pembanding skala penuh. Penalaran kueri Cypher dipadukan dengan delapan metrik Neo4j GDS untuk menghasilkan pemetaan kebutuhan kompetensi, rekomendasi berbasis profil keterampilan, analisis kesenjangan keterampilan, dan jalur keterkaitan karier yang dapat ditelusuri penjelasannya secara terbuka.

#v(0.25em)
#par(first-line-indent: 0pt)[
  *Kata kunci:* jalur karier, _Knowledge Graph_, ESCO v1.2.1, Neo4j _Graph Data Science_, _skill gap analysis_.
]

= Pendahuluan

== Latar Belakang

Bidang Informatika mencakup beragam profesi teknis dengan kebutuhan kompetensi yang saling beririsan, seperti _software developer_, _web developer_, _data scientist_, _database administrator_, _ICT network engineer_, dan _cyber incident responder_. Irisan sebagian keterampilan antarkelompok profesi tersebut membuka peluang pengembangan maupun perpindahan jalur karier. Akan tetapi, mahasiswa sering kali hanya mengenal nama jabatan yang dituju tanpa memahami secara utuh keterampilan inti yang wajib dikuasai (_essential_), keterampilan pelengkap (_optional_), serta jarak konseptual antara satu peran dan peran lainnya.

Penyimpanan data pekerjaan dan keterampilan pada basis data relasional konvensional kurang memadai untuk menelusuri hubungan berlapis, karena operasi penggabungan tabel berulang menyulitkan analisis hierarki konsep, kesamaan himpunan kompetensi, serta lintasan banyak lompatan (_multi-hop_). Pemodelan berbasis _Knowledge Graph_ merepresentasikan pekerjaan dan keterampilan sebagai simpul (_node_) beserta hubungannya sebagai sisi berarah (_relationship_) berbobot, sehingga penelusuran jalur rekomendasi dan pengukuran struktur jaringan dapat dilakukan langsung pada satu basis pengetahuan terpadu.

Tim pengusul memilih klasifikasi resmi _European Skills, Competences, Qualifications and Occupations_ (ESCO) versi 1.2.1 sebagai sumber data tunggal utama (European Commission, 2025). Berbeda dengan kumpulan teks iklan lowongan kerja mentah yang umumnya hanya memuat kategori fungsi kerja secara garis besar atau deskripsi teks bebas, ESCO telah menyediakan pengenal URI persisten, pemisahan konsep `skill/competence` terhadap `knowledge`, hierarki kelompok ISCO serta ISCED-F, dan pelabelan status kebutuhan `essential` maupun `optional`. Penggunaan satu taksonomi terkurasi ini menghindarkan proyek dari pencocokan manual antarsumber berbeda yang rentan menimbulkan duplikasi konsep.

== Rumusan Masalah

Berdasarkan latar belakang tersebut, proyek akhir ini dirancang untuk menjawab lima rumusan masalah:
1. Bagaimana memodelkan entitas pekerjaan, keterampilan, relasi keterkaitan antarketerampilan, dan hierarki klasifikasi ESCO v1.2.1 ke dalam skema _property graph_ Neo4j secara utuh tanpa merusak keunikan URI?
2. Bagaimana mengidentifikasi keterampilan yang memiliki tingkat sentralitas tinggi serta berperan sebagai penghubung antarbidang pekerjaan Informatika menggunakan Neo4j GDS?
3. Bagaimana mengelompokkan pekerjaan menurut kesamaan pola kebutuhan keterampilan dan mengukur kemiripan antarpasangan profesi?
4. Bagaimana merancang mekanisme rekomendasi pekerjaan dan analisis kesenjangan keterampilan berbobot yang membedakan kebutuhan `essential` dari `optional`?
5. Bagaimana menelusuri jalur keterhubungan konseptual antara dua pekerjaan dan mengevaluasi ketepatan keluaran sistem pada skenario profil uji?

== Tujuan Proyek

Proyek akhir yang diusulkan bertujuan untuk:
1. Membangun basis pengetahuan Neo4j dari arsip CSV resmi ESCO v1.2.1 dengan kendala keunikan URI serta pembobotan sifat relasi kompetensi.
2. Menganalisis karakteristik jaringan pekerjaan dan keterampilan menggunakan metrik sentralitas, kepadatan graf, deteksi komunitas _Louvain_, dan kesamaan _Jaccard_ pada Neo4j GDS.
3. Mengimplementasikan kueri penalaran Cypher untuk eksplorasi profil pekerjaan, rekomendasi berbobot berbasis profil pengguna, _skill gap analysis_ terurut prioritas, serta pencarian jalur keterkaitan karier.
4. Mengevaluasi integritas data hasil impor, kebenaran fungsional kueri terhadap berkas CSV sumber, konsistensi metrik GDS, dan ketepatan peringkat rekomendasi pada skenario uji.

== Manfaat Proyek

Pelaksanaan proyek akhir ini diharapkan memberi manfaat pada dua sisi berikut. Pertama, secara akademik dalam mata kuliah Rekayasa Sistem Berbasis Pengetahuan (RSBP), proyek ini mendemonstrasikan penerapan representasi jaringan semantik, konstruksi _property graph_, penelusuran Cypher, dan evaluasi Neo4j GDS pada dataset klasifikasi terbuka berskala nyata. Kedua, secara praktis bagi mahasiswa Informatika, sistem yang diusulkan membantu memetakan keterampilan inti yang harus diprioritaskan untuk mencapai target karier tertentu beserta jalur keterhubungannya dengan profesi serumpun.

== Ruang Lingkup dan Batasan Masalah

Agar pengerjaan proyek akhir realistis diselesaikan dalam satu semester oleh tim beranggotakan tiga orang, ditetapkan empat batasan:
1. Dataset yang digunakan terbatas pada klasifikasi ESCO v1.2.1 format CSV berbahasa Inggris; data lowongan kerja eksternal, informasi gaji, dan profil perusahaan tidak digabungkan.
2. Pada tahap evaluasi mendalam, fokus utama eksperimen diarahkan pada rumpun teknologi informasi dan komunikasi menurut kode resmi ISCO `25xx` (_ICT professionals_) dan `35xx` (_ICT technicians_) yang memuat 97 pekerjaan serta 5.959 relasi kompetensi, sedangkan seluruh graf ESCO (3.043 pekerjaan dan 126.051 relasi) dipakai untuk pengujian pembanding skala.
3. Sistem rekomendasi menghitung peringkat berdasarkan irisan kompetensi berbobot dan struktur graf, bukan menggunakan algoritma _machine learning_ berbasis data historis pelamar.
4. Jalur antarkarier yang ditemukan sistem menggambarkan keterkaitan kompetensi konseptual pada taksonomi ESCO, bukan jaminan perpindahan jabatan di industri tanpa pengalaman dan syarat kualifikasi formal.

= Tinjauan Pustaka

== Ontologi, Jaringan Semantik, dan _Knowledge Graph_

Pembangunan sistem berbasis pengetahuan memerlukan pemodelan formal atas konsep domain beserta relasi semantiknya agar pengetahuan dapat dibaca serta dinalar secara konsisten oleh komputer (Noy & McGuinness, 2001). Dalam konsep jaringan semantik, pengetahuan direpresentasikan melalui graf berarah berlabel yang membedakan hubungan pengelompokan taksonomi dari hubungan asosiatif atau atributif antarobjek (Sowa, 1991). Prinsip tersebut diwujudkan dalam basis data graf Neo4j melalui model _property graph_, yang memungkinkan setiap simpul dan sisi menyimpan properti numerik maupun kategoris untuk mendukung kueri penelusuran dan analisis struktur jaringan (Adhatus Solichah A., 2026).

== Klasifikasi ESCO v1.2.1

ESCO v1.2.1 merupakan sistem klasifikasi baku Eropa yang memetakan pekerjaan, keterampilan, pengetahuan, dan kompetensi menggunakan standar _Simple Knowledge Organization System_ (SKOS) dari W3C (European Commission, 2025). Setiap konsep diberi pengenal URI unik, istilah acuan (`preferredLabel`), keterhubungan ke struktur kode _International Standard Classification of Occupations_ (ISCO), serta pembedaan sifat hubungan `essential` dan `optional` antara pekerjaan dan keterampilan. Ketersediaan relasi terstruktur inilah yang menjadikan ESCO sesuai untuk langsung dimodelkan sebagai _Knowledge Graph_ tanpa ekstraksi teks mentah.

== Metrik Topologi dan Deteksi Komunitas Graf

Evaluasi struktur graf berskala besar bertumpu pada beberapa ukuran topologi yang saling melengkapi. Ukuran sentralitas mencakup _Degree Centrality_ untuk menilai banyaknya koneksi langsung, _Closeness Centrality_ untuk mengukur kedekatan jarak rata-rata suatu simpul terhadap simpul lainnya, dan _Betweenness Centrality_ untuk mendeteksi simpul jembatan pada lintasan terpendek antarkelompok (Freeman, 1978; Brandes, 2001). Kepentingan struktural yang memperhitungkan pengaruh bobot tetangga dihitung melalui algoritma _PageRank_ (Brin & Page, 1998). Selain itu, pengelompokan profesi berdasarkan kemiripan struktur relasi dapat dideteksi dengan mengoptimalkan nilai _modularity_ (Newman, 2006) menggunakan algoritma _Louvain_ (Blondel et al., 2008).

= Deskripsi dan Audit Awal Dataset

== Spesifikasi Sumber Data ESCO v1.2.1

Proyek akhir ini menggunakan arsip resmi `ESCO dataset - v1.2.1 - classification - en - csv.zip` (pembaruan 10 Desember 2025) yang diunduh dari laman resmi European Commission (`https://esco.ec.europa.eu/en/use-esco/download`) beserta dokumentasi struktur datanya (`https://esco.ec.europa.eu/en/structure-esco-downloadable-datasets`). Dari 19 berkas CSV yang tersedia di dalam arsip, enam berkas relasional utama dan dua berkas kelompok klasifikasi yang direncanakan untuk diimpor ke Neo4j tercantum pada @tbl-esco-files.

#figure(
  table(
    columns: (2.0fr, 0.7fr, 1.9fr, 1.45fr),
    table.header([Nama Berkas CSV], [Baris], [Kolom Kunci yang Digunakan], [Peran dalam Neo4j]),
    [`occupations_en.csv`], [3.043], [`conceptUri`, `preferredLabel`, `iscoGroup`, `code`, `description`], [Simpul `:Occupation`],
    [`skills_en.csv`], [13.960], [`conceptUri`, `preferredLabel`, `skillType`, `reuseLevel`, `description`], [Simpul `:Skill`],
    [`occupationSkillRelations_en.csv`], [126.051], [`occupationUri`, `skillUri`, `relationType`, `skillType`], [Relasi `REQUIRES_SKILL`],
    [`broaderRelationsOccPillar_en.csv`], [3.648], [`conceptType`, `conceptUri`, `broaderType`, `broaderUri`], [Hierarki `BROADER_THAN` (pekerjaan)],
    [`broaderRelationsSkillPillar_en.csv`], [20.819], [`conceptType`, `conceptUri`, `broaderType`, `broaderUri`], [Hierarki `BROADER_THAN` (keterampilan)],
    [`skillSkillRelations_en.csv`], [5.818], [`originalSkillUri`, `relationType`, `relatedSkillUri`], [Relasi `RELATED_SKILL`],
    [`ISCOGroups_en.csv`], [619], [`conceptUri`, `code`, `preferredLabel`, `description`], [Simpul `:ISCOGroup`],
    [`skillGroups_en.csv`], [640], [`conceptUri`, `code`, `preferredLabel`, `description`], [Simpul `:SkillGroup`],
  ),
  caption: [Daftar berkas CSV ESCO v1.2.1 berbahasa Inggris beserta kolom dan perannya pada graf Neo4j],
) <tbl-esco-files>

== Temuan Audit Awal Isi Berkas

Pemeriksaan awal terhadap berkas CSV di arsip lokal mengungkap lima karakteristik penting yang mendasari keputusan pemodelan skema:
1. Pada `skills_en.csv` (13.960 entri), properti `skillType` terdiri atas 10.734 `skill/competence`, 3.221 `knowledge`, dan 5 entri kosong, sedangkan `reuseLevel` meliputi `sector-specific` (6.667), `cross-sector` (3.788), `occupation-specific` (3.047), dan `transversal` (453). Arsip juga memuat `digitalSkillsCollection_en.csv` berisi 1.284 keterampilan digital (antara lain `Python (computer programming)`, `SQL`, `PostgreSQL`, dan `Haskell`) sebagai acuan penandaan keterampilan digital bila diperlukan.
2. Pada `occupationSkillRelations_en.csv` (126.051 relasi), proporsi hubungan terbagi atas 67.600 relasi `essential` (53,63%) dan 58.451 relasi `optional` (46,37%). Pembedaan ini memungkinkan pembobotan yang bermakna dalam kueri rekomendasi dan penentuan prioritas belajar.
3. Pada `skillSkillRelations_en.csv` (5.818 relasi), tercatat 189 hubungan `essential` dan 5.629 hubungan `optional` antarketerampilan yang mendukung penelusuran saran kompetensi terkait.
4. Pada berkas hierarki `broaderRelationsOccPillar_en.csv` dan `broaderRelationsSkillPillar_en.csv`, sebagian pengenal induk (`broaderUri`) menunjuk ke simpul kelompok klasifikasi (`ISCOGroup` dan `SkillGroup`). Oleh karena itu, kedua label kelompok tersebut diikutsertakan dalam model graf agar seluruh rantai hierarki terhubung utuh tanpa sisi menggantung.
5. Pada subgraf rumpun Informatika menurut kode ISCO `25xx` (75 pekerjaan profesional TI) dan `35xx` (22 teknisi TI), dataset mencakup 97 pekerjaan, 1.158 keterampilan unik, dan 5.959 relasi kebutuhan kompetensi.

= Rancangan Sistem yang Diusulkan

== Skema _Knowledge Graph_ Neo4j

Model _property graph_ yang diusulkan menggunakan dua label simpul inti (`:Occupation` dan `:Skill`) beserta dua label simpul induk taksonomi (`:ISCOGroup` dan `:SkillGroup`). Spesifikasi simpul, arah relasi, dan atribut kuncinya disajikan pada @tbl-nodes-rels, sedangkan ringkasan pola relasi berarah dalam notasi Neo4j tercantum pada blok pola skema di bawahnya.

#figure(
  table(
    columns: (1.2fr, 1.55fr, 1.75fr, 2.25fr),
    table.header([Komponen], [Label / Pola Relasi], [Properti Kunci], [Keterangan Semantik]),
    [Simpul Inti], [`:Occupation`], [`uri`, `preferredLabel`, `code`, `iscoGroup`, `description`], [Kendala keunikan (`CONSTRAINT`) dipasang pada `uri`.],
    [Simpul Inti], [`:Skill`], [`uri`, `preferredLabel`, `skillType`, `reuseLevel`, `description`], [Membedakan keterampilan praktik dari pengetahuan.],
    [Simpul Induk], [`:ISCOGroup`, `:SkillGroup`], [`uri`, `code`, `preferredLabel`], [Menjaga keutuhan hierarki `ISCO` dan `ISCED-F`.],
    [Relasi Kompetensi], [`(:Occupation)-[:REQUIRES_SKILL]->(:Skill)`], [`relationType`, `skillType`, `weight`], [Bobot ditetapkan `1.0` (`essential`) dan `0.5` (`optional`).],
    [Relasi Hierarki], [`(:Concept)-[:BROADER_THAN]->(:Concept)`], [`sourcePillar` (`occ` / `skill`)], [Arah dari `conceptUri` (anak) ke `broaderUri` (induk).],
    [Relasi Skill], [`(:Skill)-[:RELATED_SKILL]->(:Skill)`], [`relationType`], [Berasal dari `skillSkillRelations_en.csv`.],
  ),
  caption: [Spesifikasi simpul, relasi berarah, dan properti _Knowledge Graph_ ESCO pada Neo4j],
) <tbl-nodes-rels>

```text
(:Occupation) -[:REQUIRES_SKILL {relationType, skillType, weight}]-> (:Skill)
(:Occupation) -[:BROADER_THAN {sourcePillar: 'occ'}]->   (:ISCOGroup | :Occupation)
(:Skill)      -[:BROADER_THAN {sourcePillar: 'skill'}]-> (:SkillGroup | :Skill)
(:Skill)      -[:RELATED_SKILL {relationType}]->         (:Skill)
```

== Rancangan Fitur Penalaran Berbasis Pengetahuan

Sistem yang dirancang mencakup empat fungsi utama yang memanfaatkan struktur relasi dan bobot pada graf ESCO:
1. *Eksplorasi Profil Karier (`Career Exploration`).* Fungsi ini menampilkan daftar keterampilan suatu pekerjaan beserta status wajib (`essential`) dan pelengkap (`optional`), serta posisi induk pekerjaannya pada taksonomi ISCO. Sebagai contoh nyata dari arsip ESCO v1.2.1, entitas `software developer` (kode `2512.4`) memiliki 108 relasi keterampilan yang terdiri atas 24 keterampilan wajib (antara lain `computer programming`, `use software design patterns`, `ICT debugging tools`, `analyse software specifications`, dan `web services`) serta 84 keterampilan pelengkap.
2. *Rekomendasi Pekerjaan Berbobot (`Career Recommendation`).* Pengguna memasukkan daftar keterampilan yang telah dikuasai ($S_u$), lalu sistem menelusuri pekerjaan yang membutuhkan keterampilan tersebut dan menjumlahkan bobot relasi `REQUIRES_SKILL` ($w = 1,0$ untuk `essential` dan $w = 0,5$ untuk `optional`). Skoring berbobot ini memastikan pekerjaan yang keterampilan wajibnya terpenuhi menempati peringkat lebih tinggi daripada pekerjaan yang hanya berbagi keterampilan pelengkap.
3. *Analisis Kesenjangan Keterampilan (`Skill Gap Analysis`).* Sistem membandingkan himpunan keterampilan pengguna ($S_u$) terhadap kebutuhan pekerjaan sasaran ($S_t$) untuk memisahkan _matched skills_ ($S_u inter S_t$) dan _missing skills_ ($S_t without S_u$) terurut dari prioritas `essential` tertinggi, sekaligus menampilkan saran _related skills_ dari sisi `RELATED_SKILL`. Contoh keluaran pemetaan pada sebagian komponen wajib `software developer` diperlihatkan pada @tbl-gap-example. Tingkat kecocokan dihitung dengan dua metrik berikut:
$ "Skill Coverage" = (|S_u inter S_t|) / (|S_t|) times 100%, quad "Weighted Coverage" = (sum_(s in S_u inter S_t) w(s)) / (sum_(s in S_t) w(s)) times 100% $
Kedua metrik ini menyatakan persentase keterpenuhan konsep terhadap definisi ESCO dan bukan ukuran tingkat kemahiran praktik pengguna.
4. *Penelusuran Jalur Keterkaitan Karier (`Career Path Exploration`).* Sistem menelusuri lintasan keterhubungan antardua pekerjaan melalui irisan keterampilan atau simpul perantara. Pada data ESCO v1.2.1, `software developer` dan `web developer` tercatat berbagi 78 keterampilan (12 di antaranya sama-sama `essential`), sedangkan `data scientist` (`2511.4`) dan `database administrator` (`2521.1`) berbagi 18 keterampilan seperti `query languages`, `data engineering`, `create data models`, dan `design database scheme`. Jalur ini memvisualisasikan kedekatan kompetensi konseptual dan tidak dimaksudkan sebagai jaminan transisi jabatan tanpa pengalaman kerja.

#figure(
  table(
    columns: (2.25fr, 1.15fr, 1.05fr, 0.95fr),
    table.header([Keterampilan Wajib (`software developer`)], [Sifat Relasi], [Jenis Konsep], [Status]),
    [`computer programming`], [`essential` ($w = 1,0$)], [`knowledge`], [`OWNED`],
    [`ICT debugging tools`], [`essential` ($w = 1,0$)], [`knowledge`], [`OWNED`],
    [`use software design patterns`], [`essential` ($w = 1,0$)], [`skill/competence`], [`MISSING`],
    [`analyse software specifications`], [`essential` ($w = 1,0$)], [`skill/competence`], [`MISSING`],
    [`identify customer requirements`], [`essential` ($w = 1,0$)], [`skill/competence`], [`MISSING`],
    [`web services`], [`essential` ($w = 1,0$)], [`knowledge`], [`MISSING`],
  ),
  caption: [Ilustrasi hasil _Skill Gap Analysis_ menggunakan sebagian keterampilan wajib asli `software developer` pada ESCO v1.2.1],
) <tbl-gap-example>

== Rancangan Kueri Cypher Awal

Empat rancangan kueri berikut menjadi kerangka awal implementasi fungsi eksplorasi, rekomendasi berbobot, identifikasi profesi serupa, dan analisis kesenjangan keterampilan beserta saran keterkaitannya.

```cypher
// Kueri 1: Daftar keterampilan suatu pekerjaan terurut dari essential ke optional
MATCH (o:Occupation)-[r:REQUIRES_SKILL]->(s:Skill)
WHERE toLower(o.preferredLabel) CONTAINS 'software developer'
RETURN o.preferredLabel AS occupation, s.preferredLabel AS skill,
       r.relationType AS requirement, r.weight AS weight
ORDER BY r.weight DESC, s.preferredLabel;

// Kueri 2: Rekomendasi pekerjaan berbobot berdasarkan daftar URI keterampilan pengguna
MATCH (o:Occupation)-[r:REQUIRES_SKILL]->(s:Skill)
WHERE s.uri IN $userSkillUris
RETURN o.preferredLabel AS occupation,
       count(DISTINCT s) AS matchedCount,
       sum(r.weight) AS weightedScore
ORDER BY weightedScore DESC, matchedCount DESC LIMIT 10;
```

```cypher
// Kueri 3: Menemukan pekerjaan dengan irisan keterampilan terbanyak
MATCH (o1:Occupation {uri: $targetOccupationUri})-[:REQUIRES_SKILL]->(s:Skill)
      <-[:REQUIRES_SKILL]-(o2:Occupation)
WHERE o1 <> o2
RETURN o2.preferredLabel AS similarOccupation, count(DISTINCT s) AS sharedSkills
ORDER BY sharedSkills DESC LIMIT 10;

// Kueri 4: Analisis skill gap terurut prioritas beserta penelusuran related skills
MATCH (o:Occupation {uri: $targetOccupationUri})-[r:REQUIRES_SKILL]->(s:Skill)
WITH o, s, r,
     CASE WHEN s.uri IN $userSkillUris THEN 'OWNED' ELSE 'MISSING' END AS status
OPTIONAL MATCH (s)-[:RELATED_SKILL]-(rel:Skill)
RETURN s.preferredLabel AS skill, s.skillType AS skillType,
       r.relationType AS requirement, status,
       collect(DISTINCT rel.preferredLabel)[0..5] AS relatedSkills
ORDER BY status ASC, r.weight DESC, skill ASC;
```

== Rencana Analisis Graf dengan Neo4j GDS

Penerapan pustaka Neo4j _Graph Data Science_ (GDS) memisahkan proyeksi graf bipartit (`Occupation -> Skill`) dari proyeksi monopartit (`Occupation -- Occupation` atau `Skill -- Skill`) agar hasil perhitungan setiap metrik sahih secara teoretis (@tbl-gds-plan).

#figure(
  table(
    columns: (1.25fr, 1.45fr, 1.85fr, 1.95fr),
    table.header([Algoritma GDS], [Proyeksi Graf], [Tujuan Analisis], [Batasan Interpretasi]),
    [_Degree Centrality_], [Bipartit `Occupation -> Skill` (`REVERSE` / `NATURAL`)], [Menemukan keterampilan dengan jangkauan profesi terluas dan profesi dengan kebutuhan terpadat.], [Mencerminkan keterkaitan di taksonomi ESCO, bukan permintaan lowongan pasar.],
    [_Betweenness Centrality_], [Monopartit `Skill -- Skill` / `Occupation -- Occupation`], [Mengidentifikasi konsep jembatan antarrumpun, misalnya antara _Software Dev_ dan _Data Science_.], [Nilainya sensitif terhadap batas subgraf yang diproyeksikan.],
    [_Closeness Centrality_], [Komponen terhubung terbesar proyeksi monopartit], [Mengukur kedekatan jarak rata-rata suatu konsep terhadap simpul lain dalam komponennya.], [Tidak bermakna apabila dijalankan pada graf yang terpecah menjadi banyak komponen.],
    [_PageRank_], [Bipartit `Occupation <-> Skill` atau `Skill -- Skill`], [Menilai kepentingan struktural simpul berdasarkan pengaruh koneksi simpul tetangganya.], [Tidak berkorelasi langsung dengan tingkat gaji maupun jumlah lowongan.],
    [_Graph Density_], [Subgraf bipartit vs proyeksi `Occupation -- Occupation`], [Membandingkan kepadatan hubungan antarkarier lintas subkelompok ISCO.], [Kepadatan proyeksi monopartit secara alami lebih tinggi daripada graf bipartit.],
    [_Louvain Community_], [Monopartit `Occupation -- Occupation` berbobot irisan skill], [Mengelompokkan profesi berpola kompetensi serupa secara empiris lintas kode ISCO.], [Komposisi klaster dipengaruhi ambang batas irisan saat proyeksi dibentuk.],
    [_Node Similarity_], [Bipartit `Occupation -> Skill` (metrik _Jaccard_)], [Menghitung kemiripan pasangan profesi melalui rasio $J(A,B) = (|A inter B|) / (|A union B|)$.], [Tanpa bobot tambahan, irisan `essential` dan `optional` dihitung setara.],
    [_Shortest Path_], [Bipartit `Occupation <-> Skill` atau monopartit], [Menelusuri jalur konseptual terpendek antara pekerjaan asal dan pekerjaan tujuan.], [Menunjukkan kedekatan konsep kompetensi, bukan jenjang karier formal.],
  ),
  caption: [Rancangan algoritma Neo4j GDS, jenis proyeksi graf, dan batasan penafsirannya],
) <tbl-gds-plan>

== Pembagian Tugas Pengembangan Sistem

Pengembangan sistem mengikuti siklus rekayasa berbasis pengetahuan (_Knowledge-Based Engineering_ atau KBE) yang mencakup empat fase: akuisisi pengetahuan (_acquisition_), representasi pengetahuan (_representation_), inferensi pengetahuan (_inference_), dan evaluasi (_evaluation_). Ketiga anggota tim terlibat pada seluruh fase tersebut sesuai modul fungsional masing-masing (@tbl-pembagian-tugas).

#figure(
  table(
    columns: (1.25fr, 1.35fr, 1.45fr, 1.45fr, 1.45fr),
    table.header([Anggota dan Modul], [_Acquisition_], [_Representation_], [_Inference_], [_Evaluation_]),
    [Farikh Muhammad Fauzan (`5025241135`), modul rekomendasi karier dan kemiripan],
    [Mengambil data hubungan keterampilan dan pekerjaan dari `occupationSkillRelations_en.csv` serta `occupations_en.csv`, lalu memeriksa atribut kecocokan pekerjaan.],
    [Memodelkan profil kebutuhan keterampilan tiap simpul `:Occupation` beserta bobot kecocokan pada relasi `REQUIRES_SKILL`.],
    [Menyusun kueri rekomendasi karier berbobot, menghitung _Weighted Coverage_, serta mengukur kemiripan karier dengan _Node Similarity_ (_Jaccard_) dan komunitas _Louvain_.],
    [Menguji peringkat rekomendasi menggunakan metrik _Precision_\@K, menilai relevansi hasil terhadap kelompok ISCO, dan memeriksa skor kemiripan antarpasangan profesi.],

    [Muhammad Zaky Zein (`5025241148`), modul analisis kesenjangan keterampilan],
    [Mengambil data syarat keterampilan wajib dan pelengkap beserta keterkaitan antarketerampilan dari `skills_en.csv` dan `skillSkillRelations_en.csv`.],
    [Memodelkan pembedaan bobot `essential` (`1,0`) dan `optional` (`0,5`), atribut `skillType` serta `reuseLevel`, dan relasi `RELATED_SKILL`.],
    [Menyusun kueri analisis kesenjangan keterampilan terurut prioritas dan kueri rekomendasi keterampilan terkait sebagai saran belajar.],
    [Menguji ketepatan pemisahan status `OWNED` dan `MISSING`, mencocokkan perhitungan _Skill Coverage_ terhadap berkas CSV, dan menguji skenario profil keterampilan.],

    [Naufaldi Faqih Abimanyu (`5025241184`), modul eksplorasi karier dan penelusuran jalur],
    [Mengambil data hierarki pekerjaan dan relasi antarentitas dari `broaderRelationsOccPillar_en.csv`, `broaderRelationsSkillPillar_en.csv`, `ISCOGroups_en.csv`, dan `skillGroups_en.csv`.],
    [Memodelkan relasi hierarki `BROADER_THAN`, mempertahankan simpul induk `:ISCOGroup` serta `:SkillGroup`, dan merancang proyeksi graf bipartit maupun monopartit pada GDS.],
    [Menyusun kueri eksplorasi profil karier dan penelusuran jalur antarkarier melalui algoritma _Shortest Path_, sentralitas (_Degree_, _Betweenness_, _Closeness_), _PageRank_, dan _Graph Density_.],
    [Menguji keutuhan relasi bebas sisi menggantung, memverifikasi hasil penelusuran graf, dan memeriksa koherensi jalur antarkarier pada subgraf uji.],
  ),
  caption: [Pembagian tugas anggota tim berdasarkan siklus _Knowledge-Based Engineering_],
) <tbl-pembagian-tugas>

Untuk menjaga konsistensi skema dan hasil penalaran antarmodul, tim menerapkan tiga aturan kerja kolaboratif.
1. *Keterlibatan pada empat fase KBE.* Ketiga anggota mengeksekusi akuisisi, representasi, inferensi, dan evaluasi secara penuh pada modul masing-masing.
2. *Pemodelan pengetahuan bersama.* Seluruh anggota merumuskan dan menyepakati skema _property graph_ Neo4j sebelum tahap impor agar label simpul, kendala keunikan `uri`, arah sisi, dan bobot `1,0` serta `0,5` tetap seragam.
3. *Integrasi dan pengujian menyeluruh bersama.* Tim menggabungkan skrip impor, menyelaraskan kueri Cypher dengan proyeksi GDS, menjalankan pengujian ujung ke ujung (_end-to-end_), serta menyiapkan demonstrasi sistem secara kolektif.

= Rencana Evaluasi dan Jadwal Pelaksanaan

== Rancangan Evaluasi Sistem

Pengujian terhadap sistem yang dibangun dirancang dalam empat tahap terukur. Tahap pertama adalah evaluasi integritas data untuk memverifikasi kecocokan jumlah simpul dan sisi pada Neo4j terhadap baris valid berkas CSV sumber, memeriksa keunikan indeks `uri`, dan memastikan ketiadaan relasi menggantung; pada subgraf fokus ICT (`ISCO 25xx` dan `35xx`), acuan validitas mencakup tepat 97 simpul `:Occupation`, 1.158 simpul `:Skill`, dan 5.959 sisi `REQUIRES_SKILL`. Tahap kedua adalah evaluasi fungsional untuk menguji enam skenario utama (pencarian pekerjaan, pencarian balik dari keterampilan, profesi serupa, rekomendasi berbobot, pemisahan status `OWNED` dan `MISSING`, serta penelusuran _shortest path_) dengan memvalidasi keluaran Cypher langsung terhadap irisan berkas CSV mentah.

Tahap ketiga adalah evaluasi analitik GDS dengan mencocokkan peringkat _Degree Centrality_ terhadap agregasi `count()` Cypher serta meninjau koherensi anggota komunitas _Louvain_ beserta nilai _modularity_-nya. Tahap keempat, mengingat dataset ESCO tidak memuat riwayat pelamar nyata, tim pengusul akan menyusun profil keterampilan uji pada beberapa peminatan (seperti pengembangan web, rekayasa data, dan keamanan siber), lalu mengukur _matched skills_, _missing skills_, persentase _Skill Coverage_, _Weighted Coverage_, serta ketepatan peringkat $K$ teratas:
$ "Precision"@K = ("Jumlah rekomendasi relevan pada " K " peringkat teratas") / K $
dengan penilaian relevansi merujuk pada kesamaan kelompok ISCO dan tinjauan manual anggota tim.

== Linimasa Pengembangan Proyek

Mengacu pada kalender perkuliahan RSBP hingga demonstrasi Final Project pada pertemuan ke-15 dan ke-16 (Adhatus Solichah A., 2026), pelaksanaan proyek akhir mengikuti linimasa tujuh tahapan pada pertemuan ke-12 sampai ke-16. Setiap tahapan memetakan aktivitas teknis ke fase KBE, penanggung jawab, dan keluaran terukur (@tbl-timeline).

#figure(
  table(
    columns: (0.65fr, 1.35fr, 2.75fr, 1.1fr, 1.5fr),

    table.header(
      [Minggu],
      [Tahapan dan Fase KBE],
      [Aktivitas Teknis Utama],
      [Penanggung Jawab],
      [Keluaran],
    ),

    // Tahap 1
    [12],
    [
      *1. Eksplorasi dan pembersihan CSV*

      (_Acquisition_)
    ],
    [
      Memeriksa delapan berkas CSV ESCO v1.2.1 dan
      mengekstrak subgraf rumpun ICT (`ISCO 25xx`
      dan `35xx`: 97 pekerjaan, 1.158 keterampilan,
      5.959 relasi) beserta data skala penuh.

      Tiap anggota memilah data keterampilan dan
      pekerjaan (Farikh), syarat wajib dan pelengkap
      (Zaky), serta hierarki kelompok induk (Naufaldi).
    ],
    [Farikh, Zaky, dan Naufaldi],
    [Skrip praproses dan berkas CSV bersih siap impor],

    // Tahap 2
    [12–13],
    [
      *2. Skema dan impor Neo4j*

      (_Representation_)
    ],
    [
      Menyepakati skema _Knowledge Graph_ bersama,
      memasang kendala keunikan `uri` dan indeks
      `preferredLabel`, lalu mengimpor simpul
      `:Occupation`, `:Skill`, `:ISCOGroup`,
      dan `:SkillGroup` beserta sisi `REQUIRES_SKILL`,
      `RELATED_SKILL`, dan `BROADER_THAN`.
    ],
    [Seluruh tim],
    [
      Skrip impor Cypher dan basis data Neo4j
      bebas sisi menggantung
    ],

    // Tahap 3
    [14],
    [
      *3. Kueri Cypher empat fitur*

      (_Inference_ Cypher)
    ],
    [
      Mengimplementasikan kueri terparameterisasi
      untuk rekomendasi karier berbobot dan
      _Weighted Coverage_ (Farikh), analisis
      kesenjangan keterampilan dan saran terkait
      (Zaky), serta eksplorasi profil karier,
      hierarki ISCO, dan penelusuran jalur karier
      (Naufaldi).
    ],
    [Farikh, Zaky, dan Naufaldi],
    [
      Kumpulan skrip kueri Cypher empat fitur
      yang lolos uji unit
    ],

    // Tahap 4
    [14],
    [
      *4. Eksperimen delapan algoritma dan metrik graf*

      (_Inference_ GDS)
    ],
    [
      Membentuk proyeksi graf bipartit dan
      monopartit (Naufaldi), menjalankan
      _Node Similarity_ dan klaster _Louvain_
      (Farikh), menghubungkan bobot kesenjangan
      (Zaky), serta menghitung _Degree_,
      _Betweenness_, _Closeness_, _PageRank_,
      _Graph Density_, dan _Shortest Path_
      (Naufaldi).
    ],
    [Naufaldi dan Farikh, dibantu Zaky],
    [
      Skrip proyeksi GDS, tabel delapan hasil
      analisis graf, dan peta komunitas
    ],

    // Tahap 5
    [14–15],
    [
      *5. Evaluasi empat tahap*

      (_Evaluation_)
    ],
    [
      Mengintegrasikan seluruh modul dan menguji
      jumlah simpul terhadap CSV, enam skenario
      kueri, serta konsistensi _Degree Centrality_
      terhadap Cypher.

      Pengujian skenario profil mencakup
      _Precision_\@K (Farikh), _Skill Coverage_
      (Zaky), dan validitas jalur karier (Naufaldi).
    ],
    [Seluruh tim],
    [
      Log integritas graf, rekap _Precision_\@K,
      dan hasil validasi silang
    ],

    // Tahap 6
    [15],
    [
      *6. Visualisasi dan antarmuka*
    ],
    [
      Menyusun visualisasi subgraf ICT,
      klaster _Louvain_, dan jalur karier
      pada Neo4j Browser atau Bloom, lalu
      membangun antarmuka penjelajah kueri
      ringan untuk memperagakan empat fitur sistem.
    ],
    [Seluruh tim],
    [
      Visualisasi Neo4j Browser atau Bloom
      dan prototipe antarmuka demo
    ],

    // Tahap 7
    [15–16],
    [
      *7. Laporan PDF dan demo*
    ],
    [
      Menyusun laporan akhir PDF berdasarkan
      bukti eksperimen dan tabel evaluasi,
      melakukan gladi resik demonstrasi
      _end-to-end_, serta menyiapkan presentasi
      akhir di kelas.
    ],
    [Seluruh tim],
    [
      Laporan akhir PDF, bahan presentasi,
      dan demo final
    ],
  ),
  caption: [
    Linimasa tujuh tahapan pengembangan proyek akhir
    RSBP pada minggu ke-12 sampai ke-16
  ],
) <tbl-timeline>

Target pencapaian mingguan tim diringkas ke dalam empat tonggak utama berikut.

1. *Minggu 12–13: praproses CSV dan impor Neo4j.*

   Skema graf disepakati bersama dan seluruh entitas serta relasi ESCO v1.2.1 terimpor utuh ke Neo4j.

2. *Minggu 13–14: kueri Cypher dan delapan algoritma serta metrik graf.*

   Keempat fitur penalaran Cypher dan delapan analisis graf selesai dijalankan.

3. *Minggu 14–15: uji integritas dan _Precision_\@K.*

   Integrasi sistem dan evaluasi empat tahap terhadap CSV sumber serta skenario profil uji terverifikasi.

4. *Minggu 15–16: visualisasi graf dan demo final.*

   Visualisasi graf, prototipe antarmuka, laporan akhir PDF, dan demonstrasi kelas siap dijalankan.


#heading(level: 1, numbering: none)[Daftar Pustaka]
#set par(first-line-indent: 0pt)
#set text(size: 9pt)
1. Adhatus Solichah A. (2026). _TM11: Semantic Network (Lanjutan) --- Implementasi dan Metrik Evaluasi_ [Slide Perkuliahan RSBP]. Departemen Teknik Informatika, Institut Teknologi Sepuluh Nopember (ITS).
2. Blondel, V. D., Guillaume, J.-L., Lambiotte, R., & Lefebvre, E. (2008). Fast unfolding of communities in large networks. _Journal of Statistical Mechanics: Theory and Experiment_, 2008(10), P10008. `https://doi.org/10.1088/1742-5468/2008/10/P10008`
3. Brandes, U. (2001). A faster algorithm for betweenness centrality. _The Journal of Mathematical Sociology_, 25(2), 163--177. `https://doi.org/10.1080/0022250X.2001.9990249`
4. Brin, S., & Page, L. (1998). The anatomy of a large-scale hypertextual Web search engine. _Computer Networks and ISDN Systems_, 30(1--7), 107--117. `https://doi.org/10.1016/S0169-7552(98)00110-X`
5. European Commission. (2025). _European Skills, Competences, Qualifications and Occupations (ESCO) Classification Dataset v1.2.1 (English CSV)_. Directorate-General for Employment, Social Affairs and Inclusion. `https://esco.ec.europa.eu/en/use-esco/download`
6. Freeman, L. C. (1978). Centrality in social networks conceptual clarification. _Social Networks_, 1(3), 215--239. `https://doi.org/10.1016/0378-8733(78)90021-7`
7. Newman, M. E. J. (2006). Modularity and community structure in networks. _Proceedings of the National Academy of Sciences_, 103(23), 8577--8582. `https://doi.org/10.1073/pnas.0601602103`
8. Noy, N. F., & McGuinness, D. L. (2001). _Ontology development 101: A guide to creating your first ontology_ (Technical Report KSL-01-05). Stanford Knowledge Systems Laboratory.
9. Sowa, J. F. (Ed.). (1991). _Principles of Semantic Networks: Explorations in the Representation of Knowledge_. Morgan Kaufmann.
