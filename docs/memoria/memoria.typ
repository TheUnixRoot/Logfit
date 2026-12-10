// ============================================================================
// Memoria TFG — Plantilla parallel_for heterogénea implementada en Intel oneAPI
// Autor: Juan Pedro Domínguez Berdún | Tutor: Rafael Asenjo Plaza
// Departamento de Arquitectura de Computadores, Universidad de Málaga (2021)
// ============================================================================

#set document(
  title: "Plantilla parallel_for heterogénea implementada en Intel oneAPI",
  author: "Juan Pedro Domínguez Berdún",
)

#set text(lang: "es", size: 10.5pt)
#set heading(numbering: "1.1.")

// Estilos diferenciados para exportación HTML vs PDF
#show: doc => context {
  if target() == "html" {
    html.elem("link", attrs: (rel: "preconnect", href: "https://fonts.googleapis.com"))
    html.elem("link", attrs: (rel: "preconnect", href: "https://fonts.gstatic.com", crossorigin: ""))
    html.elem("link", attrs: (rel: "stylesheet", href: "https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,700;12..96,800&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600;700&display=swap"))
    html.elem("script", "(function(){var s=null;try{s=localStorage.getItem('portfolio-theme')}catch(e){}document.documentElement.setAttribute('data-theme',s==='dark'?'dark':'light');})();")
    html.elem("style", "
      :root {
        --bg: oklch(97.6% 0.005 85);
        --surface: oklch(99.1% 0.003 85);
        --elevated: oklch(94.8% 0.007 85);
        --fg: oklch(18.5% 0.018 258);
        --fg-sec: oklch(34% 0.016 258);
        --muted: oklch(46% 0.014 258);
        --border: oklch(88.5% 0.008 85);
        --border-strong: oklch(76% 0.013 258);
        --accent: oklch(42% 0.165 258);
        --code-bg: oklch(93.8% 0.011 255);
        --pre-bg: oklch(17.6% 0.016 258);
        --pre-fg: oklch(93.5% 0.007 85);
      }
      html[data-theme='dark'] {
        --bg: oklch(14.5% 0.014 258);
        --surface: oklch(17.6% 0.016 258);
        --elevated: oklch(20.5% 0.018 258);
        --fg: oklch(93.5% 0.007 85);
        --fg-sec: oklch(81% 0.01 258);
        --muted: oklch(66% 0.014 258);
        --border: oklch(24.5% 0.015 258);
        --border-strong: oklch(34% 0.018 258);
        --accent: oklch(73% 0.14 250);
        --code-bg: oklch(22.8% 0.022 258);
        --pre-bg: oklch(12.5% 0.014 258);
        --pre-fg: oklch(93.5% 0.007 85);
      }
      * { box-sizing: border-box; }
      body {
        font-family: 'IBM Plex Sans', system-ui, -apple-system, sans-serif;
        line-height: 1.65;
        color: var(--fg-sec);
        background: var(--bg);
        max-width: 900px;
        margin: 0 auto;
        padding: 2.25rem 1.5rem 4rem;
        -webkit-font-smoothing: antialiased;
      }
      h1, h2, h3, h4 {
        font-family: 'Bricolage Grotesque', 'IBM Plex Sans', sans-serif;
        color: var(--fg);
        line-height: 1.25;
        margin-top: 2.1rem;
        margin-bottom: 0.7rem;
        font-weight: 700;
        letter-spacing: -0.02em;
      }
      h1 { font-size: 2rem; border-bottom: 1px solid var(--border-strong); padding-bottom: 0.45rem; }
      h2 { font-size: 1.35rem; border-bottom: 1px solid var(--border); padding-bottom: 0.35rem; }
      h3 { font-size: 1.08rem; }
      p { margin: 0.8rem 0; text-align: left; }
      strong { color: var(--fg); }
      a { color: var(--accent); text-decoration: none; }
      a:hover { text-decoration: underline; text-underline-offset: 3px; }
      code {
        font-family: 'IBM Plex Mono', ui-monospace, monospace;
        font-size: 0.86em;
        background: var(--code-bg);
        color: var(--fg);
        padding: 0.12em 0.36em;
        border-radius: 4px;
      }
      pre.code-block {
        background: var(--pre-bg);
        color: var(--pre-fg);
        padding: 1rem 1.15rem;
        border-radius: 6px;
        overflow-x: auto;
        font-size: 0.84rem;
        line-height: 1.55;
        margin: 1rem 0;
        border: 1px solid var(--border);
      }
      pre.code-block code {
        background: transparent;
        color: inherit;
        padding: 0;
        font-size: inherit;
      }
      table {
        width: 100%;
        border-collapse: collapse;
        margin: 1.1rem 0;
        font-size: 0.9rem;
        border-top: 1px solid var(--border-strong);
        border-bottom: 1px solid var(--border-strong);
      }
      th, td {
        padding: 0.65rem 0.75rem 0.65rem 0;
        border-bottom: 1px solid var(--border);
        text-align: left;
      }
      thead td, thead th {
        font-family: 'IBM Plex Mono', monospace;
        font-size: 0.78rem;
        text-transform: uppercase;
        letter-spacing: 0.04em;
        font-weight: 600;
        color: var(--muted);
        border-bottom: 1px solid var(--border-strong);
      }
      figure.thesis-figure {
        margin: 1.4rem 0;
        padding: 1rem;
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: 6px;
        text-align: center;
      }
      figure.thesis-figure img {
        max-width: 100%;
        height: auto;
        display: block;
        margin: 0 auto;
        border-radius: 4px;
      }
      figcaption {
        margin-top: 0.65rem;
        font-size: 0.86rem;
        color: var(--muted);
      }
      .title-banner {
        padding: 0 0 1.75rem 0;
        border-bottom: 1px solid var(--border);
        margin-bottom: 1.75rem;
      }
      .title-banner h1 {
        border: none;
        margin: 0.4rem 0;
        padding: 0;
      }
      .title-banner p {
        margin: 0.35rem 0;
        color: var(--muted);
      }
      .dedication {
        text-align: right;
        font-style: italic;
        color: var(--muted);
        margin: 1.5rem 0;
        padding: 0.5rem 1rem;
        border-right: 2px solid var(--accent);
      }
      ul, ol { padding-left: 1.35rem; margin: 0.65rem 0; }
      li { margin: 0.35rem 0; }
    ")
    doc
  } else {
    set page(
      paper: "a4",
      margin: (x: 2.5cm, y: 2.5cm),
      numbering: "1",
    )
    set par(justify: true, leading: 0.65em)
    doc
  }
}

#show raw.where(block: true): it => context {
  if target() == "html" {
    html.elem(
      "pre",
      attrs: (class: "code-block"),
      html.elem(
        "code",
        attrs: (class: if it.lang != none { "language-" + it.lang } else { "" }),
        it.text,
      ),
    )
  } else {
    block(
      fill: rgb("#f8fafc"),
      stroke: 0.6pt + rgb("#cbd5e1"),
      inset: 9pt,
      radius: 4pt,
      width: 100%,
      text(size: 8.5pt, it),
    )
  }
}

#show figure: it => context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "thesis-figure"), {
      it.body
      if it.caption != none {
        html.elem("figcaption", it.caption)
      }
    })
  } else {
    it
  }
}

// --- PORTADA ---
#context {
  if target() == "html" {
    html.elem("div", attrs: (class: "title-banner"), {
      html.elem("p", [ESCUELA TÉCNICA SUPERIOR DE INGENIERÍA INFORMÁTICA · UNIVERSIDAD DE MÁLAGA])
      html.elem("p", [Graduado en Ingeniería Informática])
      html.elem("h1", [Plantilla `parallel_for` heterogénea implementada en Intel oneAPI])
      html.elem("p", [_Intel oneAPI implementation of a heterogeneous `parallel_for` template_])
      html.elem("p", [*Realizado por:* Juan Pedro Domínguez Berdún · *Tutorizado por:* Rafael Asenjo Plaza])
      html.elem("p", [Departamento de Arquitectura de Computadores · Málaga, Febrero / Junio 2021])
    })
  } else {
    align(center)[
      #v(1.5cm)
      #text(size: 13pt, weight: "bold")[ESCUELA TÉCNICA SUPERIOR DE INGENIERÍA INFORMÁTICA] \
      #text(size: 12pt)[GRADUADO EN INGENIERÍA INFORMÁTICA] \
      #text(size: 11pt, fill: rgb("#475569"))[UNIVERSIDAD DE MÁLAGA]
      #v(2.5cm)
      #text(size: 20pt, weight: "bold")[Plantilla `parallel_for` heterogénea implementada en Intel oneAPI]
      #v(0.8cm)
      #text(size: 14pt, style: "italic")[Intel oneAPI implementation of a heterogeneous `parallel_for` template]
      #v(2.5cm)
      *Realizado por:* \
      JUAN PEDRO DOMÍNGUEZ BERDÚN
      #v(0.8cm)
      *Tutorizado por:* \
      RAFAEL ASENJO PLAZA
      #v(0.8cm)
      *Departamento:* \
      ARQUITECTURA DE COMPUTADORES \
      UNIVERSIDAD DE MÁLAGA
      #v(2cm)
      MÁLAGA, JUNIO 2021 \
      _Fecha de la defensa: Febrero de 2021_
    ]
    pagebreak()
  }
}

