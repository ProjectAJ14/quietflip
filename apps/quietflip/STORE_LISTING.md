# QuietFlip store listings

The text each store shows, kept here so it can be reviewed and improved in one
place. When a listing changes, edit it here in the same change and add a row
to **History**; git keeps the earlier wording. Screenshots and the Play
feature graphic are rendered by `store_screenshots/` and are not tracked here.

App id everywhere: `live.iajaykumar.quietflip`.
Privacy policy: `https://quietflip.web.app/privacy`.
Icon (512 px): `web/icons/Icon-512.png`.

## Google Play (default listing, en-US)

Status: saved as draft in Play Console, 2026-12-05.

**App name** (30 max)

```text
QuietFlip
```

**Short description** (80 max)

```text
Ad-free flip clock, timer and stopwatch. Calm, full screen, no distractions.
```

**Full description** (4000 max)

```text
QuietFlip is a beautiful flip clock with nothing in the way: no ads, no clutter.

• Flip clock with smooth, realistic card flips, in 12- or 24-hour time, with or without seconds
• Countdown timer, stopwatch and Pomodoro focus/break rounds
• Skins: Classic, Bold, Type, Mono, Paper, or design your own
• Full screen, keeps the screen awake, and gently shifts pixels to lower burn-in risk
• Soft tick sound and a timer alarm, with notifications when the app is in the background
• Portrait or landscape, on phones, tablets and desktop
• 14 languages

No ads. No tracking for ads. Just the time.
```

## App Store (iOS and iPadOS)

Status: submitted for review (iOS 0.1.1 build 6, 2026-12-05).

App Information (shared by iOS and macOS):

| Field | Value |
|---|---|
| Name | QuietFlip |
| Subtitle (30 max) | Flip clock, timer & stopwatch |
| Primary category | Utilities |
| Secondary category | Productivity |
| Content rights | No third-party content |
| Age rating | Every question "None" / "No" (expected 4+) |

Version page:

| Field | Value |
|---|---|
| Version | Matches the build's version (Release sets it from melos) |
| Support URL | https://quietflip.web.app/privacy (its Contact section) |
| Marketing URL | https://quietflip.web.app |
| Copyright | 2026 Ajay Kumar |
| Sign-in required | No |
| Release | Manually release after approval |

**Promotional text** (170 max)

```text
A calm, ad-free flip clock for your desk or nightstand, with a countdown timer, stopwatch and Pomodoro rounds.
```

**Keywords** (100 max, comma-separated)

```text
flip clock,desk clock,timer,stopwatch,pomodoro,nightstand,bedside,focus,countdown,minimal
```

**Description** (4000 max): same text as the Google Play full description.

**App Review notes** (iOS; the macOS notes say "click" instead of "tap", note
the device as "a physical device running the latest OS", and add that the Mac
app has the same features). Written 2026-12-05 to answer Apple's Guideline 2.1
"Information Needed" request; the screen recording goes in App Review
Information > Attachment.

```text
1. Screen recording: attached in the Attachment field below (recorded on a physical iPhone running the latest iOS, starting at app launch; shows the clock, timer, stopwatch, Pomodoro, skins, Settings, optional sign-in and account deletion).

2. Purpose and audience: QuietFlip is an ad-free flip clock, countdown timer, stopwatch and Pomodoro timer for anyone who wants a calm desk or bedside clock. It replaces cluttered, ad-filled clock apps with a distraction-free full-screen clock.

3. How to use it: no login is needed. The clock shows at launch; tap the clock to show the controls for timer, stopwatch, Pomodoro and skins. Settings > Account offers an optional sign-in (email, Google or Sign in with Apple) that only syncs settings between devices. To delete an account: Settings > Account > Delete account. No sample files or credentials are required.

4. External services: Google Firebase only: Authentication (email, Google, Sign in with Apple) for the optional account, Cloud Firestore for settings sync, Analytics, Crashlytics and Cloud Messaging. No AI services, payment processors or data providers.

5. Regions: the app works the same in every region where it is offered. It is not offered in China mainland.

6. Regulated industry or protected material: not applicable. The app contains no third-party protected material.
```

