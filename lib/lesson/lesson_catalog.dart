import 'lesson_question.dart';

class LessonText {
  const LessonText({required this.de, required this.en});

  final String de;
  final String en;
}

class LessonVocabulary {
  const LessonVocabulary({
    required this.id,
    required this.german,
    required this.english,
    this.article,
    this.example,
  });

  final String id;
  final String german;
  final String english;
  final String? article;
  final LessonText? example;
}

class LessonDialogueLine {
  const LessonDialogueLine({required this.speaker, required this.text});

  final String speaker;
  final LessonText text;
}

class LessonContent {
  LessonContent({
    required this.id,
    required this.title,
    required this.goal,
    required this.teaching,
    required this.article,
    required this.grammar,
    required List<LessonDialogueLine> dialogue,
    required List<LessonVocabulary> vocabulary,
    required List<LessonQuestion> questions,
    this.imageAsset,
  }) : dialogue = List.unmodifiable(dialogue),
       vocabulary = List.unmodifiable(vocabulary),
       questions = List.unmodifiable(questions);

  final String id;
  final LessonText title;
  final LessonText goal;
  final LessonText teaching;
  final LessonText article;
  final LessonText grammar;
  final List<LessonDialogueLine> dialogue;
  final List<LessonVocabulary> vocabulary;
  final List<LessonQuestion> questions;
  final String? imageAsset;
}

class LessonCatalog {
  LessonCatalog._();

  /// Contextual glosses for the words used in the teaching dialogues.
  static const dialogueGlosses = <String, String>{
    'hallo': 'hello',
    'ben': 'Ben',
    'guten': 'good',
    'tag': 'day',
    'mia': 'Mia',
    'tschüss': 'goodbye',
    'bis': 'until',
    'bald': 'soon',
    'ich': 'I',
    'heiße': 'am called',
    'sam': 'Sam',
    'wie': 'how',
    'heißt': 'are called',
    'du': 'you',
    'lea': 'Lea',
    'freut': 'pleases',
    'mich': 'me',
    'auch': 'too',
    'möchte': 'would like',
    'einen': 'a',
    'kaffee': 'coffee',
    'bitte': 'please',
    'und': 'and',
    'ein': 'a',
    'wasser': 'water',
    'ja': 'yes',
    'viel': 'much',
    'kostet': 'costs',
    'der': 'the',
    'schal': 'scarf',
    'zwanzig': 'twenty',
    'euro': 'euros',
    'danke': 'thank you',
    'nehme': 'take',
    'ihn': 'it',
    'wo': 'where',
    'ist': 'is',
    'die': 'the',
    'apotheke': 'pharmacy',
    'gehen': 'go',
    'sie': 'you (formal)',
    'geradeaus': 'straight ahead',
    'dann': 'then',
    'links': 'left',
    'vielen': 'many',
    'dank': 'thanks',
  };

  static final Map<String, LessonContent> byId = Map.unmodifiable({
    for (final lesson in lessons) lesson.id: lesson,
  });

  static LessonContent? find(String id) => byId[id];