#context {
  if target() == "html" {
    html.elem("div", attrs: (class: "dedication"), [
      _A mi familia y a Sara por apoyarme todo el tiempo mientras hacía este proyecto._
    ])
  } else {
    v(6cm)
    align(right)[_A mi familia y a Sara por apoyarme todo el tiempo mientras hacía este proyecto._]
    pagebreak()
  }
}

// --- RESUMEN Y ABSTRACT ---
#heading(numbering: none)[Resumen]

Este trabajo consiste en el desarrollo e implementación de un _template_ de alto nivel, basado en la librería `oneTBB` de Intel, que permita la ejecución de bucles paralelos de forma heterogénea (_Heterogeneous Parallel For_). El _template_ se apoya en un planificador llamado *LogFit* que permite el reparto automático de la carga entre los _cores_ de CPU y la GPU. Se proporciona una implementación basada en `oneTBB 2020` que usa las clases `Flow Graph` con soporte de nodos OpenCL (`opencl_node`), y otra basada en `oneAPI/SYCL` y `oneTBB 2021` que permite mantener en el mismo fuente el código de GPU y el de CPU. Este nuevo _template_ permite la ejecución de forma fácil y eficiente de bucles paralelos sobre plataformas heterogéneas CPU-GPU, simplemente proporcionándole el rango de iteraciones del bucle, la función a ejecutar en CPU (en caso de ser este el dispositivo elegido para ejecutar un subrango de las mismas) y el _kernel_ (en lenguaje OpenCL o en SYCL) a ejecutar en la GPU (en caso de ser esta la elegida).

Además de la implementación del _template_ y la comprobación de su correcto funcionamiento, se ha realizado una comparación de rendimientos entre distintas implementaciones de dos _kernels_ computacionales (`Triadd` y `Barnes-Hut`). Además del rendimiento, se ha evaluado tanto la sobrecarga de la nueva abstracción como la reducción del esfuerzo de programación.

*Palabras clave:* C++, TBB, OpenCL, Computación paralela, Computación heterogénea, GPU, oneAPI, DPC++, SYCL.

#heading(numbering: none)[Abstract]

This work consists in the development and implementation of a high level template based on the Intel oneTBB library, which allows the heterogeneous execution of parallel loops (_Heterogeneous Parallel For_) so that they can run on CPU+GPU platforms. This template leverages the LogFit scheduler that automatically distributes the computational load between the CPU cores and the GPU. We provide an implementation based on oneTBB 2020 that uses the Flow Graph classes with OpenCL nodes support, and a different one based on oneAPI/SYCL and oneTBB 2021 that takes advantage of the single-source programming paradigm offered by SYCL. This new template is intended to get easier and more efficient implementations of heterogeneous parallel loops that can run on heterogeneous architectures (CPU-GPU). To that end, the user only has to provide the loop range, the function that CPU will run (in case CPU is the chosen device that is going to run a subrange of iterations) and the kernel (written in OpenCL language or in SYCL), which is offloaded to the GPU (if it is the chosen device).

In addition to the template implementation and verification of its correct behavior, a performance evaluation among different kernel implementations has been carried out. Moreover, the abstraction overhead due to the high level template and the programming effort reduction have been also assessed.

*Key words:* C++, TBB, OpenCL, Parallel computing, Heterogeneous computing, GPU, oneAPI, DPC++, SYCL.

#context {
  if target() != "html" {
    pagebreak()
  }
}

#outline(title: "Índice", indent: auto)

#context {
  if target() != "html" {
    pagebreak()
  }
}

// ============================================================================
// CAPÍTULO 1: INTRODUCCIÓN
// ============================================================================
= Introducción

== Motivación

En muchos casos es importante explotar simultáneamente la potencia de las CPUs y la GPU para conseguir la eficiencia deseada (ya sea en cuanto a rendimiento o en cuanto a consumo de energía). Este reparto de trabajo óptimo entre los distintos dispositivos es todo un reto sobre todo en aplicaciones con una carga de trabajo irregular. En el grupo de investigación _“Parallel Programming Models and Compilers”_ del Departamento de Arquitectura de Computadores de la Universidad de Málaga se ha abordado este problema desde hace algunos años. En este tiempo han propuesto distintas plantillas C++ basadas en Intel TBB [17], así como una variedad de planificadores que se encargan de distribuir la carga entre la CPU y la GPU (o más recientemente también la FPGA).

Desde que se democratizaron las arquitecturas _multicore_ a finales de la primera década de este siglo, se puso de manifiesto la importancia de adaptar (paralelizar) las aplicaciones para que puedan sacar el máximo partido de estas arquitecturas. Más recientemente se han complicado aún más los procesadores de las plataformas de computación ya que han incorporado diversos aceleradores, más prominentemente, unidades gráficas o GPUs (llegando a que 9 de cada 10 PCs integren CPU y GPU en el mismo silicio como dispositivos APU). Es en la implementación de aplicaciones para estas modernas arquitecturas heterogéneas donde surge la necesidad de facilitar a los desarrolladores el aprovechamiento óptimo de los distintos recursos de procesamiento.

El _framework_ `oneAPI` [9] de Intel (próxima generación de las librerías de paralelización que soporta mejoras en legibilidad, eficiencia y simplicidad en la programación de aplicaciones heterogéneas) surge como una solución que extiende el lenguaje C++ y simplifica el mapeo de las distintas tareas en que se puede descomponer una aplicación sobre una arquitectura paralela heterogénea (con CPUs, GPUs y FPGAs).

Dentro de `oneAPI` encontramos la librería `oneTBB` [10] de Intel (_Threading Building Blocks_), implementada sobre el lenguaje C++. Dicha abstracción libera al programador de la necesidad de gestionar detalles de bajo nivel (gestión de _threads_, tareas, sincronización, etc.), permitiendo que se preocupe solamente de descomponer las funcionalidades de su aplicación en tareas sencillas que se ejecutarán de forma dinámica y balanceada, empleando el algoritmo de planificación subyacente _work-stealing_. La librería `oneTBB` arranca un número configurable de hebras de ejecución, que por defecto será igual al número de núcleos de proceso de la unidad de computación, y balanceará la carga mediante el planificador de _work-stealing_ integrado.

Aunque este modelo puede ser eficaz, frecuentemente debemos aprovechar no solo una unidad de computación, sino CPU y GPU de forma simultánea para poder alcanzar los niveles de consumo de energía o tiempo deseados. Dicho balanceo entre las unidades de proceso se complica en la medida que los distintos dispositivos exhiben diferentes capacidades computacionales y los algoritmos mapean de forma diferente en las distintas unidades de computación. En el grupo de investigación _“Parallel Programming Models and Compilers”_ del Departamento de Arquitectura de Computadores de la Universidad de Málaga han propuesto un algoritmo de planificación y particionamiento adaptativo de bucles paralelos denominado *LogFit* (_Logarithmic Fitting_) [8], que proporciona de forma dinámica un rango óptimo de iteraciones del bucle para ser ejecutado en GPU, así como para las CPUs, evitando que alguno de los procesadores quede sobrecargado o a la espera de datos.

Este algoritmo fue implementado inicialmente en un _template_ de alto nivel (`Heterogeneous Parallel_For`) usando el _template_ `pipeline` de TBB para la gestión de tareas y OpenCL [5] para la ejecución de _kernels_ en GPU. Durante las últimas versiones de TBB, Intel ha proporcionado soporte a la ejecución de tareas OpenCL mediante `opencl_node` [13] dentro de `flow_graph`. Por otro lado, usando el lenguaje DPC++ de `oneAPI`, podemos simplificar el desarrollo del código que se ejecuta en GPU bajo el paradigma de fuente única: el programador escribe directamente en C++ e incluye en el mismo fichero el código de CPU y el _kernel_ de GPU.

