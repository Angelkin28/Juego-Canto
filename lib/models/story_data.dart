/// Story data and dialogues for Squishy Dash
class StoryData {
  /// Opening story sequence
  static const List<StoryDialogue> openingSequence = [
    StoryDialogue(
      speaker: 'Narrador',
      text: 'En el pacífico mundo de Cubeland, los cubos vivían en armonía...',
      emotion: DialogueEmotion.neutral,
    ),
    StoryDialogue(
      speaker: 'Narrador',
      text:
          '...hasta que el malvado Dr. Angulus atacó y robó el Núcleo de la Elasticidad!',
      emotion: DialogueEmotion.dramatic,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Squishy, eres nuestra última esperanza. Debes recuperar los tres fragmentos del Núcleo.',
      emotion: DialogueEmotion.serious,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡No te decepcionaré! Recuperaré el Núcleo y salvaré Cubeland!',
      emotion: DialogueEmotion.determined,
    ),
  ];

  /// World 1 introduction
  static const List<StoryDialogue> world1Intro = [
    StoryDialogue(
      speaker: 'Squishy',
      text: 'Este bosque era hermoso... ¿qué le hizo Dr. Angulus?',
      emotion: DialogueEmotion.sad,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Las Semillas Mecánicas Malditas corrompieron la naturaleza. Ten cuidado con las sierras.',
      emotion: DialogueEmotion.warning,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡No importa cuántas veces caiga, encontraré el primer fragmento!',
      emotion: DialogueEmotion.determined,
    ),
  ];

