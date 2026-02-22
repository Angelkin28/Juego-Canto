# 🎨 GUÍA VISUAL DE DISEÑO - SQUISHY DASH

## 🎮 ESTILO VISUAL: PIXEL ART

### Características del Estilo
- **Estética**: Pixel Art / Retro 8-bit/16-bit
- **Resolución de sprites**: Baja resolución con pixeles visibles
- **Anti-aliasing**: DESACTIVADO (bordes pixelados nítidos)
- **Escalado**: Usar "Nearest Neighbor" (sin suavizado)
- **Inspiración**: Juegos retro como Super Mario, Celeste, Terraria

### Directrices de Pixel Art
1. **Sprites del jugador y enemigos**: Diseño pixel art puro
2. **Tiles del mundo**: Texturas pixeladas con paleta limitada
3. **Efectos visuales**: Partículas y animaciones en estilo retro
4. **UI/Menús**: Pueden mezclar pixel art con elementos modernos (fuentes suaves, botones con degradados)
5. **Paleta de colores**: Limitada pero vibrante (estilo 16-bit)

---

## 📐 ESPECIFICACIONES GENERALES

### Paleta de Colores Principal
- **Morado Oscuro**: `#2D1B4E` (Color de fondo principal)
- **Morado Más Oscuro**: `#1A0F2E` (Color de degradado inferior)
- **Dorado**: `#FFD700` (Color de acentos, botones principales, texto importante)
- **Blanco**: `#FFFFFF` (Texto general)
- **Negro**: `#000000` (Sombras, overlays)
- **Gris Oscuro**: `#333333` (Elementos deshabilitados)

### Tipografía
- **Fuente**: System Default (Material Design)
- **Tamaños de Texto**:
  - Títulos principales: 48px, Bold
  - Títulos de sección: 32px, Bold
  - Botones grandes: 22px, Bold
  - Botones medianos: 18px, Bold
  - Texto normal: 16px, Regular
  - Texto pequeño: 14px, Regular
  - Texto muy pequeño: 11px, Regular

### Efectos Generales
- **Degradado de fondo**: Linear de arriba a abajo
  - Inicio: `#2D1B4E`
  - Fin: `#1A0F2E`
- **Sombras de texto**: Color negro con 54% opacidad, desplazamiento (3, 3), blur 6px
- **Bordes redondeados**: 15-20px para botones, 8px para elementos pequeños
- **Elevación de botones**: 8px

---

## 📱 ESTRUCTURA DE PANTALLAS