Con todo esto, este trabajo pretende implementar el algoritmo de planificación LogFit en un _template_ `parallel_for` de alto nivel utilizando las nuevas características de `oneAPI` disponibles:
1. El `opencl_node` de `flow_graph`.
2. El modelo de programación DPC++ / SYCL que evita el uso de OpenCL explícito.

Comúnmente, el cómputo en paralelo requiere de creación de hebras, orquestación de flujos de ejecución y protección ante manipulaciones no deseadas de la memoria compartida. Nuestra implementación delega en `oneTBB` la gestión de concurrencia en arquitecturas _multicore_ heterogéneas (MPSoC), diseñando un grafo de alto nivel con nodos específicos para CPU y GPU y dejando al usuario únicamente la codificación del cuerpo del bucle en C++ y en OpenCL o DPC++.

== Objetivos

El TFG consiste en el desarrollo e implementación de un _template_ de alto nivel empleando `oneAPI` de Intel que permita la ejecución de bucles paralelos de forma heterogénea (`Heterogeneous Parallel_For`) basado en el algoritmo LogFit y usando primero `flow_graph` con soporte de nodos OpenCL, y luego DPC++ para prescindir del lenguaje OpenCL y programar los dispositivos aceleradores en C++.

En el caso de utilizar `opencl_node`, se crea un `flow_graph` que reemplaza al `pipeline` de la implementación original y todo el código de soporte OpenCL por nodos OpenCL del grafo. En DPC++ se conserva tanto una versión `pipeline` como una versión `flow_graph`, modificando las estructuras de datos para utilizar punteros USM (_Unified Shared Memory_) y adaptando el planificador para aceptar _kernels_ DPC++.

El proceso seguido para alcanzar estos objetivos comprende:
- *Revisión bibliográfica y documentación* de Intel `oneTBB`, `oneAPI`, `flow_graph` (`opencl_node`) y DPC++ / SYCL.
- *Estudio del planificador existente* basado en `pipeline` sobre TBB para analizar el orden de ejecución y propagación de _tokens_.
- *Re-implementación usando `flow_graph`* con soporte de nodos OpenCL acoplado al algoritmo LogFit.
- *Re-implementación usando DPC++ / SYCL* tanto sobre `flow_graph` (`OneApiScheduler`) como sobre `pipeline` (`OnePipelineScheduler`), eliminando la necesidad de OpenCL.
- *Evaluación experimental* en una plataforma Intel Core con GPU integrada, comparando rendimiento y simplicidad de uso.
- *Extracción de resultados y conclusiones*, ponderando rendimiento, sobrecarga de abstracción y programabilidad.

== Resultados esperados

A priori, prevemos una ligera pérdida de eficiencia en el rendimiento en ciertos escenarios como resultado de la capa de abstracción que `Flow Graph` y `oneAPI` aportan a la ejecución de _kernels_ en GPU. No obstante, cabe esperar una reducción sustancial en la complejidad asociada al uso del _template_ nuevo frente al `Heterogeneous Parallel_For` original al no requerir manejo explícito de estructuras de datos complejas de OpenCL, ni menos aún en `oneAPI`, donde prescindimos de OpenCL completamente.

En el caso de `flow_graph`, cada invocación de `opencl_node` requiere llamadas internas de librería (selector de dispositivo, comunicación entre puertos adyacentes y gestión de _callbacks_), cuya repercusión práctica analizaremos experimentalmente.

== Estructura de la memoria

La presente memoria consta de cinco capítulos:
- *Capítulo 2 (Tecnologías):* Visión general de C++ moderno, OpenCL, Intel `oneTBB` (`flow_graph` y `opencl_node`) e interfaz `oneAPI` (SYCL, DPC++, USM, Level Zero).
- *Capítulo 3 (Ejecución heterogénea de bucles paralelos):* Especificación del problema, algoritmo LogFit, adaptación a `Flow Graph` (`GraphScheduler`) y extensión a `oneAPI` (`OneApiScheduler` y `OnePipelineScheduler`), junto con el patrón factoría con SFINAE.
- *Capítulo 4 (Resultados experimentales):* Comparativa cuantitativa con el _benchmark_ Barnes-Hut (solo CPU, solo GPU y CPU+GPU), análisis de contención en `opencl_node` y métricas de complejidad ciclomática y esfuerzo de programación (C3MS).
- *Capítulo 5 (Conclusiones y líneas futuras):* Síntesis de resultados, modularización, soporte de nuevos aceleradores (FPGAs, NPUs) y convergencia hacia futuros estándares de C++.

// ============================================================================
// CAPÍTULO 2: TECNOLOGÍAS
// ============================================================================
= Tecnologías

== Lenguaje de programación C++

Para el desarrollo de este TFG se ha utilizado el lenguaje de programación C++ en sus estándares modernos: C++14 (empleado mayoritariamente por `oneTBB` [11]), C++11 [6] (`flow_graph`) y C++17 (DPC++ [3]). C++ combina prestaciones cercanas al hardware, abstracción a coste cero (_zero-cost abstractions_), _composability_ y separación de intereses (_separation of concerns_).

Frente a C, C++ introduce clases, métodos y encapsulación de estado, manteniendo la compilación multiplataforma sobre x86, x64 o ARM y múltiples sistemas operativos (Linux, Windows, macOS). En nuestras pruebas experimentales utilizamos Linux sobre arquitectura x86 debido a su disponibilidad, herramientas de monitorización y soporte óptimo de compilación para `oneTBB`.

```cpp
// Comparación Hola Mundo: C++ (arriba) vs C (abajo) — Figura 2
#include <iostream>
int main() {
    std::cout << "Hola Mundo." << std::endl;
    return 0;
}

#include <stdio.h>
int main() {
    printf("Hola Mundo.\n");
    return 0;
}
```

Entre las características clave de C++11 empleadas en nuestra librería destacan:
- *Templates genéricos y programación con funtores* (Figura 3): permiten parametrizar algoritmos y planificadores sobre tipos arbitrarios (`struct`, `class` o tipos base) resueltos en tiempo de compilación.
- *Expresiones lambda* (Figura 4): funciones anónimas con captura de contexto utilizadas en los cuerpos de nodos de `flow_graph` y en los _kernels_ SYCL/DPC++.
- *Inferencia de tipos (`auto`), inicialización uniforme con llaves y `nullptr`*, además de utilidades de metaprogramación en `<type_traits>` como `std::enable_if` [1].

```cpp
// Demostración de Template con funtores en C++ — Figura 3
#include <iostream>

template<typename TipoNumero>
struct Punto {
    TipoNumero x, y;
};

struct PintarPunto {
    template<typename TipoNumero>
    void operator()(Punto<TipoNumero> pto) {
        auto x{pto.x};
        TipoNumero y{pto.y};
        std::cout << "Coordenada X:" << x << std::endl
                  << "Coordenada Y:" << y << std::endl;
    }
};

int main() {
    Punto<int> puntoEntero{-1, 1};
    Punto<double> puntoReal{-0.5, 0.5};
    PintarPunto pintarPunto;
    pintarPunto(puntoEntero);
    pintarPunto<double>(puntoReal);
    return 0;
}
```

```cpp
// Demostración de función lambda en C++ — Figura 4
#include <iostream>

struct Vector {
    double x, y;
};

int main() {
    Vector ejemplo{2, -3};
    auto modulo = [](Vector v) {
        return (v.x * v.x) + (v.y * v.y);
    };
    auto unitarioDe = [modulo](Vector v) {
        Vector unitario{v.x / modulo(v), v.y / modulo(v)};
        return unitario;
    };
    std::cout << "Modulo: " << modulo(ejemplo) << std::endl;
    return 0;
}
```

== Computación en GPU con OpenCL

Para realizar computación heterogénea necesitamos coordinar un procesador común (CPU) y un acelerador gráfico (GPU). La librería OpenCL [5] actúa como interfaz estándar bajo un paradigma maestro-trabajador. Un programa OpenCL se articula en cuatro componentes fundamentales:
1. *Modelo de plataforma*: abstrae los dispositivos accesibles bajo un determinado _driver_.
2. *Modelo de ejecución*: define cómo se traslada la concurrencia al hardware físico mediante contextos, colas de comandos, _work-groups_ (WG) y _work-items_ (WI).
3. *Kernel de ejecución*: rutina paralela escrita en OpenCL C que ejecuta cada WI.
4. *Modelo de memoria*: abstrae las memorias global, local, constante y privada mediante estructuras como `buffer` [12], imágenes y `pipe` (FIFO).

=== Plataforma y dispositivo

