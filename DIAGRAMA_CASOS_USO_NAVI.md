# Diagrama de Casos de Uso - Navi

## Diagrama

```mermaid
flowchart LR
    classDef actor fill:#ffffff,stroke:#333333,stroke-width:1px,color:#111111;
    classDef usecase fill:#eef7ff,stroke:#2f6ea3,stroke-width:1px,color:#111111;

    usuario["Actor<br/>Usuario registrado"]:::actor
    admin["Actor<br/>Administrador"]:::actor
    firebase["Actor<br/>Firebase Auth / Firestore"]:::actor
    camaraMl["Actor<br/>Camara + modelo ML"]:::actor
    mapas["Actor<br/>GPS + mapas / rutas"]:::actor

    subgraph sistema["Limite del sistema: App Navi"]
        direction TB
        ucAuth([Registrarse / iniciar sesion]):::usecase
        ucMapa([Explorar mapa turistico]):::usecase
        ucBuscar([Buscar lugares]):::usecase
        ucDetalle([Ver detalle de lugar]):::usecase
        ucRuta([Obtener ruta al lugar]):::usecase
        ucVisita([Marcar lugar como visitado]):::usecase
        ucCalificar([Calificar lugar]):::usecase
        ucCamara([Escanear lugar con camara]):::usecase
        ucDetectar([Detectar lugar]):::usecase
        ucFeed([Ver feed e interactuar]):::usecase
        ucPublicar([Crear publicacion]):::usecase
        ucPerfil([Gestionar perfil y seguimiento]):::usecase
        ucAdminLugares([Gestionar lugares turisticos]):::usecase
        ucAdminStats([Consultar estadisticas]):::usecase
    end

    usuario --- ucAuth
    usuario --- ucMapa
    usuario --- ucBuscar
    usuario --- ucDetalle
    usuario --- ucRuta
    usuario --- ucVisita
    usuario --- ucCalificar
    usuario --- ucCamara
    usuario --- ucFeed
    usuario --- ucPublicar
    usuario --- ucPerfil

    admin --- ucAdminLugares
    admin --- ucAdminStats

    firebase --- ucAuth
    firebase --- ucMapa
    firebase --- ucFeed
    firebase --- ucPublicar
    firebase --- ucPerfil
    firebase --- ucAdminLugares
    firebase --- ucAdminStats

    camaraMl --- ucDetectar
    mapas --- ucMapa
    mapas --- ucRuta

    ucCamara -. "<<include>>" .-> ucDetectar
    ucBuscar -. "<<extend>>" .-> ucMapa
    ucDetalle -. "<<extend>>" .-> ucMapa
    ucRuta -. "<<extend>>" .-> ucDetalle
    ucVisita -. "<<extend>>" .-> ucDetalle
    ucCalificar -. "<<extend>>" .-> ucDetalle
```

## Elementos esenciales

### Actores

- **Usuario registrado**: usa la app para explorar lugares, escanear sitios, publicar contenido y administrar su perfil.
- **Administrador**: mantiene el catalogo de lugares y consulta metricas del sistema.
- **Firebase Auth / Firestore**: autentica usuarios y almacena perfiles, lugares, publicaciones, comentarios y estadisticas.
- **Camara + modelo ML**: captura la imagen y ejecuta la clasificacion del lugar detectado.
- **GPS + mapas / rutas**: obtiene la ubicacion del usuario, muestra el mapa y calcula rutas hacia un destino.

### Casos de uso principales

- **Registrarse / iniciar sesion**: permite acceder a la app con una cuenta.
- **Explorar mapa turistico**: muestra lugares en el mapa y categorias disponibles.
- **Buscar lugares**: ayuda a localizar lugares especificos desde el mapa.
- **Ver detalle de lugar**: presenta informacion, historia, horario y datos del sitio seleccionado.
- **Obtener ruta al lugar**: calcula como llegar desde la ubicacion actual.
- **Marcar lugar como visitado**: registra la visita del usuario.
- **Calificar lugar**: permite valorar un lugar despues de haberlo visitado.
- **Escanear lugar con camara**: inicia el reconocimiento visual desde la camara.
- **Detectar lugar**: clasifica la imagen usando el modelo de ML.
- **Ver feed e interactuar**: consulta publicaciones y permite dar like, comentar, guardar o compartir.
- **Crear publicacion**: genera una nueva publicacion asociada a un lugar.
- **Gestionar perfil y seguimiento**: permite editar el perfil, ver publicaciones guardadas y seguir/dejar de seguir usuarios.
- **Gestionar lugares turisticos**: agrega, edita, activa/desactiva, destaca o elimina lugares.
- **Consultar estadisticas**: revisa indicadores y graficas del panel administrativo.

### Asociaciones

- El **Usuario registrado** se asocia con los casos de uso orientados a exploracion, camara, feed y perfil.
- El **Administrador** se asocia con la gestion de lugares y el dashboard de estadisticas.
- Los sistemas externos se asocian con los casos que dependen de autenticacion, persistencia, reconocimiento visual, ubicacion o ruteo.

### Relaciones especiales

- **`<<include>>` Escanear lugar con camara -> Detectar lugar**:
  detectar el lugar es obligatorio para completar el escaneo.
- **`<<extend>>` Buscar lugares -> Explorar mapa turistico**:
  la busqueda aparece como una accion opcional mientras el usuario explora el mapa.
- **`<<extend>>` Ver detalle de lugar -> Explorar mapa turistico**:
  ocurre cuando el usuario selecciona un marcador o resultado.
- **`<<extend>>` Obtener ruta al lugar -> Ver detalle de lugar**:
  solo sucede si el usuario elige la opcion "Como llegar".
- **`<<extend>>` Marcar lugar como visitado -> Ver detalle de lugar**:
  aparece como una accion opcional dentro de la ficha del lugar.
- **`<<extend>>` Calificar lugar -> Ver detalle de lugar**:
  se habilita como comportamiento adicional cuando el lugar ya fue marcado como visitado.

## Especificacion breve de casos de uso

| Caso de uso | Actor principal | Objetivo | Resultado esperado |
| --- | --- | --- | --- |
| Registrarse / iniciar sesion | Usuario registrado | Acceder al sistema | Usuario autenticado dentro de Navi |
| Explorar mapa turistico | Usuario registrado | Visualizar lugares disponibles | Mapa con lugares, categorias y seleccion activa |
| Escanear lugar con camara | Usuario registrado | Reconocer un sitio mediante imagen | Lugar identificado o mensaje de no reconocimiento |
| Ver feed e interactuar | Usuario registrado | Consultar publicaciones turisticas | Interacciones sociales registradas en la app |
| Crear publicacion | Usuario registrado | Compartir una experiencia en un lugar | Nueva publicacion visible en el feed |
| Gestionar perfil y seguimiento | Usuario registrado | Actualizar perfil y relaciones sociales | Perfil editado o seguimiento actualizado |
| Gestionar lugares turisticos | Administrador | Mantener el catalogo de lugares | Lugar agregado, editado o eliminado |
| Consultar estadisticas | Administrador | Revisar el estado general del sistema | Panel con KPI y graficas actualizado |

## Nota

Este diagrama es una version sencilla y academica basada en las funciones que actualmente aparecen implementadas en la app `Navi`.
