import 'package:flame/components.dart';
import 'forest_levels.dart';
import 'ruins_levels.dart';
import 'factory_levels.dart';
import 'ruins_levels.dart';

/// Sistema de gestión de niveles - 10 niveles épicos que cuentan toda la historia
class LevelManager {
  // 10 Niveles totales:
  // Niveles 1-4: Bosque de Sierras + Fragmento Verde
  // Niveles 5-7: Fábrica Ardiente + Fragmento Rojo
  // Niveles 8-9: Ruinas Olvidadas + Fragmento Dorado
  // Nivel 10: Enfrentamiento Final con Dr. Angulus

  static World getLevel(int levelNumber) {
    switch (levelNumber) {
      // MUNDO 1: BOSQUE DE SIERRAS
      case 1:
        return ForestLevel1(); // Introducción - El escape
      case 2:
        return ForestLevel2(); // Profundizando en el bosque corrupto
      case 3:
        return ForestLevel3(); // Las sierras mecánicas
      case 4:
        return ForestBossLevel(); // Boss: Árbol Mecánico + Fragmento Verde

      // MUNDO 2: FÁBRICA ARDIENTE
      case 5:
        return FactoryLevel1(); // Entrada a la fábrica
      case 6:
        return FactoryLevel2(); // El corazón industrial
      case 7:
        return FactoryBossLevel(); // Boss: Mega-Pistonbot + Fragmento Rojo

      // MUNDO 3: RUINAS OLVIDADAS
      case 8:
        return RuinsLevel1(); // El templo ancestral
      case 9:
        return RuinsBossLevel(); // Boss: Golem Guardián + Fragmento Dorado

      // NIVEL FINAL
      case 10:
        return FinalBossLevel(); // Batalla final contra Dr. Angulus

      default:
        return ForestLevel1();
    }
  }

  static String getLevelName(int levelNumber) {
    switch (levelNumber) {
      case 1:
        return "Capítulo 1: El Escape";
      case 2:
        return "Capítulo 2: Bosque Corrupto";
      case 3:
        return "Capítulo 3: Las Sierras Mecánicas";
      case 4:
        return "Capítulo 4: El Árbol Guardián";
      case 5:
        return "Capítulo 5: Entrada a la Fábrica";
      case 6:
        return "Capítulo 6: Corazón Industrial";
      case 7:
        return "Capítulo 7: El Mega-Pistonbot";
      case 8:
        return "Capítulo 8: Templo Ancestral";
      case 9:
        return "Capítulo 9: El Golem Guardián";
      case 10:
        return "Capítulo Final: Dr. Angulus";
      default:
        return "Nivel $levelNumber";
    }
  }

  static String getWorldName(int levelNumber) {
    if (levelNumber >= 1 && levelNumber <= 4) {
      return "Mundo 1: Bosque de Sierras";
    } else if (levelNumber >= 5 && levelNumber <= 7) {
      return "Mundo 2: Fábrica Ardiente";
    } else if (levelNumber >= 8 && levelNumber <= 9) {
      return "Mundo 3: Ruinas Olvidadas";
    } else if (levelNumber == 10) {
      return "Enfrentamiento Final";
    }
    return "Mundo Desconocido";
  }

  static String getLevelDescription(int levelNumber) {
    switch (levelNumber) {
      case 1:
        return "Squishy escapa del templo mientras Dr. Angulus roba el Núcleo...";
      case 2:
        return "El bosque ha sido corrompido por las Semillas Mecánicas Malditas.";
      case 3:
        return "Las sierras cortan todo a su paso. Encuentra el camino.";
      case 4:
        return "El Árbol Mecánico guarda el Fragmento Verde. ¡Derrótalo!";
      case 5:
        return "La antigua fábrica ahora fabrica solo destrucción.";
      case 6:
        return "El fuego y las máquinas intentan detenerte.";
      case 7:
        return "El Mega-Pistonbot 3000 protege el Fragmento Rojo.";
      case 8:
        return "Las Ruinas Olvidadas ponen a prueba tu valía.";
      case 9:
        return "El Golem Ancestral espera. Demuestra que eres un verdadero guardián.";
      case 10:
        return "¡Enfrenta a Dr. Angulus y restaura el Núcleo de la Elasticidad!";
      default:
        return "";
    }
  }
}