Un dispositivo OpenCL está compuesto por unidades de cómputo (_compute units_) y éstas por elementos de procesamiento (_processing elements_). En tiempo de ejecución, la aplicación debe descubrir las plataformas disponibles mediante `clGetPlatformIDs` y enumerar sus dispositivos mediante `clGetDeviceIDs`:

```cpp
// Interfaz de selección de plataforma y dispositivo en OpenCL — Figura 6
cl_int clGetPlatformIDs(
    cl_uint num_entries, cl_platform_id *platforms, cl_uint *num_platforms
);

cl_int clGetDeviceIDs(
    cl_platform_id platform, cl_device_type device_type, cl_uint num_entries,
    cl_device_id *devices, cl_uint *num_devices
);
```

=== Modelo de ejecución y programación del kernel

Una vez seleccionados plataforma y dispositivo, se crea un *contexto* que coordina anfitrión (_host_) y dispositivos, gestión de memoria y colas de comandos (_command queues_). El trabajo enviado a la GPU se divide en _work-groups_ (WG) y éstos en _work-items_ (WI), mapeados sobre las unidades de cómputo físicas. Los WI pertenecientes al mismo WG comparten espacio de memoria local y primitivas de sincronización.

=== Implicaciones del NDRange

El espacio de índices se define mediante un `NDRange` (_N-Dimensional Range_) de hasta tres dimensiones. Por ejemplo, para sumar un vector unidimensional el `NDRange` toma la forma `{size_vector, 1, 1}`, mientras que para matrices bidimensionales será `{size_dim1, size_dim2, 1}`. A partir de OpenCL 2.0 no es obligatorio especificar explícitamente el tamaño del WG, propiedad aprovechada por `oneTBB` al requerir únicamente el `NDRange` en la creación del `opencl_node`.

=== Modelo de memoria

OpenCL define transferencias explícitas entre la memoria del anfitrión y las memorias del acelerador mediante `cl::Buffer` (`buffer` [12]), imágenes y colas FIFO (`pipe`), garantizando portabilidad entre fabricantes.

== Librería Intel one Threading Building Blocks

Intel `oneTBB` es una librería C++ multiplataforma basada en el modelo de tareas. En lugar de obligar al programador a gestionar hilos de sistema operativo, permite expresar la aplicación como un conjunto de tareas independientes que un planificador basado en _work-stealing_ balancea dinámicamente entre los _workers_. Sus principales ventajas son:
- *Abstracción basada en tareas* independiente del sistema operativo.
- *Planificador _work-stealing_*: los hilos ociosos roban tareas de las colas de otros hilos.
- *Paralelización a nivel de datos* escalable automáticamente al número de núcleos.
- *Interfaz genérica mediante plantillas C++* e interoperabilidad con otras librerías.

En `oneTBB 2020`, Intel incluye `flow_graph` junto con `opencl_node` [13], heredero de `streaming_node`, que permite invocar un _kernel_ OpenCL pasando una tupla de argumentos de entrada y conectando puertos de salida hacia nodos sucesores sin gestionar manualmente la compilación del programa OpenCL ni las colas de comandos. Como limitación de su estado preliminar, el filtro por defecto se restringe a la primera plataforma OpenCL detectada por el sistema.

=== Flow Graph al detalle

Para emplear `flow_graph` con soporte OpenCL incluimos `tbb/flow_graph_opencl_node.h` (activando `TBB_PREVIEW_FLOW_GRAPH_NODES` y `TBB_PREVIEW_FLOW_GRAPH_FEATURES`). Instanciamos un objeto `tbb::flow::graph`, creamos nodos (`function_node`, `join_node`, `split_node`, `opencl_node`), los conectamos mediante `make_edge`, disparamos el flujo inicial con `try_put()` y esperamos la finalización global con `wait_for_all()`.

#figure(
  image("../assets/diagrams/flow-graph-hello.svg", width: 92%),
  caption: [Figura 9: Representación del grafo implementado en la Figura 10.],
)

```cpp
// Ejemplo de un Hola mundo empleando TBB Flow Graph — Figura 10
#define TBB_PREVIEW_FLOW_GRAPH_NODES 1
#define TBB_PREVIEW_FLOW_GRAPH_FEATURES 1

#include <tbb/flow_graph.h>
#include <iostream>
#include <string>

using namespace std;
using namespace tbb;

int main() {
    flow::graph grafo;
    flow::function_node<string, string> holaMundoNode(
        grafo, flow::unlimited,
        [](string nombre) -> string { return "Hola " + nombre; }
    );
    flow::function_node<string> consoleOutNode(
        grafo, flow::unlimited,
        [](string texto) { cout << texto << endl; }
    );
    flow::make_edge(holaMundoNode, consoleOutNode);
    holaMundoNode.try_put("Juan");
    grafo.wait_for_all();
    return 0;
}
```

=== Opencl_node al detalle

El comportamiento de `opencl_node` se controla mediante tres funtores/plantillas:
- `DeviceFilter`: genera la lista de dispositivos compatibles de la primera plataforma.
- `Factory`: proporciona a `opencl_node` los dispositivos filtrados.
- `DeviceSelector`: selecciona en cada invocación qué dispositivo ejecutará el _kernel_.

Inspirados en el capítulo 19 de _Pro TBB_ [17], implementamos un `GpuDeviceSelector` que cachea el dispositivo GPU en la primera búsqueda para evitar el coste repetido de selección en cada chunk:

```cpp
// DeviceSelector con caché de dispositivo (lib/lib/Helpers/Graph/DataStructures.cpp) — Figura 11
struct GpuDeviceSelector {
private:
    bool firstTime = true;
    tbb::flow::interface11::opencl_device device;
public:
    template<typename DeviceFilter>
    tbb::flow::opencl_device operator()(tbb::flow::opencl_factory<DeviceFilter> &f) {
        if (this->firstTime) {
            this->firstTime = false;
            auto deviceIterator = std::find_if(
                f.devices().cbegin(), f.devices().cend(),
                [](const tbb::flow::opencl_device &d) {
                    return d.type() == CL_DEVICE_TYPE_GPU;
                }
            );
            this->device = deviceIterator == f.devices().cend()
                ? *f.devices().cbegin()
                : *deviceIterator;
        }
        return this->device;
    }
};
```

== Interfaz oneAPI

Intel `oneAPI` [14] evoluciona el modelo heterogéneo hacia una interfaz unificada basada en el compilador DPC++ y el estándar SYCL [16], permitiendo alojar en un *único fichero fuente* tanto el código del anfitrión (CPU) como los _kernels_ de aceleradores (GPU, FPGA).

=== El compilador DPC++ y estándar SYCL

Mientras `oneTBB` funciona como API C++ estándar pero exige ficheros `.cl` externos cuando usa `opencl_node`, `oneAPI` combina `oneTBB` con DPC++ para unificar compilación, selección de dispositivos y gestión de memoria.

=== SYCL

SYCL es un estándar abierto basado en C++ con paradigma de fuente única [15]. El desarrollador crea una `cl::sycl::queue` asociada a un selector de dispositivo (`cpu_selector` o `gpu_selector`), encapsula datos en `buffer` con `accessor` o punteros compartidos, y envía trabajo mediante `queue.submit([&](handler &h){ ... })`.

```cpp
// Ejemplo de programa simple en SYCL (Data Parallel C++, adaptado) — Figura 12
constexpr int NUM = 16;
#include <CL/sycl.hpp>
#include <iostream>
using namespace cl::sycl;

int main() {
    int data[NUM];
    {
        queue myGPUQueue{gpu_selector{}};
        buffer<int, 1> buf{data, range<1>{NUM}};
        myGPUQueue.submit([&](handler &h) {
            auto writeResult = buf.get_access<access::mode::discard_write>(h);
            h.parallel_for<class simple_test>(range<1>{NUM}, [=](id<1> idx) {
                writeResult[idx] = idx[0];
            });
        });
    }
    for (int i = 0; i < NUM; i++)
        std::cout << "data[" << i << "] = " << data[i] << "\n";
    return 0;
}
```

#figure(
  table(
    columns: (auto, auto, 1fr),
    align: left,
    [*Work Type*], [*Handler class method*], [*Summary*],
    [Device code execution], [`single_task`], [Execute a single instance of a device function.],
    [Device code execution], [`parallel_for`], [Launch device code with different combinations of work sizes.],
    [Device code execution], [`parallel_for_work_group`], [Launch a kernel using hierarchical parallelism.],
    [Explicit memory operation], [`copy`], [Copy data between locations specified by accessor, pointer, and/or `shared_ptr` as part of the DAG.],
    [Explicit memory operation], [`update_host`], [Trigger update of host data backing of a buffer object.],
    [Explicit memory operation], [`fill`], [Initialize data in a buffer to a specified value.],
  ),
  caption: [Tabla 1: Funciones de la clase `handler` (Data Parallel C++, adaptado).],
)

