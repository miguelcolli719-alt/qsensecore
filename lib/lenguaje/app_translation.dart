import 'package:get/get.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
    // ESPAÑOL
    'es': {
      'app_nombre': 'QSenseCore',
      'app_subtitulo': 'Detección sísmica en tiempo real',
      'error': 'Error',
      'exito': 'Éxito',
      'cancelar': 'Cancelar',
      'cerrar': 'Cerrar',
      'reintentar': 'Reintentar',
      'continuar': 'Continuar',
      'guardar': 'Guardar',
      'ahora': 'ahora',
      'sin_datos': 'Sin datos',
      'sin_fecha': 'Sin fecha',
      'offline': 'offline',
      'todos': 'Todos',

      // Login
      'bienvenido': 'Bienvenido de nuevo',
      'bienvenido_subtitulo':
          'Inicia sesión para monitorear la actividad sísmica en tiempo real',
      'correo': 'Correo electrónico',
      'contrasena': 'Contraseña',
      'iniciar_sesion': 'INICIAR SESIÓN',
      'olvide_contrasena': '¿Olvidaste tu contraseña?',
      'recordarme': 'Recuérdame',
      'o_continua_con': 'O continúa con',
      'no_tienes_cuenta': '¿No tienes cuenta?',
      'registrate': 'Regístrate',
      'continuar_google': 'Continuar con Google',
      'ingresa_correo': 'Ingresa tu correo',
      'ingresa_correo_valido': 'Ingresa un correo válido',
      'ingresa_contrasena': 'Ingresa tu contraseña',
      'contrasena_min': 'Debe tener al menos 6 caracteres',

      // Signup
      'crea_cuenta': 'Crea tu cuenta',
      'crea_cuenta_subtitulo':
          'Únete para monitorear la actividad sísmica en tiempo real',
      'nombre_completo': 'Nombre completo',
      'confirmar_contrasena': 'Confirmar contraseña',
      'registrarse': 'REGISTRARSE',
      'acepto_terminos': 'Acepto los ',
      'terminos_condiciones': 'Términos y condiciones',
      'ya_tienes_cuenta': '¿Ya tienes cuenta?',
      'inicia_sesion': 'Inicia sesión',
      'ingresa_nombre': 'Ingresa tu nombre',
      'confirma_contrasena': 'Confirma tu contraseña',
      'contrasenas_no_coinciden': 'Las contraseñas no coinciden',
      'debes_aceptar_terminos': 'Debes aceptar los términos y condiciones',

      // Home
      'buenos_dias': 'Buenos días',
      'buenas_tardes': 'Buenas tardes',
      'buenas_noches': 'Buenas noches',
      'usuario': 'Usuario',
      'hola': 'Hola',
      //'hola_usuario': 'Hola, Usuario',
      'resumen': 'Resumen',
      'sensores': 'Sensores',
      'activos': 'Activos',
      'alertas': 'Alertas',
      'eventos_recientes': 'Eventos recientes',
      'sin_eventos': 'Sin eventos recientes',
      // Estado global
      'alerta_activa': 'Alerta activa',
      'alerta_subtitulo': 'Se detectó un movimiento importante',
      'sensor_sin_conexion': 'Sensor sin conexión',
      'sensor_sin_conexion_subtitulo': 'Revisa la conectividad de tus sensores',
      'todo_seguro': 'Todo seguro',
      'todo_seguro_subtitulo': 'No se han detectado movimientos anómalos',

      // Severidad sismos
      'leve': 'Leve',
      'moderado': 'Moderado',
      'fuerte': 'Fuerte',

      //  Mis sensores
      'mis_sensores': 'Mis sensores',
      'no_hay_sensores': 'No tienes sensores',
      'no_hay_sensores_subtitulo':
          'Agrega tu primer sensor para comenzar a monitorear tu hogar',
      'agregar_sensor': 'Agregar sensor',
      'activo': 'Activo',
      'inactivo': 'Inactivo',
      'alerta': 'Alerta',
      'alerta_sismica': 'Alerta sísmica',
      'normal': 'Normal',
      'sin_ubicacion': 'Sin ubicación',
      'ultima_actualizacion': 'Última actualización',

      // Agregar sensor
      'configurar_sensor': 'Configurar sensor',
      'agregar_sensor_titulo': 'Agrega tu sensor',
      'agregar_sensor_subtitulo':
          'Sigue estos pasos para vincularlo a QSenseCore',
      'conectate_wifi': 'Conéctate a esta red Wi-Fi',
      'red': 'Red',
      'contrasena_red': 'Contraseña',
      'buscando_sensor': 'Buscando sensor...',
      'sensor_encontrado': 'Sensor encontrado',
      'sin_conexion': 'Sin conexión',

      // Sensor name
      'nombre_sensor': 'Nombre del sensor',
      'ubicacion': 'Ubicación',
      'guardar_sensor': 'GUARDAR SENSOR',
      'configura_sensor': 'Configura tu sensor',
      'configura_sensor_subtitulo':
          'Personaliza el nombre y la ubicación para identificarlo fácilmente',

      //  WiFi scan
      'selecciona_wifi': 'Selecciona tu red Wi-Fi',
      'no_redes': 'No se pudieron cargar las redes',
      'conectar_a': 'Conectar a ',
      'ingresa_contrasena_wifi': 'Ingresa la contraseña de la red Wi-Fi',
      'conectar': 'Conectar',
      'contrasena_wifi': 'Contraseña',
      'ingresa_contrasena_field': 'Ingresa la contraseña',
      'configurando_sensor': 'Configurando sensor...',
      'sensor_configurado': 'Sensor configurado correctamente',
      'no_pudo_guardar': 'No se pudo guardar el sensor. Intenta de nuevo.',
      'espera_conexion': 'Ya hay un proceso de conexión en curso',
      'red_no_valida': 'Red no válida',

      // Historial
      'historial': 'Historial',
      'sin_historial': 'Sin historial',
      'sin_historial_subtitulo': 'Los sismos detectados\naparecerán aquí',
      'total': 'Total',
      'maxima': 'Máxima',
      'mas_activo': 'Más activo',
      'filtrando': 'Filtrando: ',
      'sin_resultados': 'Sin resultados para los filtros aplicados',

      // Detalles sensor
      'detalles': 'Detalles',
      'sin_info_sensor': 'No se recibió información del sensor',
      'conexion': 'Conexión',
      'en_linea': 'En línea',
      'sin_conexion_sensor': 'Sin conexión',
      'estado_sismico': 'Estado sísmico',
      'magnitud_actual': 'Magnitud actual',
      'sin_actividad': 'Sin actividad',
      'ultimo_sismo': 'Último sismo',
      'sin_registros': 'Sin registros',
      'dispositivo': 'Dispositivo',
      'firmware': 'Firmware',
      'ip_local': 'IP local',

      //  Account
      'mi_cuenta': 'Mi cuenta',
      'editar_perfil': 'Editar perfil',
      'accesos_rapidos': 'ACCESOS RÁPIDOS',
      'sesion': 'SESIÓN',
      'cerrar_sesion': 'Cerrar sesión',
      'cerrar_sesion_titulo': '¿Cerrar sesión?',
      'cerrar_sesion_subtitulo':
          'Tendrás que volver a iniciar sesión para acceder a la app',
      'error_inesperado':
          'Ocurrió un error inesperado. Por favor intenta de nuevo',

      // Settings
      'configuracion': 'Configuración',
      'apariencia': 'APARIENCIA',
      'modo_oscuro': 'Modo oscuro',
      'texto': 'TEXTO',
      'tamano_letra': 'Tamaño de letra',
      'pequeno': 'Pequeño',
      'grande': 'Grande',
      'idioma': 'Idioma',
      'espanol': 'Español',
      'ingles': 'Inglés',
      'notificaciones': 'NOTIFICACIONES',
      'notificaciones_push': 'Notificaciones push',
      'notificaciones_subtitulo': 'Recibir alertas sobre actividad sísmica',
    },

    // ENGLISH
    'en': {
      // General
      'app_nombre': 'QSenseCore',
      'app_subtitulo': 'Real-time seismic detection',
      'error': 'Error',
      'exito': 'Success',
      'cancelar': 'Cancel',
      'cerrar': 'Close',
      'reintentar': 'Retry',
      'continuar': 'Continue',
      'guardar': 'Save',
      'ahora': 'now',
      'sin_datos': 'No data',
      'sin_fecha': 'No date',
      'offline': 'offline',
      'todos': 'All',

      // Login
      'bienvenido': 'Welcome back',
      'bienvenido_subtitulo':
          'Sign in to monitor seismic activity in real time',
      'correo': 'Email',
      'contrasena': 'Password',
      'iniciar_sesion': 'SIGN IN',
      'olvide_contrasena': 'Forgot your password?',
      'recordarme': 'Remember me',
      'o_continua_con': 'Or continue with',
      'no_tienes_cuenta': "Don't have an account?",
      'registrate': 'Sign up',
      'continuar_google': 'Continue with Google',
      'ingresa_correo': 'Enter your email',
      'ingresa_correo_valido': 'Enter a valid email',
      'ingresa_contrasena': 'Enter your password',
      'contrasena_min': 'Must be at least 6 characters',

      // Signup
      'crea_cuenta': 'Create your account',
      'crea_cuenta_subtitulo': 'Join to monitor seismic activity in real time',
      'nombre_completo': 'Full name',
      'confirmar_contrasena': 'Confirm password',
      'registrarse': 'SIGN UP',
      'acepto_terminos': 'I accept the ',
      'terminos_condiciones': 'Terms and conditions',
      'ya_tienes_cuenta': 'Already have an account?',
      'inicia_sesion': 'Sign in',
      'ingresa_nombre': 'Enter your name',
      'confirma_contrasena': 'Confirm your password',
      'contrasenas_no_coinciden': 'Passwords do not match',
      'debes_aceptar_terminos': 'You must accept the terms and conditions',

      //  Home
      'buenos_dias': 'Good morning',
      'buenas_tardes': 'Good afternoon',
      'buenas_noches': 'Good evening',
      'usuario': 'User',
      'hola': 'Hello',
      //'hola_usuario': 'Hello, User',
      'resumen': 'Summary',
      'sensores': 'Sensors',
      'activos': 'Active',
      'alertas': 'Alerts',
      'eventos_recientes': 'Recent events',
      'sin_eventos': 'No recent events',

      //  Estado global
      'alerta_activa': 'Active alert',
      'alerta_subtitulo': 'A significant movement was detected',
      'sensor_sin_conexion': 'Sensor offline',
      'sensor_sin_conexion_subtitulo': 'Check your sensor connectivity',
      'todo_seguro': 'All safe',
      'todo_seguro_subtitulo': 'No anomalous movements detected',

      // Severidad sismos
      'leve': 'Light',
      'moderado': 'Moderate',
      'fuerte': 'Strong',

      // Mis sensores
      'mis_sensores': 'My sensors',
      'no_hay_sensores': 'No sensors yet',
      'no_hay_sensores_subtitulo':
          'Add your first sensor to start monitoring your home',
      'agregar_sensor': 'Add sensor',
      'activo': 'Active',
      'inactivo': 'Inactive',
      'alerta': 'Alert',
      'alerta_sismica': 'Seismic alert',
      'normal': 'Normal',
      'sin_ubicacion': 'No location',
      'ultima_actualizacion': 'Last update',

      // ── Agregar sensor ───────────────────────
      'configurar_sensor': 'Configure sensor',
      'agregar_sensor_titulo': 'Add your sensor',
      'agregar_sensor_subtitulo': 'Follow these steps to link it to QSenseCore',
      'conectate_wifi': 'Connect to this Wi-Fi network',
      'red': 'Network',
      'contrasena_red': 'Password',
      'buscando_sensor': 'Searching for sensor...',
      'sensor_encontrado': 'Sensor found',
      'sin_conexion': 'No connection',

      // ── Sensor name ──────────────────────────
      'nombre_sensor': 'Sensor name',
      'ubicacion': 'Location',
      'guardar_sensor': 'SAVE SENSOR',
      'configura_sensor': 'Configure your sensor',
      'configura_sensor_subtitulo':
          'Customize the name and location to identify it easily',

      // ── WiFi scan ────────────────────────────
      'selecciona_wifi': 'Select your Wi-Fi network',
      'no_redes': 'Could not load networks',
      'conectar_a': 'Connect to ',
      'ingresa_contrasena_wifi': 'Enter the Wi-Fi network password',
      'conectar': 'Connect',
      'contrasena_wifi': 'Password',
      'ingresa_contrasena_field': 'Enter the password',
      'configurando_sensor': 'Configuring sensor...',
      'sensor_configurado': 'Sensor configured successfully',
      'no_pudo_guardar': 'Could not save the sensor. Please try again.',
      'espera_conexion': 'A connection process is already in progress',
      'red_no_valida': 'Invalid network',

      // ── Historial ────────────────────────────
      'historial': 'History',
      'sin_historial': 'No history',
      'sin_historial_subtitulo': 'Detected earthquakes\nwill appear here',
      'total': 'Total',
      'maxima': 'Maximum',
      'mas_activo': 'Most active',
      'filtrando': 'Filtering: ',
      'sin_resultados': 'No results for the applied filters',

      // ── Detalles sensor ──────────────────────
      'detalles': 'Details',
      'sin_info_sensor': 'No sensor information received',
      'conexion': 'Connection',
      'en_linea': 'Online',
      'sin_conexion_sensor': 'Offline',
      'estado_sismico': 'Seismic status',
      'magnitud_actual': 'Current magnitude',
      'sin_actividad': 'No activity',
      'ultimo_sismo': 'Last earthquake',
      'sin_registros': 'No records',
      'dispositivo': 'Device',
      'firmware': 'Firmware',
      'ip_local': 'Local IP',

      // ── Account ──────────────────────────────
      'mi_cuenta': 'My account',
      'editar_perfil': 'Edit profile',
      'accesos_rapidos': 'QUICK ACCESS',
      'sesion': 'SESSION',
      'cerrar_sesion': 'Sign out',
      'cerrar_sesion_titulo': 'Sign out?',
      'cerrar_sesion_subtitulo':
          'You will need to sign in again to access the app',
      'error_inesperado': 'An unexpected error occurred. Please try again.',

      // ── Settings ─────────────────────────────
      'configuracion': 'Settings',
      'apariencia': 'APPEARANCE',
      'modo_oscuro': 'Dark mode',
      'texto': 'TEXT',
      'tamano_letra': 'Font size',
      'pequeno': 'Small',
      'grande': 'Large',
      'idioma': 'Language',
      'espanol': 'Spanish',
      'ingles': 'English',
      'notificaciones': 'NOTIFICATIONS',
      'notificaciones_push': 'Push notifications',
      'notificaciones_subtitulo': 'Receive alerts about seismic activity',
    },
  };
}