**App Privacy** (from `web/privacy.html`; no tracking):

| Data type | Linked to user | Purpose |
|---|---|---|
| Email address | Yes | App functionality (optional account) |
| User ID | Yes | App functionality (optional account) |
| Other user content (synced settings) | Yes | App functionality |
| Device ID (installation ID, push token) | No | Analytics, app functionality |
| Product interaction | No | Analytics |
| Coarse location (derived from IP by Firebase) | No | Analytics |
| Crash data, performance data | No | App functionality |

Availability: free, every country except China mainland (needs a Security
Assessment and AIGC filing first).

## Mac App Store

Status: submitted for review (macOS 0.1.1 build 6, 2026-12-05).

Same App Information, App Privacy, text and translations as the App Store
above; the version page is separate and holds the same values.

## App Store translations

Entered in App Store Connect for iOS and macOS on 2026-12-05 (subtitle in App
Information; promotional text, keywords and description on the version page;
support URL https://quietflip.web.app/privacy and privacy policy URL the same
in every language). Feature names follow the app's own strings in
`packages/localization`.

### Arabic (`ar`)

- Subtitle: ساعة قلّابة ومؤقت وساعة إيقاف
- Promotional text: ساعة قلّابة هادئة بلا إعلانات لمكتبك أو بجانب سريرك، مع مؤقت عدّ تنازلي وساعة إيقاف وجولات بومودورو.
- Keywords: ساعة قلابة,ساعة مكتب,مؤقت,ساعة إيقاف,بومودورو,ساعة سرير,تركيز,عد تنازلي,بسيط

```text
QuietFlip ساعة قلّابة جميلة بلا أي إزعاج: لا إعلانات ولا فوضى.

• ساعة قلّابة ببطاقات تنقلب بسلاسة وواقعية، بنظام 12 أو 24 ساعة، مع الثواني أو بدونها
• مؤقت عدّ تنازلي وساعة إيقاف وجولات بومودورو للتركيز والراحة
• أشكال: كلاسيكي، عريض، خط، أحادي، ورق، أو صمّم شكلك الخاص
• ملء الشاشة، وإبقاء الشاشة قيد التشغيل، وتحريك البكسلات بلطف لتقليل خطر احتراق الشاشة
• صوت تكتكة هادئ ومنبّه للمؤقت، مع إشعارات عندما يعمل التطبيق في الخلفية
• وضع عمودي أو أفقي، على الهواتف والأجهزة اللوحية وأجهزة الكمبيوتر
• 14 لغة

بلا إعلانات. بلا تتبّع للإعلانات. الوقت فقط.
```

### Chinese (Simplified) (`zh`)

- Subtitle: 翻页时钟、倒计时器和秒表
- Promotional text: 一款安静、无广告的翻页时钟，适合放在书桌或床头，还有倒计时器、秒表和番茄钟。
- Keywords: 翻页时钟,桌面时钟,计时器,倒计时,秒表,番茄钟,床头钟,专注,极简,时钟

```text
QuietFlip 是一款精美的翻页时钟，没有任何干扰：无广告，无杂乱。

• 翻页时钟，卡片翻动流畅逼真，支持 12 或 24 小时制，可显示或隐藏秒数
• 倒计时器、秒表和番茄钟专注/休息循环
• 皮肤：经典、粗体、字体、单色、纸张，或自己设计
• 全屏显示，保持屏幕常亮，并轻微移动像素以降低烧屏风险
• 轻柔的滴答声和计时提醒，应用在后台时也会发送通知
• 支持竖屏或横屏，适用于手机、平板和电脑
• 14 种语言

无广告。不为广告追踪。只有时间。
```

### French (`fr`)

- Subtitle: Horloge, minuteur, chronomètre
- Promotional text: Une horloge à palettes calme et sans publicité pour votre bureau ou votre table de nuit, avec minuteur, chronomètre et cycles Pomodoro.
- Keywords: horloge,palettes,réveil,minuteur,chronomètre,pomodoro,chevet,bureau,concentration,minimaliste

