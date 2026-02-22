import 'package:flutter/material.dart';
import '../services/audio_service.dart';
import '../services/servicio_supabase.dart';

class PantallaVerHistoria extends StatefulWidget {
  const PantallaVerHistoria({super.key});

  @override
  State<PantallaVerHistoria> createState() => _PantallaVerHistoriaState();
}

class _PantallaVerHistoriaState extends State<PantallaVerHistoria> {
  final PageController _pageController = PageController();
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
      "Dr. Angulus pervertió su propósito. Reprogramó las máquinas para fabricar trampas mortales, activó los hornos a temperaturas letales y convirtió las líneas de producción en senderos de muerte. Ahora la fábrica funciona día y noche, no para crear, sino para destruir a cualquier cubo que intente detenerla.",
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

  @override
  Widget build(BuildContext context) {
    // Ensure historia music plays when entering this screen
    AudioService.playBgmForRoute('/historia');
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Historia de Squishy Dash'),
        backgroundColor: Colors.black,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _historias.length,
        itemBuilder: (context, index) {
          final nivel = index + 1;
          final isUnlocked = SupabaseService().isHistoryUnlocked(nivel);
          
          if (!isUnlocked) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, color: Colors.grey, size: 80),
                  const SizedBox(height: 20),
                  Text(
                    'Historia del Nivel $nivel Bloqueada',
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Encuentra la Nota de Historia en el nivel\npara desbloquear este capítulo.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final historia =
              _historias[nivel] ?? ["No hay historia para este nivel."];
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Nivel $nivel',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...historia
                      .map(
                        (texto) => Padding(
                          padding: const EdgeInsets.only(bottom: 20.0),
                          child: Text(
                            texto,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.black,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () {
                _pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