=== DPC++

DPC++ (_Data Parallel C++_) extiende ISO C++ y Khronos SYCL incorporando *Unified Shared Memory (USM)*: un modelo unificado de memoria basado en punteros (`malloc_shared`, `malloc_device`, `malloc_host`) que permite compartir estructuras directamente entre el código C++ del host y los _kernels_ de GPU sin necesidad de reescribir el código con `buffer` y `accessor`. Además, ofrece colas ordenadas y seguimiento de dependencias de tareas.

=== oneAPI al detalle

Los componentes principales de `oneAPI` relevantes para este proyecto incluyen:
- *DPC++*: lenguaje y compilador base de fuente única para CPUs, GPUs y FPGAs.
- *oneDPL*: biblioteca de algoritmos paralelos alineada con C++ STL para aceleradores.
- *Level Zero*: interfaz de bajo nivel para interactuar directamente con el hardware subyacente.
- *oneTBB*: librería de paralelismo de tareas y grafos de flujo sobre sistemas multiprocesador.

// ============================================================================
// CAPÍTULO 3: EJECUCIÓN HETEROGÉNEA DE BUCLES PARALELOS
// ============================================================================
= Ejecución heterogénea de bucles paralelos

== Especificación del problema

Nuestro objetivo es optimizar la ejecución heterogénea (CPU+GPU) de bucles paralelos `parallel_for` ocultando un planificador dinámico dentro de un _template_ de alto nivel que reparta las iteraciones en bloques o _chunks_ procesados simultáneamente por CPU y GPU. Para mantener una alta productividad del programador, el usuario únicamente debe especificar el rango de iteraciones, la rutina para un _chunk_ en CPU y el _kernel_ equivalente para GPU.

== Heterogeneous Parallel_For

La implementación de partida, basada en `tbb::pipeline`, exige al usuario compilar el _kernel_ OpenCL y definir manualmente las estructuras de memoria compartida (`HBuffer` y `HTask`), además de integrar las medidas de rendimiento dentro de los filtros del _pipeline_. El control de concurrencia se realiza mediante _tokens_: tantos _tokens_ de CPU como núcleos configurados y un _token_ de GPU para evitar lanzar múltiples _kernels_ concurrentes sobre la GPU.

```cpp
// Esquema clásico basado en HTask y HBuffer — Figura 13
#include "HTask.h"
#include "HBuffer.h"
using namespace hbb;

class Body : public HTask {
    HBuffer<int> *buf_a;
public:
    Body(KernelInfo k, HBuffer<int> *buf_a) : HTask(k), buf_a(buf_a) {}
    void operatorCPU(int begin, int end) {
        int *a = buf_a->getHostPtr(BUFF_RW);
        for (int i = begin; i < end; i++) a[i] = a[i] + 1;
    }
    void operatorGPU(int begin, int end) {
        setKernelArg(0, sizeof(int), &begin);
        setKernelArg(1, sizeof(int), &end);
        setKernelArg(2, sizeof(BUFF), buf_a->getDevicePtr(BUFF_RW));
        launchKernel(begin, end);
    }
};
```

El algoritmo de particionado subyacente (`LogFit`) es totalmente reutilizable si se desacopla mediante una interfaz limpia, objetivo central de nuestra refactorización modular.

=== LogFit: Algoritmo de particionado

*LogFit* [8] encuentra dinámicamente el tamaño de _chunk_ que maximiza el _throughput_ de la GPU y balancea la carga con los _cores_ de CPU, adaptándose a aplicaciones irregulares y variaciones de carga del sistema operativo. Opera en tres fases más una condición de parada (fase final):

1. *Fase de exploración (`EXPLORATION`):* comienza duplicando el tamaño de _chunk_ (`nextGPUChk *= 2`, ignorando la primera transferencia H2D gracias a `#define H2D`) y midiendo el _throughput_ de GPU hasta detectar el "codo" (_elbow condition_, pendiente inferior a `GPUSLOPE = 0.005`), tras lo cual verifica tres puntos (`ELBOW`) antes de pasar a fase estable.
2. *Fase estable (`STABLE`):* toma cuatro puntos muestreados y ajusta una curva logarítmica de la forma $f(x) = a dot ln(x) + b$. Emplea una recta tangente de referencia (`ref`) para calcular el siguiente tamaño de _chunk_ óptimo en cada nueva muestra de _throughput_, incorporando una segunda oportunidad (`SECONDCHANCE`, `LogFitTHProfit = 0.9`) ante caídas puntuales.
3. *Fase final:* cuando las iteraciones restantes caen por debajo del umbral (`CHKTHRESHOLD = 0.10` o no hay suficientes iteraciones para un chunk completo), decide asignar las iteraciones restantes a GPU, CPU o ambas para minimizar el tiempo de finalización.

#figure(
  image("../assets/diagrams/logfit-phases.svg", width: 96%),
  caption: [Figuras 14 y 15: Máquina de estados del algoritmo LogFit y ajuste logarítmico del tamaño de _chunk_.],
)

== Adaptación a Flow Graph

En lugar de usar `tbb::pipeline`, diseñamos `GraphScheduler` sobre `tbb::flow::graph` con cuatro nodos, recibiendo el número de CPUs y GPUs, el rango total de iteraciones, el cuerpo heredado de `IGraphBody` y una instancia de `IEngine` (`LogFitEngine`).

=== Uso y funcionamiento

Para simplificar el uso al desarrollador sin exponer la mecánica interna de `oneTBB`, el usuario define:
- Sus tipos de datos (`t_index`, `dim_range`, `buffer_f`, `type_gpu_node`).
- Una clase que hereda de `IGraphBody` implementando `OperatorCPU(begin, end)`, `GetGPUArgs(t_index)`, `GetVsize()` y `GetNDRange()`.
- El fichero fuente `.cl` del _kernel_ OpenCL, cuyo primer argumento debe ser obligatoriamente la estructura `t_index`.

=== Ejemplo de uso

A continuación se muestran las estructuras reales y la implementación para la suma de dos vectores (`TriaddGraphBody`):

```cpp
// TriaddGraphDataStructures.h — Figura 16
using t_index = struct _t_index { int begin, end; };
using buffer_f = tbb::flow::opencl_buffer<cl_float>;
using dim_range = std::vector<size_t>;
using type_gpu_node = tbb::flow::tuple<t_index, buffer_f, buffer_f, buffer_f>;
```

```cpp
// TriaddGraphBody.h (extracto real del repositorio) — Figura 17
class TriaddGraphBody : public IGraphBody<dim_range, t_index, buffer_f, buffer_f, buffer_f> {
public:
    size_t vsize;
    dim_range ndRange;
    buffer_f Adevice, Bdevice, Cdevice;
    std::vector<float> Chost;

    void OperatorCPU(int begin, int end) {
        auto size{end - begin};
        auto asub{Adevice.subbuffer(begin, size)};
        auto bsub{Bdevice.subbuffer(begin, size)};
        for (int i = 0; i < size; i++) {
            Chost[begin + i] = asub[i] + bsub[i];
        }
    }

    type_gpu_node GetGPUArgs(t_index indexes) {
        return std::make_tuple(indexes, Adevice, Bdevice, Cdevice);
    }

    int GetVsize() { return vsize; }
    dim_range GetNDRange() { return ndRange; }
};
```

```c
// Kernel OpenCL (triaddPipelineSample.cl) — Figura 18
typedef struct {
    int begin, end;
} t_index;

__kernel void sample(t_index indexes, __global float *Adevice,
                     __global float *Bdevice, __global float *Cdevice) {
    int idx = get_global_id(0) + indexes.begin;
    if (idx >= indexes.end) return;
    Cdevice[idx] = Adevice[idx] + Bdevice[idx];
}
```

```cpp
// Función main para Flow Graph — Figura 19
int main(int argc, char **argv) {
    Params p = ConsoleUtils::parseArgs(argc, argv);
    auto logFitEngine{new LogFitEngine(p.numcpus, p.numgpus, 1, 1)};
    auto body{new TriaddGraphBody()};
    GraphScheduler<LogFitEngine, TriaddGraphBody, t_index, buffer_f, buffer_f, buffer_f>
        logFitGraphScheduler(p, *body, *logFitEngine);
    logFitGraphScheduler.StartParallelExecution();
    delete(body);
    delete(logFitEngine);
    return EXIT_SUCCESS;
}
```

=== Implementación y diseño del grafo

