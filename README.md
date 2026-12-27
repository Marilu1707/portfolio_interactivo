# 🧀 Portfolio Interactivo de Data Science

**Autora:** María Luján Massironi  
**Carreras:** Ingeniería en Inteligencia Artificial (UP) · Negocios Digitales (UADE)  
**Demo:** [portfolio-interactivo.vercel.app](https://portfolio-interactivo.vercel.app/)

---

## Descripción

Portfolio interactivo que combina **gamificación con Data Science**. Usando la temática kawaii de "Nido Mozzarella", la app permite jugar un simulador de pedidos y luego analizar los datos generados con herramientas reales: EDA, predicción ML en vivo y A/B testing.

Cada sección representa una parte del ciclo de análisis de datos: desde la recolección (juego) hasta la comunicación de insights (dashboard ejecutivo).

La IA fue compañera de trabajo durante el desarrollo — para explorar ideas, entender errores y pensar mejores implementaciones. Eso también es una habilidad que vale la pena desarrollar.

---

## Cómo se recorre

Un ratoncito animado recibe a la persona, explica qué hace la página y qué datos guarda, y la guía por **nueve paradas**. Cada parada visitada suma un quesito y le regala un outfit.

- **Paradas 1 a 6:** trabajan con los datos que genera la propia partida.
- **Paradas 7 a 9:** trabajan con datos reales, de los proyectos de Data Science II y III.
- **Privacidad:** el nombre, los puntos, los pedidos y las paradas visitadas quedan en el navegador. La home los muestra y permite borrarlos. Los quesos elegidos en la parada 4 se comparten sin nombre ni identificador.

---

## Funcionalidades

| Sección | Descripción |
|---------|-------------|
| 🎮 **Nido Mozzarella** | Juego de 60s: atendé pedidos de quesos, sumá puntos y generá datos para análisis |
| 📊 **EDA Interactiva** | Gráficos de barras, donuts, rankings + estadísticas descriptivas (media, mediana, CV%) |
| 📦 **Inventario** | Control de stock con semáforos visuales (🟢 ok · 🟡 bajo · 🔴 crítico) |
| 🤖 **Adiviná el futuro** | El ratoncito apuesta qué queso vas a elegir y aprende de la respuesta. El modelo es uno solo, compartido entre todas las visitas |
| 🧪 **A/B Testing** | Z-test de dos proporciones con CI, Cohen's h, veredicto visual e interpretación contextual |
| 📋 **Dashboard** | KPIs, métricas ML, insights automáticos con evaluación de accuracy |
| 📈 **Mercado del queso** | Producción real de quesos (INDEC) y pronóstico con su margen de error |
| 💬 **Voz del cliente** | Clasificador de reseñas en vivo (TF-IDF + regresión logística) y polaridad por aspecto |
| ✍️ **Lector de lotes** | Red neuronal que lee el número que dibujás, entrenada con MNIST |

---

## Formación y proyectos

La home suma tres secciones con lo que vengo estudiando:

- **Proyectos:** accesos directos a los repositorios principales.
  - [Nido Mozzarella · ML](https://github.com/Marilu1707/nido-mozzarella-data-science): pronóstico de la producción de quesos con APIs públicas, validación cruzada temporal, ensamble de modelos y SHAP.
  - [Diplomatura · entregas](https://github.com/Marilu1707/diplomatura-entregas): todas las entregas de la diplomatura, materia por materia.
- **Cursos con certificado (Coderhouse):** SQL, Metodologías Ágiles y Oratoria. Al tocar cada uno se abre el certificado.
- **Facultad:** materias de Ingeniería en Inteligencia Artificial (UP) y de programación.
  - Sistemas Digitales I y Computación Aplicada.
  - Estructura y Algoritmos.

---

## Data Science en detalle

| Concepto | Implementación |
|----------|---------------|
| **Regresión logística multiclase** | Softmax con SGD online y L2: 6 quesos según qué se come y con quién. Las mismas cuentas en Dart (navegador) y JavaScript (servidor) |
| **Aprendizaje compartido** | `api/quesos.mjs` en Vercel Functions, con el modelo guardado en Vercel Blob. Solo guarda la situación y el queso elegido |
| **Evaluación** | Cada apuesta se hace antes de ver la respuesta; la curva compara contra elegir al azar |
| **Explicabilidad** | La página muestra los puntajes que suma cada predicción y de cuántas respuestas salen |
| **Estadísticas Descriptivas** | Media, mediana, desviación estándar, coeficiente de variación |
| **A/B Testing** | Z-test dos proporciones, p-value, intervalos de confianza, Cohen's h |
| **NLP en el navegador** | TF-IDF + regresión logística entrenados en scikit-learn y ejecutados en Dart, con las palabras que más pesaron |
| **Deep Learning en el navegador** | Red densa 784-128-64-10 entrenada en Keras, con pesos en 8 bits (97,4% en test) |
| **Visualización** | fl_chart (barras, donuts), semáforos de stock, badges de métricas |

---

## Tecnologías

| Tecnología | Uso |
|-----------|-----|
| Flutter + Dart | Framework principal (CanvasKit renderer) |
| fl_chart | Visualizaciones interactivas |
| Provider | Gestión de estado |
| Google Fonts | Tipografía |
| Vercel | Hosting y deploy automático |

---

## Instalación local

```bash
# 1. Clonar el repositorio
git clone https://github.com/Marilu1707/portfolio_interactivo.git
cd portfolio_interactivo

# 2. Instalar dependencias
flutter pub get

# 3. Correr en el navegador
flutter run -d chrome
```

Para compilar la versión de producción:

```bash
flutter build web --release
```

---

## Pantallas

| Ruta | Descripción |
|------|-------------|
| `/welcome` | Pantalla de bienvenida |
| `/` | Home — CV, skills, educación, niveles |
| `/level1` | Juego Nido Mozzarella |
| `/level2` | EDA Interactiva |
| `/level3` | Inventario |
| `/level4` | Predicción ML |
| `/level5` | A/B Testing |
| `/dashboard` | Dashboard Ejecutivo |
| `/mercado` | Mercado del queso (Data Science II) |
| `/resenas` | Voz del cliente (Data Science III) |
| `/digitos` | Lector de lotes (Data Science III) |

---

## Deploy en Vercel

El proyecto se despliega automáticamente al hacer push a `main`.

Para deploy manual:

```bash
npm i -g vercel
flutter build web --release
vercel deploy build/web --prod
```

---

## Contacto

- ✉️ [mlujanmassironi@gmail.com](mailto:mlujanmassironi@gmail.com)
- 💼 [LinkedIn](https://www.linkedin.com/in/maria-lujan-massironi/)
- 🐙 [GitHub](https://github.com/Marilu1707)

---

Portfolio Interactivo — hecho con amor, datos y mucho queso. 🧀🐭
