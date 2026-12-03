# App de Tareas - NativeScript + Angular

Aplicación móvil para organizar pendientes personales, construida con **NativeScript** y **Angular** tomando como base la plantilla oficial con menú lateral (`template-drawer-navigation-ng`).

El objetivo del proyecto es mantener una estructura modular clara, compartir la lista de tareas desde un servicio global y adaptar ciertos detalles visuales según el sistema operativo (**Android** e **iOS**).

\---

## Estructura del proyecto

Los archivos principales creados para la funcionalidad de tareas se ubican así:

```text
src/
├── app/
│   ├── app.component.html                        # Menú lateral (Side Drawer) con enlace a /tareas
│   ├── app-routing.module.ts                     # Ruta principal lazy-loaded hacia TareasModule
│   ├── services/
│   │   └── tareas.service.ts                     # Servicio global con el listado de tareas
│   └── tareas/                                   # Módulo independiente de tareas
│       ├── tareas.module.ts                      # Agrupa los componentes y módulos de tareas
│       ├── tareas-routing.module.ts              # Rutas internas (lista y detalle/:id)
│       ├── lista-tareas.component.ts             # Lógica de la lista y detección de Android
│       ├── lista-tareas.component.html           # Vista principal con \*ngFor e ícono personalizado
│       ├── lista-tareas.component.css            # Estilos base compartidos
│       ├── lista-tareas.component.android.css    # Estilos específicos para Android
│       ├── lista-tareas.component.ios.css        # Estilos específicos para iOS
│       ├── detalle-tarea.component.ts            # Lógica para mostrar una tarea puntual
│       └── detalle-tarea.component.html          # Vista con prioridad, estado y notas
└── App\_Resources/
    └── Android/src/main/res/drawable/
        └── icono\_tarea.png                       # Ícono personalizado usado en cada tarjeta
```

\---

## Qué hace cada parte del código

### 1\. Servicio global (`tareas.service.ts`)

Centraliza los datos de las tareas para que cualquier pantalla pueda consultarlos sin duplicar información:

* Define la interfaz `Tarea` con los campos `id`, `titulo`, `completada`, `prioridad` y `notas`.
* Está registrado con `@Injectable({ providedIn: 'root' })` para inyectarlo de forma global en la aplicación.
* Incluye los métodos `getTareas()` para obtener todo el listado y `getTarea(id)` para recuperar una tarea específica al abrir su detalle.

### 2\. Módulo y navegación (`tareas.module.ts` y `tareas-routing.module.ts`)

La sección de tareas está encapsulada en su propio módulo (`TareasModule`):

* **`tareas-routing.module.ts`** configura la ruta raíz (`''`) hacia `ListaTareasComponent` y la ruta `'detalle/:id'` hacia `DetalleTareaComponent`.
* El módulo se integra en `app-routing.module.ts` y se enlaza desde el menú lateral (`RadSideDrawer`) en `app.component.html`.

### 3\. Pantalla de lista (`lista-tareas.component.ts` y `.html`)

Es la vista principal al entrar a la sección de tareas:

* En `ngOnInit`, obtiene las tareas mediante `this.tareasService.getTareas()`.
* Verifica `isAndroid` desde `@nativescript/core` para asignar el valor `'Android'` a la propiedad `etiquetaSistema` únicamente cuando se ejecuta en ese sistema.
* En la plantilla HTML recorre el arreglo con `\*ngFor` para mostrar cada tarjeta con su ícono (`res://icono\_tarea`), título, prioridad y estado (`'Hecha'` o `'Por hacer'`), además de llamar a `verDetalle(tarea)` al tocarla.

### 4\. Pantalla de detalle (`detalle-tarea.component.ts` y `.html`)

Al seleccionar una tarea, lee el parámetro `:id` de la ruta activa, busca el registro con `this.tareasService.getTarea(id)` y muestra su prioridad, estado y notas, junto con el botón `regresar()` para volver al listado.

### 5\. Estilos por plataforma (`.android.css` y `.ios.css`)

NativeScript resuelve de forma automática la hoja de estilos según el dispositivo en ejecución:

* **`lista-tareas.component.css`** define los estilos base de las tarjetas y textos.
* **`lista-tareas.component.android.css`** ajusta el radio de borde (`border-radius: 4`) y usa acentos verdes (`#2e7d32`).
* **`lista-tareas.component.ios.css`** aplica esquinas más redondeadas (`border-radius: 12`) y acentos azules (`#007aff`).

\---

## Cómo ejecutarlo en local

1. **Instalar dependencias:**

```bash
   npm install
   ```

2. **Ejecutar en Android:**

```bash
   ns run android
   ```

3. **Ejecutar en iOS (macOS):**

```bash
   ns run ios
   ```

