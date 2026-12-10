import 'package:flutter/material.dart';

import '../models/portfolio_models.dart';

const profileSummary =
    'Lulusan Sistem Informasi Fakultas Ilmu Komputer UPN Veteran Jakarta dengan minat di bidang Teknologi Informasi dan solusi digital. Berpengalaman dalam analisis sistem, pengembangan perangkat lunak, desain UI/UX, manajemen basis data, produk digital, dan pengembangan aplikasi berbantuan AI.';

const profileSummaryEn =
    'Information Systems graduate from the Faculty of Computer Science, Universitas Pembangunan Nasional Veteran Jakarta, with a strong interest in Information Technology and digital solutions. Experienced in system analysis, software development, UI/UX design, database management, and digital product development through internships, academic work, and independent projects.';

const profileHeadlineId = 'Lulusan Sistem Informasi';

const profileHeadlineEn = 'Information Systems Graduate';

const currentlyExploring = [
  'Mobile Development',
  'Data Engineering',
  'UI/UX Design',
];

final contactActions = <ContactAction>[
  const ContactAction(
    label: 'Lokasi',
    value: 'Jakarta Selatan',
    icon: Icons.location_on_outlined,
  ),
  ContactAction(
    label: 'Telepon',
    value: '+62 817-7415-8611',
    icon: Icons.phone_outlined,
    uri: Uri.parse('https://wa.me/6281774158611'),
  ),
  ContactAction(
    label: 'Email',
    value: 'm.varianwarrick04@gmail.com',
    icon: Icons.mail_outline,
    uri: Uri.https('mail.google.com', '/mail/', {
      'view': 'cm',
      'fs': '1',
      'to': 'm.varianwarrick04@gmail.com',
    }),
  ),
  ContactAction(
    label: 'LinkedIn',
    value: 'linkedin.com/in/muhammad-varian-warrick',
    icon: Icons.work_outline,
    uri: Uri.parse(
      'https://www.linkedin.com/in/muhammad-varian-warrick-4887431b7/',
    ),
  ),
  ContactAction(
    label: 'CV',
    value: 'Buka CV PDF',
    icon: Icons.picture_as_pdf_outlined,
    uri: Uri.base.resolve('cv_muhammad_varian_warrick.pdf'),
  ),
];

final portfolioSections = <PortfolioSection>[
  const PortfolioSection(
    id: 'education',
    title: 'PENDIDIKAN',
    titleEn: 'EDUCATION',
    entrySlugs: ['upnvj-information-system'],
  ),
  const PortfolioSection(
    id: 'internship',
    title: 'INTERNSHIP EXPERIENCE',
    titleEn: 'INTERNSHIP EXPERIENCE',
    entrySlugs: ['jakarta-smart-city-internship'],
  ),
  const PortfolioSection(
    id: 'projects',
    title: 'PROJECT EXPERIENCE',
    titleEn: 'PROJECT EXPERIENCE',
    entrySlugs: [
      'chemtwist-application-ui',
      'sim-online-ui',
      'necliv-application',
      'data-warehouse-olap',
      'smart-employee-jsc-redesign',
      'wryck-porto',
      'varian-canvas',
      'var-lifeos',
      'warrieck-timer',
      'warrieck-studio',
      'focusbro',
      'varian-careers-website',
    ],
  ),
  const PortfolioSection(
    id: 'volunteering',
    title: 'VOLUNTEERING EXPERIENCE',
    titleEn: 'VOLUNTEERING EXPERIENCE',
    entrySlugs: ['mabim-fik-upnvj'],
  ),
  const PortfolioSection(
    id: 'skills',
    title: 'SKILLS, INTEREST, AND OTHER EXPERIENCE',
    titleEn: 'SKILLS, INTEREST, AND OTHER EXPERIENCE',
    entrySlugs: ['skills', 'interests', 'certification'],
  ),
  const PortfolioSection(
    id: 'extra',
    title: 'TOOLKIT / KUALIFIKASI TAMBAHAN',
    titleEn: 'TOOLKIT / ADDITIONAL QUALIFICATIONS',
    entrySlugs: ['tools', 'languages'],
  ),
];

const featuredProjectSlugs = [
  'smart-employee-jsc-redesign',
  'data-warehouse-olap',
  'sim-online-ui',
  'necliv-application',
  'wryck-porto',
  'varian-canvas',
  'var-lifeos',
  'warrieck-timer',
  'warrieck-studio',
  'focusbro',
  'varian-careers-website',
];

const projectFilters = <ProjectFilter>[
  ProjectFilter(
    id: 'all',
    label: 'All',
    projectSlugs: [
      'chemtwist-application-ui',
      'sim-online-ui',
      'necliv-application',
      'data-warehouse-olap',
      'smart-employee-jsc-redesign',
      'wryck-porto',
      'varian-canvas',
      'var-lifeos',
      'warrieck-timer',
      'warrieck-studio',
      'focusbro',
      'varian-careers-website',
    ],
  ),
  ProjectFilter(
    id: 'uiux',
    label: 'UI/UX',
    projectSlugs: [
      'chemtwist-application-ui',
      'sim-online-ui',
      'necliv-application',
      'smart-employee-jsc-redesign',
      'wryck-porto',
      'varian-canvas',
    ],
  ),
  ProjectFilter(
    id: 'data',
    label: 'Data',
    projectSlugs: ['data-warehouse-olap'],
  ),
  ProjectFilter(
    id: 'mobile-web',
    label: 'Mobile/Web',
    projectSlugs: [
      'chemtwist-application-ui',
      'sim-online-ui',
      'necliv-application',
      'wryck-porto',
      'varian-canvas',
      'var-lifeos',
      'warrieck-timer',
      'warrieck-studio',
      'focusbro',
      'varian-careers-website',
    ],
  ),
  ProjectFilter(
    id: 'productivity',
    label: 'Productivity',
    projectSlugs: ['var-lifeos', 'focusbro'],
  ),
  ProjectFilter(
    id: 'internship',
    label: 'Internship',
    projectSlugs: ['smart-employee-jsc-redesign'],
  ),
  ProjectFilter(
    id: 'fitness',
    label: 'Fitness',
    projectSlugs: ['warrieck-timer'],
  ),
  ProjectFilter(
    id: 'creative-tools',
    label: 'Creative Tools',
    projectSlugs: ['varian-canvas', 'warrieck-studio'],
  ),
];

