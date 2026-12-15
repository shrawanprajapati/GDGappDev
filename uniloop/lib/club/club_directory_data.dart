/// Local fallback for the club-admin preview.
///
/// The connected app reads the same records from Supabase. Keeping this small
/// snapshot in the Flutter bundle means the club portal can still be opened in
/// DEMO_MODE without pretending that local data is live or editable.
Map<String, dynamic> _directoryRow({
  required String id,
  required String name,
  required String description,
  required String theme,
  required String parentId,
  required String source,
  String? instagram,
  String? website,
}) => {
  'id': id,
  'council_id': parentId,
  'name': name,
  'description': description,
  'theme_id': theme,
  'events': <Map<String, dynamic>>[],
  'team': <Map<String, dynamic>>[],
  'highlights': <String>[],
  'links': <String, dynamic>{
    'source': source,
    'instagram': ?instagram,
    'website': ?website,
  },
  'revision': 1,
};

const _technicalSource = 'https://gymkhana.iiti.ac.in/technicals/clubs/';
const _culturalSource = 'https://gymkhana.iiti.ac.in/culturals/clubs/';
const _sportsSource = 'https://gymkhana.iiti.ac.in/sports/clubs/';

final List<Map<String, dynamic>> officialCouncilDirectory = [
  _directoryRow(
    id: 'iiti-presidential',
    name: 'Presidential Council',
    description:
        'The Presidential Council supports the student senate and coordinates institute-wide student leadership.',
    theme: 'network',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/',
  ),
  _directoryRow(
    id: 'iiti-technical',
    name: 'Science and Technology Council',
    description:
        'A community of science and technology enthusiasts exploring the unthinkable.',
    theme: 'circuit',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/technicals/clubs/',
  ),
  _directoryRow(
    id: 'iiti-cultural',
    name: 'Cultural Council',
    description:
        'A home for artistic expression, culture and community engagement across IIT Indore.',
    theme: 'stage',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/culturals/clubs/',
  ),
  _directoryRow(
    id: 'iiti-sports',
    name: 'Sports Council',
    description: 'The voice and face of the IIT Indore sports community.',
    theme: 'pitch',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/sports/clubs/',
  ),
  _directoryRow(
    id: 'iiti-academic',
    name: 'Academic Council',
    description:
        'Student-led academic and career support across the institute.',
    theme: 'terminal',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/',
  ),
  _directoryRow(
    id: 'iiti-association',
    name: 'Counselling Outreach and Alumni Council',
    description:
        'A bridge to counselling resources, outreach partners and the IIT Indore alumni network.',
    theme: 'bloom',
    parentId: '',
    source: 'https://gymkhana.iiti.ac.in/',
  ),
];