```text
QuietFlip est une belle horloge à palettes, sans rien qui gêne : pas de publicité, pas de fouillis.

• Horloge à palettes aux bascules fluides et réalistes, au format 12 ou 24 heures, avec ou sans les secondes
• Minuteur, chronomètre et cycles Pomodoro concentration/pause
• Habillages : Classiques, Audacieux, Typo, Mono, Papier, ou créez le vôtre
• Plein écran, écran toujours allumé, et léger déplacement des pixels pour réduire le risque de marquage
• Tic-tac discret et alarme de minuteur, avec notifications quand l'app est en arrière-plan
• Portrait ou paysage, sur téléphone, tablette et ordinateur
• 14 langues

Pas de publicité. Pas de suivi publicitaire. Juste l'heure.
```

### German (`de`)

- Subtitle: Klappuhr, Timer und Stoppuhr
- Promotional text: Eine ruhige, werbefreie Klappuhr für Schreibtisch oder Nachttisch, mit Countdown-Timer, Stoppuhr und Pomodoro-Runden.
- Keywords: klappuhr,tischuhr,uhr,timer,stoppuhr,pomodoro,nachttisch,wecker,fokus,countdown,minimal

```text
QuietFlip ist eine schöne Klappuhr ohne Ablenkung: keine Werbung, kein Durcheinander.

• Klappuhr mit weichen, realistischen Kartenwechseln, im 12- oder 24-Stunden-Format, mit oder ohne Sekunden
• Countdown-Timer, Stoppuhr und Pomodoro-Runden für Fokus und Pause
• Skins: Klassisch, Kräftig, Schrift, Mono, Papier oder ein eigener
• Vollbild, Bildschirm bleibt an, und Pixel verschieben sich sanft, um Einbrennen vorzubeugen
• Leises Ticken und Timer-Alarm, mit Benachrichtigungen, wenn die App im Hintergrund läuft
• Hoch- oder Querformat, auf Smartphone, Tablet und Computer
• 14 Sprachen

Keine Werbung. Kein Tracking für Werbung. Nur die Zeit.
```

### Hindi (`hi`)

- Subtitle: फ्लिप घड़ी, टाइमर और स्टॉपवॉच
- Promotional text: आपकी डेस्क या बेडसाइड के लिए एक शांत, विज्ञापन-मुक्त फ्लिप घड़ी, काउंटडाउन टाइमर, स्टॉपवॉच और पोमोडोरो के साथ।
- Keywords: फ्लिप घड़ी,डेस्क घड़ी,टाइमर,स्टॉपवॉच,पोमोडोरो,बेडसाइड,फोकस,काउंटडाउन,घड़ी

```text
QuietFlip एक सुंदर फ्लिप घड़ी है जिसमें कोई रुकावट नहीं: न विज्ञापन, न अव्यवस्था।

• फ्लिप घड़ी जिसके कार्ड सहज और असली तरह पलटते हैं, 12 या 24 घंटे के फ़ॉर्मेट में, सेकंड के साथ या बिना
• काउंटडाउन टाइमर, स्टॉपवॉच और पोमोडोरो फोकस/ब्रेक राउंड
• स्किन: क्लासिक, बोल्ड, टाइप, मोनो, कागज़, या अपनी खुद की बनाएं
• फ़ुल स्क्रीन, स्क्रीन चालू रहती है, और बर्न-इन का जोखिम कम करने के लिए पिक्सेल धीरे-धीरे खिसकते हैं
• हल्की टिक-टिक आवाज़ और टाइमर अलार्म, ऐप बैकग्राउंड में होने पर सूचनाओं के साथ
• पोर्ट्रेट या लैंडस्केप, फ़ोन, टैबलेट और डेस्कटॉप पर
• 14 भाषाएँ

कोई विज्ञापन नहीं। विज्ञापनों के लिए कोई ट्रैकिंग नहीं। बस समय।
```

### Indonesian (`id`)

- Subtitle: Jam flip, timer, dan stopwatch
- Promotional text: Jam flip yang tenang dan tanpa iklan untuk meja atau samping tempat tidur Anda, dengan timer hitung mundur, stopwatch, dan sesi Pomodoro.
- Keywords: jam flip,jam meja,timer,stopwatch,pomodoro,hitung mundur,jam tidur,fokus,minimalis,jam

