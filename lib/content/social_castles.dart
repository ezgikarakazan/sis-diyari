import '../domain/question.dart';
import 'concepts.dart';
import 'pickers.dart';

/// Social studies castles of Kervanyolu, one for each school year; year eight
/// is about the history of the Republic. Every question is a draft waiting for
/// teacher approval.
final socialCastles = [
  Castle(
    id: 'social5-caravan-road',
    grade: 5,
    map: 'caravan',
    name: 'Kervan Hanı',
    region: 'Kervanyolu',
    unit: 'Haklar, Doğa ve Uygarlıklar',
    before:
        'Kervanlar yolunu şaşırdı Komutanım. Handa kimse kimin sırası '
        'olduğunu bilmiyor!',
    after: 'Hanın kapıları açıldı Komutanım! Çanlar yeniden çalıyor.',
    templates: [
      ...conceptTopic(
        'h5-rights',
        'Haklarımız ve sorumluluklarımız',
        hint: 'Bu bir hak mı, bir görev mi, yoksa yardım eden bir kurum mu?',
        concepts: const [
          (
            'eğitim hakkı',
            'Herkesin okula gidip öğrenebilmesini sağlayan haktır.',
            'Köydeki çocuklar için ücretsiz servis konuldu, hepsi okula '
                'gidiyor.',
          ),
          (
            'sağlık hakkı',
            'Hastalanınca bakım ve tedavi görebilme hakkıdır.',
            'Bebeklere aşıları sağlık ocağında yapılıyor.',
          ),
          (
            'oyun ve dinlenme hakkı',
            'Çocukların eğlenip boş zaman geçirebilmesi hakkıdır.',
            'Mahalleye çocuklar için bir park yapıldı.',
          ),
          (
            'özel hayatın gizliliği',
            'Kişisel eşya ve bilgilerimize izinsiz bakılamamasıdır.',
            'Kardeşim günlüğümü okumadan önce benden izin istiyor.',
          ),
          (
            'sorumluluk',
            'Üzerimize düşen işi zamanında yapma yükümlülüğüdür.',
            'Bu hafta sınıftaki çiçekleri sulamak benim görevim.',
          ),
          (
            'sivil toplum kuruluşu',
            'Gönüllülerin ortak bir amaçla kurduğu örgüttür.',
            'Gönüllüler bir araya gelip her yıl binlerce fidan dikiyor.',
          ),
          (
            'belediye',
            'Kentin temizlik, ulaşım ve park gibi işlerini yapan kurumdur.',
            'Sokağımızın çöpünü toplayan ve otobüsleri işleten kurumdur.',
          ),
        ],
        reasoningHint: 'Hakkını ararken başkasının hakkını da düşün.',
        reasoning: const [
          (
            'Bozuk çıkan ürünü geri vermek için neyi saklamalıyız?',
            'Fişi ya da faturayı',
            'Ürünün reklamını|Dükkânın adresini|Paranın üstünü',
            'Fiş ve fatura alışverişi yaptığımızı kanıtlar.',
          ),
          (
            'Gece geç saatte yüksek sesle müzik açmak neyi çiğner?',
            'Komşuların dinlenme hakkını',
            'Kendi eğitim hakkımızı|Belediyenin görevini|Müzik özgürlüğünü',
            'Haklarımız başkalarının hakkının başladığı yerde sınırlanır.',
          ),
          (
            'Sınıf başkanını seçmenin en adil yolu hangisidir?',
            'Gizli oyla seçmek',
            'En uzun olanı seçmek|Kura çekmeden atamak|En eskiyi seçmek',
            'Gizli oyda herkes düşüncesini baskı görmeden söyler.',
          ),
          (
            'Çocuk hakları hangi sözleşmeyle güvence altındadır?',
            'Çocuk Haklarına Dair Sözleşme',
            'Kira sözleşmesi|İş sözleşmesi|Ticaret sözleşmesi',
            'Bu sözleşme 1989’da Birleşmiş Milletler’de kabul edildi.',
          ),
          (
            'Hem hak hem sorumluluk olan hangisidir?',
            'Derse katılmak',
            'Yalnızca oyun oynamak|Yalnızca uyumak|Yalnızca izlemek',
            'Eğitim hakkımızdır, derse katılmak ise bize düşen görevdir.',
          ),
          (
            'Bir ailede ev işleri nasıl paylaşılmalıdır?',
            'Herkes gücüne göre yapmalı',
            'Yalnızca anne yapmalı|Yalnızca çocuklar yapmalı|Kimse yapmamalı',
            'Görev paylaşımı dayanışmayı güçlendirir.',
          ),
          (
            'Yangın görünce aranacak numara hangisidir?',
            '112',
            '100|182|1000',
            'Türkiye’de acil çağrıların hepsi 112’de toplanmıştır.',
          ),
        ],
      ),
      ...conceptTopic(
        'h5-nature',
        'İklim, doğa ve afetler',
        hint: 'Yağış ne zaman düşüyor, yer nasıl hareket ediyor?',
        concepts: const [
          (
            'Akdeniz iklimi',
            'Yazları sıcak ve kurak, kışları ılık ve yağışlıdır.',
            'Kıyıda zeytin ve turunçgil yetişiyor, kışın yağmur yağıyor.',
          ),
          (
            'Karadeniz iklimi',
            'Her mevsim yağışlı, yazı kışı ılıman geçer.',
            'Yamaçlarda çay ve fındık bahçeleri, çevrede gür ormanlar var.',
          ),
          (
            'karasal iklim',
            'Yazları sıcak ve kurak, kışları soğuk ve karlıdır.',
            'İç bölgelerde uçsuz bucaksız buğday tarlaları ve bozkır var.',
          ),
          (
            'deprem',
            'Yer kabuğunun kırılmasıyla oluşan sarsıntıdır.',
            'Avizeler sallanınca masanın yanında çök, kapan, tutun yaptık.',
          ),
          (
            'sel',
            'Aşırı yağışla suların taşıp her yeri basmasıdır.',
            'Dere yatağına yapılan evleri bir gecede su bastı.',
          ),
          (
            'heyelan',
            'Toprağın eğimli yamaçtan aşağı kaymasıdır.',
            'Çok yağmurdan sonra yamaç kaydı ve yolu kapattı.',
          ),
          (
            'erozyon',
            'Verimli toprağın su ve rüzgârla taşınmasıdır.',
            'Ağaçları kesilen tepenin üst toprağı her yıl biraz daha '
                'inceliyor.',
          ),
        ],
        reasoningHint: 'İnsan doğayı, doğa da insanın yaşamını etkiler.',
        reasoning: const [
          (
            'Erozyonu önlemenin en etkili yolu hangisidir?',
            'Ağaç dikmek',
            'Otları yakmak|Yamacı kazmak|Yolu genişletmek',
            'Kökler toprağı tutar, yapraklar yağmurun hızını keser.',
          ),
          (
            'Karadeniz kıyısında köy evleri neden çoğunlukla ahşaptır?',
            'Orman çoktur.',
            'Taş yasaktır.|Hava kuraktır.|Deniz tuzludur.',
            'İnsanlar evlerini çevrede en çok bulunan malzemeyle yapmıştır.',
          ),
          (
            'Deprem sırasında hangisi yanlıştır?',
            'Asansöre binmek',
            'Çök, kapan, tutun yapmak|Camlardan uzak durmak|Başımızı korumak',
            'Asansörde mahsur kalabiliriz. Sarsıntı bitene kadar korunmalıyız.',
          ),
          (
            'Deprem çantasında hangisi mutlaka olmalıdır?',
            'Su ve düdük',
            'Oyun konsolu|Ağır kitaplar|Cam bardak',
            'Su yaşam için, düdük yerimizi duyurmak için gerekir.',
          ),
          (
            'Akdeniz kıyısında turizm neden gelişmiştir?',
            'Yaz uzun ve güneşlidir.',
            'Her gün yağmur yağar.|Kışın çok kar yağar.|Deniz çok soğuktur.',
            'Uzun ve güneşli yazlar deniz turizmini destekler.',
          ),
          (
            'Dağların denize dik uzandığı kıyıda ne görülür?',
            'Koy ve körfez çok olur.',
            'Kıyı dümdüz olur.|Hiç liman olmaz.|Deniz buz tutar.',
            'Ege kıyıları böyledir. Deniz vadilerin içine sokulur.',
          ),
          (
            'Kar ve soğuk hangi bölgemizde en uzun sürer?',
            'Doğu Anadolu',
            'Ege|Marmara|Akdeniz',
            'Yükseklik arttıkça hava soğur. Doğu Anadolu en yüksek '
                'bölgemizdir.',
          ),
        ],
      ),
      ...conceptTopic(
        'h5-ancient',
        'Anadolu ve Mezopotamya',
        hint: 'Her uygarlığı en ünlü buluşuyla eşleştir.',
        concepts: const [
          (
            'Sümerler',
            'Çivi yazısını bularak tarihî çağları başlatan uygarlıktır.',
            'Kil tabletlere kamışla ilk yazılı kayıtları tuttular.',
          ),
          (
            'Hititler',
            'Başkenti Hattuşa olan, Kadeş Antlaşması’nı yapan uygarlıktır.',
            'Çorum’daki Hattuşa’nın aslanlı kapısını onlar yaptı.',
          ),
          (
            'Frigler',
            'Başkenti Gordion olan, tarıma büyük önem veren uygarlıktır.',
            'Öküz öldürmeyi ve saban kırmayı yasakladılar. Kral Midas '
                'onlardandır.',
          ),
          (
            'Lidyalılar',
            'Parayı bulan, Kral Yolu’nu yapan uygarlıktır.',
            'Sardes’te alışverişte ilk metal sikkeler kullanıldı.',
          ),
          (
            'Urartular',
            'Doğu Anadolu’da, Van çevresinde yaşayan uygarlıktır.',
            'Başkentleri Tuşpa’dır. Van Kalesi’ni ve su kanallarını yaptılar.',
          ),
          (
            'İyonyalılar',
            'Ege kıyısında özgür düşünce ve bilimle öne çıkan uygarlıktır.',
            'Efes ve Milet’te Thales gibi bilginler yetişti.',
          ),
          (
            'Babiller',
            'Hammurabi Kanunları’yla tanınan uygarlıktır.',
            'Kral Hammurabi yasaları taş bir sütuna yazdırdı.',
          ),
        ],
        reasoningHint: 'Buluş, günlük yaşamda hangi zorluğu ortadan kaldırdı?',
        reasoning: const [
          (
            'Yazının bulunması neyin başlangıcı sayılır?',
            'Tarih çağlarının',
            'Taş Devri’nin|Buzul Çağı’nın|Uzay Çağı’nın',
            'Yazıdan önceki döneme tarih öncesi denir.',
          ),
          (
            'Para bulunmadan önce ticaret nasıl yapılırdı?',
            'Takas ile',
            'Çek ile|Kredi kartı ile|Senet ile',
            'İnsanlar malı malla değiştirirdi.',
          ),
          (
            'Uygarlıklar neden çoğunlukla ırmak kıyısında kuruldu?',
            'Su ve verimli toprak vardı.',
            'Hava hep karlıydı.|Orada altın yağardı.|Komşu yoktu.',
            'Dicle ile Fırat gibi ırmaklar sulama ve ulaşım sağladı.',
          ),
          (
            'Kadeş Antlaşması’nı önemli yapan nedir?',
            'Bilinen ilk yazılı antlaşmadır.',
            'Son yazılı antlaşmadır.|Sözlü yapılmıştır.|Ticaret yasağıdır.',
            'Hititler ile Mısırlılar arasında yapıldı.',
          ),
          (
            'Kral Yolu en çok neyi geliştirdi?',
            'Ticareti',
            'Balıkçılığı|Ormancılığı|Madenciliği',
            'Yol, Sardes’i doğudaki kentlere bağladı.',
          ),
          (
            'Tarihî eser bulan biri ne yapmalıdır?',
            'Müzeye haber vermelidir.',
            'Evinde saklamalıdır.|Satmalıdır.|Parçalamalıdır.',
            'Tarihî eserler hepimizin ortak mirasıdır.',
          ),
          (
            'Göbeklitepe hangi ilimizdedir?',
            'Şanlıurfa',
            'Çorum|Van|Manisa',
            'Bilinen en eski anıtsal yapılardandır, yaklaşık 12 bin yıllıktır.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Elden ele gezerim, ilk Lidya’da doğdum. Cebinde şıngırdarım.',
        'para',
        'yazı|harita|çivi',
        'Parayı ilk kez Lidyalılar kullandı.',
      ),
      (
        'Ayağım yok ama yer oynatırım. Geleceğimi kimse önceden bilemez.',
        'deprem',
        'yağmur|rüzgâr|dolu',
        'Depremin tam zamanı bilinemez, bu yüzden hazırlıklı olmalıyız.',
      ),
      (
        'Kervanlar geceyi bende geçirirdi. Avlum geniş, duvarım kalın.',
        'kervansaray',
        'köprü|deniz feneri|değirmen',
        'Kervansaraylar ticaret yollarında yolculara barınak oldu.',
      ),
      (
        'Kile bastılar beni, düşünceler uçmasın diye.',
        'yazı',
        'resim|müzik|masal',
        'Sümerler yazıyı kil tabletlere yazdı.',
      ),
      (
        'Toprağı sımsıkı tutarım. Beni kesersen yamaç kayar.',
        'ağaç',
        'taş|kum|çit',
        'Ağaç kökleri toprağın kaymasını önler.',
      ),
    ]),
  ),
  Castle(
    id: 'social6-caravan-road',
    grade: 6,
    map: 'caravan',
    name: 'Pusula Kalesi',
    region: 'Kervanyolu',
    unit: 'Konum, Tarih ve Yönetim',
    before:
        'Pusulalar fır dönüyor Komutanım! Kervanbaşı kuzeyi güneyden '
        'ayıramıyor.',
    after: 'Pusula kuzeyi buldu Komutanım! İpek Yolu yeniden açık.',
    templates: [
      ...conceptTopic(
        'h6-place',
        'Yeryüzünde konum',
        hint: 'Çizgi doğudan batıya mı uzanıyor, kuzeyden güneye mi?',
        concepts: const [
          (
            'paralel',
            'Ekvator’a eşit uzaklıktaki noktaları birleştiren dairedir.',
            'Türkiye 36 ile 42 derece kuzey arasında bu çizgilerdedir.',
          ),
          (
            'meridyen',
            'Bir kutuptan ötekine uzanan yarım dairedir.',
            'İki tanesi arasında dört dakika zaman farkı vardır.',
          ),
          (
            'Ekvator',
            'Dünya’yı kuzey ve güney yarım küreye ayıran dairedir.',
            'Sıfır derece paralelidir, Afrika’nın ortasından geçer.',
          ),
          (
            'özel konum',
            'Bir yerin komşularına, denizlere ve yollara göre yeridir.',
            'Türkiye, Asya ile Avrupa arasında bir köprüdür.',
          ),
          (
            'Asya',
            'Dünya’nın en büyük ve en kalabalık kıtasıdır.',
            'Everest Dağı ve Çin bu kıtadadır.',
          ),
          (
            'Antarktika',
            'Buzullarla kaplı, sürekli yerleşimi olmayan kıtadır.',
            'Güney Kutbu’ndadır, yalnızca bilim insanları çalışır.',
          ),
          (
            'Büyük Okyanus',
            'Dünya’daki suların yaklaşık yarısını tek başına taşır.',
            'Asya ile Amerika arasında uzanır, Pasifik de denir.',
          ),
        ],
        reasoningHint: 'Güneş doğudan doğar. Doğudaki yerin saati ileridir.',
        reasoning: const [
          (
            'İki meridyen arasında 4 dakika varsa 15 meridyende ne kadar olur?',
            '1 saat',
            '15 dakika|4 saat|19 dakika',
            '15 × 4 = 60 dakika.',
          ),
          (
            'Iğdır’da öğle olduğunda İzmir’de saat nasıldır?',
            'Öğleden öncedir.',
            'Öğleden sonradır.|Gece yarısıdır.|Yerel saat aynıdır.',
            'Iğdır daha doğudadır, yerel saati ileridir.',
          ),
          (
            'Kuzey Yarım Küre’de kuzeye gidildikçe sıcaklık ne olur?',
            'Genellikle düşer.',
            'Genellikle artar.|Hiç değişmez.|İki katına çıkar.',
            'Ekvator’dan uzaklaştıkça güneş ışınları daha eğik gelir.',
          ),
          (
            'Türkiye’nin üç yanı denizlerle çevrili olması neyi kolaylaştırır?',
            'Deniz ticaretini',
            'Çöl tarımını|Kutup araştırmasını|Buzul turizmini',
            'Bu bir özel konum özelliğidir.',
          ),
          (
            'Ölçeği 1/100.000 olan haritada 3 cm gerçekte kaç km’dir?',
            '3',
            '30|300|100',
            '3 × 100.000 = 300.000 cm, bu da 3 km eder.',
          ),
          (
            'Fiziki haritada kahverengi neyi gösterir?',
            'Yüksek yerleri',
            'Denizleri|Ormanları|Kentleri',
            'Yükseklik arttıkça renk yeşilden sarıya ve kahverengiye döner.',
          ),
          (
            'Hangi veri Türkiye’nin mutlak konumunu anlatır?',
            '36°–42° kuzey paralelleri',
            'Üç yanının deniz olması|Boğazlara sahip olması|Yeraltı zengini '
                'olması',
            'Mutlak konum paralel ve meridyenlerle söylenir.',
          ),
        ],
      ),
      ...conceptTopic(
        'h6-turks',
        'İlk Türk devletleri ve İpek Yolu',
        hint: 'Hangi hükümdar, hangi eser, hangi ilk? Onu düşün.',
        concepts: const [
          (
            'Asya Hun Devleti',
            'Bilinen ilk teşkilatlı Türk devletidir.',
            'Mete Han orduyu onlu sisteme göre düzenledi.',
          ),
          (
            'Kök Türkler',
            'Türk adıyla kurulan ilk Türk devletidir.',
            'Orhun Yazıtları’nda halka öğütler bıraktılar.',
          ),
          (
            'Uygurlar',
            'Yerleşik yaşama geçen ilk Türk devletlerindendir.',
            'Tapınaklar, kentler ve matbaayla basılmış kitaplar yaptılar.',
          ),
          (
            'kurultay',
            'Devlet işlerinin görüşülüp karara bağlandığı toplantıdır.',
            'Kağan ve beyler toplanıp savaş ile barışı konuşuyor.',
          ),
          (
            'kut',
            'Yönetme yetkisinin Tanrı’dan geldiği inancıdır.',
            'Kağan, bu yetkiyi halkını doyurup koruyarak hak etmeliydi.',
          ),
          (
            'İpek Yolu',
            'Çin’den Avrupa’ya uzanan ticaret yoludur.',
            'Kervanlar doğudan batıya kumaş, baharat ve kâğıt taşıyor.',
          ),
          (
            'töre',
            'Türklerde yazılı olmayan hukuk kurallarıdır.',
            'Kağan bile bu sözlü kurallara uymak zorundaydı.',
          ),
        ],
        reasoningHint: 'Göçebe yaşam ile yerleşik yaşamın farklarını düşün.',
        reasoning: const [
          (
            'Orta Asya’dan göçlerin nedenlerinden biri hangisidir?',
            'Kuraklık ve otlak azlığı',
            'Denizlerin yükselmesi|Fabrika kurulması|Uçakların artması',
            'Kuraklık, salgın ve boylar arası savaş göçe yol açtı.',
          ),
          (
            'Uygurların yerleşik olduğunu hangisi gösterir?',
            'Kent ve tapınak yapmaları',
            'Çadırda yaşamaları|Sürekli göç etmeleri|Yazıyı bilmemeleri',
            'Kalıcı yapılar yerleşik yaşamın kanıtıdır.',
          ),
          (
            'Orhun Yazıtları neden önemlidir?',
            'Türkçenin eski yazılı belgesidir.',
            'İlk para örneğidir.|İlk haritadır.|İlk romandır.',
            'Türk adının geçtiği ilk Türkçe metinlerdendir.',
          ),
          (
            'İpek Yolu yalnızca mal mı taşıdı?',
            'Hayır, kültür de taşıdı.',
            'Evet, yalnızca ipek taşıdı.|Hayır, yalnızca asker taşıdı.|Evet, '
                'yalnızca tuz taşıdı.',
            'Din, bilim, masal ve buluşlar da bu yolla yayıldı.',
          ),
          (
            'Mete Han’ın onlu sistemi bugün nerede yaşıyor?',
            'Kara Kuvvetleri’nde',
            'Belediyelerde|Hastanelerde|Müzelerde',
            'Kara Kuvvetleri’nin kuruluşu MÖ 209 kabul edilir.',
          ),
          (
            'Türklerin İslamiyet’e yakınlaşmasında hangi savaş etkili oldu?',
            'Talas Savaşı',
            'Kadeş Savaşı|Çanakkale Savaşı|Sakarya Savaşı',
            '751’de Araplarla Türkler Çin’e karşı birlikte savaştı.',
          ),
          (
            'Anadolu’nun kapısını Türklere açan savaş hangisidir?',
            'Malazgirt Savaşı',
            'Talas Savaşı|Mohaç Savaşı|Kosova Savaşı',
            '1071’de Sultan Alparslan, Bizans ordusunu yendi.',
          ),
        ],
      ),
      ...conceptTopic(
        'h6-state',
        'Yönetim ve demokrasi',
        hint: 'Kuralı kim yapıyor, kim uyguluyor, kim denetliyor?',
        concepts: const [
          (
            'yasama',
            'Kanun yapma yetkisidir.',
            'Türkiye Büyük Millet Meclisi yeni bir kanunu oyluyor.',
          ),
          (
            'yürütme',
            'Kanunları uygulama yetkisidir.',
            'Cumhurbaşkanı ve bakanlar yeni yollar yaptırıyor.',
          ),
          (
            'yargı',
            'Kanunlara uyulup uyulmadığını denetleme yetkisidir.',
            'Bağımsız mahkeme iki tarafı dinleyip karar veriyor.',
          ),
          (
            'anayasa',
            'Devletin temel kurallarını gösteren en üst kanundur.',
            'Hiçbir kanun ona aykırı olamaz.',
          ),
          (
            'cumhuriyet',
            'Yöneticilerin halk tarafından seçildiği yönetim biçimidir.',
            '29 Ekim’de ilan edilişini her yıl kutluyoruz.',
          ),
          (
            'monarşi',
            'Yönetimin tek kişide ve ailesinde olduğu biçimdir.',
            'Kral ölünce tahta oğlu geçiyor.',
          ),
          (
            'laiklik',
            'Din ve devlet işlerinin ayrı olmasıdır.',
            'Devlet her inanca eşit uzaklıkta duruyor.',
          ),
        ],
        reasoningHint: 'Demokraside son söz kimin? Güç tek elde toplanır mı?',
        reasoning: const [
          (
            'Yetkiler neden yasama, yürütme, yargı diye ayrılır?',
            'Güç tek elde toplanmasın diye',
            'İşler yavaşlasın diye|Seçim olmasın diye|Vergi artsın diye',
            'Kuvvetler birbirini dengeler ve denetler.',
          ),
          (
            'Türkiye’de oy kullanmak için kaç yaşında olmak gerekir?',
            '18',
            '15|21|25',
            'Seçme yaşı 18’dir.',
          ),
          (
            'Seçimlerde oyun gizli kullanılması ne sağlar?',
            'Baskı görmeden seçmeyi',
            'Oyların kaybolmasını|Tek adayın kazanmasını|Sayımın uzamasını',
            'Oy gizli, sayım ise açık yapılır.',
          ),
          (
            'Aşağıdakilerden hangisi demokrasiye uymaz?',
            'Tek adayla zorunlu seçim',
            'Farklı partiler olması|Basının özgür olması|Halkın oy vermesi',
            'Demokraside seçenek ve özgür irade vardır.',
          ),
          (
            'Haksızlığa uğrayan yurttaş hakkını nerede arar?',
            'Mahkemede',
            'Sokak kavgasında|Pazarda|Statta',
            'Hakkı korumak yargının görevidir.',
          ),
          (
            'Muhtar kimin seçimiyle göreve gelir?',
            'Mahalle ya da köy halkının',
            'Valinin|Belediye başkanının|Bakanın',
            'Muhtar, yerel yönetimin seçimle gelen kişisidir.',
          ),
          (
            'Çoğunluğun kararı azınlığın temel haklarını kaldırabilir mi?',
            'Hayır, haklar korunur.',
            'Evet, her zaman.|Evet, yalnızca yazın.|Hayır, çünkü oy yoktur.',
            'Temel haklar anayasayla güvence altındadır.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'İğnem var, dikiş dikmem. Hep kuzeye bakarım.',
        'pusula',
        'saat|terzi|harita',
        'Pusulanın mıknatıslı ucu kuzeyi gösterir.',
      ),
      (
        'Dünya’nın beline takılan hayalî bir kemerim.',
        'Ekvator',
        'Kuzey Kutbu|Sahra Çölü|Boğaziçi',
        'Ekvator Dünya’yı iki eşit yarıya böler.',
      ),
      (
        'Taşım ama konuşurum, yüzyıllardır aynı öğüdü veririm.',
        'yazıt',
        'heykel|köprü|kale',
        'Orhun Yazıtları gibi eserler düşünceyi bugüne taşır.',
      ),
      (
        'Bana atılan kâğıtla başkan seçilir.',
        'sandık',
        'kitaplık|çekmece|kumbara',
        'Seçimde oylar sandıkta toplanır.',
      ),
      (
        'Düzdüm, içime Dünya sığdı. Katla beni cebine koy.',
        'harita',
        'küre|pusula|dürbün',
        'Harita, yeryüzünün düzleme çizilmiş hâlidir.',
      ),
    ]),
  ),
  Castle(
    id: 'social7-caravan-road',
    grade: 7,
    map: 'caravan',
    name: 'Çınar Kalesi',
    region: 'Kervanyolu',
    unit: 'Osmanlı, Nüfus ve İletişim',
    before:
        'Ulu çınarın yaprakları birer birer siliniyor Komutanım. Her '
        'yaprakta bir yılın adı yazılıydı!',
    after: 'Çınar yeşerdi Komutanım! Gölgesinde herkes bir hikâye anlatıyor.',
    templates: [
      ...conceptTopic(
        'h7-ottoman',
        'Osmanlı Devleti',
        hint: 'Bu bir kişi mi, bir kurum mu, bir uygulama mı?',
        concepts: const [
          (
            'Osman Bey',
            'Osmanlı Beyliği’nin kurucusudur.',
            '1299’da Söğüt ve çevresinde bir beylik kurdu.',
          ),
          (
            'Fatih Sultan Mehmet',
            '1453’te İstanbul’u alan padişahtır.',
            'Gemileri karadan yürüterek Haliç’e indirdi.',
          ),
          (
            'divan',
            'Devlet işlerinin görüşüldüğü kuruldur.',
            'Vezirler ve kazaskerler sarayda toplanıp şikâyetleri dinliyor.',
          ),
          (
            'tımar sistemi',
            'Toprak gelirinin asker beslemek için verilmesidir.',
            'Sipahi, köyün vergisiyle atlı asker yetiştiriyor.',
          ),
          (
            'iskân politikası',
            'Alınan yerlere halk yerleştirilmesidir.',
            'Anadolu’dan aileler Rumeli’deki yeni topraklara göçürüldü.',
          ),
          (
            'Enderun',
            'Devlet adamı yetiştiren saray okuludur.',
            'Yetenekli gençler sarayda yıllarca ders alıp yönetici oluyor.',
          ),
          (
            'lonca',
            'Esnafın dayanışma örgütüdür.',
            'Çıraklar burada ustalığa yükseliyor, malın kalitesi '
                'denetleniyor.',
          ),
        ],
        reasoningHint: 'Olayın sonucunda kim, ne kazandı ya da kaybetti?',
        reasoning: const [
          (
            'Osmanlı’nın kısa sürede büyümesinde hangisi etkili oldu?',
            'Hoşgörülü yönetim',
            'Denizden uzak durması|Ordusunun olmaması|Ticareti yasaklaması',
            'Halkın inancına karışılmaması yönetimi kabul ettirdi.',
          ),
          (
            'İstanbul’un fethi hangi çağı başlatmış sayılır?',
            'Yeni Çağ',
            'İlk Çağ|Orta Çağ|Yakın Çağ',
            '1453, Orta Çağ’ın sonu kabul edilir.',
          ),
          (
            'Coğrafi keşifler Osmanlı ticaretini nasıl etkiledi?',
            'İpek ve Baharat yolu zayıfladı.',
            'İpek Yolu daha da canlandı.|Akdeniz kurudu.|Ticaret hiç '
                'değişmedi.',
            'Avrupalılar okyanus yollarını kullanmaya başladı.',
          ),
          (
            'İbrahim Müteferrika’yı önemli yapan nedir?',
            'Türkçe kitap basan matbaası',
            'İlk uçağı yapması|İlk treni kullanması|İlk gazeteyi yasaklaması',
            '1727’de kurulan matbaa bilginin yayılmasına yardım etti.',
          ),
          (
            'Tanzimat Fermanı ile ne amaçlandı?',
            'Herkesin kanun önünde eşitliği',
            'Padişahın seçimle gelmesi|Vergilerin kalkması|Ordunun dağıtılması',
            '1839’da ilan edildi, can ve mal güvenliği söz verildi.',
          ),
          (
            'Sokullu’nun kanal projelerinin amacı neydi?',
            'Ticaret yollarını kısaltmak',
            'Tarlaları kurutmak|Kentleri taşımak|Balık yetiştirmek',
            'Süveyş ve Don-Volga kanalları düşünüldü.',
          ),
          (
            'Osmanlı’da vakıflar ne iş yapardı?',
            'Hastane, köprü, çeşme yaptırırdı.',
            'Yalnızca savaşırdı.|Yalnızca vergi toplardı.|Yalnızca gemi '
                'yapardı.',
            'Vakıflar toplumsal yardımlaşmanın kurumuydu.',
          ),
        ],
      ),
      ...conceptTopic(
        'h7-people',
        'Nüfus ve yerleşme',
        hint: 'Sayı mı artıyor, insanlar mı yer değiştiriyor?',
        concepts: const [
          (
            'nüfus yoğunluğu',
            'Bir kilometrekareye düşen kişi sayısıdır.',
            'İstanbul’da bir kilometrekarede yaklaşık üç bin kişi yaşıyor.',
          ),
          (
            'iç göç',
            'Ülke sınırları içinde yapılan göçtür.',
            'Ailesi iş bulmak için Sivas’tan Bursa’ya taşındı.',
          ),
          (
            'dış göç',
            'Bir ülkeden başka bir ülkeye yapılan göçtür.',
            'Dedesi 1960’larda çalışmak için Almanya’ya gitti.',
          ),
          (
            'mevsimlik göç',
            'Yılın belli bir döneminde yapılan geçici göçtür.',
            'Aile fındık toplamak için her ağustos Giresun’a gidip dönüyor.',
          ),
          (
            'beyin göçü',
            'İyi eğitimli kişilerin başka ülkeye gitmesidir.',
            'Genç bilim insanı araştırma için yurt dışına yerleşti.',
          ),
          (
            'nüfus sayımı',
            'Bir ülkedeki insanların sayılıp özelliklerinin yazılmasıdır.',
            'Cumhuriyet döneminde ilki 1927’de yapıldı.',
          ),
          (
            'kentleşme',
            'Kentlerin ve kentte yaşayanların artmasıdır.',
            'Eski köy büyüdü, fabrikalar ve apartmanlarla dolu bir yer oldu.',
          ),
        ],
        reasoningHint:
            'İnsanlar neden bir yere gider, neden bir yerden '
            'ayrılır?',
        reasoning: const [
          (
            'Hangisi göçün itici nedenlerindendir?',
            'İşsizlik',
            'İyi hastaneler|İş olanakları|Gelişmiş ulaşım',
            'İtici neden, insanı bulunduğu yerden ayrılmaya zorlar.',
          ),
          (
            '10.000 km² yerde 500.000 kişi yaşıyor. Yoğunluk kaçtır?',
            '50',
            '5|500|20',
            '500.000 ÷ 10.000 = 50 kişi.',
          ),
          (
            'Kıyılar neden iç bölgelerden daha kalabalıktır?',
            'İklim ılıman, ulaşım kolaydır.',
            'Kışlar daha serttir.|Toprak daha yüksektir.|Hiç yol yoktur.',
            'Ilıman iklim, sanayi ve ticaret nüfusu çeker.',
          ),
          (
            'Hızlı göç alan kentte hangisi beklenir?',
            'Trafik ve konut sorunu',
            'Okulların boş kalması|Kiraların düşmesi|Nüfusun azalması',
            'Altyapı artan nüfusa yetişemeyebilir.',
          ),
          (
            'Köyde kalan nüfusun yaşlanması neyi gösterir?',
            'Gençler göç ediyor.',
            'Doğum çok artıyor.|Sanayi köye geliyor.|Köy büyüyor.',
            'Çalışma çağındakiler kente gidince köyde yaşlılar kalır.',
          ),
          (
            'Yerleşme özgürlüğü ne demektir?',
            'İstediğimiz yerde yaşayabilmek',
            'Başkasının evine girebilmek|Hiç taşınamamak|Vergi ödememek',
            'Anayasa herkese bu hakkı tanır.',
          ),
          (
            'Nüfus artış hızı düşen ülkede zamanla ne olur?',
            'Yaşlı nüfus oranı artar.',
            'Çocuk oranı artar.|Okul ihtiyacı artar.|Nüfus ikiye katlanır.',
            'Daha az doğum olunca toplum yaşlanır.',
          ),
        ],
      ),
      ...conceptTopic(
        'h7-media',
        'İletişim ve bilim',
        hint: 'Kişi ne yaptı: dinledi mi, engelledi mi, keşfetti mi?',
        concepts: const [
          (
            'etkili dinleme',
            'Karşıdakini kesmeden, anlamaya çalışarak dinlemektir.',
            'Arkadaşım konuşurken gözüne bakıyor, sözünü bitirmesini '
                'bekliyorum.',
          ),
          (
            'ben dili',
            'Suçlamadan kendi duygusunu anlatmaktır.',
            '“Geç kalınca seni merak ediyorum” diyor.',
          ),
          (
            'önyargı',
            'Yeterince bilmeden verilen peşin karardır.',
            'Yeni gelen öğrenciyle hiç konuşmadan “Sevmem onu” diyor.',
          ),
          (
            'kitle iletişim aracı',
            'Bilgiyi aynı anda çok kişiye ulaştıran araçtır.',
            'Televizyon haberi bir anda milyonlara ulaştırıyor.',
          ),
          (
            'sansür',
            'Yayının bir makamca denetlenip engellenmesidir.',
            'Gazetenin bir sayfası izin çıkmadığı için boş basıldı.',
          ),
          (
            'İbn-i Sina',
            'Tıp Kanunu adlı eseriyle tanınan hekimdir.',
            'Kitabı Avrupa’da yüzyıllarca tıp derslerinde okutuldu.',
          ),
          (
            'Uluğ Bey',
            'Semerkant’ta gözlemevi kuran astronomi bilginidir.',
            'Bir hükümdardı ama en çok yıldızları incelemeyi seviyordu.',
          ),
        ],
        reasoningHint: 'Haberin kaynağını, konuşanın amacını sor.',
        reasoning: const [
          (
            'İnternette gördüğümüz haberi paylaşmadan önce ne yapmalıyız?',
            'Kaynağını kontrol etmeliyiz.',
            'Hemen paylaşmalıyız.|Başlığını büyütmeliyiz.|Yorumları '
                'silmeliyiz.',
            'Doğrulanmamış haber yanlış bilginin yayılmasına yol açar.',
          ),
          (
            'Hangi söz iletişimi engeller?',
            '“Sen zaten hep böylesin!”',
            '“Seni anlıyorum.”|“Biraz açar mısın?”|“Ne düşünüyorsun?”',
            'Suçlamak ve genellemek karşıdakini savunmaya iter.',
          ),
          (
            'Kişisel bilgilerimizi internette neden paylaşmamalıyız?',
            'Kötüye kullanılabilir.',
            'İnternet yavaşlar.|Bilgiler silinir.|Ekran kararır.',
            'Adres, okul ve şifre gibi bilgiler özel kalmalıdır.',
          ),
          (
            'Kâğıdın yaygınlaşması bilimi nasıl etkiledi?',
            'Bilgi daha kolay yayıldı.',
            'Kitaplar azaldı.|Yazı unutuldu.|Okullar kapandı.',
            'Kâğıt, tablet ve parşömenden ucuz ve hafifti.',
          ),
          (
            'Basın özgürlüğü neden önemlidir?',
            'Halk doğru bilgiye ulaşır.',
            'Gazeteler pahalanır.|Haberler gizlenir.|Tek görüş kalır.',
            'Özgür basın yöneticilerin denetlenmesine yardım eder.',
          ),
          (
            'Cezeri hangi alandaki çalışmalarıyla tanınır?',
            'Otomatik makineler',
            'Haritacılık|Şiir|Denizcilik',
            'Su gücüyle çalışan saatler ve otomatlar yaptı.',
          ),
          (
            'Tartışmada en doğru davranış hangisidir?',
            'Düşünceyi eleştirmek',
            'Kişiyi eleştirmek|Bağırmak|Konuşmayı terk etmek',
            'Eleştiri kişiye değil düşünceye yönelmelidir.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        'Söğüt’te bir tohumdum, üç kıtaya dal saldım.',
        'Osmanlı Devleti',
        'Hun Devleti|Hitit Devleti|Lidya Devleti',
        'Osmanlı, Söğüt’te bir beylik olarak doğdu.',
      ),
      (
        'Harflerim kurşundandı. Bir kitabı bin yaptım.',
        'matbaa',
        'daktilo|mühür|kalem',
        'Matbaa kitapların hızla çoğalmasını sağladı.',
      ),
      (
        'Valiz benim simgem. Bazen iş, bazen okul, bazen savaş yüzünden '
            'yapılırım.',
        'göç',
        'bayram|yarış|sayım',
        'İnsanlar türlü nedenlerle göç eder.',
      ),
      (
        'İki kulağın, bir ağzın var. Beni ağzından çok yap!',
        'dinlemek',
        'konuşmak|susmak|yazmak',
        'İyi iletişim iyi dinlemekle başlar.',
      ),
      (
        'Çırağı ustaya bağlarım, malın iyisini kötüsünden ayırırım.',
        'lonca',
        'divan|medrese|tımar',
        'Loncalar esnafı bir araya getirirdi.',
      ),
    ]),
  ),
  Castle(
    id: 'social8-caravan-road',
    grade: 8,
    map: 'caravan',
    name: 'Bağımsızlık Kalesi',
    region: 'Kervanyolu',
    unit: 'İnkılap Tarihi ve Atatürkçülük',
    before:
        'Telgraf telleri sustu Komutanım. Anadolu’ya giden haberler sisin '
        'içinde kayboluyor!',
    after: 'Teller şakıyor Komutanım! Haber bütün yurda ulaştı.',
    templates: [
      ...conceptTopic(
        'h8-road',
        'Millî Mücadele’ye hazırlık',
        hint: 'Olayları sıraya koy: Samsun, Amasya, Erzurum, Sivas, Ankara.',
        concepts: const [
          (
            'Mondros Ateşkes Antlaşması',
            'Osmanlı’yı fiilen sona erdiren 1918 tarihli ateşkestir.',
            '7. maddesine dayanılarak istenen her yer işgal edildi.',
          ),
          (
            'Samsun’a çıkış',
            'Millî Mücadele’nin başlangıcı sayılan olaydır.',
            'Mustafa Kemal 19 Mayıs 1919’da Bandırma Vapuru’ndan indi.',
          ),
          (
            'Amasya Genelgesi',
            'Mücadelenin gerekçe, amaç ve yöntemini bildiren belgedir.',
            '“Milletin bağımsızlığını yine milletin azim ve kararı '
                'kurtaracaktır.”',
          ),
          (
            'Erzurum Kongresi',
            'Toplanışı bölgesel, kararları ulusal olan kongredir.',
            'Temmuz 1919’da doğu illeri için toplandı, manda reddedildi.',
          ),
          (
            'Sivas Kongresi',
            'Toplanışı da kararları da ulusal olan kongredir.',
            'Eylül 1919’da bütün cemiyetler tek çatı altında birleşti.',
          ),
          (
            'Misakımillî',
            'Son Osmanlı Mebusan Meclisi’nde kabul edilen ulusal anttır.',
            'Ocak 1920’de yurdun sınırları ilk kez kesin biçimde çizildi.',
          ),
          (
            'Büyük Millet Meclisi',
            '23 Nisan 1920’de Ankara’da açılan meclistir.',
            'Açılış gününü çocuklarla birlikte bayram olarak kutluyoruz.',
          ),
        ],
        reasoningHint:
            'Neden ile sonucu ayır: Önce ne oldu, ardından ne '
            'geldi?',
        reasoning: const [
          (
            'Kuvayımilliye neden kuruldu?',
            'İşgallere karşı koymak için',
            'Vergi toplamak için|Yeni ülke keşfetmek için|Ticaret yapmak için',
            'Halk, işgallere karşı bölgesel silahlı birlikler kurdu.',
          ),
          (
            '“Manda ve himaye kabul olunamaz” sözü neyi savunur?',
            'Tam bağımsızlığı',
            'Başka devlete bağlanmayı|Ateşkesin uzamasını|Meclisin '
                'kapanmasını',
            'Manda, başka bir devletin yönetimi altına girmektir.',
          ),
          (
            'Olayların doğru sırası hangisidir?',
            'Samsun, Amasya, Erzurum, Sivas',
            'Amasya, Samsun, Sivas, Erzurum|Erzurum, Sivas, Samsun, Amasya|'
                'Sivas, Erzurum, Amasya, Samsun',
            'Mayıs, haziran, temmuz ve eylül 1919’da oldular.',
          ),
          (
            'Meclisin Ankara’da açılmasının bir nedeni hangisidir?',
            'İşgalden uzak ve güvenliydi.',
            'Deniz kıyısındaydı.|Osmanlı’nın başkentiydi.|En kalabalık '
                'kentti.',
            'Ankara cepheye yakındı, demir yolu ve telgrafı da vardı.',
          ),
          (
            'İzmir’in işgali halkta neye yol açtı?',
            'Millî bilincin uyanmasına',
            'Ticaretin gelişmesine|Göçün durmasına|Ordunun büyümesine',
            'İşgal, mitinglerle ve direnişle karşılandı.',
          ),
          (
            'Mustafa Kemal Çanakkale’de hangi yönüyle tanındı?',
            'Askerî başarısı',
            'Ressamlığı|Mühendisliği|Denizciliği',
            'Anafartalar’daki başarısı ününü yurda yaydı.',
          ),
          (
            'Genelge ve kongrelerdeki ortak vurgu hangisidir?',
            'Millî egemenlik',
            'Padişahın yetkisi|Toprak kazanma|Sanayi kurma',
            'Kararı millet vermelidir düşüncesi hepsinde vardır.',
          ),
        ],
      ),
      ...conceptTopic(
        'h8-fronts',
        'Cepheler ve antlaşmalar',
        hint: 'Yılı ve cephedeki komutanı hatırla.',
        concepts: const [
          (
            'Doğu Cephesi',
            'Kazım Karabekir’in Ermenilere karşı başarı kazandığı cephedir.',
            'Sonunda imzalanan Gümrü Antlaşması, Meclisin ilk '
                'antlaşmasıdır.',
          ),
          (
            'Güney Cephesi',
            'Halkın Fransızlara karşı direndiği cephedir.',
            'Antep, Maraş ve Urfa direnişleriyle unvanlarını kazandı.',
          ),
          (
            'İnönü Savaşları',
            'Düzenli ordunun Batı Cephesi’ndeki ilk zaferleridir.',
            '1921 başında İsmet Bey’in ordusu iki kez başarı kazandı.',
          ),
          (
            'Sakarya Meydan Savaşı',
            '22 gün 22 gece süren, savunmadan saldırıya geçiren savaştır.',
            'Zaferden sonra Mustafa Kemal’e gazilik ve mareşallik verildi.',
          ),
          (
            'Büyük Taarruz',
            '26 Ağustos 1922’de başlayan son büyük saldırıdır.',
            '“Ordular, ilk hedefiniz Akdeniz’dir. İleri!”',
          ),
          (
            'Mudanya Ateşkes Antlaşması',
            'Kurtuluş Savaşı’nın silahlı bölümünü bitiren antlaşmadır.',
            'Ekim 1922’de Doğu Trakya savaş yapılmadan kurtarıldı.',
          ),
          (
            'Lozan Barış Antlaşması',
            'Yeni Türk devletinin bağımsızlığını dünyaya tanıtan '
                'antlaşmadır.',
            '24 Temmuz 1923’te imzalandı, kapitülasyonlar kaldırıldı.',
          ),
        ],
        reasoningHint: 'Askerî başarı, masada neyi değiştirdi?',
        reasoning: const [
          (
            'Tekâlifimilliye Emirleri neden yayımlandı?',
            'Ordunun ihtiyacını karşılamak',
            'Yeni kent kurmak|Okul açmak|Seçim yapmak',
            'Halk, Sakarya öncesinde orduya malının bir bölümünü verdi.',
          ),
          (
            'Kapitülasyonların kaldırılması ne sağladı?',
            'Ekonomik bağımsızlığı',
            'Toprak kazancını|Nüfus artışını|Yeni bir dil',
            'Yabancılara tanınan ayrıcalıklar sona erdi.',
          ),
          (
            'Sevr Antlaşması neden geçersizdir?',
            'Meclis onaylamadı.',
            'Hiç yazılmadı.|Türkler kazandı.|Tarihi yanlıştı.',
            'Millî Mücadele onu uygulanamaz kıldı.',
          ),
          (
            'Sakarya Zaferi’nden sonra Fransa ile hangi antlaşma yapıldı?',
            'Ankara Antlaşması',
            'Gümrü Antlaşması|Sevr Antlaşması|Berlin Antlaşması',
            '1921’de Güney Cephesi kapandı.',
          ),
          (
            'Düzenli orduya geçilmesinin bir nedeni hangisidir?',
            'Kuvayımilliye’nin yetersizliği',
            'Savaşın bitmesi|Asker kalmaması|Barış istenmesi',
            'Dağınık birlikler düşmanı yavaşlattı ama durduramadı.',
          ),
          (
            'Lozan’da çözülemeyip sonraya bırakılan konu hangisidir?',
            'Musul sorunu',
            'Kapitülasyonlar|Doğu Trakya|Savaş tazminatı',
            'Musul, 1926’daki Ankara Antlaşması’yla Irak’a bırakıldı.',
          ),
          (
            '“Hattımüdafaa yoktur, sathımüdafaa vardır” ne demektir?',
            'Bütün yurt savunulacaktır.',
            'Yalnızca bir hat savunulur.|Savunma bırakılacaktır.|Yalnızca '
                'kentler savunulur.',
            'Söz, Sakarya Savaşı sırasında söylendi.',
          ),
        ],
      ),
      ...conceptTopic(
        'h8-reforms',
        'İnkılaplar ve ilkeler',
        hint: 'Yenilik hangi alanda: yönetim, hukuk, eğitim, ekonomi?',
        concepts: const [
          (
            'cumhuriyetçilik',
            'Yönetimin halkın seçimine dayanmasını savunan ilkedir.',
            'Yurttaşlar milletvekillerini seçiyor, egemenlik millette.',
          ),
          (
            'milliyetçilik',
            'Ortak tarih, dil ve ülkü birliğini savunan ilkedir.',
            'Türk Tarih Kurumu ve Türk Dil Kurumu kuruldu.',
          ),
          (
            'halkçılık',
            'Herkesin kanun önünde eşit olmasını savunan ilkedir.',
            'Soyadı Kanunu’yla ayrıcalık bildiren unvanlar kaldırıldı.',
          ),
          (
            'devletçilik',
            'Ekonomide devletin öncü olmasını savunan ilkedir.',
            'Özel girişimin yapamadığı fabrikaları devlet kurdu.',
          ),
          (
            'laiklik',
            'Din ile devlet işlerinin ayrılmasını savunan ilkedir.',
            'Halifelik 3 Mart 1924’te kaldırıldı.',
          ),
          (
            'inkılapçılık',
            'Yeniliğe ve çağdaşlaşmaya açık olmayı savunan ilkedir.',
            'Çağın gereği neyse kurumlar ona göre sürekli yenilenir.',
          ),
          (
            'Medeni Kanun',
            'Aile ve miras hukukunu düzenleyen 1926 tarihli kanundur.',
            'Resmî nikâh getirildi, kadın ile erkek mirasta eşit oldu.',
          ),
        ],
        reasoningHint: 'Yeniliğin kime, hangi hakkı kazandırdığını bul.',
        reasoning: const [
          (
            'Tevhiditedrisat Kanunu ne getirdi?',
            'Eğitimde birlik',
            'Vergide birlik|Orduda birlik|Ölçüde birlik',
            '1924’te bütün okullar Millî Eğitim Bakanlığı’na bağlandı.',
          ),
          (
            'Türk kadını milletvekili seçme hakkını hangi yıl kazandı?',
            '1934',
            '1923|1945|1950',
            'Kadınlar belediye seçimlerine 1930’da katılmaya başlamıştı.',
          ),
          (
            'Yeni Türk harfleri hangi yıl kabul edildi?',
            '1928',
            '1920|1938|1923',
            'Ardından Millet Mektepleri açıldı, halk okuma yazma öğrendi.',
          ),
          (
            'Ölçü ve takvimin değişmesi en çok neyi kolaylaştırdı?',
            'Başka ülkelerle ticareti',
            'Tarlaları sulamayı|Asker toplamayı|Ev yapmayı',
            'Ortak ölçü ve takvim alışverişteki karışıklığı giderdi.',
          ),
          (
            'Saltanatın kaldırılması hangi ilkeyle en çok ilgilidir?',
            'Cumhuriyetçilik',
            'Devletçilik|Halkçılık|Milliyetçilik',
            '1 Kasım 1922’de kaldırıldı, egemenlik millete geçti.',
          ),
          (
            'Kabotaj Kanunu neyi düzenledi?',
            'Kıyılarda deniz ticaretini',
            'Okullarda ders saatini|Köylerde nikâhı|Kentlerde imarı',
            '1 Temmuz 1926’dan beri bu hak Türk gemilerinindir.',
          ),
          (
            '“Yurtta sulh, cihanda sulh” sözü neyi anlatır?',
            'Barışçı dış politikayı',
            'Yayılmacı politikayı|Ekonomik planı|Eğitim seferberliğini',
            'Türkiye sorunlarını barış yoluyla çözmeyi seçti.',
          ),
        ],
      ),
    ],
    riddle: riddles(const [
      (
        '19 Mayıs’ta yolcum indi, bir milletin yolu başladı.',
        'Bandırma Vapuru',
        'Nusret Mayın Gemisi|Yavuz Zırhlısı|Kartal Vapuru',
        'Mustafa Kemal Samsun’a Bandırma Vapuru’yla gitti.',
      ),
      (
        'Yirmi üç nisanda kapım açıldı, içimde millet konuşur.',
        'Meclis',
        'Saray|Kışla|Medrese',
        'Büyük Millet Meclisi 23 Nisan 1920’de açıldı.',
      ),
      (
        'Yirmi dokuz ekimde doğdum. Beni gençlere emanet ettiler.',
        'Cumhuriyet',
        'Saltanat|Halifelik|Meşrutiyet',
        'Cumhuriyet 29 Ekim 1923’te ilan edildi.',
      ),
      (
        'Tellerden koşarım, atlıdan hızlıyım. Mücadelenin haberini taşıdım.',
        'telgraf',
        'radyo|gazete|güvercin',
        'Millî Mücadele telgraf sayesinde örgütlendi.',
      ),
      (
        'Kağnıyla cephane taşıdım, yağmurda battaniyemi mermiye örttüm.',
        'Anadolu kadını',
        'Padişah veziri|Saray hekimi|Liman kaptanı',
        'Şerife Bacı gibi kadınlar cepheye cephane taşıdı.',
      ),
    ]),
  ),
];
