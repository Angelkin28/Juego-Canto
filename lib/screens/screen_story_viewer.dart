import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/service_supabase.dart';

class ScreenStoryViewer extends StatefulWidget {
  const ScreenStoryViewer({super.key});

  @override
  State<ScreenStoryViewer> createState() => _ScreenStoryViewerState();
}

class _ScreenStoryViewerState extends State<ScreenStoryViewer>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  int _currentPage = 0;

  static const _chapters = [
    _ChapterMeta(
      1,
      'Prólogo',
      'El Mundo de Cubeland',
      '🌐',
      Color(0xFF1A472A),
      Color(0xFF0A1F0A),
      Color(0xFF4CAF50),
    ),
    _ChapterMeta(
      2,
      'Capítulo 1',
      'La Misión de Squishy',
      '🗺️',
      Color(0xFF1A3A47),
      Color(0xFF0A1525),
      Color(0xFF2196F3),
    ),
    _ChapterMeta(
      3,
      'Capítulo 2',
      'Bosque de Sierras',
      '🌲',
      Color(0xFF1B4E1B),
      Color(0xFF0A1F0A),
      Color(0xFF66BB6A),
    ),
    _ChapterMeta(
      4,
      'Capítulo 3',
      'La Corrupción Verde',
      '🌳',
      Color(0xFF1B4E1B),
      Color(0xFF0A1F0A),
      Color(0xFF81C784),
    ),
    _ChapterMeta(
      5,
      'Capítulo 4',
      'Fábrica Ardiente',
      '🔥',
      Color(0xFF4E2B1B),
      Color(0xFF1F100A),
      Color(0xFFFF5722),
    ),
    _ChapterMeta(
      6,
      'Capítulo 5',
      'El Corazón Industrial',
      '⚙️',
      Color(0xFF4E2B1B),
      Color(0xFF1F100A),
      Color(0xFFFF7043),
    ),
    _ChapterMeta(
      7,
      'Capítulo 6',
      'Ruinas Olvidadas',
      '🏛️',
      Color(0xFF3B2E1B),
      Color(0xFF150F0A),
      Color(0xFFFFD700),
    ),
    _ChapterMeta(
      8,
      'Capítulo 7',
      'El Juicio del Pasado',
      '📜',
      Color(0xFF3B2E1B),
      Color(0xFF150F0A),
      Color(0xFFFFCA28),
    ),
    _ChapterMeta(
      9,
      'Capítulo 8',
      'El Enfrentamiento',
      '👾',
      Color(0xFF2D1B4E),
      Color(0xFF150A2A),
      Color(0xFFB39DDB),
    ),
    _ChapterMeta(
      10,
      'Capítulo 9',
      'La Victoria de Squishy',
      '👑',
      Color(0xFF2D1B4E),
      Color(0xFF150A2A),
      Color(0xFFCE93D8),
    ),
  ];

  final Map<int, List<String>> _historias = {
    1: [
      "Prólogo: El Mundo de Cubeland",
      "Hace mucho tiempo, en una dimensión paralela conocida como Cubeland, existía una civilización pacífica de cubos de colores que vivían en armonía. Cada cubo tenía su propia función en la sociedad: los cubos azules controlaban el agua, los verdes cuidaban la naturaleza, los amarillos generaban energía, y los cubos rojos... los cubos rojos eran los guardianes.",
      "Los Cubos Rojos tenían una misión sagrada: proteger el Núcleo de la Elasticidad, una gema mística que otorgaba a todos los cubos su capacidad de saltar, rebotar y moverse libremente. Sin esta gema, Cubeland perdería su vitalidad y se convertiría en un lugar rígido y sin vida.",
      "Capítulo 1: La Catástrofe",
      "Un día oscuro, el malvado Dr. Angulus, un triángulo puntiagudo desterrado hace siglos por su crueldad, regresó con un ejército de sierras mecánicas, pinchos afilados y trampas mortales. Su objetivo era simple pero devastador: robar el Núcleo de la Elasticidad para convertir Cubeland en un mundo angular y puntiagudo bajo su control.",
      "El ataque fue rápido y brutal. Dr. Angulus y sus máquinas invadieron el Templo del Núcleo, destruyendo todo a su paso. Los guardianes cubos rojos lucharon valientemente, pero uno por uno fueron capturados o convertidos en piedra por el rayo petrificador del villano.",
      "Cuando todo parecía perdido, un pequeño cubo rojo llamado Squishy logró escapar. Aunque era el más joven y el menos experimentado de todos los guardianes, Squishy tenía algo especial: una determinación inquebrantable y una elasticidad extraordinaria que le permitía pegarse a las paredes y saltar con una agilidad inigualable.",
    ],
    2: [
      "Capítulo 2: La Misión",
      "Escondido en las sombras, Squishy presenció cómo Dr. Angulus robaba el Núcleo de la Elasticidad y lo fragmentaba en tres partes, escondiéndolas en los lugares más peligrosos y mortales de Cubeland.",
      "Fragmento 1: Bosque de Sierras",
      "El primer fragmento fue escondido en el corazón del Bosque de Sierras, donde pinchos crecían como maleza venenosa entre la vegetación corrupta.",
      "Fragmento 2: Fábrica Ardiente",
      "El segundo fue llevado a las profundidades de la antigua Fábrica Ardiente, convertida en una trampa infernal de llamas y pistones.",
      "Fragmento 3: Ruinas Olvidadas",
      "El tercero quedó sellado en las Ruinas Olvidadas, protegido por trampas milenarias y estatuas guardianas.",
    ],
    3: [
      "Mundo 1: Bosque de Sierras — La Corrupción Verde",
      "Historia del Bosque",
      "El Bosque de Sierras era antes conocido como el Jardín de los Mil Saltos, un paraíso verde donde los cubos practicaban sus habilidades de parkour natural.",
      "Pero cuando Dr. Angulus llegó, plantó sus Semillas Mecánicas Malditas en el corazón del bosque. Estas semillas crecieron como árboles metálicos con sierras circulares que comenzaron a cortar y destruir la naturaleza.",
    ],
    4: [
      "La Misión de Squishy en el Bosque",
      "Squishy debe atravesar los niveles del bosque corrupto. Las trampas se vuelven más complejas: sierras que se mueven en patrones sincronizados, pinchos ocultos bajo hojas falsas, y plataformas que se desmoronan al pisarlas.",
      "El jefe: Guardián del Bosque",
      "En el último nivel, Squishy se enfrenta al Guardián del Bosque: un gigantesco árbol mecánico con sierras giratorias como ramas. Al derrotarlo, recupera el primer fragmento del Núcleo, que brilla con una luz verde esmeralda.",
      "Cinemática de victoria",
      "Al tocar el fragmento, Squishy siente una ola de energía. Una parte de su elasticidad regresa. El bosque comienza a regenerarse: algunos árboles reviven, las flores comienzan a crecer entre los escombros.",
    ],
    5: [
      "Mundo 2: Fábrica Ardiente — El Corazón Industrial",
      "Historia de la Fábrica",
      "La Fábrica Ardiente fue construida hace siglos por los primeros cubos para crear herramientas útiles. Era un símbolo de progreso y colaboración.",
      "Dr. Angulus pervertió su propósito. Reprogramó las máquinas para fabricar trampas mortales, activó los hornos a temperaturas letales.",
    ],
    6: [
      "La Misión de Squishy en la Fábrica",
      "Squishy enfrenta nuevos desafíos: chorros de fuego que se activan en patrones temporales, plataformas móviles sobre pozos de lava, ventiladores gigantes y pistones que aplastan todo a su paso.",
      "El jefe: Mega-Pistonbot 3000",
      "Una máquina gigante con múltiples brazos mecánicos que intentan aplastar a Squishy mientras navega por una plataforma que se desintegra lentamente.",
      "Cinemática de victoria",
      "Al obtener el segundo fragmento (brillando con un rojo ardiente), Squishy puede realizar un dash rápido en el aire. Las máquinas comienzan a apagarse, el fuego se extingue.",
    ],
    7: [
      "Mundo 3: Ruinas Olvidadas — El Juicio del Pasado",
      "Historia de las Ruinas",
      "Las Ruinas Olvidadas son los restos del Templo de los Primeros Guardianes, donde se entrenaban los cubos rojos más legendarios. Las paredes están llenas de inscripciones sobre honor, valentía y perseverancia.",
      "Dr. Angulus despertó estas trampas ancestrales y las amplificó. Además, activó las Estatuas Guardianas, autómatas de piedra que disparan proyectiles mágicos.",
    ],
    8: [
      "La Misión de Squishy en las Ruinas",
      "El Mundo 3 es el desafío definitivo: bloques que caen en secuencias complejas, pinchos retráctiles que requieren timing perfecto, proyectiles mágicos disparados por estatuas, plataformas que desaparecen.",
      "El jefe: Golem Guardián Ancestral",
      "Un gigante de piedra corrompido por la magia de Dr. Angulus. Después de demostrar su valía durante 3 minutos, el Golem reconoce a Squishy como un verdadero guardián y se desactiva voluntariamente.",
      "Cinemática de victoria",
      "Al obtener el tercer fragmento (brillando con un dorado místico), Squishy adquiere el doble salto. Las ruinas se iluminan: 'El verdadero guardián no es quien nunca cae, sino quien siempre se levanta'.",
    ],
    9: [
      "Capítulo 4: El Enfrentamiento Final",
      "Con los tres fragmentos reunidos, Squishy regresa al Templo del Núcleo, ahora fortaleza de Dr. Angulus. El nivel combina todos los mundos anteriores al máximo nivel de dificultad.",
      "El Diálogo Final",
      "Dr. Angulus: '¡Imposible! ¿Cómo un cubo tan insignificante ha llegado hasta aquí? He contado 2,487 muertes tuyas, pequeño guardián. ¿No te cansas de fallar?'",
      "Squishy: 'Cada muerte me enseñó algo nuevo. Cada caída me hizo más fuerte. Tú solo entiendes el ángulo y la rigidez, pero yo represento la elasticidad: la capacidad de adaptarse, de doblarse sin romperse, de levantarse siempre.'",
      "Dr. Angulus: '¡Palabras vacías! ¡Prepárate para morir... por última vez!'",
    ],
    10: [
      "La Batalla Final — La Máquina del Caos",
      "Dr. Angulus activa la Máquina del Caos Absoluto, un dispositivo que genera todas las trampas de los tres mundos simultáneamente en una arena cerrada.",
      "Squishy usa TODAS sus habilidades: Wall jump, dash, doble salto y timing perfecto para esquivar proyectiles.",
      "El Desenlace",
      "Los fragmentos se fusionan en una explosión de luz. El Núcleo de la Elasticidad se restaura completamente. Dr. Angulus es desterrado a una dimensión sin forma alguna.",
      "Epílogo: El Nuevo Guardián Legendario",
      "Cubeland celebra a su héroe. Squishy es condecorado como el Guardián Supremo. El Sabio Hexágono declara: 'El éxito no es para quienes nunca fallan, sino para quienes nunca se rinden.'",
      "FIN... O TAL VEZ SOLO EL COMIENZO",
    ],
  };

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
    AudioService.playBgmForRoute('/historia');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1A0F2E), Color(0xFF0D0820)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                _buildChapterSelector(),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemCount: _chapters.length,
                    itemBuilder: (context, index) {
                      final chapter = _chapters[index];
                      final isUnlocked = SupabaseService().isHistoryUnlocked(
                        chapter.level,
                      );
                      return _buildChapterPage(chapter, isUnlocked);
                    },
                  ),
                ),
                _buildNavBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1), width: 1),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Color(0xFFFFD700),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HISTORIA',
                  style: TextStyle(
                    color: Color(0xFFFFD700),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                Text(
                  'Squishy Dash — La Saga Completa',
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          // Book icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFD700).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Text('📖', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  Widget _buildChapterSelector() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: _chapters.length,
        itemBuilder: (context, i) {
          final chapter = _chapters[i];
          final isSelected = i == _currentPage;
          final isUnlocked = SupabaseService().isHistoryUnlocked(chapter.level);
          return GestureDetector(
            onTap: () {
              _pageController.animateToPage(
                i,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? chapter.accent.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? chapter.accent
                      : Colors.white.withValues(alpha: 0.15),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: chapter.accent.withValues(alpha: 0.3),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Text(
                    isUnlocked ? chapter.icon : '🔒',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Cap. ${chapter.level}',
                    style: TextStyle(
                      color: isSelected ? chapter.accent : Colors.white54,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChapterPage(_ChapterMeta chapter, bool isUnlocked) {
    if (!isUnlocked) {
      return _buildLockedPage(chapter);
    }

    final texts = _historias[chapter.level] ?? ['Sin historia.'];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            chapter.bgTop.withValues(alpha: 0.4),
            chapter.bgBottom.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Column(
        children: [
          // Chapter header banner
          Container(
            padding: const EdgeInsets.all(20),
            width: double.infinity,
            decoration: BoxDecoration(
              color: chapter.accent.withValues(alpha: 0.1),
              border: Border(
                bottom: BorderSide(
                  color: chapter.accent.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(chapter.icon, style: const TextStyle(fontSize: 36)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.chapterLabel,
                        style: TextStyle(
                          color: chapter.accent.withValues(alpha: 0.8),
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        chapter.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Story content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: texts.map((text) {
                  final isHeading =
                      text.length < 60 &&
                      !text.endsWith('.') &&
                      !text.endsWith("'") &&
                      !text.contains('Dr. Angulus:') &&
                      !text.contains('Squishy:');
                  final isDialogue =
                      text.contains('Dr. Angulus:') ||
                      text.contains('Squishy:') ||
                      text.startsWith('El Sabio');

                  if (isHeading) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 20, bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 20,
                            decoration: BoxDecoration(
                              color: chapter.accent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              text,
                              style: TextStyle(
                                color: chapter.accent,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (isDialogue) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: chapter.accent.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Color(0xFFE0E0E0),
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          height: 1.6,
                        ),
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      text,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 15,
                        height: 1.7,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedPage(_ChapterMeta chapter) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.grey.shade900, Colors.black],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24, width: 2),
              ),
              child: const Center(
                child: Text('🔒', style: TextStyle(fontSize: 44)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              chapter.chapterLabel,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              chapter.title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white24),
              ),
              child: const Text(
                'Encuentra la Nota de Historia en el nivel\npara desbloquear este capítulo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    final chapter = _chapters[_currentPage];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.1), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous
          IconButton(
            onPressed: _currentPage > 0
                ? () => _pageController.previousPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  )
                : null,
            icon: Icon(
              Icons.arrow_back_ios,
              color: _currentPage > 0 ? chapter.accent : Colors.white24,
            ),
          ),

          // Page indicator
          Row(
            children: List.generate(_chapters.length, (i) {
              final isActive = i == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? chapter.accent
                      : Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),

          // Next
          IconButton(
            onPressed: _currentPage < _chapters.length - 1
                ? () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                  )
                : null,
            icon: Icon(
              Icons.arrow_forward_ios,
              color: _currentPage < _chapters.length - 1
                  ? chapter.accent
                  : Colors.white24,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChapterMeta {
  final int level;
  final String chapterLabel;
  final String title;
  final String icon;
  final Color bgTop;
  final Color bgBottom;
  final Color accent;

  const _ChapterMeta(
    this.level,
    this.chapterLabel,
    this.title,
    this.icon,
    this.bgTop,
    this.bgBottom,
    this.accent,
  );
}

