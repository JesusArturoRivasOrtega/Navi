abstract class AppStrings {
  // App
  static const String appName = 'NAVI';
  static const String appTagline = 'Descubre México';

  // Auth
  static const String login = 'Iniciar sesión';
  static const String register = 'Crear cuenta';
  static const String email = 'Correo electrónico';
  static const String password = 'Contraseña';
  static const String confirmPassword = 'Confirmar contraseña';
  static const String fullName = 'Nombre completo';
  static const String username = 'Nombre de usuario';
  static const String forgotPassword = '¿Olvidaste tu contraseña?';
  static const String noAccount = '¿No tienes cuenta? ';
  static const String hasAccount = '¿Ya tienes cuenta? ';
  static const String signIn = 'Inicia sesión';
  static const String signUp = 'Regístrate';
  static const String logout = 'Cerrar sesión';

  // Navigation
  static const String mapa = 'Mapa';
  static const String feed = 'Feed';
  static const String camara = 'Cámara';
  static const String perfil = 'Perfil';

  // Map
  static const String searchPlaces = 'Buscar lugares turísticos...';
  static const String todos = 'Todos';
  static const String iglesias = 'Iglesias';
  static const String museos = 'Museos';
  static const String parques = 'Parques';
  static const String restaurantes = 'Restaurantes';
  static const String playas = 'Playas';
  static const String arqueologia = 'Arqueología';
  static const String lugares = 'lugares';
  static const String comoLlegar = 'Cómo llegar';
  static const String destacado = 'Destacado';
  static const String historia = 'Historia';
  static const String horario = 'Horario';
  static const String resenas = 'reseñas';
  static const String admin = 'Admin';

  // Feed
  static const String paraTi = 'Para ti';
  static const String tendencias = 'Tendencias';
  static const String tendenciaEstaSemana = 'Tendencia esta semana';
  static const String lugaresPopulares = 'Lugares populares';
  static const String publicaciones = 'publicaciones esta semana';

  // Camera
  static const String camaraInteligente = 'Cámara Inteligente';
  static const String apuntaLugar = 'Apunta hacia un lugar turístico';
  static const String presionaEscanear = 'Presiona escanear para\nreconocer lugares';
  static const String tocaBoton = 'Toca el botón para reconocer lugares';
  static const String detectado = 'DETECTADO';
  static const String verInfo = 'Ver info >';
  static const String reconocido = 'Reconocido';
  static const String datosHistoricos = 'Datos Históricos';
  static const String tomarFoto = 'Tomar foto y compartir';
  static const String confianza = 'de confianza';

  // Profile
  static const String fotos = 'Fotos';
  static const String seguidores = 'Seguidores';
  static const String siguiendo = 'Siguiendo';
  static const String likes = 'Likes';
  static const String logros = 'LOGROS';
  static const String lugaresVisitados = 'Lugares Visitados';
  static const String verTodos = 'Ver todos >';
  static const String editarPerfil = 'Editar perfil';
  static const String cancelar = 'Cancelar';
  static const String guardarCambios = 'Guardar cambios';
  static const String nombreCompleto = 'NOMBRE COMPLETO';
  static const String nombreUsuario = 'NOMBRE DE USUARIO';
  static const String bio = 'BIO';

  // Admin
  static const String panelAdministracion = 'Panel de Administración';
  static const String dashboard = 'Dashboard';
  static const String mapaGestion = 'Mapa de Gestión';
  static const String gestionContenido = 'Gestión de Contenido';
  static const String visitasHoy = 'Visitas hoy';
  static const String nuevasPublicaciones = 'Nuevas publicaciones';
  static const String ratingPromedio = 'Rating promedio';
  static const String lugaresActivos = 'Lugares activos';
  static const String usuariosRegistrados = 'Usuarios registrados';
  static const String visitasTotales = 'Visitas totales';
  static const String agregarLugar = '+ Agregar lugar';
  static const String agregarNuevoLugar = 'Agregar nuevo lugar';
  static const String editarLugar = 'Editar lugar';
  static const String nombreDelLugar = 'NOMBRE DEL LUGAR *';
  static const String categoria = 'CATEGORÍA *';
  static const String urlImagen = 'URL DE IMAGEN';
  static const String descripcion = 'DESCRIPCIÓN *';
  static const String historiaContexto = 'HISTORIA / CONTEXTO CULTURAL';
  static const String direccion = 'DIRECCIÓN';
  static const String seleccionar = 'Seleccionar...';
  static const String ejCatedral = 'Ej: Catedral Metropolitana';
  static const String descripcionPlaceholder = 'Descripción del lugar turístico...';
  static const String historiaPlaceholder =
      'Historia e información cultural del lugar...';

  // Errors
  static const String emailRequired = 'El correo es requerido';
  static const String emailInvalid = 'Correo inválido';
  static const String passwordRequired = 'La contraseña es requerida';
  static const String passwordShort = 'Mínimo 6 caracteres';
  static const String fieldRequired = 'Este campo es requerido';
  static const String genericError = 'Ocurrió un error, intenta de nuevo';
  static const String noInternet = 'Sin conexión a internet';

  // Categories list
  static const List<String> categories = [
    todos,
    iglesias,
    museos,
    parques,
    restaurantes,
    playas,
    arqueologia,
  ];
}