final List<Map<String, dynamic>> officialClubDirectory = [
  _directoryRow(
    id: 'iiti-astronomy',
    name: 'Astronomy Club',
    description:
        'Explore space and the night sky through observation, discussion and campus stargazing.',
    theme: 'orbit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/astronomyclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-aeromodelling',
    name: 'The Aeromodelling Club',
    description:
        'Design, build and fly aircraft while learning practical engineering and teamwork.',
    theme: 'circuit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/aeroclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-biocrats',
    name: 'Biocrats Club',
    description:
        'Explore biology, biotechnology and interdisciplinary science through hands-on learning.',
    theme: 'bloom',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/biocrats_iiti/',
  ),
  _directoryRow(
    id: 'iiti-cfa',
    name: 'CFA',
    description:
        'A technical community for finance, analytics and quantitative thinking.',
    theme: 'network',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/cfaclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-concreate',
    name: 'Concreate Club',
    description:
        'Build, experiment and solve real-world civil engineering and concrete challenges.',
    theme: 'circuit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/concreate_iiti/',
  ),
  _directoryRow(
    id: 'iiti-cynaptics',
    name: 'Cynaptics Club',
    description:
        'A community exploring artificial intelligence, machine learning and creative computing.',
    theme: 'terminal',
    parentId: 'iiti-technical',
    source: _technicalSource,
    website: 'https://cynaptics.vercel.app/',
  ),
  _directoryRow(
    id: 'iiti-electronics',
    name: 'Electronics Club',
    description:
        'Learn electronics, embedded systems and hardware through projects and workshops.',
    theme: 'circuit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/electronics_club_iiti/',
  ),
  _directoryRow(
    id: 'iiti-gdg',
    name: 'Google Developer Group',
    description:
        'Developers interested in Google technologies, workshops, hackathons, study jams and tech talks.',
    theme: 'pixel',
    parentId: 'iiti-technical',
    source: _technicalSource,
    website:
        'https://gdsc.community.dev/indian-institute-of-technology-indore-india/',
  ),
  _directoryRow(
    id: 'iiti-infinitrix',
    name: 'Infinitrix - The Math Club',
    description:
        'Make mathematics approachable through problem solving, talks and collaborative exploration.',
    theme: 'orbit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/math_club_iiti/',
  ),
  _directoryRow(
    id: 'iiti-ivdc',
    name: 'IVDC - Intelligent Vehicle Design Club',
    description:
        'Design intelligent vehicles and learn through applied mobility and engineering projects.',
    theme: 'circuit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/ivdc_iiti/',
  ),
  _directoryRow(
    id: 'iiti-metacryst',
    name: 'Metacryst Club',
    description:
        'Explore cybersecurity, computing and responsible technology practice.',
    theme: 'terminal',
    parentId: 'iiti-technical',
    source: _technicalSource,
    website: 'https://metacryst.iiti.ac.in/',
  ),
  _directoryRow(
    id: 'iiti-programming',
    name: 'The Programming Club',
    description:
        'Practice competitive programming, solve problems together and build software.',
    theme: 'terminal',
    parentId: 'iiti-technical',
    source: _technicalSource,
    website: 'https://progclub.iiti.ac.in/',
  ),
  _directoryRow(
    id: 'iiti-quantum-computing',
    name: 'Quantum Computing',
    description:
        'Learn the ideas and applications shaping the next generation of computation.',
    theme: 'orbit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/quantum_computing_iiti/',
  ),
  _directoryRow(
    id: 'iiti-robotics',
    name: 'Robotics Club',
    description:
        'Build robots and experiment with electronics, hardware and automation.',
    theme: 'circuit',
    parentId: 'iiti-technical',
    source: _technicalSource,
    instagram: 'https://www.instagram.com/roboticsclub_iitindore/',
  ),
  _directoryRow(
    id: 'iiti-aaina',
    name: 'Aaina Club',
    description:
        'Celebrate expression, performance and the many stories of campus life.',
    theme: 'stage',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/dramaticsclubiiti/',
  ),
  _directoryRow(
    id: 'iiti-avana',
    name: 'Avana Club',
    description:
        'Create spaces for cultural expression, collaboration and community.',
    theme: 'bloom',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/avana_iiti/',
  ),
  _directoryRow(
    id: 'iiti-cinephiles',
    name: 'Cinephiles',
    description:
        'Discuss, create and celebrate the art of cinema and visual storytelling.',
    theme: 'stage',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/cinephiles_iiti/',
  ),
  _directoryRow(
    id: 'iiti-d-alpha-crewz',
    name: "D' Alpha Crewz",
    description: 'Bring energy, movement and performance to campus events.',
    theme: 'motion',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/d_alphazcrew/',
  ),
  _directoryRow(
    id: 'iiti-debating',
    name: 'The Debating Society',
    description:
        'Build confidence, critical thinking and respectful public dialogue.',
    theme: 'network',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/debsociiti/',
  ),
  _directoryRow(
    id: 'iiti-ebsb',
    name: 'EBSB Club',
    description:
        'Create cultural exchange and celebrate the diversity of India.',
    theme: 'bloom',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/ebsbclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-gaming',
    name: 'Gaming Club',
    description:
        'Connect through games, strategy, competition and playful creativity.',
    theme: 'pixel',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/gamingclubiiti/',
  ),
  _directoryRow(
    id: 'iiti-kalakriti',
    name: 'Kalakriti Club',
    description:
        'Explore visual art, craft and creative practice across campus.',
    theme: 'bloom',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/kalakriti_iiti/',
  ),
  _directoryRow(
    id: 'iiti-literary',
    name: 'Literary Club',
    description:
        'Read, write and share ideas through literature and conversation.',
    theme: 'network',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/thelitclub.iiti/',
  ),
  _directoryRow(
    id: 'iiti-mystic-hues',
    name: 'Mystic Hues',
    description:
        'Find colour, creativity and visual expression in student life.',
    theme: 'bloom',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/mystichues/',
  ),
  _directoryRow(
    id: 'iiti-music',
    name: 'Music Club',
    description:
        'Find singers and instrumentalists for jam sessions and live performances.',
    theme: 'sound',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/themusicclub.iiti/',
  ),
  _directoryRow(
    id: 'iiti-prakriti',
    name: 'Prakriti',
    description:
        'Connect with nature, sustainability and thoughtful campus living.',
    theme: 'bloom',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/prakriti.iiti/',
  ),
  _directoryRow(
    id: 'iiti-quiz',
    name: 'The Quiz Club',
    description:
        'Stay curious, learn widely and compete through questions and ideas.',
    theme: 'network',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/thequizclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-srijan',
    name: 'Srijan',
    description: 'Create, collaborate and bring new cultural ideas to life.',
    theme: 'stage',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/srijan_iit_indore/',
  ),
  _directoryRow(
    id: 'iiti-vlr',
    name: 'VLR Club',
    description: 'Explore visual language, design and creative communication.',
    theme: 'pixel',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/vlr_iiti/',
  ),
  _directoryRow(
    id: 'iiti-fashion',
    name: 'Fashion Club',
    description:
        'Express identity, styling and design through fashion and performance.',
    theme: 'motion',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/drapes.collective/',
  ),
  _directoryRow(
    id: 'iiti-nrityanjali',
    name: 'Nrityanjali',
    description: 'Celebrate Indian dance, rhythm and performance.',
    theme: 'motion',
    parentId: 'iiti-cultural',
    source: _culturalSource,
    instagram: 'https://www.instagram.com/iiti_nrityanjali/',
  ),
  _directoryRow(
    id: 'iiti-athletics',
    name: 'Athletics Club',
    description:
        'Train, compete and grow through track and field at IIT Indore.',
    theme: 'track',
    parentId: 'iiti-sports',
    source: _sportsSource,
    website: 'https://people.iiti.ac.in/~sports/athletics/athletics.php',
  ),
  _directoryRow(
    id: 'iiti-aquatics',
    name: 'Aquatics Club',
    description:
        'Build fitness and discipline through swimming and aquatic sports.',
    theme: 'track',
    parentId: 'iiti-sports',
    source: _sportsSource,
    website: 'https://people.iiti.ac.in/~sports/aquatics/aquatics.php',
  ),
  _directoryRow(
    id: 'iiti-badminton',
    name: 'Badminton Club',
    description:
        'Play, train and compete as part of the IIT Indore sports community.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/badmintonclub_iiti/',
  ),
  _directoryRow(
    id: 'iiti-basketball',
    name: 'Basketball Club',
    description: 'Build teamwork, fitness and competitive spirit on the court.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/club_basketball_iiti/',
  ),
  _directoryRow(
    id: 'iiti-chess',
    name: 'Chess Club',
    description:
        'Develop strategy, focus and community through the game of chess.',
    theme: 'network',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/theberserkers_iiti/',
  ),
  _directoryRow(
    id: 'iiti-cricket',
    name: 'Cricket Club',
    description: 'Follow the institute cricket team and its matches.',
    theme: 'crease',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/cricket_iiti/',
  ),
  _directoryRow(
    id: 'iiti-football',
    name: 'Football Club',
    description: 'Follow the institute football team on and off the pitch.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/football_club_iiti/',
  ),
  _directoryRow(
    id: 'iiti-tennis',
    name: 'Tennis Club',
    description: 'Train and compete through tennis at IIT Indore.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/tennis_iiti/',
  ),
  _directoryRow(
    id: 'iiti-table-tennis',
    name: 'Table Tennis Club',
    description:
        'Find fast rallies, regular practice and a welcoming sports community.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/table_tennis_iiti/',
  ),
  _directoryRow(
    id: 'iiti-volleyball',
    name: 'Volleyball Club',
    description:
        'Build coordination, fitness and team spirit through volleyball.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/volleyball.iiti/',
  ),
  _directoryRow(
    id: 'iiti-weightlifting',
    name: 'Weightlifting Club',
    description: 'Develop strength, discipline and healthy training habits.',
    theme: 'track',
    parentId: 'iiti-sports',
    source: _sportsSource,
  ),
  _directoryRow(
    id: 'iiti-hockey',
    name: 'Hockey Club',
    description: 'Train and compete through institute hockey.',
    theme: 'pitch',
    parentId: 'iiti-sports',
    source: _sportsSource,
    instagram: 'https://www.instagram.com/hockey_iiti/',
  ),
  _directoryRow(
    id: 'iiti-cycling',
    name: 'Cycling Club',
    description:
        'Explore endurance, fitness and campus community on two wheels.',
    theme: 'track',
    parentId: 'iiti-sports',
    source: _sportsSource,
  ),
];