```text
QuietFlip adalah jam flip yang indah tanpa gangguan: tanpa iklan, tanpa kekacauan.

• Jam flip dengan kartu yang berbalik halus dan realistis, format 12 atau 24 jam, dengan atau tanpa detik
• Timer hitung mundur, stopwatch, dan sesi Pomodoro fokus/istirahat
• Skin: Klasik, Tebal, Huruf, Mono, Kertas, atau buat sendiri
• Layar penuh, layar tetap menyala, dan piksel bergeser perlahan untuk mengurangi risiko burn-in
• Suara detak lembut dan alarm timer, dengan notifikasi saat aplikasi berjalan di latar belakang
• Potret atau lanskap, di ponsel, tablet, dan desktop
• 14 bahasa

Tanpa iklan. Tanpa pelacakan untuk iklan. Hanya waktu.
```

### Italian (`it`)

- Subtitle: Orologio, timer e cronometro
- Promotional text: Un orologio a palette tranquillo e senza pubblicità per la scrivania o il comodino, con timer, cronometro e cicli Pomodoro.
- Keywords: orologio,palette,sveglia,timer,cronometro,pomodoro,comodino,scrivania,concentrazione,minimal

```text
QuietFlip è un bellissimo orologio a palette senza distrazioni: niente pubblicità, niente confusione.

• Orologio a palette con giri fluidi e realistici, in formato 12 o 24 ore, con o senza secondi
• Timer, cronometro e cicli Pomodoro di concentrazione e pausa
• Skin: Classiche, Decise, Caratteri, Mono, Carta, oppure creane una tua
• Schermo intero, schermo sempre acceso e pixel che si spostano leggermente per ridurre il rischio di burn-in
• Ticchettio delicato e sveglia del timer, con notifiche quando l'app è in background
• Verticale od orizzontale, su telefono, tablet e computer
• 14 lingue

Niente pubblicità. Nessun tracciamento pubblicitario. Solo l'ora.
```

### Japanese (`ja`)

- Subtitle: フリップ時計・タイマー・ストップウォッチ
- Promotional text: デスクやベッドサイドに置きたい、静かで広告なしのフリップ時計。カウントダウンタイマー、ストップウォッチ、ポモドーロも搭載。
- Keywords: フリップ時計,置き時計,時計,タイマー,ストップウォッチ,ポモドーロ,集中,カウントダウン,シンプル

```text
QuietFlip は、邪魔なものが何もない美しいフリップ時計です。広告も、ごちゃごちゃもありません。

• なめらかでリアルにめくれるフリップ時計。12時間・24時間表示、秒の表示も選べます
• カウントダウンタイマー、ストップウォッチ、集中と休憩のポモドーロ
• スキン：クラシック、ボールド、書体、モノ、ペーパー、または自分でデザイン
• 全画面表示、画面を常にオン、焼き付きのリスクを減らすため画素を少しずつ移動
• やさしいチクタク音とタイマーのアラーム。アプリがバックグラウンドでも通知します
• 縦向き・横向き、スマートフォン、タブレット、パソコンに対応
• 14 言語

広告なし。広告のためのトラッキングなし。時間だけ。
```

### Korean (`ko`)

- Subtitle: 플립 시계, 타이머, 스톱워치
- Promotional text: 책상이나 침대 옆에 두기 좋은 조용하고 광고 없는 플립 시계. 카운트다운 타이머, 스톱워치, 뽀모도로까지.
- Keywords: 플립시계,탁상시계,시계,타이머,스톱워치,뽀모도로,집중,카운트다운,미니멀,침대