  static final List<LessonContent> lessons = List.unmodifiable([
    LessonContent(
      id: 'hello',
      title: const LessonText(de: 'Hallo sagen', en: 'Say hello'),
      goal: const LessonText(
        de: 'Begrüße jemanden und verabschiede dich.',
        en: 'Greet someone and say goodbye.',
      ),
      teaching: const LessonText(
        de: 'Im Deutschen kannst du mit „Hallo“ oder „Guten Tag“ begrüßen. „Tschüss“ ist eine freundliche Verabschiedung.',
        en: 'In German, greet someone with “Hallo” or “Guten Tag”. “Tschüss” is a friendly way to say goodbye.',
      ),
      article: const LessonText(
        de: 'Mia kommt in den Park. „Hallo, Ben!“ sagt sie. Ben antwortet: „Guten Tag, Mia!“ Nach dem Gespräch sagt Mia: „Tschüss!“ Ben winkt und sagt: „Bis bald!“',
        en: 'Mia arrives at the park. “Hello, Ben!” she says. Ben replies, “Good day, Mia!” After their conversation, Mia says, “Bye!” Ben waves and says, “See you soon!”',
      ),
      grammar: const LessonText(
        de: '„Guten Morgen“, „Guten Tag“ und „Guten Abend“ passen zur Tageszeit. „Hallo“ und „Tschüss“ funktionieren informell.',
        en: '“Guten Morgen”, “Guten Tag” and “Guten Abend” match the time of day. “Hallo” and “Tschüss” are informal.',
      ),
      dialogue: const [
        LessonDialogueLine(
          speaker: 'Mia',
          text: LessonText(de: 'Hallo, Ben!', en: 'Hello, Ben!'),
        ),
        LessonDialogueLine(
          speaker: 'Ben',
          text: LessonText(de: 'Guten Tag, Mia!', en: 'Good day, Mia!'),
        ),
        LessonDialogueLine(
          speaker: 'Mia',
          text: LessonText(de: 'Tschüss! Bis bald!', en: 'Bye! See you soon!'),
        ),
      ],
      vocabulary: const [
        LessonVocabulary(id: 'hallo', german: 'Hallo', english: 'hello'),
        LessonVocabulary(
          id: 'guten-tag',
          german: 'Guten Tag',
          english: 'good day',
        ),
        LessonVocabulary(id: 'tschuss', german: 'Tschüss', english: 'bye'),
        LessonVocabulary(
          id: 'bis-bald',
          german: 'Bis bald',
          english: 'see you soon',
        ),
      ],
      questions: [
        LessonQuestion(
          id: 'hello-teach',
          type: LessonQuestionType.teaching,
          prompt: 'Greet someone with Hallo.',
          acceptedAnswers: ['Hallo'],
        ),
        LessonQuestion(
          id: 'hello-reading',
          type: LessonQuestionType.choice,
          prompt: 'Wie verabschiedet sich Mia?',
          choices: ['Guten Morgen', 'Tschüss', 'Guten Tag'],
          acceptedAnswers: ['Tschüss'],
          explanation: 'Mia sagt „Tschüss“. / Mia says “Bye.”',
        ),
        LessonQuestion(
          id: 'hello-written',
          type: LessonQuestionType.written,
          prompt: 'Translate “See you soon” into German.',
          acceptedAnswers: ['Bis bald', 'bis bald'],
        ),
        LessonQuestion(
          id: 'hello-listening',
          type: LessonQuestionType.listening,
          prompt: 'Listen and choose the greeting. / Hör zu und wähle die Begrüßung.',
          audioId: 'Guten Tag! Wie geht es dir?',
          choices: ['Guten Tag!', 'Tschüss!', 'Gute Nacht!'],
          acceptedAnswers: ['Guten Tag!'],
        ),
        LessonQuestion(
          id: 'hello-bank',
          type: LessonQuestionType.wordBank,
          prompt: 'Build: “Good day, Mia!”',
          choices: ['Guten', 'Tag,', 'Mia!'],
          acceptedAnswers: ['Guten Tag, Mia!'],
        ),
      ],
    ),
    LessonContent(
      id: 'introduce-yourself',
      title: const LessonText(de: 'Stell dich vor', en: 'Introduce yourself'),
      goal: const LessonText(
        de: 'Sag deinen Namen und frage nach dem Namen.',
        en: 'Say your name and ask someone’s name.',
      ),
      teaching: const LessonText(
        de: '„Ich heiße …“ bedeutet “My name is …”. Frage freundlich: „Wie heißt du?“',
        en: '“Ich heiße …” means “My name is …”. Ask politely: “Wie heißt du?”',
      ),
      article: const LessonText(
        de: 'Sam trifft Lea im Sprachkurs. Sam sagt: „Hallo, ich heiße Sam. Wie heißt du?“ Lea antwortet: „Ich heiße Lea. Freut mich!“ Sam sagt: „Freut mich auch.“',
        en: 'Sam meets Lea in language class. Sam says, “Hello, my name is Sam. What is your name?” Lea replies, “My name is Lea. Nice to meet you!” Sam says, “Nice to meet you too.”',
      ),
      grammar: const LessonText(
        de: 'Bei „ich“ wird heißen zu „heiße“: Ich heiße Sam. Bei „du“ fragst du: Wie heißt du?',
        en: 'With “ich”, heißen becomes “heiße”: Ich heiße Sam. With “du”, ask: Wie heißt du?',
      ),
      dialogue: const [
        LessonDialogueLine(
          speaker: 'Sam',
          text: LessonText(
            de: 'Ich heiße Sam. Wie heißt du?',
            en: 'My name is Sam. What is your name?',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Lea',
          text: LessonText(
            de: 'Ich heiße Lea. Freut mich!',
            en: 'My name is Lea. Nice to meet you!',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Sam',
          text: LessonText(de: 'Freut mich auch.', en: 'Nice to meet you too.'),
        ),
      ],
      vocabulary: const [
        LessonVocabulary(id: 'ich', german: 'ich', english: 'I'),
        LessonVocabulary(
          id: 'heissen',
          german: 'heißen',
          english: 'to be called',
        ),
        LessonVocabulary(
          id: 'wie-heisst-du',
          german: 'Wie heißt du?',
          english: 'What is your name?',
        ),
        LessonVocabulary(
          id: 'freut-mich',
          german: 'Freut mich',
          english: 'Nice to meet you',
        ),
      ],
      questions: [
        LessonQuestion(
          id: 'intro-teach',
          type: LessonQuestionType.teaching,
          prompt: 'Say “My name is Lea” in German.',
          acceptedAnswers: ['Ich heiße Lea.', 'Ich heiße Lea'],
        ),
        LessonQuestion(
          id: 'intro-reading',
          type: LessonQuestionType.choice,
          prompt: 'Wie heißt die neue Person?',
          choices: ['Sam', 'Lea', 'Mia'],
          acceptedAnswers: ['Lea'],
        ),
        LessonQuestion(
          id: 'intro-written',
          type: LessonQuestionType.written,
          prompt: 'Translate “What is your name?”',
          acceptedAnswers: ['Wie heißt du?', 'Wie heisst du?'],
        ),
        LessonQuestion(
          id: 'intro-listening',
          type: LessonQuestionType.listening,
          prompt: 'Listen and choose the name. / Hör zu und wähle den Namen.',
          audioId: 'Ich heiße Lea.',
          choices: ['Sam', 'Lea', 'Mia'],
          acceptedAnswers: ['Lea'],
        ),
        LessonQuestion(
          id: 'intro-bank',
          type: LessonQuestionType.wordBank,
          prompt: 'Build: “My name is Sam.”',
          choices: ['Ich', 'heiße', 'Sam.'],
          acceptedAnswers: ['Ich heiße Sam.'],
        ),
      ],
    ),
    LessonContent(
      id: 'cafe',
      title: const LessonText(de: 'Im Café bestellen', en: 'At a café'),
      goal: const LessonText(
        de: 'Bestelle ein Getränk und bedanke dich.',
        en: 'Order a drink and say thank you.',
      ),
      teaching: const LessonText(
        de: 'Bestelle höflich mit „Ich möchte bitte …“. Getränke stehen oft mit einem unbestimmten Artikel: einen Kaffee, einen Tee.',
        en: 'A guest asks for coffee. The server offers water too.',
      ),
      article: const LessonText(
        de: 'Nora geht in ein Café. Sie sagt: „Ich möchte einen Kaffee, bitte.“ Der Kellner fragt: „Und ein Wasser?“ Nora antwortet: „Ja, bitte.“',
        en: 'Nora goes into a café. She says, “I would like a coffee, please.” The server asks, “And some water?” Nora replies, “Yes, please.”',
      ),
      grammar: const LessonText(
        de: 'Bei „möchte“ steht die Sache, die du bestellst, danach: Ich möchte einen Tee. „Bitte“ macht die Bitte höflich.',
        en: 'After “möchte”, put the item you want: Ich möchte einen Tee. “Bitte” makes the request polite.',
      ),
      dialogue: const [
        LessonDialogueLine(
          speaker: 'Nora',
          text: LessonText(
            de: 'Ich möchte einen Kaffee, bitte.',
            en: 'I would like a coffee, please.',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Kellner',
          text: LessonText(de: 'Und ein Wasser?', en: 'And some water?'),
        ),
        LessonDialogueLine(
          speaker: 'Nora',
          text: LessonText(de: 'Ja, bitte.', en: 'Yes, please.'),
        ),
      ],
      vocabulary: const [
        LessonVocabulary(
          id: 'kaffee',
          german: 'Kaffee',
          english: 'coffee',
          article: 'der',
          example: LessonText(de: 'einen Kaffee', en: 'a coffee'),
        ),
        LessonVocabulary(
          id: 'tee',
          german: 'Tee',
          english: 'tea',
          article: 'der',
          example: LessonText(de: 'einen Tee', en: 'a tea'),
        ),
        LessonVocabulary(
          id: 'wasser',
          german: 'Wasser',
          english: 'water',
          article: 'das',
          example: LessonText(de: 'ein Wasser', en: 'a water'),
        ),
        LessonVocabulary(id: 'bitte', german: 'bitte', english: 'please'),
        LessonVocabulary(id: 'danke', german: 'danke', english: 'thank you'),
      ],
      questions: [
        LessonQuestion(
          id: 'cafe-teach',
          type: LessonQuestionType.teaching,
          prompt:
              'Bestelle ein Getränk auf Deutsch. / Order a drink in German.',
          acceptedAnswers: [
            'Ich möchte bitte einen Kaffee.',
            'Ich möchte einen Kaffee, bitte.',
          ],
        ),
        LessonQuestion(
          id: 'cafe-reading',
          type: LessonQuestionType.choice,
          prompt: 'Was bestellt der Gast? / What did the guest order?',
          choices: ['Kaffee und Wasser', 'Nur Kaffee', 'Tee und Wasser'],
          acceptedAnswers: ['Kaffee und Wasser'],
          explanation: 'Nora bestellt Kaffee, und der Kellner bietet Wasser an. / Nora asks for coffee, and the waiter offers water.',
        ),
        LessonQuestion(
          id: 'cafe-written',
          type: LessonQuestionType.written,
          prompt: 'Translate “No, thank you.”',
          acceptedAnswers: ['Nein, danke.', 'Nein danke'],
        ),
        LessonQuestion(
          id: 'cafe-listening',
          type: LessonQuestionType.listening,
          prompt:
              'Listen and choose the drink. / Hör zu und wähle das Getränk.',
          audioId: 'Ich möchte bitte einen Tee.',
          choices: ['Einen Kaffee', 'Einen Tee', 'Ein Wasser'],
          acceptedAnswers: ['Einen Tee'],
        ),
        LessonQuestion(
          id: 'cafe-bank',
          type: LessonQuestionType.wordBank,
          prompt: 'Build: “I would like a tea, please.”',
          choices: ['Ich', 'möchte', 'bitte', 'einen', 'Tee.'],
          acceptedAnswers: [
            'Ich möchte bitte einen Tee.',
            'Ich möchte einen Tee, bitte.',
          ],
        ),
      ],
    ),
    LessonContent(
      id: 'shopping',
      title: const LessonText(
        de: 'Im Geschäft einkaufen',
        en: 'Shop in a store',
      ),
      goal: const LessonText(
        de: 'Frage nach einem Preis und nenne einen Artikel.',
        en: 'Ask a price and name an item.',
      ),
      teaching: const LessonText(
        de: 'Frage „Wie viel kostet …?“ für einen Preis. „Ich suche …“ hilft dir, einen Artikel zu nennen.',
        en: 'Ask “Wie viel kostet …?” for a price. “Ich suche …” helps you name an item.',
      ),
      article: const LessonText(
        de: 'Omar ist in einem kleinen Geschäft. Er fragt: „Entschuldigung, wie viel kostet der Schal?“ Die Verkäuferin sagt: „Zwanzig Euro.“ Omar antwortet: „Danke. Ich nehme ihn.“',
        en: 'Omar is in a small shop. He asks, “Excuse me, how much is the scarf?” The shop assistant says, “Twenty euros.” Omar replies, “Thank you. I’ll take it.”',
      ),
      grammar: const LessonText(
        de: '„Wie viel kostet“ steht vor einem einzelnen Gegenstand: Wie viel kostet der Schal? „Ich nehme …“ bedeutet, dass du ihn kaufst.',
        en: '“Wie viel kostet” comes before one item: Wie viel kostet der Schal? “Ich nehme …” means you will buy it.',
      ),
      dialogue: const [
        LessonDialogueLine(
          speaker: 'Omar',
          text: LessonText(
            de: 'Wie viel kostet der Schal?',
            en: 'How much is the scarf?',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Verkäuferin',
          text: LessonText(de: 'Zwanzig Euro.', en: 'Twenty euros.'),
        ),
        LessonDialogueLine(
          speaker: 'Omar',
          text: LessonText(
            de: 'Danke. Ich nehme ihn.',
            en: 'Thanks. I’ll take it.',
          ),
        ),
      ],
      vocabulary: const [
        LessonVocabulary(
          id: 'schal',
          german: 'Schal',
          english: 'scarf',
          article: 'der',
        ),
        LessonVocabulary(
          id: 'tasche',
          german: 'Tasche',
          english: 'bag',
          article: 'die',
        ),
        LessonVocabulary(
          id: 'hemd',
          german: 'Hemd',
          english: 'shirt',
          article: 'das',
        ),
        LessonVocabulary(id: 'kosten', german: 'kosten', english: 'to cost'),
        LessonVocabulary(
          id: 'euro',
          german: 'Euro',
          english: 'euro',
          article: 'der',
        ),
      ],
      questions: [
        LessonQuestion(
          id: 'shopping-teach',
          type: LessonQuestionType.teaching,
          prompt: 'Ask “How much is the bag?” in German.',
          acceptedAnswers: [
            'Wie viel kostet die Tasche?',
            'Was kostet die Tasche?',
          ],
        ),
        LessonQuestion(
          id: 'shopping-reading',
          type: LessonQuestionType.choice,
          prompt: 'Wie viel kostet der Schal?',
          choices: ['Zehn Euro', 'Zwanzig Euro', 'Dreißig Euro'],
          acceptedAnswers: ['Zwanzig Euro'],
        ),
        LessonQuestion(
          id: 'shopping-written',
          type: LessonQuestionType.written,
          prompt: 'Translate “I’ll take it” (the scarf).',
          acceptedAnswers: ['Ich nehme ihn.', 'Ich nehme ihn'],
        ),
        LessonQuestion(
          id: 'shopping-listening',
          type: LessonQuestionType.listening,
          prompt: 'Listen and choose the price. / Hör zu und wähle den Preis.',
          audioId: 'Der Schal kostet zwanzig Euro.',
          choices: ['Zehn Euro', 'Zwanzig Euro', 'Dreißig Euro'],
          acceptedAnswers: ['Zwanzig Euro'],
        ),
        LessonQuestion(
          id: 'shopping-bank',
          type: LessonQuestionType.wordBank,
          prompt: 'Build: “How much does the shirt cost?”',
          choices: ['Wie', 'viel', 'kostet', 'das', 'Hemd?'],
          acceptedAnswers: ['Wie viel kostet das Hemd?'],
        ),
      ],
    ),
    LessonContent(
      id: 'finding-your-way',
      title: const LessonText(
        de: 'Nach dem Weg fragen',
        en: 'Ask for directions',
      ),
      goal: const LessonText(
        de: 'Frage nach einem Ort und verstehe eine einfache Wegbeschreibung.',
        en: 'Ask for a place and understand simple directions.',
      ),
      teaching: const LessonText(
        de: 'Beginne höflich mit „Entschuldigung“. Frage „Wo ist …?“ und achte auf Richtungen wie links, rechts und geradeaus.',
        en: 'Begin politely with “Entschuldigung”. Ask “Wo ist …?” and listen for directions such as left, right and straight ahead.',
      ),
      article: const LessonText(
        de: 'Lina steht am Bahnhof. Sie fragt: „Entschuldigung, wo ist die Apotheke?“ Ein Mann sagt: „Gehen Sie geradeaus und dann links.“ Lina bedankt sich: „Vielen Dank!“',
        en: 'Lina is at the station. She asks, “Excuse me, where is the pharmacy?” A man says, “Go straight ahead and then left.” Lina says, “Thank you very much!”',
      ),
      grammar: const LessonText(
        de: '„Wo ist …?“ fragt nach einem Ort. Höfliche Wegbeschreibungen verwenden oft „Gehen Sie …“; „du“ wird hier nicht benötigt.',
        en: '“Wo ist …?” asks for a place. Polite directions often use “Gehen Sie …”; you do not need “du” here.',
      ),
      dialogue: const [
        LessonDialogueLine(
          speaker: 'Lina',
          text: LessonText(
            de: 'Wo ist die Apotheke?',
            en: 'Where is the pharmacy?',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Mann',
          text: LessonText(
            de: 'Gehen Sie geradeaus und dann links.',
            en: 'Go straight ahead and then left.',
          ),
        ),
        LessonDialogueLine(
          speaker: 'Lina',
          text: LessonText(de: 'Vielen Dank!', en: 'Thank you very much!'),
        ),
      ],
      vocabulary: const [
        LessonVocabulary(
          id: 'apotheke',
          german: 'Apotheke',
          english: 'pharmacy',
          article: 'die',
        ),
        LessonVocabulary(
          id: 'bahnhof',
          german: 'Bahnhof',
          english: 'station',
          article: 'der',
        ),
        LessonVocabulary(id: 'links', german: 'links', english: 'left'),
        LessonVocabulary(id: 'rechts', german: 'rechts', english: 'right'),
        LessonVocabulary(
          id: 'geradeaus',
          german: 'geradeaus',
          english: 'straight ahead',
        ),
      ],
      questions: [
        LessonQuestion(
          id: 'way-teach',
          type: LessonQuestionType.teaching,
          prompt: 'Ask “Where is the station?” in German.',
          acceptedAnswers: ['Wo ist der Bahnhof?'],
        ),
        LessonQuestion(
          id: 'way-reading',
          type: LessonQuestionType.choice,
          prompt: 'Wohin soll Lina zuerst gehen?',
          choices: ['Nach rechts', 'Geradeaus', 'Nach links'],
          acceptedAnswers: ['Geradeaus'],
        ),
        LessonQuestion(
          id: 'way-written',
          type: LessonQuestionType.written,
          prompt: 'Translate “Then left.”',
          acceptedAnswers: ['Dann links.', 'Dann nach links.'],
        ),
        LessonQuestion(
          id: 'way-listening',
          type: LessonQuestionType.listening,
          prompt: 'Listen and choose the direction. / Hör zu und wähle die Richtung.',
          audioId: 'Gehen Sie geradeaus und dann links.',
          choices: [
            'Nach rechts',
            'Geradeaus und dann links',
            'Nur nach links',
          ],
          acceptedAnswers: ['Geradeaus und dann links'],
        ),
        LessonQuestion(
          id: 'way-bank',
          type: LessonQuestionType.wordBank,
          prompt: 'Build: “Go straight ahead and then left.”',
          choices: ['Gehen', 'Sie', 'geradeaus', 'und', 'dann', 'links.'],
          acceptedAnswers: ['Gehen Sie geradeaus und dann links.'],
        ),
      ],
    ),
  ]);
}