Nuestro grafo modela la ejecución paralela CPU+GPU mediante un grafo cíclico dirigido de cuatro nodos:
1. `processorSelectorNode` (`flow::serial`): recibe _tokens_ (`CPU` o `GPU`), consulta a `LogFitEngine` el siguiente tamaño de _chunk_ y ejecuta `try_put()` sobre el nodo correspondiente sin aristas salientes directas.
2. `cpuNode` (`flow::unlimited`): ejecuta `body.OperatorCPU(indexes.begin, indexes.end)`, mide tiempos con `tbb::tick_count` y devuelve el _token_ `CPU` al selector.
3. `gpuNode` (`tbb::flow::opencl_node`): compila/carga el _kernel_ OpenCL y lo ejecuta sobre el dispositivo GPU seleccionado por `GpuDeviceSelector`.
4. `gpuCallbackReceiver` (`flow::serial`): conectado al puerto de salida 0 (`flow::output_port<0>(gpuNode)`), actúa como receptor de finalización de esta "caja negra" que es `opencl_node`. Al recibir el `t_index` devuelto en el puerto 0, detiene el cronómetro `stopGpu`, registra `engine.recordGPUTh(...)` y reinyecta el _token_ `GPU` en `processorSelectorNode`.

#figure(
  image("../assets/diagrams/flow-graph-architecture.svg", width: 95%),
  caption: [Figura 20: Esquema de la arquitectura de la solución basada en `flow_graph`.],
)

=== Implementación del GraphScheduler

Para desacoplar algoritmo de particionado y estrategia de ejecución definimos las clases abstractas `IScheduler` (Figura 21) e `IEngine` (Figura 22):

```cpp
// lib/lib/Interfaces/Schedulers/IScheduler.cpp — Figura 21
class IScheduler {
protected:
    Params parameters;
    tbb::tick_count startBench, stopBench, startCpu, stopCpu, startGpu, stopGpu;
    double runtime;
    IScheduler(Params p) : parameters{p} {}
public:
    virtual void StartParallelExecution() = 0;
    void startTimeAndEnergy() { startBench = tbb::tick_count::now(); }
    void endTimeAndEnergy() {
        stopBench = tbb::tick_count::now();
        runtime = (stopBench - startBench).seconds() * 1000;
    }
    void saveResultsForBench() { ConsoleUtils::saveResultsForBench(parameters, runtime); }
    virtual void *getEngine() = 0;
    virtual void *getBody() = 0;
    virtual ~IScheduler() {}
};
```

```cpp
// lib/lib/Interfaces/Engines/IEngine.cpp — Figura 22
class IEngine {
public:
    virtual unsigned int getGPUChunk(unsigned int begin, unsigned int end) = 0;
    virtual unsigned int getCPUChunk(unsigned int begin, unsigned int end) = 0;
    virtual void recordGPUTh(unsigned int chunk, float time) = 0;
    virtual void recordCPUTh(unsigned int chunk, float time) = 0;
    virtual void reStart() = 0;
    virtual ~IEngine() {}
};
```

Uno de los retos clave de C++11 en `GraphScheduler` es enviar los argumentos de `GetGPUArgs` a los puertos de entrada del `opencl_node`. Dado que `tbb::flow::tuple` no puede iterarse dinámicamente en tiempo de ejecución, implementamos `dataStructures::try_put` usando *metaprogramación recursiva con `std::enable_if`* para desenrollar la tupla en tiempo de compilación puerto a puerto:

```cpp
// Desenrollado de tuplas en tiempo de compilación (DataStructures.cpp) — Figura 27
template<std::size_t I = 0, typename ...Tg>
inline typename std::enable_if<I == sizeof...(Tg), void>::type
try_put(tbb::flow::opencl_node<tbb::flow::tuple<Tg...>> *node,
        tbb::flow::tuple<Tg...> &args) {}

template<std::size_t I = 0, typename ...Tg>
inline typename std::enable_if<I < sizeof...(Tg), void>::type
try_put(tbb::flow::opencl_node<tbb::flow::tuple<Tg...>> *node,
        tbb::flow::tuple<Tg...> &args) {
    auto t = tbb::flow::get<I>(args);
    tbb::flow::interface11::input_port<I>(*node).try_put(t);
    try_put<I + 1, Tg...>(node, args);
}
```

```cpp
// Inicialización de nodos y ejecución en GraphScheduler.cpp — Figuras 23-29
cpuNode{graph, flow::unlimited, [&](t_index indexes) -> ProcessorUnit {
    startCpu = tick_count::now();
    body.OperatorCPU(indexes.begin, indexes.end);
    stopCpu = tick_count::now();
    engine.recordCPUTh(indexes.end - indexes.begin, (stopCpu - startCpu).seconds());
    return CPU;
}},
gpuNode{graph,
        flow::opencl_program<>(flow::opencl_program_type::SOURCE,
                               parameters.openclFile).get_kernel(parameters.kernelName),
        gpuSelector},
gpuCallbackReceiver{graph, flow::serial, [&](t_index indexes) -> ProcessorUnit {
    stopGpu = tick_count::now();
    engine.recordGPUTh(indexes.end - indexes.begin, (stopGpu - startGpu).seconds());
    return GPU;
}}
```

== Implementación en oneAPI

Para la implementación en `oneAPI` adaptamos tanto el grafo (`OneApiScheduler`) como el _pipeline_ (`OnePipelineScheduler`) sustituyendo OpenCL y sus manejadores por el paradigma de fuente única de DPC++/SYCL y punteros USM (_Unified Shared Memory_).

=== Uso y funcionamiento: Patrón Factoría con SFINAE

Para unificar la instanciación y destrucción segura de planificadores, motores y cuerpos sin exponer punteros ni detalles internos al usuario, introducimos `HelperFactories::SchedulerFactory` apoyado en `std::enable_if` [1]. De este modo, incompatibilidades entre un `Scheduler` y un `Body` (por ejemplo, intentar pasar un `IGraphBody` a `OneApiScheduler`) se capturan en *tiempo de compilación*:

```cpp
// lib/include/scheduler/SchedulerFactory.h — Figuras 30-33
namespace HelperFactories {
    struct SchedulerFactory {
        template<typename TScheduler, typename TEngine, typename TBody, typename ...Args>
        static inline typename std::enable_if<
            std::is_same<TScheduler, GraphScheduler<TEngine, TBody, Args...>>::value &&
            is_graph_body<TBody>(), TScheduler *>::type
        getInstance(Params p, TBody *body) {
            auto engine{HelperFactories::EngineFactory::getInstance<TEngine>(p.numcpus, p.numgpus, 1, 1)};
            return new GraphScheduler<TEngine, TBody, Args...>(p, *body, *engine);
        }

        template<typename TScheduler, typename TEngine, typename TBody, typename ...Args>
        static inline typename std::enable_if<
            std::is_same<TScheduler, OneApiScheduler<TEngine, TBody>>::value &&
            std::is_base_of<IOneApiBody, TBody>::value, TScheduler *>::type
        getInstance(Params p, TBody *body) {
            auto engine{HelperFactories::EngineFactory::getInstance<TEngine>(p.numcpus, p.numgpus, 1, 1)};
            return new OneApiScheduler<TEngine, TBody>(p, *body, *engine);
        }

        template<typename TScheduler, typename TEngine, typename TBody, typename ...Args>
        static inline typename std::enable_if<
            std::is_same<TScheduler, OnePipelineScheduler<TEngine, TBody>>::value &&
            std::is_base_of<IOneApiBody, TBody>::value, TScheduler *>::type
        getInstance(Params p, TBody *body) {
            auto engine{HelperFactories::EngineFactory::getInstance<TEngine>(p.numcpus, p.numgpus, 1, 1)};
            return new OnePipelineScheduler<TEngine, TBody>(p, *body, *engine);
        }

        template<typename TScheduler, typename TEngine, typename TBody>
        static inline void deleteInstance(TScheduler *instance) {
            delete ((TBody*)instance->getBody());
            HelperFactories::EngineFactory::deleteInstance<TEngine>((TEngine*)instance->getEngine());
            delete (instance);
        }
    };
}
```

=== Ejemplo de uso en oneAPI

Con `SchedulerFactory`, el `main` es prácticamente idéntico para `OneApiScheduler` y `OnePipelineScheduler`, reutilizando exactamente el mismo `TriaddOneApiBody` basado en `malloc_shared` y `cl::sycl::queue`:

