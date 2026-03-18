import 'dart:async';
import 'package:flutter/material.dart';
import 'screen_game_new.dart';

class ScreenStory extends StatefulWidget {
  final int nivel;
  const ScreenStory({super.key, required this.nivel});

  @override
  State<ScreenStory> createState() => _ScreenStoryState();
}

class _ScreenStoryState extends State<ScreenStory>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bgController;
  late Animation<double> _fadeAnim;
  late Animation<double> _bgAnim;

  int _currentPage = 0;
  int _charIndex = 0;
  Timer? _typewriterTimer;
  Timer? _autoTimer;
  String _displayedText = '';
  bool _isTyping = false;

  static const Duration _typewriterSpeed = Duration(milliseconds: 28);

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
      "Escondido en las sombras, Squishy presenció cómo Dr. Angulus robaba el Núcleo de la Elasticidad y lo fragmentaba en tres partes, escondiéndolas en los lugares más peligrosos y mortales de Cubeland:",
      "Fragmento 1: Bosque de Sierras",
      "El primer fragmento fue escondido en el corazón del Bosque de Sierras, donde antes había paz y naturaleza. Ahora, el bosque estaba infestado de sierras circulares mecánicas que cortaban árboles y creaban senderos mortales. Los pinchos crecían como maleza venenosa entre la vegetación corrupta.",
    ],
    3: [
      "Mundo 1: Bosque de Sierras - 'La Corrupción Verde'",
      "La Historia del Bosque",
      "El Bosque de Sierras era antes conocido como el Jardín de los Mil Saltos, un paraíso verde donde los cubos practicaban sus habilidades de parkour natural. Los árboles formaban plataformas naturales perfectas, y los ríos cristalinos reflejaban el cielo siempre azul.",
      "Pero cuando Dr. Angulus llegó, plantó sus Semillas Mecánicas Malditas en el corazón del bosque. Estas semillas crecieron como árboles metálicos con sierras circulares que comenzaron a cortar y destruir la naturaleza. La vegetación se marchitó, los ríos se secaron, y pinchos afilados brotaron de la tierra como plantas carnívoras.",
    ],
    4: [
      "Mundo 1: Bosque de Sierras - 'La Corrupción Verde'",
      "La Misión de Squishy",
      "Squishy debe atravesar 15 niveles progresivamente más difíciles del bosque corrupto. Al principio, las sierras son predecibles y los pinchos están en lugares obvios. Pero a medida que avanza, las trampas se vuelven más complejas: sierras que se mueven en patrones sincronizados, pinchos ocultos bajo hojas falsas, y plataformas que se desmoronan al pisarlas.",
      "En el último nivel del Mundo 1, Squishy se enfrenta al Guardián del Bosque: un gigantesco árbol mecánico con sierras giratorias como ramas. Después de un intenso desafío de precisión y timing, Squishy recupera el primer fragmento del Núcleo, que brilla con una luz verde esmeralda.",
      "Cinemática: Al tocar el fragmento, Squishy siente una ola de energía. Una parte de su elasticidad regresa, y ahora puede agarrarse a las paredes por más tiempo. El bosque comienza a regenerarse lentamente: algunos árboles reviven, las flores comienzan a crecer entre los escombros.",
    ],
    5: [
      "Fragmento 2: Fábrica Ardiente",
      "El segundo fragmento fue llevado a las profundidades de la antigua Fábrica Ardiente, convertida en una trampa infernal. Llamas mortales, plataformas móviles sobre lava hirviente, y ventiladores gigantes que empujaban a cualquier intruso hacia su muerte esperaban a quien osara entrar.",
      "Mundo 2: Fábrica Ardiente - 'El Corazón Industrial'",
      "La Historia de la Fábrica",
      "La Fábrica Ardiente fue construida hace siglos por los primeros cubos para crear herramientas útiles y máquinas que mejoraran la vida en Cubeland. Era un símbolo de progreso y colaboración.",
      "Dr. Angulus pervirtió su propósito. Reprogramó las máquinas para fabricar trampas mortales, activó los hornos a temperaturas letales y convirtió las líneas de producción en senderos de muerte. Ahora la fábrica funciona día y noche, no para crear, sino para destruir a cualquier cubo que intente detenerla.",
    ],
    6: [
      "Mundo 2: Fábrica Ardiente - 'El Corazón Industrial'",
      "La Misión de Squishy",
      "En el Mundo 2, Squishy enfrenta nuevos desafíos: chorros de fuego que se activan en patrones temporales, plataformas móviles sobre pozos de lava, ventiladores gigantes que lo empujan hacia trampas, y pistones que aplastan todo a su paso.",
      "Los 15 niveles de la fábrica enseñan a Squishy sobre el timing perfecto y la planificación anticipada. No basta con ser rápido; debe observar, aprender los patrones y moverse con precisión milimétrica.",
      "El jefe final es el Mega-Pistonbot 3000, una máquina gigante con múltiples brazos mecánicos que intentan aplastar a Squishy mientras navega por una plataforma que se desintegra lentamente.",
      "Cinemática: Al obtener el segundo fragmento (que brilla con un rojo ardiente), Squishy siente como si su cuerpo se volviera más ágil. Ahora puede realizar un dash rápido en el aire (nueva habilidad). Las máquinas de la fábrica comienzan a apagarse, el fuego se extingue y el silencio reemplaza el rugido industrial.",
    ],
    7: [
      "Fragmento 3: Ruinas Olvidadas",
      "El tercer y último fragmento fue sellado en las Ruinas Olvidadas, un templo ancestral lleno de trampas milenarias. Bloques que caen, pinchos retráctiles activados por presión, y estatuas guardianas que disparan proyectiles mortales protegían el fragmento.",
      "Mundo 3: Ruinas Olvidadas - 'El Juicio del Pasado'",
      "La Historia de las Ruinas",
      "Las Ruinas Olvidadas son los restos del Templo de los Primeros Guardianes, donde se entrenaban los cubos rojos más legendarios. Las paredes están llenas de inscripciones sobre honor, valentía y perseverancia. Las trampas del templo no fueron creadas con maldad, sino como pruebas de valía para los aspirantes a guardianes.",
      "Dr. Angulus despertó estas trampas ancestrales y las amplificó, convirtiéndolas en desafíos casi imposibles. Además, activó las Estatuas Guardianas, autómatas de piedra que disparan proyectiles mágicos a cualquier intruso.",
    ],
    8: [
      "Mundo 3: Ruinas Olvidadas - 'El Juicio del Pasado'",
      "La Misión de Squishy",
      "El Mundo 3 es el desafío definitivo. Aquí, Squishy enfrenta: Bloques que caen del techo en secuencias complejas, pinchos retráctiles que requieren timing perfecto, proyectiles mágicos disparados por estatuas, plataformas que desaparecen momentos después de pisarlas y paredes móviles que reducen el espacio disponible.",
      "Los 15 niveles de las ruinas exigen perfección absoluta. Cada nivel es un puzzle de parkour donde un solo error significa muerte instantánea.",
      "El jefe final es el Golem Guardián Ancestral, un gigante de piedra que fue el primer guardián de Cubeland. Aunque está corrompido por la magia de Dr. Angulus, aún conserva parte de su honor. Después de demostrar su valía al evitar todos los ataques del Golem durante 3 minutos, el Golem reconoce a Squishy como un verdadero guardián y se desactiva voluntariamente.",
      "Cinemática: Al obtener el tercer y último fragmento (brillando con un dorado místico), Squishy siente como los tres fragmentos en su poder comienzan a resonar. Su cuerpo brilla y adquiere la capacidad de doble salto. Las ruinas se iluminan con una luz dorada antigua, revelando inscripciones que dicen: 'El verdadero guardián no es quien nunca cae, sino quien siempre se levanta'.",
    ],
    9: [
      "Capítulo 4: El Enfrentamiento Final",
      "Con los tres fragmentos reunidos, Squishy regresa al Templo del Núcleo, ahora transformado en la fortaleza de Dr. Angulus.",
      "El templo es el Nivel Final, el más difícil de todos. Combina elementos de los tres mundos anteriores: sierras del bosque, llamas de la fábrica, y trampas ancestrales de las ruinas, todo amplificado al máximo.",
      "Al final del nivel, Squishy se encuentra cara a cara con Dr. Angulus.",
      "El Diálogo Final",
      "Dr. Angulus: '¡Imposible! ¿Cómo un cubo tan insignificante ha llegado hasta aquí? He contado 2,487 muertes tuyas, pequeño guardián. ¿No te cansas de fallar?'",
      "Squishy: 'Cada muerte me enseñó algo nuevo. Cada caída me hizo más fuerte. Tú solo entiendes el ángulo y la rigidez, pero yo represento la elasticidad: la capacidad de adaptarse, de doblarse sin romperse, de levantarse siempre.'",
      "Dr. Angulus: '¡Palabras vacías! ¡Prepárate para morir... por última vez!'",
    ],
    10: [
      "La Batalla Final",
      "Dr. Angulus no se enfrenta directamente a Squishy (los triángulos son cobardes). En su lugar, activa la Máquina del Caos Absoluto, un dispositivo que genera todas las trampas de los tres mundos simultáneamente en una arena cerrada.",
      "Squishy debe usar TODAS sus habilidades: Wall jump para escalar entre sierras giratorias, dash para atravesar chorros de fuego, doble salto para evitar pinchos que brotan del suelo, y timing perfecto para esquivar proyectiles y bloques que caen.",
      "Después de 5 minutos de parkour extremo, Squishy alcanza el centro de la máquina y coloca los tres fragmentos del Núcleo en el pedestal correcto.",
      "El Desenlace",
      "Los fragmentos se fusionan en una explosión de luz. El Núcleo de la Elasticidad se restaura completamente y libera una onda de energía pura que: desactiva todas las trampas de Dr. Angulus, desintegra la Máquina del Caos, restaura a todos los cubos petrificados y regenera la naturaleza de Cubeland.",
      "Dr. Angulus, sin su ejército mecánico, es atrapado por los otros guardianes liberados y desterrado nuevamente, esta vez a una dimensión sin forma alguna, donde no puede hacer daño.",
      "Epílogo: El Nuevo Guardián Legendario",
      "Cubeland celebra a su héroe. Squishy es condecorado como el Guardián Supremo, el primer cubo en la historia en completar el Juicio de los Tres Mundos solo.",
      "El Sabio Hexágono declara: 'Hoy celebramos no solo la restauración del Núcleo, sino el poder de la perseverancia. Squishy nos enseñó que el verdadero poder no está en nunca caer, sino en levantarse siempre, en aprender de cada fracaso y convertirlo en experiencia. Que su historia inspire a las generaciones futuras: el éxito no es para quienes nunca fallan, sino para quienes nunca se rinden.'",
      "Cinemática Final: Se muestra una secuencia de Squishy transformado en una estatua en el centro del Templo del Núcleo. Pero no es una estatua común: está en pose de salto, eternamente congelado en el momento de su mayor triunfo. La cámara se aleja mostrando Cubeland completamente restaurado, verde y lleno de vida, con cubos de todos los colores saltando y jugando felizmente.",
      "En la última escena, un pequeño cubo azul se acerca a la estatua de Squishy y dice: 'Algún día seré tan valiente como tú...'",
      "La pantalla se desvanece a negro con el texto: 'FIN... O TAL VEZ SOLO EL COMIENZO'",
    ],
  };

  // World-themed config
  static const _worldThemes = {
    1: _WorldTheme(
      Color(0xFF1B4E1B),
      Color(0xFF0A1F0A),
      Color(0xFF4CAF50),
      '🌲',
      'Prólogo',
    ),
    2: _WorldTheme(
      Color(0xFF1B3A4E),
      Color(0xFF0A1525),
      Color(0xFF2196F3),
      '🗺️',
      'La Misión',
    ),
    3: _WorldTheme(
      Color(0xFF1B4E1B),
      Color(0xFF0A1F0A),
      Color(0xFF66BB6A),
      '🌿',
      'Bosque de Sierras',
    ),
    4: _WorldTheme(
      Color(0xFF1B4E1B),
      Color(0xFF0A1F0A),
      Color(0xFF81C784),
      '⚔️',
      'Bosque de Sierras',
    ),
    5: _WorldTheme(
      Color(0xFF4E2B1B),
      Color(0xFF1F100A),
      Color(0xFFFF5722),
      '🔥',
      'Fábrica Ardiente',
    ),
    6: _WorldTheme(
      Color(0xFF4E2B1B),
      Color(0xFF1F100A),
      Color(0xFFFF7043),
      '⚙️',
      'Fábrica Ardiente',
    ),
    7: _WorldTheme(
      Color(0xFF3B2E1B),
      Color(0xFF150F0A),
      Color(0xFFFFD700),
      '🏛️',
      'Ruinas Olvidadas',
    ),
    8: _WorldTheme(
      Color(0xFF3B2E1B),
      Color(0xFF150F0A),
      Color(0xFFFFCA28),
      '⚖️',
      'Ruinas Olvidadas',
    ),
    9: _WorldTheme(
      Color(0xFF2D1B4E),
      Color(0xFF150A2A),
      Color(0xFFB39DDB),
      '👾',
      'El Enfrentamiento',
    ),
    10: _WorldTheme(
      Color(0xFF4E1B1B),
      Color(0xFF1F0A0A),
      Color(0xFFE53935),
      '💀',
      'La Batalla Final',
    ),
  };

  List<String> get _currentPages =>
      _historias[widget.nivel] ?? ['No hay historia para este nivel.'];

  String get _fullText => _currentPages[_currentPage];

  _WorldTheme get _theme =>
      _worldThemes[widget.nivel] ??
      const _WorldTheme(
        Color(0xFF2D1B4E),
        Color(0xFF1A0F2E),
        Color(0xFFFFD700),
        '📖',
        'Historia',
      );

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);

    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);

    _fadeController.forward();
    _startTypewriter();
  }

  void _startTypewriter() {
    _typewriterTimer?.cancel();
    _charIndex = 0;
    _displayedText = '';
    _isTyping = true;

    _typewriterTimer = Timer.periodic(_typewriterSpeed, (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_charIndex < _fullText.length) {
        setState(() {
          _charIndex++;
          _displayedText = _fullText.substring(0, _charIndex);
        });
      } else {
        t.cancel();
        setState(() => _isTyping = false);
        if (_currentPage < _currentPages.length - 1) {
          _autoTimer = Timer(const Duration(seconds: 4), _nextPage);
        }
      }
    });
  }

  void _nextPage() {
    _autoTimer?.cancel();
    if (_currentPage < _currentPages.length - 1) {
      _fadeController.reverse().then((_) {
        if (!mounted) return;
        setState(() => _currentPage++);
        _fadeController.forward();
        _startTypewriter();
      });
    } else {
      _navigateToGame();
    }
  }

  void _skipTyping() {
    if (_isTyping) {
      _typewriterTimer?.cancel();
      setState(() {
        _displayedText = _fullText;
        _charIndex = _fullText.length;
        _isTyping = false;
      });
      if (_currentPage < _currentPages.length - 1) {
        _autoTimer = Timer(const Duration(seconds: 3), _nextPage);
      }
    } else {
      _nextPage();
    }
  }

  void _navigateToGame() {
    _typewriterTimer?.cancel();
    _autoTimer?.cancel();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ScreenGameNew(nivelInicial: widget.nivel),
      ),
    );
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _autoTimer?.cancel();
    _fadeController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  bool _isTitle(String text) {
    return text.length < 60 &&
        !text.endsWith('.') &&
        !text.endsWith("'") &&
        !text.contains('Dr. Angulus:') &&
        !text.contains('Squishy:');
  }

  bool _isDialogue(String text) {
    return text.contains('Dr. Angulus:') ||
        text.contains('Squishy:') ||
        text.contains('El Sabio');
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    final pages = _currentPages;
    final isTitle = _isTitle(_fullText);
    final isDialogue = _isDialogue(_fullText);

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnim,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(theme.bgTop, theme.bgBottom, _bgAnim.value)!,
                  Color.lerp(theme.bgBottom, theme.bgTop, _bgAnim.value)!,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildHeader(theme),
                  _buildPageDots(pages.length, theme),
                  Expanded(
                    child: GestureDetector(
                      onTap: _skipTyping,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 20,
                          ),
                          child: FadeTransition(
                            opacity: _fadeAnim,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 60,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: theme.accent,
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: theme.accent.withValues(alpha: 0.6),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  _displayedText,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isTitle
                                        ? theme.accent
                                        : isDialogue
                                        ? const Color(0xFFE0E0E0)
                                        : Colors.white.withValues(alpha: 0.9),
                                    fontSize: isTitle
                                        ? 26
                                        : isDialogue
                                        ? 17
                                        : 19,
                                    fontWeight: isTitle
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    fontStyle: isDialogue
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                    height: 1.6,
                                    letterSpacing: isTitle ? 1.5 : 0.3,
                                    shadows: isTitle
                                        ? [
                                            Shadow(
                                              color: theme.accent.withValues(alpha: 
                                                0.7,
                                              ),
                                              blurRadius: 12,
                                            ),
                                          ]
                                        : [
                                            const Shadow(
                                              color: Colors.black54,
                                              offset: Offset(1, 1),
                                              blurRadius: 4,
                                            ),
                                          ],
                                  ),
                                ),
                                if (_isTyping)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: _BlinkingCursor(color: theme.accent),
                                  ),
                                const SizedBox(height: 20),
                                if (!_isTyping)
                                  Text(
                                    _currentPage < pages.length - 1
                                        ? 'Toca para continuar...'
                                        : 'Toca para empezar el nivel',
                                    style: TextStyle(
                                      color: theme.accent.withValues(alpha: 0.7),
                                      fontSize: 14,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _buildBottomBar(theme, pages.length),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(_WorldTheme theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        border: Border(
          bottom: BorderSide(color: theme.accent.withValues(alpha: 0.3), width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.accent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(theme.icon, style: const TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nivel ${widget.nivel} Ã¢â‚¬â€ ${theme.worldName}',
                  style: TextStyle(
                    color: theme.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const Text(
                  'Historia de Squishy Dash',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _navigateToGame,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
              ),
            ),
            child: const Text(
              'SALTAR',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageDots(int count, _WorldTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (i) {
          final isActive = i == _currentPage;
          final isPast = i < _currentPage;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive
                  ? theme.accent
                  : isPast
                  ? theme.accent.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: theme.accent.withValues(alpha: 0.5),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomBar(_WorldTheme theme, int totalPages) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        border: Border(
          top: BorderSide(color: theme.accent.withValues(alpha: 0.3), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton.icon(
              onPressed: () {
                _autoTimer?.cancel();
                _fadeController.reverse().then((_) {
                  if (!mounted) return;
                  setState(() => _currentPage--);
                  _fadeController.forward();
                  _startTypewriter();
                });
              },
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 16,
                color: Colors.white54,
              ),
              label: const Text(
                'Anterior',
                style: TextStyle(color: Colors.white54),
              ),
            )
          else
            const SizedBox(width: 90),
          Text(
            '${_currentPage + 1} / $totalPages',
            style: TextStyle(
              color: theme.accent.withValues(alpha: 0.8),
              fontSize: 13,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _skipTyping,
            icon: Icon(
              _currentPage < totalPages - 1
                  ? Icons.arrow_forward
                  : Icons.play_arrow,
              size: 18,
            ),
            label: Text(
              _isTyping
                  ? 'Saltar texto'
                  : _currentPage < totalPages - 1
                  ? 'Siguiente'
                  : 'Ã‚Â�Jugar!',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.accent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorldTheme {
  final Color bgTop;
  final Color bgBottom;
  final Color accent;
  final String icon;
  final String worldName;
  const _WorldTheme(
    this.bgTop,
    this.bgBottom,
    this.accent,
    this.icon,
    this.worldName,
  );
}

class _BlinkingCursor extends StatefulWidget {
  final Color color;
  const _BlinkingCursor({required this.color});
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _ctrl,
      child: Container(
        width: 12,
        height: 22,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
