# TaskFlow

TaskFlow ayuda a estudiantes a organizar las tareas de un proyecto de Flutter. Permite consultar y buscar tareas, filtrarlas por estado, crear tareas de práctica, editar su título y eliminarlas durante la sesión. También recuerda el nombre mostrado en Configuración.

La [presentación de la entrega final](docs/entrega-final.md) reúne las capturas, la explicación técnica y los pasos para generar el APK.

## Requisitos

- Git y Flutter SDK en el `PATH`. El proyecto declara Dart `^3.13.7` en [pubspec.yaml](pubspec.yaml) y se verificó con Flutter `3.47.9` y Dart `3.13.7`.
- Para Android, instala Android Studio y configura el Android SDK. Usa un emulador o un teléfono con Android 7.0 (API 24) o posterior. [Configuración de Flutter para Android](https://docs.flutter.dev/platform-integration/android/setup)
- Para la opción web, Flutter debe detectar Chrome como dispositivo. [Configuración de Flutter para web](https://docs.flutter.dev/platform-integration/web/setup)
- La descarga inicial de dependencias y la lista remota requieren conexión a internet. Las pruebas usan datos controlados.

## Instalación y ejecución

Clona el repositorio y ejecuta los comandos desde `taskflow`.

```sh
git clone https://github.com/Josue04KB/taskFlow.git taskflow
cd taskflow
flutter doctor -v
flutter pub get
```

Para Android, inicia el emulador o conecta un teléfono con depuración USB. Si `flutter doctor` señala licencias pendientes, ejecuta `flutter doctor --android-licenses`. Usa el identificador que muestra `flutter devices`.

```sh
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

Para ejecutar la versión web en Chrome, usa `flutter run -d chrome`. Al iniciar, **Mis tareas** carga el listado de práctica. Selecciona una tarjeta para abrir su detalle.

## Arquitectura

`Vista → TasksViewModel → TaskRepository → TaskApiService → JSONPlaceholder`

| Parte | Dónde empezar |
| --- | --- |
| Arranque y navegación | [main.dart](lib/main.dart) conecta el repositorio remoto con Provider. [taskflow_app.dart](lib/app/taskflow_app.dart) declara las rutas. |
| Vistas | [TaskListScreen](lib/features/tasks/presentation/task_list_screen.dart) muestra la lista con [TaskCard](lib/features/tasks/presentation/task_card.dart) y [TaskSearchControls](lib/features/tasks/presentation/task_search_controls.dart). [TaskDetailScreen](lib/features/tasks/presentation/task_detail_screen.dart) permite consultar y editar una tarea. [TaskFormScreen](lib/features/tasks/presentation/task_form_screen.dart) permite crearla. |
| Estado | [TasksViewModel](lib/features/tasks/presentation/tasks_view_model.dart) coordina las cargas, los cambios de estado y los filtros. |
| Datos remotos | [TaskRepository](lib/features/tasks/data/task_repository.dart) define el contrato. [RemoteTaskRepository](lib/features/tasks/data/remote_task_repository.dart) conserva los datos de la sesión y traduce errores. [TaskApiService](lib/features/tasks/data/task_api_service.dart) usa Dio para hacer peticiones HTTP. |
| Modelo y datos locales | [Task](lib/features/tasks/domain/task.dart) representa una tarea. [LocalTaskRepository](lib/features/tasks/data/local_task_repository.dart) contiene las cinco tareas de práctica locales. |
| Configuración | [SettingsScreen](lib/core/settings_screen.dart) usa [UserPreferences](lib/core/user_preferences.dart) para leer y guardar el nombre. |

## Alcance de TaskFlow

Un estudiante que prepara un proyecto de Flutter necesita reunir en un solo lugar las actividades de configuración, modelado, interfaz, navegación y revisión, para saber qué ha completado y qué requiere atención.

El usuario objetivo es un estudiante que organiza el trabajo semanal de su proyecto. Puede consultar tareas de la API de práctica, abrir sus detalles, crear tareas, cambiarles el título y eliminarlas durante la sesión. Las cinco tareas originales quedan disponibles en el repositorio local.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para decidir en qué trabajar primero. **Criterio de aceptación.** La lista muestra las tareas de la fuente configurada en tarjetas con título, prioridad e icono de estado.
2. Como estudiante, quiero consultar una tarea para leer sus instrucciones. **Criterio de aceptación.** Al tocar una tarjeta, su detalle muestra el identificador, título, descripción, prioridad, estado y usuario de esa tarea.
3. Como estudiante, quiero crear una tarea para registrar una actividad nueva. **Criterio de aceptación.** Al guardar un formulario con título, descripción y prioridad válidos, la nueva tarea aparece como pendiente en la lista.
4. Como estudiante, quiero editar una tarea para actualizar sus datos si cambian las instrucciones. **Criterio de aceptación.** Tras guardar un cambio de título, el nuevo título aparece en la lista y en el detalle de la misma tarea.
5. Como estudiante, quiero eliminar una tarea terminada para despejar la lista. **Criterio de aceptación.** Después de confirmar la eliminación, la tarjeta de esa tarea desaparece.

### Pantallas y rutas

| Pantalla | Ruta | Contenido y acciones |
| --- | --- | --- |
| Lista | `/` | Muestra tarjetas y permite buscar, filtrar, actualizar y abrir el formulario de nueva tarea. |
| Detalle | `/task/:id` | Muestra la tarea cargada y permite cambiar el estado, editar el título o confirmar su eliminación. |
| Formulario | `/new` | Valida título, descripción y prioridad. Permite elegir una fecha opcional. |
| Configuración | `/settings` | Permite cambiar el nombre mostrado y guardarlo de forma local. |

### Requisitos no funcionales

- La navegación y los mensajes usan textos comprensibles en español.
- Si el identificador del detalle es inválido o la tarea no existe, la pantalla muestra «No se encontró esta tarea» y la aplicación sigue funcionando.

### Modelo de datos y contrato JSON

| Campo de `Task` | Tipo Dart | Significado |
| --- | --- | --- |
| `id` | `int` | Identificador único de la tarea. |
| `title` | `String` | Título que identifica la tarea en la lista. |
| `description` | `String` | Instrucciones o información de la tarea. |
| `priority` | `String` | `Alta`, `Media` o `Baja`. |
| `isCompleted` | `bool` | `true` para completada y `false` para pendiente. |
| `userId` | `int` | Identificador del propietario. Las tareas locales pertenecen al usuario de prueba `1`. |
| `dueDate` | `DateTime?` | Fecha opcional que se puede elegir al crear una tarea durante la sesión. |

`Task.fromJson` acepta este formato local y el formato de la API de práctica descrito más abajo. Este ejemplo representa una tarea completada del listado local.

```json
{
  "id": 1,
  "title": "Configurar estructura del proyecto",
  "description": "Inicializar el repositorio Git local, conectar con la rama remota en GitHub y verificar el entorno de Flutter.",
  "priority": "Alta",
  "isCompleted": true,
  "userId": 1
}
```

### Contrato de API previsto

| Método y ruta | Operación |
| --- | --- |
| `GET /tasks` | Listar las tareas. |
| `GET /tasks/:id` | Consultar el detalle de una tarea. |
| `POST /tasks` | Crear una tarea. |
| `PATCH /tasks/:id` | Actualizar los campos de una tarea. |
| `DELETE /tasks/:id` | Eliminar una tarea. |

Estas rutas describen las operaciones previstas para la API del proyecto.

### API de práctica y limitaciones

TaskFlow usa `https://jsonplaceholder.typicode.com` y ejecuta `GET /todos?userId=2`. El parámetro `userId=2` limita la respuesta a las tareas del segundo usuario de prueba. La constante `TaskApiService.userId` configura ese filtro. El detalle consulta el listado ya cargado por identificador. [Endpoint de JSONPlaceholder](https://jsonplaceholder.typicode.com/todos?userId=2)

La respuesta incluye `id`, `userId`, `title` y `completed`. `Task.fromJson` convierte `completed` en `isCompleted` y usa `Sin descripción (API)` y `Sin prioridad (API)` para los campos ausentes. La consola registra `GET /todos?userId=2 → HTTP 200` cuando la consulta se atiende correctamente.

`TaskApiService` conoce la URL y convierte el JSON en objetos `Task`. `RemoteTaskRepository` conserva una copia en memoria y `TasksViewModel` avisa a la lista y al detalle. Marcar una tarea cambia esa copia durante la ejecución. Al reiniciar la app, vuelve a mostrarse el estado recibido de la API.

### Estados de la lista remota

| Estado | Cómo provocarlo y qué observar |
| --- | --- |
| Carga | Limita la velocidad de la red del emulador o navegador y pulsa el icono **Actualizar tareas**. Mientras la consulta está pendiente aparece un indicador y el icono queda deshabilitado. |
| Éxito | Con conexión y `userId=2`, inicia la app. Abre una tarjeta y comprueba que el detalle corresponde a esa tarea. Vuelve a la lista y desliza hacia abajo para consultar de nuevo. |
| Vacío | Cambia temporalmente `TaskApiService.userId` a `9999` y reinicia la app. La API devuelve una lista vacía y se muestra «Todavía no hay tareas para mostrar» con el botón **Actualizar**. Restablece `userId=2` al terminar. |
| Error y reintento | Con la app abierta, interrumpe la conexión y pulsa **Actualizar tareas**. Cuando aparezca «Revisa tu conexión a internet.», restablece la conexión y pulsa **Reintentar**. La lista vuelve a aparecer en la misma ejecución. |

Actualizar vuelve a leer el estado del servidor y reemplaza las marcas que se hicieron en memoria.

### Formulario de nueva tarea

Desde **Mis tareas**, pulsa **Nueva tarea**. El título requiere al menos tres caracteres y la descripción debe tener contenido. Ambos se guardan sin espacios al inicio o al final. La prioridad inicial es **Media** y se puede cambiar a **Alta** o **Baja**. El calendario está en español y la fecha se puede quitar después de seleccionarla.

Al pulsar **Guardar**, la validación mantiene el formulario abierto si hay errores. Con datos válidos, se envía `POST /todos` y, tras la confirmación, aparece la tarea en la lista. Si el envío falla, el formulario conserva los datos para reintentar. **Cancelar** vuelve a la lista sin enviar el borrador.

### Escrituras de práctica

| Acción | Petición a JSONPlaceholder |
| --- | --- |
| Crear una tarea | `POST /todos` con `title`, `completed` y `userId`. |
| Editar el título de una tarea obtenida por GET | `PATCH /todos/:id` con `title` y `completed`. |
| Eliminar una tarea obtenida por GET | `DELETE /todos/:id` después de confirmar. |

JSONPlaceholder simula las escrituras. TaskFlow conserva los cambios en memoria durante la sesión y la siguiente consulta recupera los datos originales. La descripción, la prioridad y la fecha de las tareas nuevas también se guardan en memoria. Los registros creados con POST pueden recibir el mismo ID simulado, así que TaskFlow asigna un ID temporal si hay una colisión. Esas tareas se pueden editar y eliminar localmente hasta la próxima recarga. [Guía de JSONPlaceholder](https://jsonplaceholder.typicode.com/guide/)

### Errores y recuperación

El repositorio convierte los fallos de Dio y de formato en `TaskFailure`. La lista o el aviso de la operación muestran un mensaje breve. Los detalles técnicos se registran en la consola.

| Caso | Mensaje y cómo comprobarlo |
| --- | --- |
| Conexión interrumpida | «Revisa tu conexión a internet.» Desconecta la red y pulsa **Actualizar tareas**. |
| Tiempo agotado | «El servidor tardó demasiado.» Con una respuesta que supera el tiempo límite, comprueba que desaparece el indicador de carga. |
| Error HTTP | «La API respondió con HTTP 404.» En una prueba temporal, solicita una ruta inexistente y después vuelve a `/todos`. El mensaje incluye el código recibido. |
| Datos inesperados | «La API devolvió datos inesperados.» Simula una respuesta correcta en HTTP cuyo contenido no coincide con el formato de las tareas. |

**Reintentar** repite la consulta de la lista. Durante una escritura, **Guardar** y las demás acciones de escritura quedan deshabilitados hasta que termina la solicitud. Si falla el guardado, el formulario conserva lo escrito para que el usuario decida si vuelve a enviarlo.

### Pruebas automatizadas

| Archivo | Qué comprueba |
| --- | --- |
| `test/task_model_test.dart` | `Task.fromJson` convierte `completed` y completa los campos ausentes de la API. |
| `test/tasks_view_model_test.dart` | Una consulta vacía y una consulta fallida terminan con estados distintos. |
| `test/task_widgets_test.dart` | Validación del título, estado vacío y filtros con texto grande. |
| `test/settings_screen_test.dart` | Nombre inicial, validación y recuperación de la preferencia al abrir otra vez Configuración. |
| `test/widget_test.dart` | Navegación, reintentos y operaciones de tareas de las sesiones anteriores. |

`FakeTaskRepository` implementa en memoria el contrato de `TaskRepository`. Permite controlar cuándo termina una consulta o provocar un fallo. Las pruebas existentes del repositorio remoto interceptan las solicitudes de Dio con respuestas de prueba.

```sh
dart format lib test
flutter analyze
flutter test
git diff --check
```

Con las dependencias en caché, ejecuta `flutter pub get --offline` para prepararlas y `flutter test --no-pub --reporter expanded` para probar el proyecto sin resolver dependencias por internet.

### Preferencia de nombre

Abre **Configuración** desde el icono de engranaje en **Mis tareas**. La primera vez, el campo **Tu nombre** muestra «Estudiante». Escribe otro nombre y pulsa **Guardar**. Cierra por completo la app, ábrela de nuevo y vuelve a Configuración para comprobar que conserva el nombre.

`SharedPreferencesAsync` lee y guarda el nombre con la clave `user_name` en el almacenamiento local del dispositivo o navegador. El valor sirve como preferencia de presentación. La API de práctica sigue funcionando sin autenticación y la preferencia no representa una sesión de usuario.

### Búsqueda y filtros de tareas

Desde **Mis tareas**, escribe parte del título en **Buscar por título**. La búsqueda ignora mayúsculas y espacios al inicio o al final. Puedes combinarla con **Solo pendientes**. **Limpiar filtros** borra el texto, desactiva el filtro y vuelve a mostrar todas las tareas cargadas.

El mensaje «No hay resultados para estos filtros» aparece cuando hay tareas cargadas y ninguna coincide. Las tarjetas distinguen los estados con iconos etiquetados como «Completada» y «Pendiente» para lectores de pantalla. Los controles y resultados se pueden desplazar cuando hay poco espacio por el teclado o el tamaño del texto.

## Capturas

| Lista remota | Detalle |
| --- | --- |
| ![Lista de tareas remotas con búsqueda y filtro](docs/capturas/lista.png) | ![Detalle de una tarea con su título, prioridad y estado](docs/capturas/detalle.png) |
| **Formulario** | **Error de conexión** |
| ![Formulario Nueva tarea con título, descripción, prioridad y fecha](docs/capturas/formulario.png) | ![Mensaje de error de conexión con el botón Reintentar](docs/capturas/error.png) |

## Lista de verificación

- [x] La aplicación inicia y consulta la API de práctica con HTTP 200.
- [x] Al abrir una tarjeta, el detalle muestra la tarea elegida.
- [x] El formulario valida los datos. Las pruebas de escritura simulan respuestas exitosas de POST, PATCH y DELETE y un fallo de conexión al guardar.
- [x] Reintentar recupera la lista después de un fallo de carga.
- [x] Las pruebas comprueban la combinación y limpieza de filtros y la recuperación del nombre guardado.
- [x] El código cumple el formato de Dart, `flutter analyze` termina sin problemas y las 17 pruebas pasan.

Consulta la [salida de las comprobaciones del Codelab 15](docs/verificacion-codelab15.txt).