```cpp
// mainTriaddOneApiGraph.cpp — Figura 34
using MySchedulerType = OneApiScheduler<LogFitEngine, TriaddOneApiBody>;

int main(int argc, char **argv) {
    Params p = ConsoleUtils::parseArgs(argc, argv);
    size_t threadNum{p.numcpus + p.numgpus};
    tbb::global_control gc{tbb::global_control::max_allowed_parallelism, threadNum};

    auto logFitScheduler{HelperFactories::SchedulerFactory::getInstance<
        MySchedulerType, LogFitEngine, TriaddOneApiBody, std::vector<double>
    >(p, new TriaddOneApiBody())};

    logFitScheduler->startTimeAndEnergy();
    logFitScheduler->StartParallelExecution();
    logFitScheduler->endTimeAndEnergy();
    logFitScheduler->saveResultsForBench();

    HelperFactories::SchedulerFactory::deleteInstance<
        MySchedulerType, LogFitEngine, TriaddOneApiBody
    >(logFitScheduler);
    return EXIT_SUCCESS;
}
```

=== IOneApiBody

La clase abstracta `IOneApiBody` exige únicamente `OperatorCPU(int begin, int end)`, `OperatorGPU(int begin, int end)` y `GetVsize()`. Al usar punteros USM (`malloc_shared`), desaparece la duplicación de estructuras host/device y los ficheros `.cl` externos:

```cpp
// TriaddOneApiBody.h (extracto) — Figura 35
void OperatorCPU(int begin, int end) {
    for (int i = begin; i < end; i++) {
        Chost[i] = A[i] + B[i];
    }
}

void OperatorGPU(int begin, int end) {
    using namespace cl::sycl;
    size_t range_size = end - begin;
    auto C = this->Cdevice, A = this->A, B = this->B;
    gpu_queue.submit([&](handler &handler) {
        handler.parallel_for(range<1>{range_size}, id<1>(begin), [=](id<1> idx) {
            if (idx >= end) return;
            C[idx] = A[idx] + B[idx];
        });
    });
    gpu_queue.wait();
}
```

=== OneApiScheduler

Al eliminar `opencl_node` y reemplazarlo por un `flow::function_node` que invoca `body.OperatorGPU(indexes.begin, indexes.end)`, también desaparece la necesidad del nodo `gpuCallbackReceiver`, reduciendo el grafo a tres nodos: `processorSelectorNode`, `cpuNode` y `gpuNode`.

#figure(
  image("../assets/diagrams/oneapi-graph-architecture.svg", width: 92%),
  caption: [Figura 36: Esquema de la arquitectura de la solución basada en `oneAPI` sobre `flow_graph`.],
)

```cpp
// gpuNode en OneApiScheduler.cpp — Figura 38
gpuNode{graph, flow::unlimited,
    [&](execution_range indexes) -> ProcessorUnit {
        startGpu = tick_count::now();
        body.OperatorGPU(indexes.begin, indexes.end);
        stopGpu = tick_count::now();
        engine.recordGPUTh(indexes.end - indexes.begin, (stopGpu - startGpu).seconds());
        return GPU;
    }
}
```

=== OnePipelineScheduler

De forma análoga, `OnePipelineScheduler` conserva la estructura clásica de dos etapas (`SerialFilter` que genera `Bundle*` según LogFit y `ParallelFilter` que despacha a CPU o GPU), eliminando todo el código de compilación OpenCL, colas de comandos y gestión explícita de buffers. Cuando `numgpus < 1`, delega directamente en `tbb::parallel_for` con `tbb::auto_partitioner()`.

#figure(
  image("../assets/diagrams/oneapi-pipeline-architecture.svg", width: 92%),
  caption: [Figura 39: Esquema de la arquitectura de la solución basada en `oneAPI` sobre `pipeline`.],
)

#figure(
  image("../assets/diagrams/class-diagram.svg", width: 96%),
  caption: [Figura 42: Diagrama de clases de la librería incluyendo los _bodies_ para el _benchmark_ Barnes-Hut.],
)

// ============================================================================
// CAPÍTULO 4: RESULTADOS EXPERIMENTALES
// ============================================================================
= Resultados experimentales

== Introducción al benchmarking

Las pruebas de rendimiento se han planteado enfrentando a los cuatro planificadores (`Pipeline`, `Flow Graph`, `oneAPI Graph` y `oneAPI Pipeline`) al mismo conjunto de datos y al mismo algoritmo de particionado (`LogFit`). Para ello utilizamos el _benchmark_ gravitacional irregular de n-cuerpos *Barnes-Hut* [8] con *100.000 cuerpos* (100.000 iteraciones por paso temporal), ejecutando 5 repeticiones por configuración para evitar perturbaciones puntuales del sistema operativo.

La plataforma de pruebas cuenta con un procesador *Intel Core i7-7700HQ* (4 núcleos físicos, 8 hilos lógicos con _Hyper-Threading_) y una GPU integrada *Intel HD Graphics 630* (24 unidades de ejecución) compatible con OpenCL y `oneAPI`/DPC++.

== Ejecución en solo CPU

Partiendo de un único hilo de CPU como línea base (`12.962,7 ms` en el `Pipeline` original), evaluamos la escalabilidad desde 1 hasta 8 hilos de CPU (Tablas 2 y 3). A partir de 5 hilos la mejora se atenúa porque entran en juego los núcleos lógicos de _Hyper-Threading_. `Pipeline` y `oneAPI Pipeline` recortan décimas frente a los modelos `flow_graph` en ejecución solo-CPU gracias a `tbb::parallel_for` con `auto_partitioner`.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: center,
    [*Hilos CPU*], [*Pipeline (ms)*], [*Flow Graph (ms)*], [*oneAPI Graph (ms)*], [*oneAPI Pipeline (ms)*],
    [1], [12.962,70], [12.806,00], [12.886,00], [12.929,40],
    [2], [6.828,51], [7.037,04], [7.069,68], [6.944,16],
    [3], [4.742,25], [4.974,42], [4.965,95], [4.826,35],
    [4], [3.730,15], [3.866,06], [3.877,52], [3.762,99],
    [5], [3.390,87], [3.517,46], [3.521,86], [3.370,96],
    [6], [3.107,36], [3.283,39], [3.296,42], [3.088,10],
    [7], [2.898,41], [3.053,14], [3.068,17], [2.855,26],
    [8], [2.703,51], [2.940,53], [2.938,19], [2.726,62],
  ),
  caption: [Tablas 2 y 3: Tiempo mínimo de ejecución (ms) empleando de 1 a 8 hilos de CPU sin GPU.],
)

== Ejecución solo en GPU

Al ejecutar exclusivamente en la GPU integrada HD Graphics 630, los cuatro planificadores superan ampliamente la marca de los 8 hilos de CPU (~2.700 ms):

#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: center,
    [*Pipeline (ms)*], [*Flow Graph (ms)*], [*oneAPI Graph (ms)*], [*oneAPI Pipeline (ms)*],
    [2.094,98], [1.911,60], [1.969,32], [1.899,46],
  ),
  caption: [Tabla 4: Tiempo mínimo de ejecución (ms) empleando únicamente la GPU.],
)

== Ejecución heterogénea en CPU y GPU

En la ejecución cooperativa GPU + 1..8 hilos de CPU (Tabla 5), las soluciones `oneAPI` muestran un comportamiento más estable, alcanzando `oneAPI Graph` el mejor tiempo global con *1.616,21 ms* en GPU + 8 hilos de CPU (un speedup de ~8× respecto al baseline de 1 hilo y ~1,67× frente a 8 hilos CPU). Por el contrario, `Flow Graph` (`opencl_node`) sufre una degradación severa al llegar a 8 hilos de CPU (*2.941,32 ms*).

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: center,
    [*Hilos CPU (+GPU)*], [*Pipeline (ms)*], [*Flow Graph (ms)*], [*oneAPI Graph (ms)*], [*oneAPI Pipeline (ms)*],
    [1], [1.792,38], [1.746,04], [1.705,43], [1.725,45],
    [2], [2.106,03], [2.048,18], [1.739,69], [2.058,58],
    [3], [1.855,18], [2.051,83], [1.946,54], [1.972,96],
    [4], [1.983,72], [1.603,59], [1.969,35], [1.897,20],
    [5], [1.858,11], [1.883,63], [1.882,55], [1.993,28],
    [6], [1.843,66], [1.620,09], [1.753,63], [1.870,53],
    [7], [1.708,29], [1.609,92], [1.764,32], [1.815,46],
    [8], [1.888,14], [2.941,32], [1.616,21], [1.815,99],
  ),
  caption: [Tabla 5: Tiempo mínimo de ejecución heterogénea (ms) en GPU + 1..8 hilos de CPU.],
)

#figure(
  image("../assets/diagrams/bench-execution.svg", width: 96%),
  caption: [Comparativa gráfica del rendimiento heterogéneo (GPU + 1..8 hilos CPU, Tabla 5).],
)

