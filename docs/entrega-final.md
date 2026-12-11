# Presentación escrita de TaskFlow

## 1. Proyecto

TaskFlow reúne las actividades de un proyecto de Flutter en una lista. Un estudiante puede consultar el detalle de cada tarea, identificar cuáles están pendientes y organizar su trabajo con búsqueda por título y filtros.

- [Repositorio de TaskFlow en GitHub](https://github.com/Josue04KB/taskFlow)
- **Historial.** La rama `main` de GitHub tenía 17 commits al preparar esta entrega.
- **APK.** La entrega incluye `app-release.apk` como archivo separado. La versión `1.0.0+1` requiere Android 7.0 (API 24) o posterior. Para reconstruirla, ejecuta `flutter pub get` y `flutter build apk --release` desde la raíz del repositorio. El archivo generado queda en `build/app/outputs/flutter-apk/`. Con un dispositivo Android conectado o un emulador activo, puedes instalarlo con `flutter install --release`.
- **SHA-256 del archivo entregado.** `cdaa422f48a5762913b79d2360febd960c0bea4bb79fdaf72bdd906c54a44842`.
- **Firma.** El APK se compiló en modo release con la clave de depuración configurada en el proyecto para la entrega del curso.

## 2. Resultado de la aplicación

Capturas del APK release instalado en un emulador con Android 17 (API 37).

| Lista remota | Detalle de tarea |
| --- | --- |
| ![Lista remota de TaskFlow](capturas/01-lista.png) | ![Detalle de una tarea remota](capturas/02-detalle.png) |
| La pantalla inicial muestra las tareas recuperadas y permite buscar o filtrar las pendientes. | Al tocar la primera tarjeta se abre la tarea #21, con el mismo título de la lista, su estado y las acciones de edición. |
| **Formulario de nueva tarea** | **Error recuperable** |
| ![Validación del formulario de nueva tarea](capturas/03-formulario.png) | ![Error de conexión y botón Reintentar](capturas/04-error.png) |
| Al pulsar **Guardar** con los campos vacíos, el formulario pide un título y una descripción. La fecha es opcional. | Al interrumpir la red y actualizar, aparece el mensaje de conexión. Tras restaurar la red, **Reintentar** recupera el listado. |

## 3. Cómo funciona

- **Arquitectura.** Vista → `TasksViewModel` → `TaskRepository` → `TaskApiService` → JSONPlaceholder. El servicio usa Dio para las peticiones y el ViewModel notifica a la interfaz cuando cambian los datos.
- **API.** La base es `https://jsonplaceholder.typicode.com`. Usa `GET /todos?userId=2` para listar, `POST /todos` para crear y `PATCH /todos/:id` y `DELETE /todos/:id` para editar y eliminar tareas obtenidas del servidor.
- **Prueba de aceptación en Android.** La carga inicial recibió HTTP 200. Abrí la tarea #21, la marqué como completada y comprobé el nuevo estado. El formulario validó los campos obligatorios y **Reintentar** volvió a cargar la lista con HTTP 200 después de reconectar.
- **Controles finales.** `dart format lib test` revisó 23 archivos sin cambios, `flutter analyze` terminó sin problemas y `flutter test` completó 17 pruebas con éxito. Las pruebas usan respuestas controladas para comprobar el formulario, las operaciones CRUD, los filtros y la recuperación tras fallos.
- **Límite de la API.** JSONPlaceholder simula las escrituras. TaskFlow conserva los cambios en memoria y vuelve a mostrar los datos del servidor al recargar. La preferencia de nombre se guarda por separado en el dispositivo.