final portfolioEntries = <PortfolioEntry>[
  PortfolioEntry(
    slug: 'profile',
    kind: PortfolioEntryKind.profile,
    title: 'Muhammad Varian Warrick',
    titleEn: 'Muhammad Varian Warrick',
    subtitle: profileHeadlineId,
    subtitleEn: profileHeadlineEn,
    location: 'Jakarta Selatan, Indonesia',
    summary: profileSummary,
    summaryEn: profileSummaryEn,
    detailParagraphs: const [
      'Lulusan Sistem Informasi dari Fakultas Ilmu Komputer, Universitas '
          'Pembangunan Nasional Veteran Jakarta, dengan minat kuat pada '
          'Teknologi Informasi dan solusi digital. Berpengalaman dalam analisis '
          'sistem, pengembangan perangkat lunak, desain UI/UX, manajemen basis '
          'data, serta pengembangan produk digital melalui magang, proyek '
          'akademik, dan proyek mandiri.',
      'Terampil dalam menganalisis kebutuhan, mengevaluasi sistem, memecahkan '
          'masalah teknis, dan mengarahkan pengembangan aplikasi berbantuan AI. '
          'Memiliki kemampuan pemecahan masalah, komunikasi, kerja tim, dan '
          'adaptabilitas yang kuat dengan komitmen untuk terus belajar dan '
          'berkembang secara profesional.',
    ],
    detailParagraphsEn: const [
      'Information Systems graduate from the Faculty of Computer Science, '
          'Universitas Pembangunan Nasional Veteran Jakarta, with a strong '
          'interest in Information Technology and digital solutions. Experienced '
          'in system analysis, software development, UI/UX design, database '
          'management, and digital product development through internships, '
          'academic work, and independent projects.',
      'Skilled in analyzing requirements, evaluating systems, solving technical '
          'problems, and guiding AI-assisted application development. Strong in '
          'problem-solving, communication, teamwork, and adaptability, with a '
          'commitment to continuous learning and professional growth.',
    ],
    tags: const [
      'Information Systems',
      'System Analysis',
      'Software Development',
      'UI/UX Design',
      'Database Management',
      'AI-Assisted Development',
    ],
  ),
  PortfolioEntry(
    slug: 'upnvj-information-system',
    kind: PortfolioEntryKind.education,
    title: 'Universitas Pembangunan Nasional Veteran Jakarta',
    titleEn: 'Universitas Pembangunan Nasional Veteran Jakarta',
    subtitle: 'Sarjana Sistem Informasi',
    subtitleEn: 'Bachelor of Information Systems',
    period: 'Agustus 2022 – September 2026',
    location: 'DKI Jakarta, Indonesia',
    summary:
        'GPA 3.89/4.00. Mata kuliah relevan: UI/UX Design, Data Engineering, '
        'Human-Computer Interaction, Database Systems, Data Structures and '
        'Algorithms, Web Programming, dan Mobile Development.',
    summaryEn:
        'GPA 3.89/4.00. Relevant courses: UI/UX Design, Data Engineering, '
        'Human-Computer Interaction, Database Systems, Data Structures and '
        'Algorithms, Web Programming, and Mobile Development.',
    bullets: const [
      'GPA: 3.89/4.00.',
      'Relevant courses: UI/UX Design, Data Engineering, Human-Computer Interaction, Database Systems, Data Structures and Algorithms, Web Programming, and Mobile Development.',
    ],
    bulletsEn: const [
      'GPA: 3.89/4.00.',
      'Relevant courses: UI/UX Design, Data Engineering, Human-Computer Interaction, Database Systems, Data Structures and Algorithms, Web Programming, and Mobile Development.',
    ],
    detailParagraphs: const [
      'Menempuh pendidikan Sarjana Sistem Informasi di Fakultas Ilmu Komputer '
          'UPN Veteran Jakarta pada Agustus 2022 hingga September 2026 dengan '
          'GPA 3.89/4.00.',
      'Mata kuliah relevan meliputi UI/UX Design, Data Engineering, Human-Computer '
          'Interaction, Database Systems, Data Structures and Algorithms, Web '
          'Programming, serta Mobile Development.',
    ],
    detailParagraphsEn: const [
      'Studied for a Bachelor’s Degree in Information Systems at the Faculty of '
          'Computer Science, UPN Veteran Jakarta, from August 2022 to September '
          '2026, with a GPA of 3.89/4.00.',
      'Relevant courses include UI/UX Design, Data Engineering, Human-Computer '
          'Interaction, Database Systems, Data Structures and Algorithms, Web '
          'Programming, and Mobile Development.',
    ],
    tags: const [
      'GPA 3.89/4.00',
      'Data Engineering',
      'HCI',
      'Database',
      'Flutter',
    ],
  ),
  PortfolioEntry(
    slug: 'jakarta-smart-city-internship',
    kind: PortfolioEntryKind.internship,
    title: 'Intern',
    titleEn: 'Intern',
    subtitle: 'Jakarta Smart City',
    period: 'Sept 2024 - Jan 2025',
    summary:
        'Terlibat dalam review dan redesign sistem Smart Employee JSC untuk '
        'meningkatkan usability, performa, dan kualitas pengalaman pengguna.',
    summaryEn:
        'Involved in reviewing and redesigning the Smart Employee JSC system '
        'to improve usability, performance, and the overall user experience.',
    bullets: const [
      'Terlibat dalam review dan redesign sistem Smart Employee JSC.',
      'Berkontribusi pada usability dan performa sistem melalui prinsip UI/UX modern dan kolaborasi lintas fungsi.',
    ],
    bulletsEn: const [
      'Involved in the review and redesign of the Smart Employee JSC system.',
      'Contributed to system usability and performance through modern UI/UX principles and cross-functional collaboration.',
    ],
    detailParagraphs: const [
      'Selama internship di Jakarta Smart City, fokus pekerjaan berada pada '
          'peninjauan sistem Smart Employee JSC dan perancangan ulang modul '
          'serta alur kerja yang membutuhkan peningkatan pengalaman pengguna.',
      'Kontribusi utama mencakup identifikasi isu usability, penyusunan arah '
          'redesign, dan penerapan prinsip UI/UX modern agar sistem lebih '
          'mudah dipahami serta lebih responsif terhadap kebutuhan pengguna.',
    ],
    detailParagraphsEn: const [
      'During the Jakarta Smart City internship, the work focused on reviewing '
          'Smart Employee JSC and redesigning modules and workflows that needed '
          'a clearer user experience.',
      'The contribution included identifying usability issues, shaping redesign '
          'directions, and applying modern UI/UX principles to make the system '
          'easier to understand and use.',
    ],
    tags: const ['UI/UX', 'System Review', 'Redesign', 'Collaboration'],
  ),
  PortfolioEntry(
    slug: 'chemtwist-application-ui',
    kind: PortfolioEntryKind.project,
    title: 'ChemTwist Application UI',
    titleEn: 'ChemTwist Application UI',
    subtitle: 'UPNVJ',
    period: 'Mei 2022 - Juni 2022',
    summary:
        'Merancang UI/UX menu aplikasi ChemTwist untuk halaman Login, Register, dan Play menggunakan Figma.',
    summaryEn:
        'Designed the ChemTwist application UI/UX menu for Login, Register, '
        'and Play pages using Figma.',
    bullets: const [
      'Membuat UI/UX Menu Display untuk Login Page, Register Page, dan Play Page.',
      'Membuat Application Interface untuk tampilan ChemTwist dengan Figma.',
    ],
    bulletsEn: const [
      'Created the UI/UX menu display for Login Page, Register Page, and Play Page.',
      'Created the application interface for the ChemTwist display with Figma.',
    ],
    detailParagraphs: const [
      'ChemTwist Application UI adalah proyek perancangan antarmuka untuk '
          'menampilkan alur dasar aplikasi, mulai dari masuk, mendaftar, '
          'hingga halaman bermain.',
      'Pekerjaan berfokus pada penyusunan tampilan yang jelas, konsisten, dan '
          'mudah diikuti oleh pengguna. Figma digunakan sebagai alat utama '
          'untuk membangun rancangan visual dan struktur layar.',
    ],
    detailParagraphsEn: const [
      'ChemTwist Application UI was an interface design project covering core '
          'application flows from login and registration to the play screen.',
      'The work focused on building clear, consistent screens in Figma so the '
          'application flow could be understood quickly by users.',
    ],
    categories: const ['UI/UX', 'Mobile/Web'],
    outcomes: const [
      'Rancangan layar utama aplikasi tersusun untuk Login, Register, dan Play.',
      'Alur visual aplikasi lebih mudah dipahami sebelum masuk tahap implementasi.',
    ],
    learnings: const [
      'Menyusun hierarchy visual untuk flow aplikasi sederhana.',
      'Menjaga konsistensi komponen antar halaman di Figma.',
    ],
    tags: const ['Figma', 'UI/UX', 'Login Page', 'Register Page', 'Play Page'],
  ),
  PortfolioEntry(
    slug: 'sim-online-ui',
    kind: PortfolioEntryKind.project,
    title: 'SIM Online',
    titleEn: 'SIM Online',
    subtitle: 'UPNVJ',
    subtitleEn: 'UPNVJ',
    period: '2023',
    summary:
        'Merancang antarmuka dan alur UI/UX aplikasi SIM Online di Figma yang mencakup halaman Login, Register, dan Play Page saat studi di UPNVJ.',
    summaryEn:
        'Designed the UI/UX menu display and interface of the SIM Online application in Figma covering Login Page, Register Page, and Play Page during studies at UPNVJ.',
    bullets: const [
      'Membuat UI/UX Menu Display aplikasi SIM Online yang mencakup Login Page, Register Page, dan Play Page.',
      'Merancang antarmuka dan alur navigasi layar SIM Online menggunakan Figma.',
    ],
    bulletsEn: const [
      'Created the UI/UX menu display of the SIM Online application containing Login Page, Register Page, and Play Page.',
      'Created the application interface and screen flow for SIM Online with Figma.',
    ],
    detailParagraphs: const [
      'SIM Online adalah proyek desain UI/UX pada tahun 2023 selama menempuh studi di UPN Veteran Jakarta yang berfokus pada perancangan antarmuka menu aplikasi secara terstruktur.',
      'Desain di Figma mencakup halaman Login Page, Register Page, dan Play Page dengan penekanan pada keterbacaan komponen, konsistensi visual, dan kemudahan navigasi pengguna.',
    ],
    detailParagraphsEn: const [
      'SIM Online is a 2023 UI/UX design project from UPN Veteran Jakarta focused on crafting a structured application interface and menu flow.',
      'The Figma design covers Login Page, Register Page, and Play Page screens with emphasis on component clarity, visual consistency, and intuitive navigation.',
    ],
    categories: const ['UI/UX', 'Mobile/Web'],
    outcomes: const [
      'Seluruh layar inti SIM Online (Login, Register, Play Page) tersusun rapi dalam satu prototype Figma.',
      'Alur interaksi pengguna antarhalaman terdokumentasi dan siap untuk tahap pengembangan.',
    ],
    learnings: const [
      'Menyusun sistem komponen dan tata letak UI mobile/web yang konsisten di Figma.',
      'Merancang alur onboarding autentikasi hingga halaman fitur utama yang intuitif.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Figma Design',
        url:
            'https://www.figma.com/design/lOqvKNU28j8BrzPG9xUe03/Kelompok-5-UAS-SIM-Online?m=auto&t=fBdxT9K5l0NHTiLR-1',
        description:
            'Desain UI/UX aplikasi SIM Online di Figma (Login Page, Register Page, dan Play Page).',
      ),
    ],
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Slideshow desain SIM Online (Figma) — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/sim-online-ui/hero.mp4',
        description: 'assets/images/projects/sim-online-ui/09-home.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Splash screen',
        url: 'assets/images/projects/sim-online-ui/01-splash.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Onboarding 1',
        url: 'assets/images/projects/sim-online-ui/02-onboarding-1.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Onboarding 2',
        url: 'assets/images/projects/sim-online-ui/03-onboarding-2.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Login dengan email',
        url: 'assets/images/projects/sim-online-ui/04-login-email.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Login dengan nomor HP',
        url: 'assets/images/projects/sim-online-ui/05-login-phone.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Register',
        url: 'assets/images/projects/sim-online-ui/06-register.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Verifikasi OTP',
        url: 'assets/images/projects/sim-online-ui/07-otp.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Lupa kata sandi',
        url: 'assets/images/projects/sim-online-ui/08-forgot.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Home / beranda',
        url: 'assets/images/projects/sim-online-ui/09-home.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Popup menu SIM',
        url: 'assets/images/projects/sim-online-ui/10-popup-menu.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Notifikasi',
        url: 'assets/images/projects/sim-online-ui/11-notifications.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Mulai ujian (Play)',
        url: 'assets/images/projects/sim-online-ui/12-exam-start.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Soal ujian',
        url: 'assets/images/projects/sim-online-ui/13-exam-question.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Navigasi soal',
        url: 'assets/images/projects/sim-online-ui/14-exam-navigate.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Tinjau jawaban',
        url: 'assets/images/projects/sim-online-ui/15-exam-review.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Hasil ujian',
        url: 'assets/images/projects/sim-online-ui/16-exam-result.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Profil pengguna',
        url: 'assets/images/projects/sim-online-ui/17-profile.webp',
      ),
    ],
    tags: const [
      'Figma',
      'UI/UX',
      'UPNVJ',
      'Login Page',
      'Register Page',
      'Play Page',
    ],
  ),
  PortfolioEntry(
    slug: 'necliv-application',
    kind: PortfolioEntryKind.project,
    title: 'Necliv Application',
    titleEn: 'Necliv Application',
    subtitle: 'HACKFEST',
    period: 'Februari 2023',
    summary:
        'Membuat UI/UX menu Necliv berisi Learn Page, Community Page, Career Page, dan Profile Page dengan FlutterFlow.',
    summaryEn:
        'Created the Necliv UI/UX menu containing Learn, Community, Career, '
        'and Profile pages with FlutterFlow.',
    bullets: const [
      'Membuat UI/UX Menu Display untuk Learn Page, Community Page, Career Page, dan Profile Page.',
      'Membuat Application Interface untuk tampilan Necliv dengan FlutterFlow.',
    ],
    bulletsEn: const [
      'Created the UI/UX menu display for Learn Page, Community Page, Career Page, and Profile Page.',
      'Created the application interface for the Necliv display with FlutterFlow.',
    ],
    detailParagraphs: const [
      'Necliv Application dikembangkan dalam konteks HACKFEST sebagai rancangan '
          'aplikasi dengan beberapa area utama: belajar, komunitas, karier, '
          'dan profil pengguna.',
      'Kontribusi pada proyek ini menitikberatkan pada perancangan alur layar '
          'dan struktur navigasi. FlutterFlow digunakan untuk membantu '
          'membangun tampilan antarmuka secara cepat dan konsisten.',
    ],
    detailParagraphsEn: const [
      'Necliv Application was developed in the HACKFEST context as an app '
          'concept with learning, community, career, and profile areas.',
      'The contribution emphasized screen flow and navigation structure while '
          'using FlutterFlow to assemble a consistent application interface.',
    ],
    categories: const ['UI/UX', 'Mobile/Web'],
    outcomes: const [
      'Struktur layar utama Necliv tersusun untuk kebutuhan belajar, komunitas, karier, dan profil.',
      'Prototype antarmuka dapat dikembangkan cepat dengan FlutterFlow.',
    ],
    learnings: const [
      'Membagi fitur aplikasi ke dalam navigasi yang mudah dipindai.',
      'Menggunakan FlutterFlow untuk mempercepat validasi tampilan.',
    ],
    tags: const ['FlutterFlow', 'UI/UX', 'Learn Page', 'Community', 'Career'],
  ),
  PortfolioEntry(
    slug: 'data-warehouse-olap',
    kind: PortfolioEntryKind.project,
    title: 'Project Data Warehouse and OLAP',
    titleEn: 'Data Warehouse and OLAP Project',
    subtitle: 'UPNVJ',
    period: '16 Maret - 29 Maret 2023',
    summary:
        'Proyek akademik UPNVJ tentang implementasi data warehouse dan OLAP, meliputi desain database, proses ETL dengan Pentaho Data Integration, dan analisis data.',
    summaryEn:
        'UPNVJ academic project covering data warehouse and OLAP implementation, including database design, ETL with Pentaho Data Integration, and data analysis.',
    bullets: const [
      'Menyelesaikan implementasi end-to-end data warehouse dan OLAP solution.',
      'Melakukan database design dan ETL process menggunakan Pentaho Data Integration.',
      'Melakukan data analysis untuk mengekstraksi insight dan mendukung decision-making process.',
    ],
    bulletsEn: const [
      'Completed end-to-end implementation of a data warehouse and OLAP solution.',
      'Designed the database and ETL process using Pentaho Data Integration.',
      'Conducted data analysis to extract insights and support decision-making processes.',
    ],
    detailParagraphs: const [
      'Proyek Data Warehouse and OLAP berfokus pada penyusunan solusi data '
          'end-to-end, mulai dari perancangan database, proses ETL, hingga '
          'analisis untuk menghasilkan insight.',
      'Pentaho Data Integration digunakan dalam proses ETL. Proyek ini '
          'memperkuat pemahaman tentang bagaimana data disiapkan, '
          'ditransformasikan, dan dianalisis untuk mendukung pengambilan '
          'keputusan.',
    ],
    detailParagraphsEn: const [
      'The Data Warehouse and OLAP project focused on building an end-to-end '
          'data solution from database design and ETL to analytical insight.',
      'Pentaho Data Integration supported the ETL workflow and strengthened '
          'understanding of how data is prepared, transformed, and analyzed.',
    ],
    categories: const ['Data'],
    outcomes: const [
      'Solusi data warehouse dan OLAP selesai dari desain database sampai ETL.',
      'Analisis data digunakan untuk mendukung proses pengambilan keputusan.',
    ],
    learnings: const [
      'Mendesain pipeline ETL dengan Pentaho Data Integration.',
      'Menghubungkan struktur data warehouse dengan kebutuhan analisis.',
    ],
    tags: const ['Data Warehouse', 'OLAP', 'ETL', 'Pentaho', 'Data Analysis'],
  ),
  PortfolioEntry(
    slug: 'smart-employee-jsc-redesign',
    kind: PortfolioEntryKind.project,
    title: 'Smart Employee - Evaluasi UX & Redevelopment Web',
    titleEn: 'Smart Employee - UX Evaluation & Web Redevelopment',
    subtitle: 'Jakarta Smart City',
    period: 'Sept 2024 - Jan 2025',
    summary:
        'Mengevaluasi sistem Smart Employee JSC, mengidentifikasi isu usability dan kesenjangan fungsi, lalu merancang ulang modul inti serta workflow responsif.',
    summaryEn:
        'Evaluated Smart Employee JSC, identified usability issues and functionality gaps, then redesigned core modules and responsive workflows.',
    bullets: const [
      'Merancang ulang modul dan workflow inti untuk meningkatkan pengalaman pengguna, skalabilitas sistem, dan performa dengan prinsip UI/UX modern dan desain responsif.',
      'Meninjau sistem Smart Employee JSC untuk mengidentifikasi inefisiensi, masalah usability, dan kesenjangan fungsi sesuai kebutuhan pengguna.',
      'Membuat antarmuka Smart Employee menggunakan Figma.',
    ],
    bulletsEn: const [
      'Redesigned core modules and workflows to enhance user experience, system scalability, and performance with modern UI/UX principles and responsive design.',
      'Reviewed the existing Smart Employee JSC system to identify inefficiencies, usability issues, and functionality gaps aligned with user requirements.',
      'Created the Smart Employee interface with Figma.',
    ],
    detailParagraphs: const [
      'Proyek ini meninjau sistem Smart Employee JSC yang sudah ada untuk '
          'mengidentifikasi inefisiensi, masalah usability, dan kesenjangan fungsi '
          'berdasarkan kebutuhan pengguna.',
      'Pekerjaan meliputi perancangan ulang modul dan workflow inti dengan '
          'prinsip UI/UX modern serta desain responsif, dan pembuatan antarmuka '
          'dengan Figma.',
    ],
    detailParagraphsEn: const [
      'This project reviewed the existing Smart Employee JSC system to identify '
          'inefficiencies, usability issues, and functionality gaps aligned with '
          'user requirements.',
      'The work included redesigning core modules and workflows with modern '
          'UI/UX principles and responsive design, and creating the interface '
          'with Figma.',
    ],
    categories: const ['UI/UX', 'Internship'],
    outcomes: const [
      'Core modules dan workflows memiliki arah redesign yang lebih responsif.',
      'Usability issues dan gaps in functionality terdokumentasi sebagai dasar perbaikan.',
    ],
    learnings: const [
      'Melakukan review sistem berdasarkan kebutuhan pengguna.',
      'Menyelaraskan prinsip UI/UX dengan konteks sistem internal organisasi.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Web App',
        url: 'https://smartemployee-app-59c4f.web.app/',
        description:
            'Aplikasi web redevelopment Smart Employee yang sudah di-deploy.',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Figma Design',
        url:
            'https://www.figma.com/design/r10lGMOZeP6sKeAgdUPUNj/CloneSmartEmployee?node-id=0-1&t=b0FeIjReUYajnvC4-1',
        description:
            'Rancangan UI/UX dan prototype Smart Employee JSC di Figma.',
      ),
    ],
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough aplikasi Smart Employee (live) — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/smart-employee-jsc-redesign/hero.mp4',
        description:
            'assets/images/projects/smart-employee-jsc-redesign/03-live-dashboard.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Halaman login',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/01-live-login.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Lupa password',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/02-live-forgot.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Dashboard pegawai',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/03-live-dashboard.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Data Persona / profil',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/04-live-profile.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Absensi (Kepegawaian)',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/05-live-attendance.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Daftar pekerjaan',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/06-live-jobs.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Tambah pekerjaan',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/07-live-jobs-add.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Daftar proyek',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/08-live-projects.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Dashboard proyek & grafik',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/09-live-projects-dashboard.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Grafik status proyek',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/10-live-projects-chart.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Pengajuan proyek',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/11-live-projects-submission.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Riwayat proyek',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/12-live-projects-history.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Kalender / agenda',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/13-live-calendar.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Laporan bulanan',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/14-live-reports.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Tambah laporan',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/15-live-reports-add.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Arsip laporan',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/16-live-reports-archive.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Notifikasi',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/17-live-notifications.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Approval proyek (PIC)',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/18-live-approval-pic.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Laporan perlu review (PIC)',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/19-live-reports-review-pic.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Kelola pengguna (Admin)',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/20-live-users-admin.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Tambah pengguna (Admin)',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/21-live-users-add-admin.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Live app — Dashboard admin',
        url:
            'assets/images/projects/smart-employee-jsc-redesign/22-live-dashboard-admin.webp',
      ),
    ],
    tags: const ['Jakarta Smart City', 'UI/UX', 'Responsive Design', 'Review'],
  ),
  PortfolioEntry(
    slug: 'mabim-fik-upnvj',
    kind: PortfolioEntryKind.volunteering,
    title: 'Mabim FIK UPNVJ 2022',
    titleEn: 'Mabim FIK UPNVJ 2022',
    subtitle: 'BEM FIK UPNVJ - Event Committee',
    period: 'Oktober 2022',
    summary:
        'Menjadi event committee untuk kegiatan yang melibatkan 150+ peserta, termasuk fun games dan pembagian job description staff.',
    summaryEn:
        'Served as an event committee member for an activity involving 150+ participants, including fun games and staff job description planning.',
    bullets: const [
      'Mengorganisasi fun games untuk menjaga antusiasme 150+ peserta.',
      'Mendistribusikan job descriptions secara merata antar staff untuk workflow yang efisien.',
    ],
    bulletsEn: const [
      'Organized fun games to maintain enjoyment and enthusiasm for 150+ participants.',
      'Distributed job descriptions among staff to support an efficient workflow.',
    ],
    detailParagraphs: const [
      'Dalam kegiatan Mabim FIK UPNVJ 2022, peran sebagai event committee '
          'berfokus pada kelancaran aktivitas peserta dan koordinasi internal '
          'antar staff.',
      'Pengalaman ini memperkuat kemampuan teamwork, komunikasi, adaptasi, dan '
          'pengelolaan tugas dalam konteks kegiatan dengan jumlah peserta yang '
          'besar.',
    ],
    detailParagraphsEn: const [
      'In Mabim FIK UPNVJ 2022, the event committee role focused on supporting participant activities and coordinating responsibilities among staff.',
      'This experience strengthened teamwork, communication, adaptation, and task coordination in a large participant setting.',
    ],
    tags: const ['Event Committee', 'Teamwork', '150+ peserta', 'Coordination'],
  ),
  PortfolioEntry(
    slug: 'skills',
    kind: PortfolioEntryKind.skill,
    title: 'Skills',
    titleEn: 'Skills',
    summary:
        'Python, JavaScript, Dart, Rust, HTML, CSS, Flutter, SQL, SQLite, Supabase, Firebase, PostgreSQL, serta soft skills.',
    summaryEn:
        'Python, JavaScript, Dart, Rust, HTML, CSS, Flutter, SQL, SQLite, Supabase, Firebase, PostgreSQL, and soft skills.',
    bullets: const [
      'Programming & Web Technologies: Python, JavaScript, Dart, Rust, HTML, CSS.',
      'Frameworks & Databases: Flutter, SQL, SQLite, Supabase, Firebase, PostgreSQL.',
      'Soft Skills: Problem-Solving, Analytical Thinking, Teamwork, Communication, Adaptability, Creativity.',
    ],
    bulletsEn: const [
      'Programming & Web Technologies: Python, JavaScript, Dart, Rust, HTML, CSS.',
      'Frameworks & Databases: Flutter, SQL, SQLite, Supabase, Firebase, PostgreSQL.',
      'Soft Skills: Problem-Solving, Analytical Thinking, Teamwork, Communication, Adaptability, Creativity.',
    ],
    detailParagraphs: const [
      'Keahlian teknis mencakup Python, JavaScript, Dart, Rust, HTML, CSS, '
          'serta framework dan basis data Flutter, SQL, SQLite, Supabase, Firebase, '
          'dan PostgreSQL.',
      'Di sisi nonteknis, CV mencantumkan Problem-Solving, Analytical Thinking, '
          'Teamwork, Communication, Adaptability, dan Creativity.',
    ],
    detailParagraphsEn: const [
      'Technical skills cover Python, JavaScript, Dart, Rust, HTML, CSS, and '
          'frameworks and databases including Flutter, SQL, SQLite, Supabase, Firebase, '
          'and PostgreSQL.',
      'Soft skills listed in the CV include Problem-Solving, Analytical Thinking, '
          'Teamwork, Communication, Adaptability, and Creativity.',
    ],
    tags: const [
      'Python',
      'JavaScript',
      'Dart',
      'Rust',
      'HTML',
      'CSS',
      'Flutter',
      'SQL',
      'SQLite',
      'Supabase',
      'Firebase',
      'PostgreSQL',
      'Problem-Solving',
      'Teamwork',
    ],
  ),
  PortfolioEntry(
    slug: 'interests',
    kind: PortfolioEntryKind.skill,
    title: 'Interest',
    titleEn: 'Interest',
    summary:
        'Software Development, System Analysis, UI/UX Design, Database Management, dan Artificial Intelligence.',
    summaryEn:
        'Software Development, System Analysis, UI/UX Design, Database Management, and Artificial Intelligence.',
    bullets: const [
      'Software Development, System Analysis, UI/UX Design, Database Management, Artificial Intelligence.',
    ],
    bulletsEn: const [
      'Software Development, System Analysis, UI/UX Design, Database Management, Artificial Intelligence.',
    ],
    detailParagraphs: const [
      'Area minat yang tercantum dalam CV meliputi Software Development, '
          'System Analysis, UI/UX Design, Database Management, dan Artificial Intelligence.',
    ],
    detailParagraphsEn: const [
      'The areas of interest listed in the CV cover Software Development, '
          'System Analysis, UI/UX Design, Database Management, and Artificial Intelligence.',
    ],
    tags: const [
      'Software Development',
      'System Analysis',
      'UI/UX Design',
      'Database Management',
      'Artificial Intelligence',
    ],
  ),
  PortfolioEntry(
    slug: 'certification',
    kind: PortfolioEntryKind.certification,
    title: 'Certifikasi',
    titleEn: 'Certifications',
    summary:
        'Sertifikat Code Generations and Optimization, pengembangan software dengan Generative AI, IBM Granite, dan Junior Web Programmer.',
    summaryEn:
        'Certificates in code generation and optimization, software development with generative AI, IBM Granite, and junior web programming.',
    bullets: const [
      'Code Generations and Optimization Certificate.',
      'Use Generative AI for Software Development Certificate.',
      'Code Generation and Optimization Using IBM Granite Certificate.',
      'IBM Granite Models for Software Development.',
      'Junior Web Programmer Certificate.',
    ],
    bulletsEn: const [
      'Code Generations and Optimization Certificate.',
      'Use Generative AI for Software Development Certificate.',
      'Code Generation and Optimization Using IBM Granite Certificate.',
      'IBM Granite Models for Software Development.',
      'Junior Web Programmer Certificate.',
    ],
    detailParagraphs: const [
      'Daftar CV mencantumkan sertifikasi code generation dan optimization, '
          'penggunaan generative AI untuk software development, IBM Granite, '
          'serta Junior Web Programmer.',
    ],
    detailParagraphsEn: const [
      'The CV lists certifications in code generation and optimization, using '
          'generative AI for software development, IBM Granite, and junior web programming.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.document,
        title: 'BNSP — Junior Web Programmer',
        url:
            'https://drive.google.com/file/d/11Hu77NmGGd3VV4Fn8pz8QV6TCLmr5VqP/view?usp=drive_link',
        description:
            'Sertifikat kompetensi Junior Web Programmer dari BNSP (2 halaman PDF).',
        contentType: 'application/pdf',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.document,
        title: 'IBM — Code Generation and Optimization Using IBM Granite',
        url:
            'https://drive.google.com/file/d/1Ici0EeLx9zlGdbAIfCt_WdMbbkqgrprg/view?usp=sharing',
        description:
            'Sertifikat resmi IBM SkillsBuild / Credly: Code Generation and Optimization Using IBM Granite.',
        contentType: 'application/pdf',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.document,
        title: 'IBM SkillsBuild — Code Generation & Optimization (MDL-566)',
        url:
            'https://drive.google.com/file/d/1XHWUo4I2CGDlvgkERXQKlTgFY00z3ScX/view?usp=sharing',
        description:
            'Completion Certificate IBM SkillsBuild untuk Code Generation and Optimization Using IBM Granite.',
        contentType: 'application/pdf',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.document,
        title:
            'IBM SkillsBuild — Use Generative AI for Software Development (MDL-504)',
        url:
            'https://drive.google.com/file/d/1tKSeLUy9sDFqQPQBHogc-MVqhnScjRU9/view?usp=sharing',
        description:
            'Completion Certificate IBM SkillsBuild untuk Use Generative AI for Software Development.',
        contentType: 'application/pdf',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.document,
        title:
            'IBM SkillsBuild — IBM Granite Models for Software Development (MDL-567)',
        url:
            'https://drive.google.com/file/d/1CBs9eNXwbd8AfTqVoFn1kepQvsBXE4Wc/view?usp=sharing',
        description:
            'Completion Certificate IBM SkillsBuild untuk IBM Granite Models for Software Development.',
        contentType: 'application/pdf',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'IBM × Hacktiv8 — Certification Milestone',
        url:
            'https://drive.google.com/file/d/1rH_g496q1SGRoFswoJTQL94BOPMwlaoD/view?usp=sharing',
        description:
            'Kartu pencapaian resmi Hacktiv8 × IBM SkillsBuild: Code Generation and Optimization Using IBM Granite.',
        fileName: 'twcertcoding.jpg',
        contentType: 'image/jpeg',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'IBM Badge — Code Generation & Optimization',
        url:
            'https://drive.google.com/file/d/1tSbJFDdKMGUzu12o9E4bfiI8XXo8nlU1/view?usp=sharing',
        description:
            'Lencana digital IBM SkillsBuild untuk Code Generation and Optimization Using IBM Granite.',
        fileName: 'code-generation-and-optimization-using-ibm-granite.png',
        contentType: 'image/png',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'IBM Sticker — IBM Granite Models',
        url:
            'https://drive.google.com/file/d/1EnNaPnCtjNXf0nx4DhqPbV-9u7Q6-zKA/view?usp=sharing',
        description:
            'Stiker digital IBM SkillsBuild untuk IBM Granite Models for Software Development.',
        fileName:
            'Digital Sticker_IBM Granite Models for Software Development.png',
        contentType: 'image/png',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'IBM Sticker — Generative AI for Software Dev',
        url:
            'https://drive.google.com/file/d/1E9nShr3IGP34y_JMxCLLf296OEcnrH5S/view?usp=sharing',
        description:
            'Stiker digital IBM SkillsBuild untuk Use Generative AI for Software Development.',
        fileName: 'Use Generative AI for Software Development.png',
        contentType: 'image/png',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'IBM — Google Drive Folder',
        url:
            'https://drive.google.com/drive/folders/1DKGN-rEFUwcynGI3diiBG0pEBD_D5x9H?usp=sharing',
        description:
            'Folder Google Drive berisi seluruh sertifikat dan lencana IBM SkillsBuild & Granite.',
      ),
    ],
    tags: const ['Generative AI', 'IBM Granite', 'Web Development'],
  ),
  PortfolioEntry(
    slug: 'tools',
    kind: PortfolioEntryKind.tools,
    title: 'Tools',
    titleEn: 'Tools',
    summary:
        'Visual Studio Code, Android Studio, Zed, Git/GitHub, Figma, Pencil, FigCraft, Canva, Microsoft Office, dan AI-Assisted Development Tools.',
    summaryEn:
        'Visual Studio Code, Android Studio, Zed, Git/GitHub, Figma, Pencil, FigCraft, Canva, Microsoft Office, and AI-assisted development tools.',
    bullets: const [
      'Development Tools: Visual Studio Code, Android Studio, Zed, Git, GitHub.',
      'UI/UX & Creative Tools: Figma, Pencil, FigCraft, Canva, Draw.io, CapCut.',
      'AI-Assisted Development Tools: Claude Code, Codex, OpenCode, Hermes Agent, Pi Agent, Factory Droid.',
      'Productivity & Collaboration: Microsoft Office (Word, Excel, PowerPoint), Google Workspace, Trello, Notion, Zoom.',
    ],
    bulletsEn: const [
      'Development Tools: Visual Studio Code, Android Studio, Zed, Git, GitHub.',
      'UI/UX & Creative Tools: Figma, Pencil, FigCraft, Canva, Draw.io, CapCut.',
      'AI-Assisted Development Tools: Claude Code, Codex, OpenCode, Hermes Agent, Pi Agent, Factory Droid.',
      'Productivity & Collaboration: Microsoft Office (Word, Excel, PowerPoint), Google Workspace, Trello, Notion, Zoom.',
    ],
    detailParagraphs: const [
      'CV mencantumkan Visual Studio Code, Android Studio, Zed, Git, dan GitHub '
          'sebagai alat pengembangan; Figma, Pencil, FigCraft, Canva, Draw.io, '
          'dan CapCut untuk UI/UX dan kreatif; Microsoft Office (Word, Excel, '
          'PowerPoint), Google Workspace, Trello, Notion, dan Zoom untuk '
          'produktivitas; serta Claude Code, Codex, OpenCode, Hermes Agent, Pi Agent, '
          'dan Factory Droid sebagai alat pengembangan berbantuan AI.',
    ],
    detailParagraphsEn: const [
      'The CV lists Visual Studio Code, Android Studio, Zed, Git, and GitHub for '
          'development; Figma, Pencil, FigCraft, Canva, Draw.io, and CapCut for '
          'UI/UX and creative work; Microsoft Office (Word, Excel, PowerPoint), '
          'Google Workspace, Trello, Notion, and Zoom for productivity; and Claude '
          'Code, Codex, OpenCode, Hermes Agent, Pi Agent, and Factory Droid for '
          'AI-assisted development.',
    ],
    tags: const [
      'Visual Studio Code',
      'Android Studio',
      'Zed',
      'Git',
      'GitHub',
      'Figma',
      'Pencil',
      'FigCraft',
      'Canva',
      'Draw.io',
      'CapCut',
      'Microsoft Office',
      'Google Workspace',
      'Trello',
      'Notion',
      'Zoom',
      'Claude Code',
      'Codex',
      'OpenCode',
      'Hermes Agent',
      'Pi Agent',
      'Factory Droid',
    ],
  ),
  PortfolioEntry(
    slug: 'languages',
    kind: PortfolioEntryKind.language,
    title: 'Language',
    titleEn: 'Language',
    summary:
        'Indonesia (Native Proficiency) dan English (Intermediate Proficiency).',
    summaryEn:
        'Indonesian (Native Proficiency) and English (Intermediate Proficiency).',
    bullets: const [
      'Indonesia (Native Proficiency).',
      'English (Intermediate Proficiency).',
    ],
    bulletsEn: const [
      'Indonesian (Native Proficiency).',
      'English (Intermediate Proficiency).',
    ],
    detailParagraphs: const [
      'CV mencantumkan Bahasa Indonesia dengan native proficiency dan Bahasa '
          'Inggris dengan intermediate proficiency.',
    ],
    detailParagraphsEn: const [
      'The listed language skills are Indonesian at native level and English at intermediate level.',
    ],
    tags: const ['Indonesia', 'English'],
  ),
  PortfolioEntry(
    slug: 'wryck-porto',
    kind: PortfolioEntryKind.project,
    title: 'Wryck Porto',
    titleEn: 'Wryck Porto Portfolio',
    subtitle: 'Portofolio Web | Flutter',
    subtitleEn: 'Flutter Web Portfolio',
    summary:
        'Portofolio web Flutter dengan profil, proyek, pencarian, filter, halaman detail yang dapat dibagikan, serta dukungan bahasa Indonesia dan Inggris.',
    summaryEn:
        'A Flutter web portfolio with profile, projects, search, filters, shareable detail pages, and Indonesian and English support.',
    bullets: const [
      'Menyusun Featured Projects, pencarian, filter proyek, dan tautan detail yang mudah dibagikan.',
      'Menyediakan pilihan Bahasa Indonesia dan Inggris serta tema terang dan gelap.',
      'Membangun panel admin untuk memperbarui konten portofolio dan lampiran media.',
    ],
    bulletsEn: const [
      'Added Featured Projects, project search and filters, and shareable project detail links.',
      'Provided Indonesian and English content with light and dark themes.',
      'Built an admin panel for updating portfolio content and media attachments.',
    ],
    detailParagraphs: const [
      'Wryck Porto adalah proyek portofolio web berbasis Flutter untuk menampilkan profil, pengalaman, dan karya dengan konten yang dikelola melalui panel admin.',
      'Pencarian dan filter proyek, rute detail yang dapat dibagikan, tema terang dan gelap, bahasa Indonesia dan Inggris, serta pratinjau lampiran membantu pengunjung menemukan informasi relevan.',
    ],
    detailParagraphsEn: const [
      'Wryck Porto is a Flutter web portfolio for presenting the owner’s profile, experience, and work, with content managed through an admin panel.',
      'Project search and filters, shareable detail routes, light and dark themes, Indonesian and English, and attachment previews help visitors find relevant information.',
    ],
    categories: const ['Web', 'UI/UX'],
    previewAssetPath: 'assets/images/projects/wryck-porto.png',
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough portofolio ini — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/wryck-porto/hero.mp4',
        description: 'assets/images/projects/wryck-porto/01-hero-id.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Hero portofolio (ID)',
        url: 'assets/images/projects/wryck-porto/01-hero-id.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Hero portofolio (EN)',
        url: 'assets/images/projects/wryck-porto/02-hero-en.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Tema gelap (EN)',
        url: 'assets/images/projects/wryck-porto/03-dark-en.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Pencarian proyek "timer"',
        url: 'assets/images/projects/wryck-porto/04-search.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Detail proyek Smart Employee',
        url: 'assets/images/projects/wryck-porto/05-detail-smart-employee.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Detail Skills',
        url: 'assets/images/projects/wryck-porto/06-skills-detail.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Detail proyek SIM Online',
        url: 'assets/images/projects/wryck-porto/07-detail-sim-online.webp',
      ),
    ],
    outcomes: const [
      'Informasi karier dan proyek tersedia dalam pengalaman web yang terstruktur dan dapat dicari.',
      'Konten portofolio dapat diperbarui tanpa mengubah kode halaman secara langsung.',
    ],
    learnings: const [
      'Mengelola konten portofolio melalui backend Firebase.',
      'Membangun navigasi dan kontrol responsif untuk pengalaman Flutter Web.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Portfolio',
        url: 'https://varianwarrick.web.app/',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/wryck_porto',
      ),
    ],
    tags: const ['Flutter', 'Dart', 'Firebase', 'Portfolio', 'Responsive Web'],
  ),
  PortfolioEntry(
    slug: 'varian-canvas',
    kind: PortfolioEntryKind.project,
    title: 'Varian',
    titleEn: 'Varian',
    subtitle: 'Creative Canvas Workspace | Personal Project',
    subtitleEn: 'Creative Canvas Workspace | Personal Project',
    period: 'Aug 2026 - Present',
    summary:
        'Mendefinisikan pengalaman dan kebutuhan fitur creative workspace berbasis canvas dengan alur multimedia dan capture.',
    summaryEn:
        'Defined the experience and feature requirements for a canvas-based creative workspace with multimedia and capture workflows.',
    bullets: const [
      'Mendefinisikan pengalaman dan kebutuhan fitur creative workspace berbasis canvas dengan alur multimedia dan capture.',
      'Memandu AI coding agents serta mengevaluasi antarmuka dan perilaku fitur terhadap pengalaman produk yang direncanakan.',
    ],
    bulletsEn: const [
      'Defined the experience and feature requirements for a canvas-based creative workspace with multimedia and capture workflows.',
      'Guided AI coding agents and evaluated resulting interfaces and feature behavior against the intended product experience.',
    ],
    detailParagraphs: const [
      'Proyek personal ini berfokus pada definisi pengalaman dan kebutuhan fitur '
          'untuk ruang kerja kreatif berbasis canvas dengan alur multimedia dan '
          'capture.',
      'Pengembangan diarahkan dengan bantuan AI coding agents. Antarmuka dan '
          'perilaku fitur ditinjau terhadap pengalaman produk yang direncanakan.',
    ],
    detailParagraphsEn: const [
      'This personal project focuses on defining the experience and feature '
          'requirements for a canvas-based creative workspace with multimedia and '
          'capture workflows.',
      'AI coding agents support implementation, while interfaces and feature '
          'behavior are reviewed against the intended product experience.',
    ],
    categories: const ['Mobile/Web', 'UI/UX', 'Creative Tools'],
    previewAssetPath: 'assets/images/projects/varian-canvas.png',
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough Varian Canvas — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/varian-canvas/hero.mp4',
        description:
            'assets/images/projects/varian-canvas/02-canvas-shape.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Canvas guest — LOCAL ONLY',
        url: 'assets/images/projects/varian-canvas/01-canvas-guest.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Canvas dengan shape tergambar',
        url: 'assets/images/projects/varian-canvas/02-canvas-shape.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Canvas + flyout Notes & Cards',
        url: 'assets/images/projects/varian-canvas/03-canvas-sticky.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Layers panel — Object Tree',
        url: 'assets/images/projects/varian-canvas/04-layers.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'AI Agent panel',
        url: 'assets/images/projects/varian-canvas/05-ai-panel.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Library',
        url: 'assets/images/projects/varian-canvas/06-library.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Plus',
        url: 'assets/images/projects/varian-canvas/07-plus.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Capture',
        url: 'assets/images/projects/varian-canvas/08-capture.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Settings canvas',
        url: 'assets/images/projects/varian-canvas/09-settings.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Auth (Supabase)',
        url: 'assets/images/projects/varian-canvas/10-auth.webp',
      ),
    ],
    outcomes: const [
      'Satu workspace canvas mendukung alur kerja ide, media, dan kolaborasi.',
      'Pekerjaan generasi 3D diproses secara asinkron dan hasil GLB dapat dimasukkan kembali ke canvas.',
    ],
    learnings: const [
      'Merancang aplikasi lintas platform Flutter dengan alur local-first.',
      'Menghubungkan fitur UI dengan layanan autentikasi, penyimpanan, dan worker asinkron.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Web App',
        url: 'https://varian.web.app/',
        description:
            'Aplikasi web Creative Canvas Studio (buka di tab baru bila server membatasi embed).',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/varian',
      ),
    ],
    tags: const [
      'Flutter',
      'Dart',
      'Supabase',
      'Canvas',
      'Collaboration',
      'AI 3D',
    ],
  ),
  PortfolioEntry(
    slug: 'var-lifeos',
    kind: PortfolioEntryKind.project,
    title: 'Var LifeOS',
    titleEn: 'Var LifeOS',
    subtitle: 'Calendar-Based Productivity App | Personal Project',
    subtitleEn: 'Calendar-Based Productivity App | Personal Project',
    period: 'May 2026 - Present',
    summary:
        'Mendefinisikan konsep produk calendar-first, user flow, dan interaksi untuk perencanaan harian, tasks, kanban, dan mind-map workspace.',
    summaryEn:
        'Defined the calendar-first product concept, user flows, and interactions for daily planning, tasks, kanban, and mind-map workspaces.',
    bullets: const [
      'Mendefinisikan konsep produk calendar-first, user flow, dan interaksi untuk perencanaan harian, tasks, kanban, dan mind-map workspace.',
      'Mengarahkan implementasi berbantuan AI dan meninjau build iteratif; mendokumentasikan public beta untuk web, Windows, dan Android.',
    ],
    bulletsEn: const [
      'Defined the calendar-first product concept, user flows, and interactions for daily planning, tasks, kanban, and mind-map workspaces.',
      'Directed AI-assisted implementation and reviewed iterative builds; documented a public beta for web, Windows, and Android.',
    ],
    detailParagraphs: const [
      'Var LifeOS mengubah kalender harian menjadi ruang kerja yang dapat disusun sesuai kebutuhan. Pengguna dapat berpindah dari ringkasan kalender ke mindmap hari tertentu dan menghubungkan item antarhari.',
      'Aplikasi dirancang local-first agar fitur utama tetap dapat digunakan offline; sinkronisasi HTTP menjadi lapisan opsional.',
    ],
    detailParagraphsEn: const [
      'Var LifeOS turns each day on the calendar into a configurable workspace. Users can move from calendar summaries to a day mindmap and connect items across dates.',
      'The app is designed local-first so core workflows remain available offline, with HTTP sync as an optional layer.',
    ],
    categories: const ['Mobile/Web', 'Productivity'],
    previewAssetPath: 'assets/images/projects/var-lifeos.png',
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough Var LifeOS — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/var-lifeos/hero.mp4',
        description: 'assets/images/projects/var-lifeos/01-landing.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Landing page Var LifeOS',
        url: 'assets/images/projects/var-lifeos/01-landing.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Kalender harian kosong',
        url: 'assets/images/projects/var-lifeos/02-calendar.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Timeline harian dengan node',
        url: 'assets/images/projects/var-lifeos/03-timeline.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Canvas hari — Life Explorer',
        url: 'assets/images/projects/var-lifeos/04-canvas.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Canvas dengan node editor terbuka',
        url: 'assets/images/projects/var-lifeos/05-canvas-seeded.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Node editor — prioritas & subtask',
        url: 'assets/images/projects/var-lifeos/06-node-editor.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Board view (Open/Planned/Doing)',
        url: 'assets/images/projects/var-lifeos/07-board.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Table view semua node',
        url: 'assets/images/projects/var-lifeos/08-table.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Insights panel',
        url: 'assets/images/projects/var-lifeos/09-insights.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Graph panel',
        url: 'assets/images/projects/var-lifeos/10-graph.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Workspaces panel',
        url: 'assets/images/projects/var-lifeos/11-workspaces.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Collab panel — join room',
        url: 'assets/images/projects/var-lifeos/12-collab.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Settings — prompt signed-out',
        url: 'assets/images/projects/var-lifeos/13-settings.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Mobile — table view',
        url: 'assets/images/projects/var-lifeos/14-mobile-table.webp',
      ),
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Web App',
        url: 'https://var-lifeos.web.app/app/',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Website',
        url: 'https://var-lifeos.web.app/',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/var-lifeos',
      ),
    ],
    tags: const [
      'Flutter',
      'Dart',
      'Riverpod',
      'Sembast',
      'Local-first',
      'Mindmap',
    ],
  ),
  PortfolioEntry(
    slug: 'warrieck-timer',
    kind: PortfolioEntryKind.project,
    title: 'Warrieck Timer',
    titleEn: 'Warrieck Timer',
    subtitle: 'Workout Timer | AMRAP · For Time · Tabata · EMOM',
    subtitleEn: 'Workout Timer | AMRAP · For Time · Tabata · EMOM',
    summary:
        'Aplikasi Flutter web workout timer dengan format AMRAP, For Time, Tabata, dan EMOM — termasuk mode For Time tanpa batas waktu (count-up) — lengkap dengan rutinitas personal, riwayat sesi, dan pengaturan timer.',
    summaryEn:
        'A Flutter web workout timer app with AMRAP, For Time, Tabata, and EMOM formats — including a no-time-cap count-up mode for For Time — plus personal routines, session history, and timer settings.',
    bullets: const [
      'Interval Timer Studio untuk empat format — AMRAP, FOR TIME (termasuk count-up tanpa time cap), TABATA, dan EMOM — masing-masing dengan layar pengaturannya sendiri.',
      'Pengguna dapat menyimpan rutinitas workout personal dan preset timer, lalu menemukannya lagi lewat pencarian serta filter All, Favorites, dan Recent.',
      'Workout History mencatat sesi yang telah selesai, sementara Settings menyediakan tema, sound cues, haptic vibration, wake lock, reminders, serta export/restore dan status sync.',
    ],
    bulletsEn: const [
      'An Interval Timer Studio for four formats — AMRAP, FOR TIME (including count-up with no time cap), TABATA, and EMOM — each with its own setup screen.',
      'Users can save personal workout routines and timer presets, then find them again through search and the All, Favorites, and Recent filters.',
      'Workout History records completed sessions, while Settings covers theme, sound cues, haptic vibration, wake lock, reminders, plus export/restore and sync status.',
    ],
    detailParagraphs: const [
      'Warrieck Timer adalah aplikasi Flutter web untuk latihan interval: dashboard Training Hub menampilkan Daily Focus, ringkasan This Week, dan streak latihan, sedangkan Interval Timer Studio membuka pengaturan per format yang dapat langsung dijalankan sebagai sesi.',
      'Sesi cukup diatur sekali: pengguna menyimpan rutinitas dan preset timer untuk dipakai ulang, meninjau sesi yang selesai di Workout History, dan menyesuaikan tema, sound cues, getaran, wake lock, pengingat, serta backup di Settings. Data tersimpan lokal terlebih dahulu (local-first) dan dapat disinkronkan secara opsional lewat Firebase.',
    ],
    detailParagraphsEn: const [
      'Warrieck Timer is a Flutter web app for interval training: the Training Hub dashboard shows a Daily Focus quote, a This Week summary, and the training streak, while the Interval Timer Studio opens a per-format setup that can be run as a session right away.',
      'Sessions only need to be configured once: users save routines and timer presets for reuse, review completed sessions in Workout History, and adjust theme, sound cues, vibration, wake lock, reminders, and backup in Settings. Data is stored locally first (local-first) and can optionally sync through Firebase.',
    ],
    categories: const ['Fitness', 'Mobile/Web'],
    previewAssetPath: 'assets/images/projects/warrieck-timer.png',
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough Warrieck Timer — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/warrieck-timer/hero.mp4',
        description: 'assets/images/projects/warrieck-timer/01-dashboard.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Training Hub — Dashboard berisi rutinitas',
        url: 'assets/images/projects/warrieck-timer/01-dashboard.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Detail rutinitas Morning Burner',
        url: 'assets/images/projects/warrieck-timer/02-routine-detail.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Sesi siap — READY 10:00',
        url: 'assets/images/projects/warrieck-timer/03-session-ready.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Sesi berjalan — WORK PHASE',
        url: 'assets/images/projects/warrieck-timer/04-session-running.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Sesi dijeda — PAUSED',
        url: 'assets/images/projects/warrieck-timer/05-session-paused.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Dialog Workout Finished',
        url: 'assets/images/projects/warrieck-timer/06-session-finished.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Workout History',
        url: 'assets/images/projects/warrieck-timer/07-history.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Pengaturan AMRAP',
        url: 'assets/images/projects/warrieck-timer/08-amrap-setup.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Pengaturan TABATA',
        url: 'assets/images/projects/warrieck-timer/09-tabata-setup.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Pengaturan FOR TIME',
        url: 'assets/images/projects/warrieck-timer/10-fortime-setup.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Pengaturan EMOM',
        url: 'assets/images/projects/warrieck-timer/11-emom-setup.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Form Add Workout Routine',
        url: 'assets/images/projects/warrieck-timer/12-add-workout.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Form workout terisi latihan',
        url: 'assets/images/projects/warrieck-timer/13-workout-filled.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Settings timer',
        url: 'assets/images/projects/warrieck-timer/14-settings.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Form Add Exercise',
        url: 'assets/images/projects/warrieck-timer/15-add-exercise.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Interval Timer Studio',
        url: 'assets/images/projects/warrieck-timer/16-timer-studio.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Mobile — TABATA setup',
        url: 'assets/images/projects/warrieck-timer/17-mobile-tabata.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Mobile — sesi berjalan',
        url: 'assets/images/projects/warrieck-timer/18-mobile-running.webp',
      ),
    ],
    outcomes: const [
      'Empat format latihan waktu tersedia dalam satu alur, dari pengaturan hingga sesi berjalan.',
      'Rutinitas, riwayat sesi, dan streak mendukung latihan yang berulang dan personal.',
    ],
    learnings: const [
      'Merancang alur timer yang terbaca cepat saat latihan — angka besar, fase kerja/istirahat, dan progres ronde yang jelas.',
      'Menghubungkan rutinitas personal, riwayat sesi, dan pengaturan (tema, cues, wake lock, backup) dalam satu aplikasi local-first.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Web App',
        url: 'https://warrieck-timer.web.app/',
        description:
            'Aplikasi web Warrieck Timer (pratinjau interaktif 16:9 dari build terbaru).',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/warrieck',
      ),
    ],
    tags: const [
      'Flutter',
      'Fitness',
      'AMRAP',
      'For Time',
      'Tabata',
      'EMOM',
      'Workout',
      'Local-first',
    ],
  ),
  PortfolioEntry(
    slug: 'warrieck-studio',
    kind: PortfolioEntryKind.project,
    title: 'Warrieck Studio',
    titleEn: 'Warrieck Studio',
    subtitle: 'Photo & Video Editing | Upload · Refine · Share',
    subtitleEn: 'Photo & Video Editing | Upload · Refine · Share',
    summary:
        'Aplikasi web untuk mengunggah foto dan video, menyesuaikan hasil edit, lalu menerbitkannya melalui tautan publik.',
    summaryEn:
        'A web app for uploading photos and videos, adjusting edits, and publishing the results as public links.',
    bullets: const [
      'Mendukung penyesuaian rotasi, flip, crop, dan posisi media.',
      'Menyediakan kontrol warna untuk menyempurnakan hasil foto dan video.',
      'Menerbitkan hasil sebagai tautan publik agar mudah dibagikan.',
    ],
    bulletsEn: const [
      'Supports rotation, flipping, crop, and media positioning adjustments.',
      'Provides color controls to refine photo and video output.',
      'Publishes the result as a public link for easy sharing.',
    ],
    detailParagraphs: const [
      'Warrieck Studio menyatukan proses unggah, penyesuaian media, dan berbagi dalam satu alur web.',
      'Pengguna dapat mengatur orientasi, crop, posisi, dan warna sebelum menerbitkan tautan publik, sehingga hasilnya siap dibagikan tanpa perlu mengirim file mentah.',
    ],
    detailParagraphsEn: const [
      'Warrieck Studio brings media upload, editing adjustments, and sharing into one web workflow.',
      'Users can adjust orientation, crop, position, and color before publishing a public link, making the result easy to share without sending the raw file.',
    ],
    categories: const ['Creative Tools', 'Mobile/Web'],
    previewAssetPath: 'assets/images/projects/warrieck-studio.png',
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Walkthrough Warrieck Studio — Video',
        url:
            'https://varianwarrick.web.app/videos/projects/warrieck-studio/hero.mp4',
        description:
            'assets/images/projects/warrieck-studio/02-editor-photo.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Landing & dropzone upload',
        url: 'assets/images/projects/warrieck-studio/01-landing.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Editor foto — rotate & slider warna',
        url: 'assets/images/projects/warrieck-studio/02-editor-photo.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Dialog konfirmasi publish',
        url: 'assets/images/projects/warrieck-studio/03-publish-dialog.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Error publish — quota Storage',
        url: 'assets/images/projects/warrieck-studio/04-publish-error.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Editor video — Trim & Speed',
        url: 'assets/images/projects/warrieck-studio/05-editor-video.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Gallery / Riwayat publik',
        url: 'assets/images/projects/warrieck-studio/06-gallery.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Privacy',
        url: 'assets/images/projects/warrieck-studio/07-privacy.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Terms',
        url: 'assets/images/projects/warrieck-studio/08-terms.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Halaman Contact & Report',
        url: 'assets/images/projects/warrieck-studio/09-contact.webp',
      ),
    ],
    outcomes: const [
      'Alur edit dan berbagi media tersedia dalam satu aplikasi web.',
      'Tautan publik memudahkan hasil akhir dibagikan kepada orang lain.',
    ],
    learnings: const [
      'Merancang alur media dari unggah hingga publikasi.',
      'Menyediakan kontrol edit yang relevan tanpa membebani proses berbagi.',
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Open App',
        url: 'https://warrieck-c7d03.web.app/',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Project Notes in GitHub README',
        url: 'https://github.com/VarianRasa/VarianRasa#selected-work',
      ),
    ],
    tags: const [
      'Creative Tools',
      'Photo Editing',
      'Video Editing',
      'Crop',
      'Color Controls',
      'Public Sharing',
    ],
  ),
  PortfolioEntry(
    slug: 'focusbro',
    kind: PortfolioEntryKind.project,
    title: 'FocusBro',
    titleEn: 'FocusBro',
    subtitle: 'Productivity and Focus Application',
    subtitleEn: 'Productivity and Focus Application',
    summary:
        'Aplikasi produktivitas dan fokus berbasis Flutter dengan timer Pomodoro, Smart Agenda, Smart Notes, PDF Reader, dan statistik sesi harian.',
    summaryEn:
        'Flutter productivity and focus application featuring a Pomodoro timer, Smart Agenda, Smart Notes, PDF Reader, and daily session statistics.',
    bullets: const [
      'Menyediakan timer fokus Pomodoro dengan pemantauan progres melingkar dan Quick Stats.',
      'Dilengkapi Smart Agenda, Smart Notes, PDF Reader, dan kustomisasi tema di Settings.',
      'Tersedia pratinjau web workspace interaktif (16:9) serta rekaman video demo versi Android.',
    ],
    bulletsEn: const [
      'Provides a Pomodoro focus timer with circular progress tracking and Quick Stats.',
      'Includes Smart Agenda, Smart Notes, PDF Reader, and theme customization in Settings.',
      'Includes an interactive web workspace preview (16:9) plus an Android demo video walkthrough.',
    ],
    detailParagraphs: const [
      'FocusBro dikembangkan sebagai aplikasi mobile Android berbasis Flutter untuk membantu menjaga ritme kerja terfokus melalui sesi timer terstruktur, manajemen tugas harian, catatan cepat, dan pembaca PDF.',
      'Pratinjau langsung di atas menampilkan aplikasi web workspace FocusBro dalam rasio 16:9 (1920x1080), sementara pratinjau di bawahnya memutar rekaman walkthrough aplikasi Android FocusBro yang sebenarnya.',
    ],
    detailParagraphsEn: const [
      'FocusBro is built with Flutter for Android to support focused work sessions with structured timers, daily task management, quick notes, and an integrated PDF reader.',
      'The live preview above runs the FocusBro web workspace at a 16:9 (1920x1080) viewport, while the preview below plays a screen-recorded walkthrough of the native Android app.',
    ],
    categories: const ['Productivity', 'Flutter'],
    previewItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Demo aplikasi Android FocusBro — Video',
        url: 'https://varianwarrick.web.app/videos/projects/focusbro/hero.mp4',
        description: 'assets/images/projects/focusbro/03-focus-running.webp',
        contentType: 'video/mp4',
        fileName: 'hero.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Onboarding FocusBro',
        url: 'assets/images/projects/focusbro/01-onboarding.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Focus timer idle 25:00',
        url: 'assets/images/projects/focusbro/02-focus-idle.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Focus timer berjalan',
        url: 'assets/images/projects/focusbro/03-focus-running.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Quick Stats dialog',
        url: 'assets/images/projects/focusbro/04-quick-stats.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Smart Agenda dengan task',
        url: 'assets/images/projects/focusbro/05-agenda.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Smart Notes — daftar catatan',
        url: 'assets/images/projects/focusbro/06-notes.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Note editor dengan toolbar',
        url: 'assets/images/projects/focusbro/07-note-editor.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'PDF Reader membaca sample.pdf',
        url: 'assets/images/projects/focusbro/08-pdf-reader.webp',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.image,
        title: 'Settings FocusBro',
        url: 'assets/images/projects/focusbro/09-settings.webp',
      ),
    ],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'Live Web App',
        url: 'https://focusbro-workspace.web.app/',
        description:
            'Aplikasi web workspace FocusBro (pratinjau interaktif 16:9 1920x1080).',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.video,
        title: 'Android Demo Video',
        url: 'https://varianwarrick.web.app/videos/focusbro-demo.mp4',
        description:
            'Rekaman demo aplikasi Android FocusBro (Focus Timer, Quick Stats, Smart Agenda, Smart Notes, PDF Reader, Settings).',
        contentType: 'video/mp4',
        fileName: 'focusbro-demo.mp4',
      ),
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/FocusBro',
      ),
    ],
    tags: const ['Flutter', 'Productivity', 'Focus', 'Multilingual'],
  ),
  PortfolioEntry(
    slug: 'varian-careers-website',
    kind: PortfolioEntryKind.project,
    title: 'Varian Careers Website',
    titleEn: 'Varian Careers Website',
    subtitle: 'Careers Website',
    subtitleEn: 'Careers Website',
    summary:
        'Repositori publik berisi situs karier untuk Varian. README belum memberikan rincian fitur atau kontribusi yang dapat dideskripsikan lebih jauh.',
    summaryEn:
        'Public repository for a careers website for Varian. Its README does not provide further verifiable feature or contribution details.',
    detailParagraphs: const [
      'Repositori publik saat ini hanya menjelaskan proyek sebagai careers website untuk Varian. Deskripsi dibatasi pada informasi tersebut agar tidak menambahkan klaim yang belum didukung sumber.',
    ],
    detailParagraphsEn: const [
      'The public repository currently describes the project only as a careers website for Varian. This entry stays within that evidence and does not add unsupported claims.',
    ],
    categories: const ['Web'],
    mediaItems: const [
      PortfolioMediaItem(
        kind: PortfolioMediaKind.link,
        title: 'GitHub Repository',
        url: 'https://github.com/VarianRasa/varian_careers_website',
      ),
    ],
    tags: const ['Careers', 'Website'],
  ),
];

final portfolioEntryBySlug = {
  for (final entry in portfolioEntries) entry.slug: entry,
};