== Diferencias clave entre Flow Graph y oneAPI

¿Por qué `Flow Graph` con `opencl_node` cae bruscamente al alcanzar 8 hilos de CPU mientras `oneAPI Graph` obtiene su mejor marca? El análisis del número de solicitudes de _chunks_ a LogFit revela la causa raíz: entre 0 y 7 hilos de CPU ambos se comportan de forma similar, pero al saturar los 8 hilos lógicos del sistema, la hebra interna del `opencl_node` deja de solicitar _chunks_ en `Flow Graph`.

Esto ocurre porque la implementación interna de `opencl_node` emplea una *espera activa (_polling / spinning_)* para comprobar la finalización del _kernel_ OpenCL, consumiendo prácticamente un núcleo lógico completo y generando *oversubscription* y cambios de contexto continuos frente a los 8 _workers_ de CPU. Por el contrario, el modelo `oneAPI`/DPC++ realiza una *espera pasiva bloqueante* (`gpu_queue.wait()`), liberando la hebra del sistema operativo hasta que el acelerador concluye su ejecución.

== Rendimientos entre los distintos schedulers

El análisis del número de peticiones de _chunk_ y su tamaño medio confirma la relación inversa entre sobrecarga de lanzamiento y granularidad del balanceo. Con 100.000 iteraciones frente a una GPU de 24 unidades de ejecución, la GPU procesa grandes bloques sin alcanzar saturación completa en todos los casos antes de agotar el espacio de iteraciones; asimismo, `oneAPI Pipeline` presenta ligeramente mayor sobrecarga de sincronización entre filtros que `oneAPI Graph`.

== Complejidad ciclomática y esfuerzo de programación

Para cuantificar la mejora en programabilidad utilizamos la herramienta C3MS [4] evaluando la *Complejidad Ciclomática* (número de caminos independientes) y el *Esfuerzo de Programación de Halstead* sobre los códigos de usuario (Tabla 6) y la propia librería (Tabla 7).

#figure(
  table(
    columns: (auto, auto, auto),
    align: center,
    [*Implementación (C3MS)*], [*Esfuerzo de programación*], [*Complejidad ciclomática*],
    [Pipeline sin modificar (original)], [5.704.702], [117],
    [Pipeline (refactorizado)], [3.647.966], [72],
    [Flow Graph], [3.498.900], [64],
    [oneAPI Pipeline], [3.592.930], [56],
    [oneAPI Graph], [3.201.406], [57],
  ),
  caption: [Tabla 6: Complejidad ciclomática y esfuerzo de programación necesarios para usar los _templates_.],
)

#figure(
  table(
    columns: (auto, auto, auto),
    align: center,
    [*Métrica de librería (C3MS)*], [*Esfuerzo de programación*], [*Complejidad ciclomática*],
    [Librería (`include`)], [2.985.369], [120],
    [Librería (`include` y `lib`)], [4.225.463], [162],
    [Librería original sin modificar], [10.948.225], [262],
  ),
  caption: [Tabla 7: Complejidad ciclomática y esfuerzo de programación de la librería.],
)

#figure(
  image("../assets/diagrams/bench-c3ms.svg", width: 96%),
  caption: [Comparativa visual de esfuerzo de programación y complejidad ciclomática (C3MS, Tabla 6).],
)

Los resultados muestran una reducción de ~43,9% en esfuerzo de programación y ~51,3% en complejidad ciclomática para el usuario al pasar del `Pipeline` original (`5.704.702` / `117`) a `oneAPI Graph` (`3.201.406` / `57`), y una reducción de más del 61% en el esfuerzo de mantenimiento de la propia librería (`10.948.225` a `4.225.463`).

// ============================================================================
// CAPÍTULO 5: CONCLUSIONES Y LÍNEAS FUTURAS
// ============================================================================
= Conclusiones y Líneas Futuras

== Conclusiones sobre el proyecto

Partiendo del `Heterogeneous Parallel_For` desarrollado por el Departamento de Arquitectura de Computadores de la Universidad de Málaga, hemos rediseñado e implementado una librería modular en C++ moderno capaz de soportar cuatro planificadores (`PipelineScheduler`, `GraphScheduler`, `OneApiScheduler` y `OnePipelineScheduler`) acoplados de forma agnóstica al motor de particionado `LogFitEngine`:

- *Desacoplamiento y mantenibilidad:* Separar `IScheduler`, `IEngine` e `IBody` junto con `SchedulerFactory` (SFINAE) permite intercambiar planificadores y motores de particionado sin reescribir la lógica de negocio.
- *Simplicidad con oneAPI y DPC++:* La programación de fuente única y memoria compartida unificada (USM) elimina la necesidad de mantener ficheros `.cl` externos y permite reutilizar exactamente el mismo `IOneApiBody` tanto en `OneApiScheduler` como en `OnePipelineScheduler`.
- *Rendimiento y diagnóstico de concurrencia:* Cuantificamos cómo la espera pasiva de DPC++/SYCL evita la contención por _oversubscription_ observada en `opencl_node` cuando todos los hilos lógicos de CPU están activos, logrando el mejor tiempo heterogéneo (`1.616,21 ms`).
- *Código abierto:* Toda la implementación se encuentra publicada en el repositorio `Logfit` [7].

== Líneas futuras

=== Modularización e integración

La arquitectura extensible facilita incorporar nuevos motores de planificación heredando de `IEngine` y evaluarlos frente a LogFit bajo cargas regulares e irregulares con mínimo código adicional.

=== Nuevos dispositivos

A medida que aceleradores dedicados como FPGAs y NPUs se consolidan junto a las GPUs integradas, el soporte progresivo de `oneAPI`/SYCL permitirá que el _template_ despache iteraciones hacia estos nuevos dispositivos de forma transparente.

=== Futuros estándares de C++

La convergencia de DPC++, SYCL, fuente única y memoria unificada compartida representa la evolución natural hacia la integración del paralelismo heterogéneo en futuros estándares ISO de C++.

// ============================================================================
// REFERENCIAS
// ============================================================================
#heading(numbering: none)[Referencias]

+ _C++ enable_if_. `https://en.cppreference.com/w/cpp/types/enable_if`. 2020.
+ _Diagramas de clases online_. `https://yuml.me/`. 2021.
+ _DPC++ SDK_. `https://spec.oneapi.com/versions/latest/elements/dpcpp/source/index.html`. Sep. 2020.
+ Carlos H. González y Basilio B. Fraguela. «A Generic Algorithm Template for Divide-and-Conquer in Multicore Systems». En: _12th IEEE International Conference on High Performance Computing and Communications (HPCC 2010)_, págs. 79–88, 2010.
+ David Kaeli et al. _Heterogeneous Computing with OpenCL 2.0_. 1.ª ed. Morgan Kaufmann, 2015. ISBN: 9780128014141.
+ Ray Lischner. _Exploring C++ 11_. 2.ª ed. Apress, 2013. ISBN: 9781430261940.
+ _LogFit GitHub_. `https://github.com/TheUnixRoot/Logfit`. 2021.
+ Ángeles Navarro et al. «Heterogeneous `parallel_for` Template for CPU–GPU Chips». En: _International Journal of Parallel Programming_, ene. 2018.
+ _oneAPI_. `https://software.intel.com/content/www/us/en/develop/tools/oneapi.html`. 2021.
+ _oneTBB GitHub_. `https://github.com/01org/tbb/tree/tbb_2020`. 2020.
+ _oneTBB SDK_. `https://spec.oneapi.com/versions/latest/elements/oneTBB/source/nested-index.html`. Sep. 2020.
+ _OpenCL buffers_. `https://downloads.ti.com/mctools/esd/docs/opencl/memory/buffers.html`. Dic. 2019.
+ _OpenCL node_. `https://software.intel.com/en-us/blogs/2015/12/09/opencl-node-overview`. 2015.
+ James Reinders et al. _Data Parallel C++. Mastering DPC++ for Programming of Heterogeneous Systems using C++ and SYCL_. 1.ª ed. Apress, 2021. ISBN: 9781484255735.
+ _SYCL API_. `https://intel.github.io/llvm-docs/doxygen/group__sycl__api.html`. 2020.
+ _SYCL especificación_. `https://www.khronos.org/registry/SYCL/specs/sycl-1.2.1.pdf`. Abr. 2020.
+ Michael Voss, Rafael Asenjo y James Reinders. _Pro TBB. C++ Parallel Programming with Threading Building Blocks_. 1.ª ed. Apress, 2019. ISBN: 9781484243978.