```text
QuietFlip은 방해 요소가 전혀 없는 아름다운 플립 시계입니다. 광고도, 복잡함도 없습니다.

• 부드럽고 사실적으로 넘어가는 플립 시계, 12시간 또는 24시간 형식, 초 표시 선택 가능
• 카운트다운 타이머, 스톱워치, 집중/휴식 뽀모도로
• 스킨: 클래식, 굵게, 서체, 모노, 종이, 또는 직접 디자인
• 전체 화면, 화면 켜짐 유지, 번인 위험을 줄이기 위해 픽셀을 조금씩 이동
• 잔잔한 째깍 소리와 타이머 알람, 앱이 백그라운드에 있을 때도 알림
• 세로 또는 가로, 휴대폰, 태블릿, 데스크톱 지원
• 14개 언어

광고 없음. 광고를 위한 추적 없음. 오직 시간만.
```

### Portuguese (Brazil) (`pt`)

- Subtitle: Relógio flip, timer e mais
- Promotional text: Um relógio flip tranquilo e sem anúncios para a sua mesa ou cabeceira, com timer, cronômetro e ciclos Pomodoro.
- Keywords: relógio flip,relógio de mesa,timer,cronômetro,pomodoro,cabeceira,foco,contagem regressiva

```text
QuietFlip é um lindo relógio flip sem nada atrapalhando: sem anúncios, sem bagunça.

• Relógio flip com viradas suaves e realistas, no formato 12 ou 24 horas, com ou sem segundos
• Timer de contagem regressiva, cronômetro e ciclos Pomodoro de foco e pausa
• Temas visuais: Clássicos, Marcantes, Tipografia, Mono, Papel, ou crie o seu
• Tela cheia, tela sempre ligada e pixels que se deslocam suavemente para reduzir o risco de burn-in
• Tique-taque suave e alarme do timer, com notificações quando o app está em segundo plano
• Retrato ou paisagem, em celulares, tablets e computadores
• 14 idiomas

Sem anúncios. Sem rastreamento para anúncios. Só a hora.
```

### Russian (`ru`)

- Subtitle: Часы, таймер и секундомер
- Promotional text: Спокойные перекидные часы без рекламы для рабочего стола или тумбочки, с таймером, секундомером и циклами Pomodoro.
- Keywords: перекидные часы,настольные часы,таймер,секундомер,pomodoro,помодоро,фокус,обратный отсчет

```text
QuietFlip — красивые перекидные часы, которым ничто не мешает: ни рекламы, ни лишнего.

• Перекидные часы с плавными и реалистичными перелистываниями, в 12- или 24-часовом формате, с секундами или без
• Таймер обратного отсчета, секундомер и циклы Pomodoro для работы и отдыха
• Скины: Классика, Жирные, Шрифт, Моно, Бумага или создайте свой
• Полноэкранный режим, экран не гаснет, а пиксели слегка смещаются, чтобы снизить риск выгорания
• Тихое тиканье и сигнал таймера, с уведомлениями, когда приложение в фоне
• Книжная или альбомная ориентация, на телефонах, планшетах и компьютерах
• 14 языков

Без рекламы. Без отслеживания для рекламы. Только время.
```

### Spanish (Spain) (`es`)

- Subtitle: Reloj, temporizador y más
- Promotional text: Un reloj de paletas tranquilo y sin anuncios para tu escritorio o mesilla, con temporizador, cronómetro y ciclos Pomodoro.
- Keywords: reloj de paletas,reloj de mesa,temporizador,cronómetro,pomodoro,mesilla,concentración,minimalista

```text
QuietFlip es un precioso reloj de paletas sin nada que estorbe: sin anuncios, sin desorden.

• Reloj de paletas con giros suaves y realistas, en formato de 12 o 24 horas, con o sin segundos
• Temporizador, cronómetro y ciclos Pomodoro de concentración y descanso
• Estilos: Clásicos, Llamativos, Tipografía, Mono, Papel, o crea el tuyo
• Pantalla completa, pantalla siempre encendida y píxeles que se desplazan suavemente para reducir el riesgo de quemado
• Tictac suave y alarma del temporizador, con notificaciones cuando la app está en segundo plano
• Vertical u horizontal, en móviles, tabletas y ordenadores
• 14 idiomas

Sin anuncios. Sin seguimiento publicitario. Solo la hora.
```

### Turkish (`tr`)

