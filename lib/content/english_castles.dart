import '../domain/question.dart';
import 'pickers.dart';

/// An English word, its Turkish meaning, and a sentence with a gap that only
/// this word of the topic fits.
typedef _Word = (String english, String turkish, String sentence);

/// Easy asks what a word means, medium puts it into a sentence, and hard is
/// about short talks.
List<QuestionTemplate> _english(
  String id,
  String topic,
  List<_Word> words,
  List<Entry> talks,
) => [
  QuestionTemplate(
    id: '$id-easy',
    topic: topic,
    difficulty: Difficulty.easy,
    build: (r) {
      final word = pick(r, words);
      return wordQuestion(
        r,
        scene: '“${word.$1}”',
        prompt: 'Bu İngilizce sözün Türkçesi hangisi?',
        answer: word.$2,
        traps: others(r, words, word, (w) => w.$2),
        hint:
            'Sözü bir cümlede ya da bir oyunda duymuş olabilirsin. Önce '
            'emin olduğun seçenekleri ele.',
        solution: '“${word.$1}” Türkçede “${word.$2}” demektir.',
        effort: words.indexOf(word),
      );
    },
  ),
  QuestionTemplate(
    id: '$id-medium',
    topic: topic,
    difficulty: Difficulty.medium,
    build: (r) {
      final word = pick(r, words);
      return wordQuestion(
        r,
        scene: word.$3,
        prompt: 'Boşluğa hangisi gelir?',
        answer: word.$1,
        traps: others(r, words, word, (w) => w.$1),
        hint: 'Cümlede bildiğin sözcükleri bul. Onlar sana konuyu anlatır.',
        solution: 'Boşluğa “${word.$1}” gelir. Türkçesi “${word.$2}” demektir.',
        effort: words.indexOf(word),
      );
    },
  ),
  wordList(
    '$id-hard',
    topic,
    Difficulty.hard,
    prompt: 'Doğru cevap hangisi?',
    hint: 'Cümlenin ne sorduğunu bul: kim, ne, nerede, ne zaman, ne sıklıkla?',
    entries: talks,
  ),
];

Castle _castle(
  int grade,
  String name,
  String unit,
  List<QuestionTemplate> templates,
  List<Entry> riddle,
) => Castle(
  id: 'english$grade-pass',
  grade: grade,
  map: 'tongues',
  name: name,
  region: 'Tercüman Geçidi',
  unit: unit,
  before:
      'Geçitte iki dil konuşulurdu Komutanım. Sis inince kimse komşusunu '
      'anlamaz oldu!',
  after: 'Hello Komutanım! Geçitte herkes yeniden birbirini anlıyor.',
  templates: templates,
  riddle: riddles(riddle),
);