### 1. PANTALLA DE BIENVENIDA (`pantalla_bienvenida.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│  Logo (Izquierda)                   Botones │
│  Título                             (Derecha│
│                                     Centrado│
│                                     Vertical│
│                                            )│
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Logo (Superior Izquierda)**
- Posición: Top 40px, Left 40px
- Tamaño: 140px × 140px
- Diseño:
  - Círculo con borde dorado de 3px
  - Fondo: Morado oscuro con 10% opacidad blanca
  - Icono: Gamepad (Icons.videogame_asset_rounded)
  - Color del icono: Dorado (#FFD700)
  - Tamaño del icono: 80px
  - Padding interno: 20px

**Título "SQUISHY DASH" (Debajo del logo)**
- Posición: Left 40px, debajo del logo con 30px de separación
- Tamaño de fuente: 48px
- Peso: Bold
- Color: Dorado (#FFD700)
- Letter spacing: 3px
- Sombra: Negro 54% opacidad, offset (3,3), blur 6px

**Botones (Derecha, Centrados Verticalmente)**
- Posición: Right 40px, centrado verticalmente
- Disposición: Columna vertical con 20px de separación entre cada botón
- Tamaño de cada botón: 300px ancho × 60px alto

**Botón "INICIAR SESIÓN"**
- Fondo: Dorado sólido (#FFD700)
- Texto: Negro, 18px, Bold
- Icono: Login (Icons.login, 28px)
- Border radius: 15px
- Elevación: 8px

**Botón "REGISTRARSE"**
- Fondo: Transparente
- Borde: Dorado 2px
- Texto: Dorado, 18px, Bold
- Icono: Person Add (Icons.person_add, 28px)
- Border radius: 15px
- Elevación: 0px

**Botón "SALIR"**
- Fondo: Transparente
- Borde: Blanco 70% opacidad, 2px
- Texto: Blanco 70% opacidad, 18px, Bold
- Icono: Exit (Icons.exit_to_app, 28px)
- Border radius: 15px
- Elevación: 0px

---

### 2. PANTALLA MENÚ PRINCIPAL (`pantalla_menu_principal.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [Foto] Usuario          [⚙]                │ ← Barra superior
│                                             │
│ SQUISHY DASH (Izquierda)                   │
│                                             │
│                                             │
│                              [JUGAR      ] │ ← Botones
│                              [RECORDS    ] │   (Derecha
│                              [TIENDA     ] │   Centrado
│                                             │   Vertical)
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Barra Superior (Top)**
- Padding: 16px todos los lados
- Altura: ~82px

**Foto de Perfil (Izquierda de barra superior)**
- Tamaño: 50px × 50px (cuadrado)
- Border radius: 8px
- Fondo: Dorado (#FFD700)
- Borde: Blanco 2px
- Icono: Person (Icons.person, 30px negro)
- Clickeable → va a Pantalla Perfil

**Nombre de Usuario (Centro de barra superior)**
- Texto: Blanco, 18px, Bold
- Overflow: Ellipsis (corta con ...)

**Botón Configuración (Derecha de barra superior)**
- Icono: Settings (Icons.settings)
- Tamaño: 32px
- Color: Dorado (#FFD700)
- Sin fondo, solo icono

**Título "SQUISHY DASH" (Izquierda, debajo de barra)**
- Posición: Top 120px, Left 40px
- Tamaño: 48px, Bold
- Color: Dorado (#FFD700)
- Letter spacing: 3px
- Sombra: Negro 54%, offset (3,3), blur 6px

**Botones del Menú (Derecha, Centrados Verticalmente)**
- Posición: Right 40px, centrado verticalmente
- Tamaño: 300px ancho × 70px alto
- Separación: 20px entre botones
- Total: 3 botones (JUGAR, RECORDS, TIENDA)

**Estilo de Botones del Menú**
- Fondo: Dorado (#FFD700)
- Texto: Negro, 22px, Bold
- Letter spacing: 1px
- Border radius: 15px
- Elevación: 8px
- Contenido: Icono + Texto centrados horizontalmente
- Iconos: 32px
  - JUGAR: Icons.play_arrow
  - RECORDS: Icons.emoji_events
  - TIENDA: Icons.shopping_cart

---

### 3. PANTALLA DE PERFIL (`pantalla_perfil.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [←]  PERFIL                                │ ← Header
├─────────────────────────────────────────────┤
│                                             │
│  Nombre Usuario              [Foto]        │ ← Info
│  email@ejemplo.com           120x120       │
│                                             │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━    │ ← Separador
│                                             │
│  ESTADÍSTICAS                               │
│  [Carta Nivel Máx.] [Carta Puntaje] ...    │
│                                             │
│             [CERRAR SESIÓN]                 │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Header (Top)**
- Padding: 16px todos los lados
- Fondo: Semi-transparente negro 30%
- Altura: ~80px

**Botón Regresar (Izquierda del header)**
- Icono: Arrow Back (Icons.arrow_back)
- Tamaño: 32px
- Color: Dorado (#FFD700)

**Título "PERFIL" (Centro del header)**
- Texto: Blanco, 28px, Bold
- Letter spacing: 2px

**Sección de Información del Usuario**
- Padding: 24px horizontal
- Layout: Row (fila horizontal)

**Información de Usuario (Izquierda)**
- Expanded: ocupa espacio disponible
- Column vertical con crossAxisAlignment start

**Nombre de Usuario**
- Texto: Blanco, 28px, Bold

**Email**
- Texto: Blanco 70% opacidad, 16px, Regular
- Margin top: 8px

**Foto de Perfil (Derecha)**
- Tamaño: 120px × 120px (circular)
- Borde: Dorado 4px
- Fondo: Dorado (#FFD700)
- Icono: Person (Icons.person, 60px negro)

**Separador (Línea divisoria)**
- Margin vertical: 32px
- Color: Blanco 20% opacidad
- Grosor: 1px

**Título "ESTADÍSTICAS"**
- Texto: Dorado, 24px, Bold
- Margin bottom: 24px
- Centrado

**Tarjetas de Estadísticas**
- Layout: Grid de 2 columnas
- Separación: 16px entre tarjetas
- Tamaño sugerido: ~160px ancho × 120px alto

**Diseño de Cada Tarjeta**
- Fondo: Degradado de morado con opacidad variable
- Border: Dorado 2px
- Border radius: 15px
- Padding: 20px
- Sombra: Dorado 30% opacidad, blur 15px, offset (0, 5)

**Contenido de Tarjetas**
- Icono: 40px, color según tipo
  - Nivel: Icons.leaderboard, cyan
  - Puntaje: Icons.emoji_events, amarillo
  - Coleccionables: Icons.stars, dorado
  - Muertes: Icons.favorite, rojo
- Título: Blanco 70%, 14px
- Valor: Blanco, 28px, Bold

**Botón "CERRAR SESIÓN" (Bottom)**
- Posición: Bottom 40px, centrado
- Tamaño: 300px ancho × 60px alto
- Fondo: Rojo (#DC2626)
- Texto: Blanco, 18px, Bold
- Icono: Logout (Icons.logout, 24px)
- Border radius: 15px
- Elevación: 8px

---

### 4. PANTALLA DE TIENDA (`pantalla_tienda_impl.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [←] TIENDA DE POTENCIADORES    [✓Conectado]│
├─────────────────────────────────────────────┤
│ ┌─────┐  ┌─────┐  ┌─────┐                  │
│ │Item │  │Item │  │Item │  ...              │
│ │ $10 │  │ $10 │  │ $10 │                  │
│ │[BTN]│  │[BTN]│  │[BTN]│                  │
│ └─────┘  └─────┘  └─────┘                  │
│                                             │
│ (Grid horizontal scrollable)                │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Header (Top)**
- Padding: 16px
- Fondo: Semi-transparente negro 30%

**Botón Regresar (Izquierda)**
- Icono: Arrow Back (Icons.arrow_back)
- Tamaño: 32px
- Color: Dorado

**Icono de Tienda (Al lado del botón)**
- Icono: Store (Icons.store)
- Tamaño: 32px
- Color: Dorado
- Fondo: Círculo gris oscuro 50% opacidad, 48px

**Título "TIENDA DE POTENCIADORES"**
- Texto: Blanco, 24px, Bold
- Letter spacing: 1px

**Badge de Conexión (Derecha)**
- Tamaño: Auto × 40px
- Fondo: Verde (#10B981)
- Border radius: 20px
- Padding: 8px horizontal, 12px vertical
- Icono: Check Circle (Icons.check_circle, 20px blanco)
- Texto: "Conectado", blanco, 14px, Bold

**Grid de Items**
- Padding: 24px horizontal
- Grid: 3 columnas en pantallas grandes, 2 en medianas, 1 en pequeñas
- Separación: 16px entre items
- Scroll: Vertical

**Tarjeta de Power-Up (Item Individual)**
- Tamaño sugerido: ~200px ancho (flexible) × ~320px alto
- Border radius: 20px
- Border: 3px (color variable según estado)
  - Owned (comprado): Color del power-up
  - Not owned: Gris (#6B7280)
- Sombra: Color del borde con 30% opacidad, blur 15px, offset (0, 5)

**Estructura Interna de Tarjeta**
```
┌─────────────────┐
│                 │
│     [ICONO]     │ ← Círculo con icono
│                 │
│   Nombre Item   │ ← Título
│   Descripción   │ ← Subtítulo
│                 │
├─────────────────┤ ← Separador
│     $ 10.00     │ ← Precio (si no está comprado)
│    [COMPRAR]    │ ← Botón (cambia según estado)
└─────────────────┘
```

**Icono del Power-Up (Top de tarjeta)**
- Tamaño del contenedor: 70px × 70px (circular)
- Borde: 2px (color según estado)
- Fondo: Color del power-up con opacidad variable
- Icono: 40px
- Efecto de brillo si está comprado (box shadow con blur 15px)

**Nombre del Power-Up**
- Texto: 16px, Bold
- Color: Blanco si comprado, Gris si no
- Centrado
- Max 1 línea con ellipsis

**Descripción**
- Texto: 11px, Regular
- Color: Blanco 70% si comprado, Gris 70% si no
- Centrado
- Max 2 líneas

**Sección de Precio (Bottom de tarjeta)**
- Fondo: Negro 50% opacidad
- Border top: 2px del color del item
- Border radius bottom: 17px
- Padding: 12px

**Precio (Solo si NO está comprado)**
- Texto: "$ 10.00"
- Color: Dorado
- Tamaño: 24px, Bold
- Centrado

**Botones (Variable según estado)**

**Si NO está comprado:**
- Texto: "COMPRAR"
- Fondo: Verde (#10B981)
- Tamaño: Full width × 45px
- Border radius: 12px
- Icono: Shopping Cart (Icons.shopping_cart, 20px)
- Texto: Blanco, 16px, Bold

**Si está comprado y NO activado:**
- Texto: "ACTIVAR"
- Fondo: Azul (#3B82F6)
- Tamaño: Full width × 45px
- Border radius: 12px
- Icono: Power (Icons.power_settings_new, 20px)
- Texto: Blanco, 16px, Bold

**Si está comprado y ACTIVADO:**
- Texto: "DESACTIVAR"
- Fondo: Naranja (#F59E0B)
- Tamaño: Full width × 45px
- Border radius: 12px
- Icono: Power Off (Icons.power_off, 20px)
- Texto: Blanco, 16px, Bold

**Overlay de Candado (Si NO está comprado)**
- Cubre desde top hasta justo antes del botón de comprar
- Fondo: Negro 70% opacidad
- Icono: Lock (Icons.lock)
- Tamaño icono: 48px
- Color: Blanco 50% opacidad
- Centrado vertical y horizontal

**Colores de Power-Ups**
- Doble Salto: Verde (#10B981)
- Velocidad Extra: Cyan (#06B6D4)
- Escudo Protector: Azul (#3B82F6)
- Otros: Variaciones de estos colores

---

### 5. PANTALLA DE REGISTRO (`pantalla_registro.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│                  [←]                        │
│                                             │
│            CREAR CUENTA                     │
│                                             │
│         [Campo Usuario]                     │
│         [Campo Email]                       │
│         [Campo Confirmar Email]             │
│                                             │
│            [REGISTRARSE]                    │
│                                             │
│       ¿Ya tienes cuenta? Inicia sesión      │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Botón Regresar (Top Left)**
- Posición: Top 16px, Left 16px
- Icono: Arrow Back (Icons.arrow_back_ios)
- Tamaño: 24px
- Color: Dorado

**Título "CREAR CUENTA"**
- Posición: Centrado, Top ~100px
- Texto: Dorado, 32px, Bold
- Letter spacing: 2px

**Formulario (Centrado)**
- Width: 400px máximo
- Padding: 32px horizontal
- Separación entre campos: 24px

**Campos de Texto (TextField)**
- Height: 60px
- Border: Dorado 2px
- Border radius: 15px
- Fondo: Negro 30% opacidad
- Padding horizontal: 20px
- Texto: Blanco, 16px
- Hint text: Blanco 50% opacidad
- Iconos (prefixIcon): Dorado, 24px
  - Usuario: Icons.person
  - Email: Icons.email
  - Confirmar: Icons.email_outlined

**Botón "REGISTRARSE"**
- Width: Full
- Height: 60px
- Fondo: Dorado (#FFD700)
- Texto: Negro, 20px, Bold
- Border radius: 15px
- Elevación: 8px
- Margin top: 32px

**Link "¿Ya tienes cuenta?"**
- Posición: Bottom ~40px, centrado
- Texto base: Blanco 70%, 14px
- Texto clickeable: Dorado, 14px, Bold, Underline

---

### 6. PANTALLA INICIAR SESIÓN (`pantalla_iniciar_sesion.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│                  [←]                        │
│                                             │
│           INICIAR SESIÓN                    │
│                                             │
│         [Campo Email]                       │
│                                             │
│         [ENVIAR CÓDIGO]                     │
│                                             │
│       ¿No tienes cuenta? Regístrate         │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

Similar a Pantalla de Registro con las siguientes diferencias:

**Título**
- Texto: "INICIAR SESIÓN"

**Campos**
- Solo un campo: Email
- Icono: Icons.email, Dorado, 24px

**Botón Principal**
- Texto: "ENVIAR CÓDIGO"
- Mismo estilo que botón de registro

**Link Inferior**
- Texto: "¿No tienes cuenta? Regístrate"

---

### 7. PANTALLA VERIFICAR EMAIL (`pantalla_verificar_email.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│                  [←]                        │
│                                             │
│               [📧 ICONO]                    │
│                                             │
│       VERIFICA TU CORREO                    │
│                                             │
│  Hemos enviado un código a:                 │
│       email@ejemplo.com                     │
│                                             │
│         [_ _ _ _ _ _]                       │ ← 6 campos
│                                             │
│            [VERIFICAR]                      │
│                                             │
│         Reenviar código (0:30)              │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Icono Email (Top Center)**
- Posición: Centrado, Top ~80px
- Icono: Email (Icons.email)
- Tamaño: 80px
- Color: Dorado
- Fondo: Círculo negro 30% opacidad, 140px

**Título "VERIFICA TU CORREO"**
- Centrado, debajo del icono (~30px)
- Texto: Blanco, 28px, Bold
- Letter spacing: 2px

**Texto Informativo**
- Centrado
- "Hemos enviado...": Blanco 70%, 16px
- Email: Dorado, 18px, Bold
- Margin vertical: 16px

**Campos de Código OTP**
- Layout: Row con 6 campos
- Tamaño de cada campo: 50px × 60px
- Separación: 8px entre campos
- Border: Dorado 2px
- Border radius: 12px
- Fondo: Negro 30% opacidad
- Texto: Blanco, 24px, Bold, Centrado
- Focus: Border dorado más grueso (3px)

**Botón "VERIFICAR"**
- Width: 300px
- Height: 60px
- Fondo: Dorado
- Texto: Negro, 20px, Bold
- Border radius: 15px
- Margin top: 40px

**Contador y Reenvío**
- Centrado, Bottom ~40px
- Texto: "Reenviar código"
- Color: Blanco 70% si en espera, Dorado si disponible
- Tamaño: 14px
- Contador: (0:30) decrementa cada segundo

---

### 8. PANTALLA MODOS DE JUEGO (`pantalla_modos_juego.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [←]  SELECCIONA MODO DE JUEGO              │
├─────────────────────────────────────────────┤
│                                             │
│   ┌──────────────┐    ┌──────────────┐    │
│   │              │    │              │    │
│   │  [👤 SOLO]  │    │[👥 MULTI]    │    │
│   │              │    │              │    │
│   └──────────────┘    └──────────────┘    │
│                                             │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Header**
- Igual que otras pantallas
- Título: "SELECCIONA MODO DE JUEGO"
- Tamaño: 24px, Bold

**Botones de Modo (2 botones horizontales)**
- Layout: Row con spacing 20px
- Cada botón: Expanded (mismo ancho)
- Padding: 24px horizontal

**Tarjeta de Modo**
- Height: ~200px
- Border: Dorado 3px
- Border radius: 20px
- Fondo: Degradado vertical
  - Top: Morado con 20% opacidad blanca
  - Bottom: Negro 30% opacidad
- Sombra: Dorado 30%, blur 15px, offset (0, 5)
- Padding: 32px

**Contenido de Tarjeta**
- Icono: 80px, Dorado
  - Solo: Icons.person (o Icons.play_circle)
  - Multi: Icons.people (o Icons.diversity_3)
- Texto: "SOLO" o "MULTIJUGADOR"
  - Tamaño: 24px, Bold
  - Color: Dorado
  - Letter spacing: 2px
- Centrado vertical y horizontal

**Estado Hover/Press (si aplicable)**
- Border: Dorado más brillante
- Escala: 1.05
- Sombra más intensa

---

### 9. PANTALLA CONFIGURACIÓN (`pantalla_configuracion.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [←]  CONFIGURACIÓN                          │
├─────────────────────────────────────────────┤
│                                             │
│  AUDIO                                      │
│  ┌─────────────────────────────────────┐   │
│  │ Música         [═══════○] 70%       │   │
│  │ Efectos        [══════○·] 60%       │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  CUENTA                                     │
│  ┌─────────────────────────────────────┐   │
│  │ [Editar Perfil]                     │   │
│  │ [Cambiar Contraseña]               │   │
│  └─────────────────────────────────────┘   │
│                                             │
│  ACERCA DE                                  │
│  Versión 1.0.0                              │
│                                             │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Secciones**
- Padding: 24px horizontal
- Separación entre secciones: 32px

**Título de Sección**
- Texto: Dorado, 18px, Bold
- Margin bottom: 16px
- Letter spacing: 1px

**Contenedor de Sección**
- Fondo: Negro 20% opacidad
- Border: Blanco 10% opacidad, 1px
- Border radius: 15px
- Padding: 20px

**Controles Deslizantes (Sliders)**
- Width: Full
- Height: 40px
- Track:
  - Activo: Dorado
  - Inactivo: Gris 30% opacidad
  - Height: 4px
- Thumb: Círculo dorado, 16px
- Etiqueta de valor: Blanco, 16px (muestra %)

**Botones de Opción**
- Width: Full
- Height: 50px
- Fondo: Transparente
- Border bottom: Blanco 10% opacidad, 1px
- Texto: Blanco, 16px
- Icono derecha: Arrow Forward (Icons.arrow_forward_ios), Blanco 50%, 16px

**Texto de Versión**
- Color: Blanco 50%
- Tamaño: 14px
- Centrado

---

### 10. PANTALLA RECORDS/LEADERBOARD (`pantalla_records.dart`)

#### Layout General
```
┌─────────────────────────────────────────────┐
│ [←]  🏆 CLASIFICACIÓN                       │
├─────────────────────────────────────────────┤
│  #  JUGADOR           PUNTOS    NIVELES     │
│ ┌───────────────────────────────────────┐  │
│ │1️⃣ [foto] Juan       1,250      5      │  │
│ │2️⃣ [foto] María        980      4      │  │
│ │3️⃣ [foto] Pedro        750      3      │  │
│ │4  [foto] Ana          620      3      │  │
│ │5  [foto] Luis         500      2      │  │
│ └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

#### Elementos Visuales

**Header con Icono**
- Icono: Trophy (Icons.emoji_events)
- Tamaño: 32px, Dorado
- Título: "CLASIFICACIÓN"

**Header de Tabla**
- Fondo: Negro 30% opacidad
- Padding: 12px
- Texto: Blanco 70%, 14px, Bold
- Columnas:
  - #: 40px fijo
  - Jugador: Expandido
  - Puntos: 80px fijo
  - Niveles: 80px fijo

**Fila de Jugador**
- Height: 70px
- Fondo alternado:
  - Impar: Negro 10% opacidad
  - Par: Transparente
- Border bottom: Blanco 5% opacidad, 1px
- Padding: 12px

**Posiciones Top 3**
- Medallas/Emojis: 32px
  - 1ro: 🥇 (oro)
  - 2do: 🥈 (plata)
  - 3ro: 🥉 (bronce)
- Fondo destacado: Color sutil
  - 1ro: Dorado 10% opacidad
  - 2do: Gris 10% opacidad
  - 3ro: Naranja 10% opacidad

**Avatar en Lista**
- Tamaño: 40px × 40px (circular)
- Border: Blanco 2px
- Fondo: Dorado si es foto, Gris si es icono

**Nombre de Jugador**
- Texto: Blanco, 16px, Bold si es top 3, Regular si no
- Max width con ellipsis

**Puntos**
- Texto: Dorado si es top 3, Blanco 70% si no
- Tamaño: 18px, Bold
- Format: 1,234 (con comas)

**Niveles Completados**
- Texto: Blanco 50%, 14px
- Format: "X niveles"

---

## 🎨 RECURSOS VISUALES NECESARIOS

### Assets de Imágenes (Carpeta `assets/images/`)

**🎨 IMPORTANTE: TODOS LOS SPRITES DEBEN SER PIXEL ART**

**Jugador (Pixel Art)**
- `jugador/idle.png`: Sprite del jugador en reposo (estilo pixel art)
- `jugador/run-X.png`: Sprites de animación corriendo (múltiples frames, 4-6 frames recomendados)
- `jugador/jump.png`: Sprite saltando
- **Tamaño sugerido**: 64px × 64px por frame
- **Resolución real del sprite**: 16px × 16px o 32px × 32px (escalado a 64px)
- **Estilo**: Pixel art con paleta limitada (8-16 colores por sprite)
- **Fondo**: Transparente (PNG con alpha channel)
- **Detalles**: Bordes nítidos, sin anti-aliasing

**Tiles del Mapa (Pixel Art)**
- `tiles/ground.png`: Tile de suelo (textura pixelada)
- `tiles/platform.png`: Plataforma (estilo retro)
- `tiles/spike.png`: Obstáculo peligroso (pinchos pixelados)
- `tiles/background_tile.png`: Tile de fondo decorativo
- **Tamaño**: 32px × 32px (o 16px × 16px escalado)
- **Estilo**: Pixel art seamless (tileable, se repiten sin costuras)
- **Paleta**: Consistente con los colores del juego

**Iconos/UI** (Estilo Mixto)
- Logo del juego: **Pixel art** personalizado
- Iconos de power-ups: **Pixel art** únicos para cada power-up
- Elementos de menú: Pueden usar Material Icons (modernos) o diseños custom
- **Nota**: Los menús pueden combinar estética moderna (botones suaves, degradados) con elementos pixel art

### Assets de Audio (Carpeta `assets/audio/`)

**Música de Fondo**
- `music/menu_theme.mp3`: Música del menú
- `music/game_theme.mp3`: Música durante el juego
- Formato: MP3, Bitrate 128kbps, Duración: 2-3 minutos en loop

**Efectos de Sonido**
- `sfx/jump.wav`: Sonido de salto
- `sfx/coin.wav`: Recolectar item
- `sfx/death.wav`: Muerte del jugador
- `sfx/button_click.wav`: Click en botones
- `sfx/purchase.wav`: Compra exitosa
- Formato: WAV, 44.1kHz, Mono

---

## 📐 MEDIDAS Y DIMENSIONES CLAVE

### Tamaños de Pantalla Soportados
- **Mínimo**: 360px × 640px (Smartphones pequeños)
- **Óptimo**: 1080px × 1920px (Full HD móvil)
- **Máximo**: 1440px × 2560px (2K móvil)

### Espaciados Estándar
- **Padding de pantalla**: 16-24px
- **Margin entre secciones**: 32px
- **Spacing entre elementos relacionados**: 8-12px
- **Spacing entre elementos no relacionados**: 16-24px

### Tamaños de Botones
- **Botón grande**: 300px ancho × 60-70px alto
- **Botón mediano**: 200px ancho × 50px alto
- **Botón pequeño**: 100px ancho × 40px alto
- **Botón de icono**: 48px × 48px (área clickeable)

### Tamaños de Avatares/Fotos
- **Grande** (Perfil): 120px × 120px
- **Mediano** (Header): 50px × 50px
- **Pequeño** (Lista): 40px × 40px

### Border Radius Estándar
- **Botones principales**: 15px
- **Tarjetas**: 20px
- **Campos de texto**: 15px
- **Elementos pequeños**: 8-12px
- **Avatares**: 50% (circular)

---

## 🎯 DIRECTRICES DE DISEÑO

### Consistencia
1. **Usa siempre los mismos colores** de la paleta definida
2. **Mantén tamaños de texto consistentes** para elementos similares
3. **Border radius uniforme** en elementos del mismo tipo
4. **Espaciado sistemático** usando múltiplos de 4px o 8px

### Accesibilidad
1. **Contraste mínimo 4.5:1** entre texto y fondo
2. **Tamaño mínimo de botones**: 44px × 44px (área táctil)
3. **No usar solo color** para transmitir información
4. **Texto legible** en todos los tamaños

### Jerarquía Visual
1. **Elementos importantes**: Más grandes, colores brillantes, elevación
2. **Elementos secundarios**: Tamaños medianos, colores suaves
3. **Elementos terciarios**: Pequeños, colores apagados

### Animaciones (Opcional pero Recomendado)
1. **Duración**: 200-300ms para UI, 100-150ms para sprites del juego
2. **Easing**: Ease-in-out o curves personalizadas
3. **Aplicar en**:
   - Transiciones de pantalla (UI)
   - Hover/press de botones (UI)
   - Aparición de diálogos (UI)
   - **Animaciones de sprites**: Frame-by-frame (4-8 frames típico)
   - **Movimiento del jugador**: Suave pero con "snapping" a pixels
4. **Animaciones Pixel Art**:
   - Correr: 4-6 frames, loop continuo
   - Saltar: 2-3 frames (subida, peak, bajada)
   - Idle: 2-4 frames, loop lento (breathing effect)
   - Muerte: 4-6 frames, one-shot

---

## 📝 NOTAS PARA DISEÑADORES

### Herramientas Recomendadas
- **Figma**: Para diseño de UI/UX (pantallas de menú)
- **Aseprite**: ⭐ **PRINCIPAL** - Para crear sprites de pixel art (jugador, tiles, enemigos)
- **Piskel**: Alternativa gratuita online para pixel art
- **GraphicsGale**: Otra opción para animaciones pixel art
- **Adobe Photoshop**: Configurar grid de píxeles, sin anti-aliasing
- **Audacity**: Para edición de audio (efectos retro opcionales)

### Exportación de Assets
- **Sprites Pixel Art**: 
  - Formato: PNG con fondo transparente
  - Interpolación: **Nearest Neighbor** (sin suavizado)
  - Sin anti-aliasing en los bordes
  - Tamaño base pequeño (16px, 32px) que se escala en el juego
- **Resoluciones**: @1x suficiente para pixel art (el escalado lo hace el engine)
- **Sprites**: PNG individual o atlas (asegurarse de mantener bordes nítidos)
- **Audio**: Comprimido pero con buena calidad (MP3 128kbps o WAV)
  - Opcional: Efectos de sonido estilo 8-bit/chiptune para consistencia retro

### Estructura de Carpetas Sugerida
```
assets/
├── images/
│   ├── jugador/
│   │   ├── idle.png
│   │   ├── run-1.png
│   │   └── jump.png
│   ├── tiles/
│   │   ├── ground.png
│   │   └── platform.png
│   └── ui/
│       └── logo.png
└── audio/
    ├── music/
    │   ├── menu_theme.mp3
    │   └── game_theme.mp3
    └── sfx/
        ├── jump.wav
        └── coin.wav
```

---

## ✅ CHECKLIST DE DISEÑO

### Antes de Empezar
- [ ] Revisar toda la guía visual
- [ ] Confirmar paleta de colores
- [ ] Preparar herramientas de diseño
- [ ] Crear estructura de carpetas

### Durante el Diseño
- [ ] Seguir medidas exactas especificadas
- [ ] Usar colores de la paleta definida
- [ ] Mantener consistencia en bordes redondeados (UI)
- [ ] Verificar contraste de texto
- [ ] Probar en diferentes tamaños de pantalla
- [ ] **PIXEL ART**: Desactivar anti-aliasing en sprites
- [ ] **PIXEL ART**: Usar paleta de colores limitada (8-16 colores por sprite)
- [ ] **PIXEL ART**: Verificar que los píxeles sean visibles al escalar
- [ ] **PIXEL ART**: Mantener consistencia de estilo en todos los sprites
- [ ] **PIXEL ART**: Crear animaciones frame-by-frame (no tweening)

### Antes de Entregar
- [ ] Exportar assets en formatos correctos
- [ ] Organizar archivos en carpetas apropiadas
- [ ] Verificar nombres de archivos
- [ ] Incluir todas las variantes (@1x, @2x, @3x)
- [ ] Documentar cualquier desviación de la guía

---

## 🎨 EJEMPLOS VISUALES

### Configuración de Sprites Pixel Art (Código de Referencia)
```dart
// Para renderizar sprites pixel art sin suavizado
Sprite sprite = await Sprite.load('jugador/idle.png');

// En el componente del jugador (Flame Engine):
class PlayerComponent extends SpriteComponent {
  @override
  void onLoad() {
    // Desactivar anti-aliasing para mantener píxeles nítidos
    paint.filterQuality = FilterQuality.none;
  }
}

// Para escalar sprites manteniendo bordes pixelados:
Image.asset(
  'assets/images/jugador/idle.png',
  filterQuality: FilterQuality.none, // ← CRÍTICO para pixel art
  width: 64,
  height: 64,
)
```

### Degradado de Fondo (Código de Referencia)
```dart
decoration: BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2D1B4E), Color(0xFF1A0F2E)],
  ),
)
```

### Sombra de Texto (Código de Referencia)
```dart
shadows: [
  Shadow(
    color: Colors.black54,
    offset: Offset(3, 3),
    blurRadius: 6,
  ),
]
```

### Botón Estándar (Código de Referencia)
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Color(0xFFFFD700),
    foregroundColor: Colors.black,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
    elevation: 8,
  ),
  child: Text('TEXTO', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
)
```

---

**VERSIÓN**: 1.0  
**FECHA**: Noviembre 2025  
**PROYECTO**: Squishy Dash - Juego de Plataformas con Sistema de Pagos
