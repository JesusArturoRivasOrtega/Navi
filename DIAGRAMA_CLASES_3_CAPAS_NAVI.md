# Diagrama de Clases UML - Tres Capas

## Enfoque

Este diagrama muestra una version **sencilla** de la arquitectura de tres capas de `Navi`, usando el flujo de **autenticacion** para que no quede extenso:

- **Capa de Presentacion**
- **Capa de Dominio**
- **Capa de Datos**

Incluye lo esencial de UML:

- **Clases**
- **Atributos**
- **Operaciones / metodos**
- **Visibilidad**
  - `+` Publico
  - `-` Privado
  - `#` Protegido
  - `~` De paquete

## Diagrama

```mermaid
classDiagram
direction LR

namespace Presentacion {
  class LoginViewModel {
    +formKey: GlobalKey~FormState~
    +emailCtrl: TextEditingController
    +passwordCtrl: TextEditingController
    +handleLogin(context, ref): Future~void~
  }

  class AuthNotifier {
    -_iniciarSesion: IniciarSesionUseCase
    +login(correo: String, contrasena: String): Future~void~
    +limpiarError(): void
  }
}

namespace Dominio {
  class IniciarSesionUseCase {
    -_repository: AuthRepository
    +call(correo: String, contrasena: String): Future~UsuarioEntity~
  }

  class AuthRepository {
    <<interface>>
    +iniciarSesion(correo: String, contrasena: String): Future~UsuarioEntity~
    +obtenerUsuarioActual(): Future~UsuarioEntity?~
  }

  class UsuarioEntity {
    +id: String
    +correo: String
    +nombreCompleto: String
    +nombreUsuario: String
    +esAdmin: bool
    +fechaCreacion: DateTime
    +copyWith(nombreCompleto, nombreUsuario): UsuarioEntity
  }
}

namespace Datos {
  class AuthRepositoryImpl {
    -_source: AuthDataSourceImpl
    +iniciarSesion(correo: String, contrasena: String): Future~UsuarioEntity~
    +obtenerUsuarioActual(): Future~UsuarioEntity?~
  }

  class AuthDataSourceImpl {
    -_firebaseAuth: FirebaseAuth
    -_firestore: FirebaseFirestore
    +iniciarSesion(correo: String, contrasena: String): Future~UsuarioModel~
    +obtenerUsuarioActual(): Future~UsuarioModel?~
  }

  class UsuarioModel {
    +id: String
    +correo: String
    +nombreCompleto: String
    +nombreUsuario: String
    +fromFirestore(doc): UsuarioModel
    +toFirestore(): Map
  }
}

LoginViewModel ..> AuthNotifier : usa
AuthNotifier ..> IniciarSesionUseCase : depende de
IniciarSesionUseCase --> AuthRepository : usa
AuthRepository <|.. AuthRepositoryImpl : implementa
AuthRepositoryImpl --> AuthDataSourceImpl : usa
UsuarioEntity <|-- UsuarioModel : hereda
AuthDataSourceImpl --> UsuarioModel : crea
AuthRepositoryImpl ..> UsuarioEntity : retorna
```

## Interpretacion rapida

- **Presentacion**: recibe la accion del usuario y coordina el inicio de sesion.
- **Dominio**: contiene las reglas del negocio por medio de casos de uso e interfaces.
- **Datos**: se encarga de Firebase, del modelo concreto y del acceso a la informacion.

## Nota

Se eligio solo el modulo de autenticacion para que el diagrama de clases sea **claro, corto y facil de exponer**.