/// English castles of Tercüman Geçidi, one for each school year. Every question
/// is a draft waiting for teacher approval.
final englishCastles = [
  _castle(
    5,
    'Merhaba Kulesi',
    'Günlük İşler, Kentim ve Hobiler',
    [
      ..._english(
        'e5-routine',
        'İngilizce: günlük işler',
        const [
          ('get up', 'kalkmak', 'I ___ at seven o’clock and leave my bed.'),
          (
            'have breakfast',
            'kahvaltı yapmak',
            'I ___ with eggs and cheese in '
                'the morning.',
          ),
          (
            'brush my teeth',
            'dişlerimi fırçalamak',
            'I ___ after meals to keep '
                'them white.',
          ),
          ('go to school', 'okula gitmek', 'I ___ by bus and meet my teacher.'),
          (
            'do homework',
            'ödev yapmak',
            'I ___ in the evening with my notebook '
                'and pencil.',
          ),
          ('take a shower', 'duş almak', 'I ___ with warm water and soap.'),
          (
            'go to bed',
            'yatmaya gitmek',
            'I am sleepy. I ___ at ten o’clock at '
                'night.',
          ),
        ],
        const [
          (
            '— What time is it?\n— ___ (08.30)',
            'It’s half past eight.',
            'It’s eight o’clock.|It’s half past seven.|It’s nine o’clock.',
            '“Half past eight” sekiz buçuk demektir.',
          ),
          (
            '— What time do you get up?\n— ___',
            'At seven o’clock.',
            'On my bed.|With my sister.|By school bus.',
            '“What time” saati sorar.',
          ),
          (
            'My brother ___ breakfast at eight.',
            'has',
            'have|having|to have',
            'He, she, it ile “have” yerine “has” kullanılır.',
          ),
          (
            'Ali gets up at 7.00. He has breakfast at 7.30. He goes to school at '
                '8.15.\nWhat does Ali do at half past seven?',
            'He has breakfast.',
            'He gets up.|He goes to school.|He goes to bed.',
            '“Half past seven” 7.30 demektir.',
          ),
          (
            '— ___ do you go to school?\n— By bus.',
            'How',
            'Who|When|Where',
            '“How” nasıl demektir. Yanıt ulaşım biçimini söylüyor.',
          ),
          (
            'I ___ watch TV in the morning. I have no time.',
            'don’t',
            'doesn’t|am not|isn’t',
            '“I” ile geniş zamanda olumsuzluk “don’t” ile kurulur.',
          ),
          (
            '— What time is it?\n— ___ (10.15)',
            'It’s quarter past ten.',
            'It’s quarter to ten.|It’s half past ten.|It’s ten o’clock.',
            '“Quarter past” çeyrek geçiyor demektir.',
          ),
        ],
      ),
      ..._english(
        'e5-town',
        'İngilizce: kentim',
        const [
          ('hospital', 'hastane', 'The doctors work at the ___.'),
          ('library', 'kütüphane', 'We read and borrow books at the ___.'),
          ('bakery', 'fırın', 'We buy fresh bread at the ___.'),
          ('pharmacy', 'eczane', 'You can buy medicine at the ___.'),
          ('post office', 'postane', 'I send a letter at the ___.'),
          ('bus stop', 'otobüs durağı', 'We wait for the bus at the ___.'),
          ('museum', 'müze', 'We see very old things from history at the ___.'),
        ],
        const [
          (
            '— Excuse me, where is the park?\n— ___',
            'It’s next to the school.',
            'It’s five o’clock.|I like the park.|She is my friend.',
            '“Where” nerede demektir. “Next to” yanında anlamına gelir.',
          ),
          (
            'Kente yeni gelen birine “Sola dön” demek istiyorsun.',
            'Turn left.',
            'Turn right.|Go straight ahead.|Stop here.',
            '“Left” sol, “right” sağ demektir.',
          ),
          (
            'The bank is ___ the cafe and the cinema.\n(Bir yanında kafe, öbür '
                'yanında sinema var.)',
            'between',
            'behind|under|on',
            '“Between” iki şeyin arasında demektir.',
          ),
          (
            'Birinden yol sorarken söze nasıl başlarız?',
            'Excuse me!',
            'Good night!|Well done!|Happy birthday!',
            '“Excuse me” affedersiniz demektir.',
          ),
          (
            '— ___ is the museum?\n— It’s on Atatürk Street.',
            'Where',
            'Who|When|What time',
            'Yanıt bir yer bildiriyor.',
          ),
          (
            '— Thank you very much!\n— ___',
            'You’re welcome.',
            'I’m sorry.|Good morning.|Yes, I do.',
            '“You’re welcome” rica ederim demektir.',
          ),
          (
            'Karşıdaki binayı göstererek “düz git” diyorsun.',
            'Go straight ahead.',
            'Turn left.|Turn right.|Come back.',
            '“Go straight ahead” dümdüz git demektir.',
          ),
        ],
      ),
      ..._english(
        'e5-hobby',
        'İngilizce: oyunlar ve hobiler',
        const [
          ('swimming', 'yüzme', 'I love ___. I go to the pool every week.'),
          (
            'drawing',
            'resim çizme',
            'She likes ___ pictures with colour '
                'pencils.',
          ),
          (
            'chess',
            'satranç',
            'We play ___ with a black king and a white king.',
          ),
          (
            'hide and seek',
            'saklambaç',
            'In ___, one child counts and the '
                'others hide.',
          ),
          (
            'cycling',
            'bisiklete binme',
            'He likes ___, so he wants a new bike.',
          ),
          (
            'fishing',
            'balık tutma',
            'My father likes ___ at the lake. We eat '
                'the fish.',
          ),
          (
            'camping',
            'kamp yapma',
            'We like ___. We sleep in a tent in the '
                'forest.',
          ),
        ],
        const [
          (
            '— Can you play chess?\n— ___',
            'Yes, I can.',
            'Yes, I am.|Yes, I do.|Yes, I have.',
            '“Can” ile sorulan soruya “can” ile yanıt verilir.',
          ),
          (
            'Yüzmeyi bilmiyorsun. Nasıl söylersin?',
            'I can’t swim.',
            'I can swim.|I like swimming.|I am swimming.',
            '“Can’t” yapamam demektir.',
          ),
          (
            'She ___ playing football.',
            'likes',
            'like|liking|to like',
            'He, she, it ile fiile “-s” eklenir.',
          ),
          (
            '— ___ do you like doing?\n— I like reading comics.',
            'What',
            'Who|Where|When',
            'Yanıt ne yapmaktan hoşlandığını söylüyor.',
          ),
          (
            'Arkadaşını oyuna çağırıyorsun.',
            'Let’s play a game!',
            'I hate games.|The game is over.|Don’t play games.',
            '“Let’s” hadi yapalım demektir.',
          ),
          (
            'Can can ride a bike, but he can’t swim.\nWhat can Can do?',
            'He can ride a bike.',
            'He can swim.|He can fly.|He can’t ride a bike.',
            '“But” ama demektir. Yüzemiyor, bisiklete binebiliyor.',
          ),
          (
            'I don’t like chess. I ___ it.',
            'dislike',
            'love|enjoy|want',
            '“Dislike” hoşlanmamak demektir.',
          ),
        ],
      ),
    ],
    const [
      (
        'Dilin değişse de ben hep ilk sözüm. “Hello” deyince de gelirim.',
        'selam',
        'veda|teşekkür|özür',
        '“Hello” bir selamlaşma sözüdür.',
      ),
      (
        'İngilizcede “sun”, gündüzün lambasıyım.',
        'güneş',
        'ay|yıldız|bulut',
        '“Sun” güneş demektir.',
      ),
      (
        'İngilizcede “book”. Kapağım var, kapım yok.',
        'kitap',
        'kutu|dolap|defter',
        '“Book” kitap demektir.',
      ),
      (
        'İngilizcede “water”. Rengim yok ama herkes beni ister.',
        'su',
        'süt|çay|hava',
        '“Water” su demektir.',
      ),
      (
        'İngilizcede “key”. Küçüğüm ama koca kapıyı açarım.',
        'anahtar',
        'kilit|çekiç|çivi',
        '“Key” anahtar demektir.',
      ),
    ],
  ),
  _castle(
    6,
    'Rüzgâr Kulesi',
    'Yiyecekler, Hava ve Meslekler',
    [
      ..._english(
        'e6-food',
        'İngilizce: yiyecek ve içecek',
        const [
          ('honey', 'bal', 'Bees make ___. It is very sweet.'),
          ('egg', 'yumurta', 'The hen gives us an ___ every morning.'),
          (
            'cheese',
            'peynir',
            'The mouse loves ___. People make it from milk.',
          ),
          ('soup', 'çorba', 'I eat my hot ___ with a spoon from a bowl.'),
          (
            'olive',
            'zeytin',
            'An ___ can be black or green, and it gives oil.',
          ),
          ('butter', 'tereyağı', 'I put yellow ___ on my bread with a knife.'),
          ('juice', 'meyve suyu', 'I drink a glass of orange ___.'),
        ],
        const [
          (
            'Kahvaltıda daha çay ister misin diye soruyorlar. İstemiyorsun.',
            'No, thanks. I’m full.',
            'Yes, please.|I’m very hungry.|Can I have some more?',
            '“I’m full” doydum demektir.',
          ),
          (
            '— Do you want some cheese?\n— ___ I love it.',
            'Yes, please.',
            'No, thanks.|I’m full.|Good night.',
            'Sevdiğini söylediği için kabul ediyor.',
          ),
          (
            'Fast food is not good for you. It is ___.',
            'unhealthy',
            'healthy|delicious|fresh',
            '“Un-” eki sözcüğü olumsuz yapar: sağlıksız.',
          ),
          (
            '— What is your favourite food?\n— ___',
            'My favourite is pizza.',
            'I have breakfast at eight.|My favourite colour is blue.|I am '
                'twelve.',
            '“Favourite food” en sevilen yemektir.',
          ),
          (
            'There aren’t ___ eggs in the fridge.',
            'any',
            'some|a|an',
            'Olumsuz cümlede “any” kullanılır.',
          ),
          (
            'Lokantada yemek isterken en kibar söz hangisi?',
            'Can I have some soup, please?',
            'Give me soup!|I hate soup.|Where is my soup!',
            '“Can I have… please?” kibar bir istektir.',
          ),
          (
            'Ece eats fruit every day. She never drinks cola.\nWhich is true?',
            'Ece eats healthy food.',
            'Ece loves cola.|Ece never eats fruit.|Ece eats only pizza.',
            'Her gün meyve yiyor, hiç kola içmiyor.',
          ),
        ],
      ),
      ..._english(
        'e6-weather',
        'İngilizce: hava ve duygular',
        const [
          ('rainy', 'yağmurlu', 'It is ___. Take your umbrella!'),
          ('snowy', 'karlı', 'It is ___. Let’s make a snowman!'),
          (
            'windy',
            'rüzgârlı',
            'It is ___. My hat is flying away! Let’s fly a '
                'kite.',
          ),
          ('foggy', 'sisli', 'It is ___. I can’t see the road.'),
          ('scared', 'korkmuş', 'There is a big spider! I feel ___.'),
          ('sleepy', 'uykulu', 'It is late and I want my bed. I feel ___.'),
          (
            'happy',
            'mutlu',
            'I have a birthday present and I am smiling. I feel '
                '___.',
          ),
        ],
        const [
          (
            '— ___\n— It’s sunny and hot.',
            'What’s the weather like?',
            'What time is it?|How old are you?|What’s your name?',
            'Yanıt havanın nasıl olduğunu söylüyor.',
          ),
          (
            'It’s cold and snowy. What do you wear?',
            'A coat and gloves',
            'A T-shirt and shorts|Sunglasses and sandals|A swimsuit and a hat',
            'Soğuk ve karlı havada palto ve eldiven giyeriz.',
          ),
          (
            'It is 35 degrees today. It is very ___.',
            'hot',
            'cold|snowy|icy',
            '35 derece çok sıcaktır.',
          ),
          (
            '— How do you feel on rainy days?\n— ___',
            'I feel sad.',
            'I feel an umbrella.|It is Monday.|I am ten years old.',
            '“How do you feel” duyguyu sorar.',
          ),
          (
            'It is windy, ___ I am wearing my jacket.',
            'so',
            'but|or|because',
            '“So” bu yüzden demektir.',
          ),
          (
            'Look! It ___ now.',
            'is raining',
            'rains|rain|rainy',
            '“Now” şu anda olan bir işi anlatır: is + -ing.',
          ),
          (
            'Monday: sunny. Tuesday: cloudy. Wednesday: rainy.\nWhen do you need '
                'an umbrella?',
            'On Wednesday',
            'On Monday|On Tuesday|On Sunday',
            'Çarşamba günü hava yağmurlu.',
          ),
        ],
      ),
      ..._english(
        'e6-jobs',
        'İngilizce: meslekler',
        const [
          ('farmer', 'çiftçi', 'A ___ grows vegetables and has animals.'),
          ('teacher', 'öğretmen', 'A ___ works at a school and gives lessons.'),
          ('tailor', 'terzi', 'A ___ makes and repairs clothes.'),
          ('firefighter', 'itfaiyeci', 'A ___ puts out fires.'),
          ('architect', 'mimar', 'An ___ draws plans of buildings.'),
          ('waiter', 'garson', 'A ___ brings your food in a restaurant.'),
          ('mechanic', 'tamirci', 'A ___ repairs cars.'),
        ],
        const [
          (
            '— What does your mother do?\n— ___',
            'She is a nurse.',
            'She is at home.|She is forty.|She is happy.',
            '“What does she do” mesleği sorar.',
          ),
          (
            'My uncle can fly a plane. He is a ___.',
            'pilot',
            'driver|baker|vet',
            'Uçağı pilot kullanır.',
          ),
          (
            'A vet ___ sick animals.',
            'helps',
            'help|helping|to help',
            '“A vet” tekildir, fiil “-s” alır.',
          ),
          (
            '— Where does a chef work?\n— ___',
            'In a kitchen',
            'In a hospital|On a farm|On a ship',
            '“Chef” aşçı demektir.',
          ),
          (
            'Yesterday Ayşe ___ at home.',
            'was',
            'is|were|are',
            '“Yesterday” geçmiş zamandır. Ayşe için “was” kullanılır.',
          ),
          (
            'We ___ at the farm last week.',
            'were',
            'was|are|is',
            '“We” ile geçmiş zamanda “were” kullanılır.',
          ),
          (
            'A person at the airport checks your bag and your ticket.\nWhat do '
                'you show?',
            'My ticket',
            'My homework|My sandwich|My garden',
            '“Ticket” bilet demektir.',
          ),
        ],
      ),
    ],
    const [
      (
        'İngilizcede “wind”. Beni göremezsin ama yaprakları oynatırım.',
        'rüzgâr',
        'yağmur|kar|güneş',
        '“Wind” rüzgâr demektir.',
      ),
      (
        'İngilizcede “bridge”. Suyun üstünden yürütürüm seni.',
        'köprü',
        'gemi|kayık|liman',
        '“Bridge” köprü demektir.',
      ),
      (
        'İngilizcede “clock”. Ellerim var ama alkışlayamam.',
        'saat',
        'eldiven|kukla|ayna',
        '“Clock” duvar saatidir. Akrep ve yelkovana İngilizcede “hands” denir.',
      ),
      (
        'İngilizcede “tomorrow”. Hep gelirim derim, gelince adım değişir.',
        'yarın',
        'dün|bugün|sabah',
        '“Tomorrow” yarın demektir. Gelince bugün olur.',
      ),
      (
        'İngilizcede “candle”. Yandıkça kısalırım.',
        'mum',
        'kalem|sabun|lamba',
        '“Candle” mum demektir.',
      ),
    ],
  ),
  _castle(
    7,
    'Tercüman Kulesi',
    'Kişilik, Spor ve Yabani Hayat',
    [
      ..._english(
        'e7-people',
        'İngilizce: görünüş ve kişilik',
        const [
          (
            'generous',
            'cömert',
            'She is ___. She always shares her money and '
                'food.',
          ),
          ('stubborn', 'inatçı', 'He is ___. He never changes his mind.'),
          (
            'honest',
            'dürüst',
            'You can believe her. She is ___ and tells the '
                'truth.',
          ),
          ('punctual', 'dakik', 'He is ___. He is never late.'),
          ('selfish', 'bencil', 'He is ___. He thinks only of himself.'),
          ('clumsy', 'sakar', 'I am ___. I always drop and break things.'),
          (
            'hardworking',
            'çalışkan',
            'She is ___. She studies for hours every '
                'day.',
          ),
        ],
        const [
          (
            '— What does he look like?\n— ___',
            'He is tall and slim.',
            'He is honest.|He likes chess.|He is at school.',
            '“Look like” dış görünüşü sorar.',
          ),
          (
            'Selin is 1.50 m. Defne is 1.62 m.\nWhich is true?',
            'Defne is taller than Selin.',
            'Selin is taller than Defne.|They are the same height.|Defne is '
                'shorter than Selin.',
            '“Taller than” daha uzun demektir.',
          ),
          (
            'A car is ___ than a bike.',
            'more expensive',
            'expensive|most expensive|expensiver',
            'Uzun sıfatlarda karşılaştırma “more” ile yapılır.',
          ),
          (
            '— What is she like?\n— ___',
            'She is kind and helpful.',
            'She likes ice cream.|She has curly hair.|She is in the garden.',
            '“What is she like” kişiliği sorar.',
          ),
          (
            'He has got ___ hair.',
            'short curly',
            'curly and tall|slim|short old',
            'Saçı anlatırken önce uzunluk, sonra biçim söylenir.',
          ),
          (
            'My exam was bad, but yours was worse.\nWhose exam was better?',
            'Mine was better.',
            'Yours was better.|They were the same.|Nobody had an exam.',
            '“Worse” daha kötü demektir. Benimki daha iyiymiş.',
          ),
          (
            'Ömer never says “please”. He shouts at people. He is ___.',
            'rude',
            'polite|shy|cheerful',
            '“Rude” kaba demektir.',
          ),
        ],
      ),
      ..._english(
        'e7-sport',
        'İngilizce: spor ve sıklık',
        const [
          ('always', 'her zaman', 'I ___ brush my teeth: seven days a week.'),
          ('never', 'hiçbir zaman', 'He hates running. He ___ runs.'),
          ('team', 'takım', 'There are eleven players in a football ___.'),
          ('beat', 'yenmek', 'We scored more, so we can ___ them.'),
          (
            'train',
            'antrenman yapmak',
            'Swimmers ___ hard with their coach '
                'before the race.',
          ),
          ('medal', 'madalya', 'The winner got a gold ___.'),
          ('referee', 'hakem', 'The ___ showed a red card.'),
        ],
        const [
          (
            '— How often do you play tennis?\n— ___',
            'Twice a week.',
            'At the club.|With my cousin.|In 2019.',
            '“How often” ne sıklıkla demektir.',
          ),
          (
            'Pazartesi, çarşamba ve cuma yüzüyorsun.',
            'I swim three times a week.',
            'I swim once a week.|I never swim.|I swim every day.',
            '“Three times a week” haftada üç kez demektir.',
          ),
          (
            'She ___ a gold medal last year.',
            'won',
            'wins|win|winning',
            '“Last year” geçmiştir. “Win” geçmişte “won” olur.',
          ),
          (
            '— Did you watch the match?\n— No, I ___.',
            'didn’t',
            'don’t|wasn’t|can’t',
            '“Did” sorusuna “didn’t” ile olumsuz yanıt verilir.',
          ),
          (
            'You ___ drink water after sport. It is good for you.',
            'should',
            'shouldn’t|can’t|didn’t',
            '“Should” öğüt verir: içmelisin.',
          ),
          (
            'Naim was born in 1967. He lifted weights and won many medals.\nWhat '
                'was his sport?',
            'Weightlifting',
            'Swimming|Basketball|Archery',
            '“Lift weights” halter kaldırmak demektir.',
          ),
          (
            'I ___ late for training, but yesterday I was late.',
            'am rarely',
            'am always|always|was never',
            '“Rarely” nadiren demektir.',
          ),
        ],
      ),
      ..._english(
        'e7-wild',
        'İngilizce: yabani hayat ve çevre',
        const [
          (
            'endangered',
            'soyu tükenmekte olan',
            'There are only a few of them '
                'left. They are ___.',
          ),
          ('protect', 'korumak', 'We must ___ animals from hunters.'),
          ('hunt', 'avlamak', 'Lions ___ other animals for food.'),
          ('desert', 'çöl', 'Camels live in the ___. It is dry and sandy.'),
          (
            'recycle',
            'geri dönüştürmek',
            'We ___ old paper to make new paper.',
          ),
          ('waste', 'israf etmek', 'Turn off the tap! Don’t ___ water.'),
          ('plant', 'dikmek', 'Let’s ___ a tree in the garden.'),
        ],
        const [
          (
            'Dinosaurs ___ millions of years ago.',
            'lived',
            'live|are living|lives',
            '“Ago” geçmiş zamanı gösterir.',
          ),
          (
            'We ___ throw rubbish into the sea. Fish eat it.',
            'shouldn’t',
            'should|must|can',
            '“Shouldn’t” yapmamalıyız demektir.',
          ),
          (
            '— Why are pandas in danger?\n— ___ people cut down their forests.',
            'Because',
            'So|But|And',
            '“Why” sorusuna “because” ile yanıt verilir.',
          ),
          (
            'Which one saves energy?',
            'Turning off the lights',
            'Leaving the TV on|Opening the fridge|Taking a long shower',
            'Işığı kapatmak enerji tasarrufudur.',
          ),
          (
            'Caretta carettas lay their eggs on the beach at night. Lights '
                'confuse the babies.\nWhat should we do?',
            'Turn off the beach lights',
            'Take the eggs home|Play loud music|Light a big fire',
            'Işık yavruların yönünü şaşırtır.',
          ),
          (
            'A cheetah is ___ animal on land.',
            'the fastest',
            'faster|fast|the most fast',
            '“The fastest” en hızlı demektir.',
          ),
          (
            'There ___ many tigers a hundred years ago.',
            'were',
            'was|are|is',
            'Geçmişte çoğul bir varlık “were” ile anlatılır.',
          ),
        ],
      ),
    ],
    const [
      (
        'İngilizcede “shadow”. Peşinden gelirim ama hiç ses çıkarmam.',
        'gölge',
        'yankı|köpek|rüzgâr',
        '“Shadow” gölge demektir.',
      ),
      (
        'İngilizcede “echo”. Dağa ne dersen sana onu söylerim.',
        'yankı',
        'gölge|ayna|çan',
        '“Echo” yankı demektir.',
      ),
      (
        'İngilizcede “promise”. Verilirim ama elle tutulmam. Tutulmazsam '
            'kırılırım.',
        'söz',
        'bardak|ödül|para',
        '“Promise” verilen sözdür.',
      ),
      (
        'İngilizcede “silence”. Adımı söylersen yok olurum.',
        'sessizlik',
        'karanlık|uyku|sis',
        '“Silence” sessizlik demektir. Konuşunca bozulur.',
      ),
      (
        'İngilizcede “needle”. Bir gözüm var ama göremem.',
        'iğne',
        'düğme|makas|iplik',
        '“Needle” iğne demektir. İpin geçtiği deliğe göz denir.',
      ),
    ],
  ),
  _castle(
    8,
    'Elçi Kulesi',
    'Arkadaşlık, Mutfak ve İletişim',
    [
      ..._english(
        'e8-friends',
        'İngilizce: arkadaşlık ve davet',
        const [
          ('invite', 'davet etmek', 'I want to ___ you to my party.'),
          (
            'accept',
            'kabul etmek',
            'Thanks! I ___ your invitation. I’ll be '
                'there.',
          ),
          (
            'refuse',
            'geri çevirmek',
            'I’m busy, so I must ___ your offer. '
                'Sorry!',
          ),
          ('trust', 'güvenmek', 'I ___ my best friend. She keeps my secrets.'),
          ('argue', 'tartışmak', 'They shout at each other. They always ___.'),
          (
            'apologise',
            'özür dilemek',
            'It was my mistake. I want to ___ to '
                'you.',
          ),
          (
            'support',
            'destek olmak',
            'True friends ___ you on hard days and '
                'help you.',
          ),
        ],
        const [
          (
            '— Would you like to come to the cinema?\n— ___ I have an exam '
                'tomorrow.',
            'I’d love to, but I can’t.',
            'Yes, I’d love to.|That sounds great!|Sure, why not?',
            'Yarın sınavı var, bu yüzden kibarca geri çeviriyor.',
          ),
          (
            '— Shall we meet at six?\n— ___ See you there.',
            'Sounds good!',
            'Sorry, I’m busy.|I’m afraid I can’t.|No, thanks.',
            '“See you there” orada görüşürüz demektir, yani kabul ediyor.',
          ),
          (
            'Hangisi bir davettir?',
            'Would you like to join us?',
            'What did you do yesterday?|How tall are you?|Who called you?',
            '“Would you like to…” ister miydin demektir.',
          ),
          (
            'Mert and I get on well with each other.\nWhat does it mean?',
            'We have a good relationship.',
            'We argue all the time.|We are in the same bus.|We don’t know each '
                'other.',
            '“Get on well” iyi anlaşmak demektir.',
          ),
          (
            'Party! Saturday, 5 p.m. My house. Bring your music.\nWhat is NOT in '
                'the invitation?',
            'The reason for the party',
            'The day|The time|The place',
            'Gün, saat ve yer yazıyor. Neden kutlandığı yazmıyor.',
          ),
          (
            'A good friend ___ behind your back.',
            'never talks',
            'always talks|usually talks|often talks',
            '“Behind your back” arkandan demektir.',
          ),
          (
            'Ela can keep a secret and always tells the truth.\nEla is ___.',
            'reliable and honest',
            'selfish and rude|lazy and jealous|stubborn and shy',
            '“Reliable” güvenilir, “honest” dürüst demektir.',
          ),
        ],
      ),
      ..._english(
        'e8-kitchen',
        'İngilizce: mutfakta',
        const [
          ('boil', 'kaynatmak', '___ the water at 100 degrees for the tea.'),
          (
            'chop',
            'doğramak',
            '___ the onions into small pieces with a knife.',
          ),
          ('peel', 'kabuğunu soymak', '___ the banana before you eat it.'),
          ('pour', 'dökmek', '___ the milk into the glass.'),
          (
            'bake',
            'fırında pişirmek',
            '___ the cake in the oven for forty '
                'minutes.',
          ),
          (
            'mix',
            'karıştırmak',
            '___ the eggs and the flour together with a '
                'spoon.',
          ),
          ('taste', 'tadına bakmak', '___ the soup. Is it salty enough?'),
        ],
        const [
          (
            'Omlet yapıyoruz. İlk adım hangisi?',
            'First, break the eggs.',
            'Finally, eat the omelette.|Then, cook the eggs.|After that, serve '
                'it.',
            '“First” önce demektir. İşe yumurtaları kırarak başlarız.',
          ),
          (
            'First, boil the water. ___, add the pasta. Finally, add the sauce.',
            'Then',
            'Before|Because|But',
            '“Then” sonra demektir.',
          ),
          (
            '— How do you make tea?\n— ___',
            'First, I boil some water.',
            'I like tea very much.|It is on the table.|I drink it every day.',
            '“How” yapılışını sorar.',
          ),
          (
            'I prefer fruit ___ chocolate.',
            'to',
            'than|from|for',
            '“Prefer A to B” A’yı B’ye yeğlemek demektir.',
          ),
          (
            'How ___ sugar do we need?',
            'much',
            'many|often|old',
            'Sayılamayan adlarla “much” kullanılır.',
          ),
          (
            'You need three eggs, a cup of milk and some flour.\nThese are the '
                '___.',
            'ingredients',
            'plates|cooks|steps',
            '“Ingredients” malzemeler demektir.',
          ),
          (
            'The soup is too hot. What should you do?',
            'Wait for a few minutes',
            'Drink it quickly|Put it in the oven|Boil it again',
            'Çok sıcaksa biraz beklemek gerekir.',
          ),
        ],
      ),
      ..._english(
        'e8-online',
        'İngilizce: internet ve telefon',
        const [
          (
            'download',
            'indirmek',
            'You can ___ this game from the internet to '
                'your phone.',
          ),
          (
            'password',
            'şifre',
            'Never share your ___ with anyone. It is '
                'secret.',
          ),
          (
            'search',
            'arama yapmak',
            'I ___ the web when I look for '
                'information.',
          ),
          (
            'hang up',
            'telefonu kapatmak',
            'Goodbye! I must ___ the phone now.',
          ),
          ('attachment', 'ek dosya', 'I sent the photo as an ___ to my email.'),
          (
            'screen',
            'ekran',
            'My eyes hurt because I look at the ___ all day.',
          ),
          ('comment', 'yorum', 'She wrote a nice ___ under my photo.'),
        ],
        const [
          (
            '— Hello, may I speak to Deniz?\n— ___ I’ll call her.',
            'Hold on, please.',
            'Wrong number.|She isn’t here.|Goodbye.',
            '“Hold on” hatta kalın, bekleyin demektir.',
          ),
          (
            '— Can I speak to Ali?\n— He isn’t in. ___',
            'Would you like to leave a message?',
            'He is speaking.|I am Ali.|How old is he?',
            'Ali yok, not bırakmak ister misiniz diye soruyor.',
          ),
          (
            'Tanımadığın biri internette adresini istiyor. Ne yaparsın?',
            'I don’t share it.',
            'I send my address.|I invite him home.|I give my password.',
            'Kişisel bilgiler yabancılarla paylaşılmaz.',
          ),
          (
            'I can’t hear you. ___',
            'Can you repeat that, please?',
            'Can you be quiet, please?|I hear you very well.|Nice to meet you.',
            '“Repeat” tekrarlamak demektir.',
          ),
          (
            'I ___ use the internet for homework, about five days a week.',
            'usually',
            'never|hardly ever|rarely',
            '“Usually” genellikle demektir.',
          ),
          (
            'Emre checks his phone every five minutes. He can’t sleep without '
                'it.\nEmre is ___.',
            'an internet addict',
            'a good sleeper|a phone seller|an early bird',
            '“Addict” bağımlı demektir.',
          ),
          (
            'I will call you ___ tomorrow evening.',
            'back',
            'up on|off|down',
            '“Call back” geri aramak demektir.',
          ),
        ],
      ),
    ],
    const [
      (
        'İngilizcede “language”. Komşunla aramda köprü kurarım.',
        'dil',
        'duvar|kapı|yol',
        '“Language” dil demektir.',
      ),
      (
        'İngilizcede “secret”. Beni paylaşırsan artık ben değilim.',
        'sır',
        'ekmek|oyun|haber',
        '“Secret” sır demektir. Paylaşılınca sır olmaktan çıkar.',
      ),
      (
        'İngilizcede “future”. Hep önündeyim ama beni göremezsin.',
        'gelecek',
        'geçmiş|burun|gölge',
        '“Future” gelecek demektir.',
      ),
      (
        'İngilizcede “stamp”. Köşede dururum ama dünyayı gezerim.',
        'pul',
        'zarf|mektup|bavul',
        '“Stamp” pul demektir. Zarfın köşesine yapıştırılır.',
      ),
      (
        'İngilizcede “towel”. Kuruttukça ıslanırım.',
        'havlu',
        'sünger|sabun|güneş',
        '“Towel” havlu demektir.',
      ),
    ],
  ),
];