- Subtitle: Çevirmeli saat ve kronometre
- Promotional text: Masanız veya komodininiz için sakin, reklamsız bir çevirmeli saat; geri sayım, kronometre ve Pomodoro turlarıyla.
- Keywords: çevirmeli saat,masa saati,saat,zamanlayıcı,kronometre,pomodoro,geri sayım,odak,minimal,komodin

```text
QuietFlip, hiçbir şeyin araya girmediği güzel bir çevirmeli saattir: reklam yok, karmaşa yok.

• Akıcı ve gerçekçi kart çevirmeli saat, 12 veya 24 saat biçiminde, saniyeli ya da saniyesiz
• Geri sayım, kronometre ve odak/mola Pomodoro turları
• Görünümler: Klasik, Kalın, Yazı, Mono, Kâğıt ya da kendinizinkini tasarlayın
• Tam ekran, ekran açık kalır ve ekran yanması riskini azaltmak için pikseller hafifçe kayar
• Yumuşak tik tak sesi ve zamanlayıcı alarmı, uygulama arka plandayken bildirimlerle
• Dikey veya yatay, telefon, tablet ve bilgisayarda
• 14 dil

Reklam yok. Reklam için takip yok. Sadece zaman.
```

## Google Play translations

Entered in Play Console on 2026-12-05 for the 13 languages below (saved as
draft). App name is `QuietFlip` everywhere; the full description is the same
text as that language's App Store description above.

| Language (Play code) | Short description (80 max) |
|---|---|
| Arabic (`ar`) | ساعة قلّابة ومؤقت وساعة إيقاف بلا إعلانات. هادئة، ملء الشاشة، بلا تشتيت. |
| Chinese (Simplified) (`zh-CN`) | 无广告的翻页时钟、计时器和秒表。安静、全屏、无干扰。 |
| French (`fr-FR`) | Horloge à palettes, minuteur et chronomètre sans pub. Calme, plein écran. |
| German (`de-DE`) | Werbefreie Klappuhr, Timer und Stoppuhr. Ruhig, Vollbild, ohne Ablenkung. |
| Hindi (`hi-IN`) | विज्ञापन-मुक्त फ्लिप घड़ी, टाइमर और स्टॉपवॉच। शांत, फ़ुल स्क्रीन, बिना रुकावट। |
| Indonesian (`id`) | Jam flip, timer, dan stopwatch tanpa iklan. Tenang, layar penuh, tanpa gangguan. |
| Italian (`it-IT`) | Orologio a palette, timer e cronometro, senza pubblicità. A schermo intero. |
| Japanese (`ja-JP`) | 広告なしのフリップ時計、タイマー、ストップウォッチ。静かで全画面、邪魔なし。 |
| Korean (`ko-KR`) | 광고 없는 플립 시계, 타이머, 스톱워치. 조용하고 전체 화면, 방해 없음. |
| Portuguese (Brazil) (`pt-BR`) | Relógio flip, timer e cronômetro sem anúncios. Calmo, em tela cheia. |
| Russian (`ru-RU`) | Перекидные часы, таймер и секундомер без рекламы. Спокойно, на весь экран. |
| Spanish (Spain) (`es-ES`) | Reloj de paletas, temporizador y cronómetro sin anuncios. A pantalla completa. |
| Turkish (`tr-TR`) | Reklamsız çevirmeli saat, zamanlayıcı ve kronometre. Sakin ve tam ekran. |

## Microsoft Store

Not filled yet.

## Web

`web/index.html` meta description:

```text
An ad-free flip clock, countdown timer, and stopwatch.
```

## History

| Date | Store | Change |
|---|---|---|
| 2026-12-05 | Google Play | First name, short and full description (draft) |
| 2026-12-05 | App Store (iOS) | First listing in English plus 13 translations; submitted with 0.1.1 |
| 2026-12-05 | Mac App Store | Same listing and translations; submitted with 0.1.1 |
| 2026-12-05 | Google Play | 13 translated listings added (draft) |
| 2026-12-05 | App Store (iOS, macOS) | App Review notes rewritten for Apple's Guideline 2.1 information request (iOS 0.1.1 returned) |