  /// World 1 completion
  static const List<StoryDialogue> world1Complete = [
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡Lo logré! El primer fragmento del Núcleo...',
      emotion: DialogueEmotion.happy,
    ),
    StoryDialogue(
      speaker: 'Narrador',
      text:
          'Al tocar el fragmento, Squishy sintió una ola de energía. El bosque comenzó a sanar.',
      emotion: DialogueEmotion.neutral,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Bien hecho, joven guardián. Pero quedan dos fragmentos más. La Fábrica Ardiente te espera.',
      emotion: DialogueEmotion.proud,
    ),
  ];

  /// World 2 introduction
  static const List<StoryDialogue> world2Intro = [
    StoryDialogue(
      speaker: 'Squishy',
      text: 'Hace mucho calor aquí... y esas llamas son mortales.',
      emotion: DialogueEmotion.nervous,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'La Fábrica Ardiente fue corrompida para fabricar muerte. Observa los patrones, aprende los tiempos.',
      emotion: DialogueEmotion.serious,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text: 'Si superé el bosque, puedo superar esto. ¡Vamos!',
      emotion: DialogueEmotion.determined,
    ),
  ];

  /// World 2 completion
  static const List<StoryDialogue> world2Complete = [
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡Dos fragmentos recuperados! Me siento... más ágil.',
      emotion: DialogueEmotion.happy,
    ),
    StoryDialogue(
      speaker: 'Narrador',
      text:
          'El segundo fragmento otorgó a Squishy una nueva habilidad: el dash en el aire.',
      emotion: DialogueEmotion.neutral,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'El fragmento final está en las Ruinas Olvidadas. El desafío más grande te espera.',
      emotion: DialogueEmotion.warning,
    ),
  ];

  /// World 3 introduction
  static const List<StoryDialogue> world3Intro = [
    StoryDialogue(
      speaker: 'Squishy',
      text: 'Estas ruinas... puedo sentir el poder de los antiguos guardianes.',
      emotion: DialogueEmotion.awed,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Este es el Templo de los Primeros Guardianes. Las trampas son pruebas de valía.',
      emotion: DialogueEmotion.serious,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡Demostraré que soy digno del título de Guardián Supremo!',
      emotion: DialogueEmotion.determined,
    ),
  ];

  /// World 3 completion
  static const List<StoryDialogue> world3Complete = [
    StoryDialogue(
      speaker: 'Golem Guardián',
      text: 'Has demostrado tu valía, joven cubo. Eres un verdadero guardián.',
      emotion: DialogueEmotion.proud,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text: '¡Los tres fragmentos! Ahora puedo enfrentar a Dr. Angulus!',
      emotion: DialogueEmotion.determined,
    ),
    StoryDialogue(
      speaker: 'Narrador',
      text:
          'Con el poder completo del Núcleo, Squishy obtuvo el doble salto. El enfrentamiento final comienza.',
      emotion: DialogueEmotion.dramatic,
    ),
  ];

  /// Final battle
  static const List<StoryDialogue> finalBattle = [
    StoryDialogue(
      speaker: 'Dr. Angulus',
      text: '¡Imposible! ¿Cómo llegaste hasta aquí, insignificante cubo?',
      emotion: DialogueEmotion.angry,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text:
          'Cada muerte me enseñó algo. Cada caída me hizo más fuerte. ¡Ahora devuelvo el Núcleo!',
      emotion: DialogueEmotion.determined,
    ),
    StoryDialogue(
      speaker: 'Dr. Angulus',
      text: '¡Prepárate para morir... por última vez!',
      emotion: DialogueEmotion.evil,
    ),
  ];

  /// Good ending
  static const List<StoryDialogue> goodEnding = [
    StoryDialogue(
      speaker: 'Narrador',
      text:
          'Los fragmentos se fusionaron. El Núcleo de la Elasticidad fue restaurado.',
      emotion: DialogueEmotion.neutral,
    ),
    StoryDialogue(
      speaker: 'Narrador',
      text:
          'Una ola de energía purificó Cubeland, desactivando todas las trampas y liberando a los guardianes.',
      emotion: DialogueEmotion.neutral,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Hoy celebramos no solo la restauración del Núcleo, sino el poder de la perseverancia.',
      emotion: DialogueEmotion.proud,
    ),
    StoryDialogue(
      speaker: 'Sabio Hexágono',
      text:
          'Squishy nos enseñó que el verdadero poder está en levantarse siempre. ¡Eres el Guardián Supremo!',
      emotion: DialogueEmotion.proud,
    ),
    StoryDialogue(
      speaker: 'Squishy',
      text:
          '¡Gracias a todos! Mientras haya elasticidad en nuestros corazones, Cubeland siempre estará a salvo.',
      emotion: DialogueEmotion.happy,
    ),
  ];

  /// Encouraging messages during gameplay
  static const List<String> encouragementMessages = [
    'Una muerte más, una lección más!',
    'Los guardianes nunca se rinden!',
    'Cada caída te acerca a la victoria!',
    'La elasticidad está en tu corazón!',
    'Inténtalo de nuevo, puedes lograrlo!',
    'Has aprendido el patrón. ¡Ahora ejecútalo!',
    'La perseverancia es tu mayor fortaleza!',
    'Cada intento te hace más fuerte!',
  ];

  /// Death milestone messages
  static Map<int, String> deathMilestones = {
    10: '10 muertes... apenas estás calentando!',
    50: '50 muertes. El aprendizaje continúa.',
    100: '100 muertes. La perseverancia es admirable.',
    250: '250 muertes. Un verdadero guardián en formación.',
    500: '500 muertes. Tu determinación es inquebrantable.',
    1000: '1000 muertes. Eres la personificación de la elasticidad.',
    2487: 'Dr. Angulus predijo 2487 muertes. ¡Estás en el camino correcto!',
  };

  /// Level descriptions
  static const Map<String, String> levelDescriptions = {
    '1-1': 'El comienzo del viaje. Aprende los controles básicos.',
    '1-5': 'Las sierras se vuelven más rápidas. Observa los patrones.',
    '1-10': 'La mitad del bosque. Los pinchos ocultos aparecen.',
    '1-15': 'El Guardián del Bosque. Tu primera prueba real.',
    '2-1': 'Bienvenido a la fábrica. El fuego es implacable.',
    '2-5': 'Plataformas móviles. El timing es todo.',
    '2-10': 'Los ventiladores complican el movimiento.',
    '2-15': 'Mega-Pistonbot 3000. Precisión absoluta requerida.',
    '3-1': 'Las ruinas ancestrales. Respeta las trampas antiguas.',
    '3-5': 'Bloques que caen. Mantén el ritmo.',
    '3-10': 'Los guardianes de piedra disparan. Nunca pares.',
    '3-15': 'El Golem Guardián. Demuestra tu valía.',
  };
}

/// Dialogue structure
class StoryDialogue {
  final String speaker;
  final String text;
  final DialogueEmotion emotion;

  const StoryDialogue({
    required this.speaker,
    required this.text,
    required this.emotion,
  });
}

/// Dialogue emotions
enum DialogueEmotion {
  neutral,
  happy,
  sad,
  angry,
  determined,
  nervous,
  proud,
  serious,
  warning,
  dramatic,
  evil,
  awed,
}
