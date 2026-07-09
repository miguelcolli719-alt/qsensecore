import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:qsensecore/features/auth/controllers/auth_controller.dart';

class HomeController extends GetxController {
  static const int HEARTBEAT_INTERVAL = 30;
  static const int OFFLINE_THRESHOLD = 20;
  static const int MAX_EVENTOS = 50;
  static const int MAX_REINTENTOS = 3;

  final sensores = <Map<String, dynamic>>[].obs;
  final eventos = <Map<String, dynamic>>[].obs;
  final cargando = true.obs;
  final error = ''.obs;
  final refrescando = false.obs;

  final filtroTexto = ''.obs;
  final filtroEstado = 'todos'.obs;

  final auth = Get.find<AuthController>();
  final _storage = GetStorage();

  final List<StreamSubscription> _subs = [];
  final Map<String, StreamSubscription> _eventSubs = {};
  Timer? _timerPresencia;
  StreamSubscription? _authSubscription;

  int _reintentos = 0;

  @override
  void onInit() {
    super.onInit();
    _inicializar();
  }

  Future<void> _inicializar() async {
    await FirebaseAuth.instance.authStateChanges().firstWhere(
      (user) => user != null,
    );

    final cached = _cargarSensoresCache();

    if (cached.isNotEmpty) {
      sensores.value = cached;
      cargando.value = false;
    }

    escucharSensores();
    escucharEventos();

    _timerPresencia = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _recalcularPresencia(),
    );
  }

  List<Map<String, dynamic>> get sensoresFiltrados {
    var lista = sensores.toList();

    if (filtroTexto.value.isNotEmpty) {
      final texto = filtroTexto.value.toLowerCase();
      lista = lista.where((s) {
        final nombre = (s['nombre'] ?? '').toLowerCase();
        final ubicacion = (s['ubicacion'] ?? '').toLowerCase();
        return nombre.contains(texto) || ubicacion.contains(texto);
      }).toList();
    }

    if (filtroEstado.value == 'online') {
      lista = lista.where((s) => s['online'] == true).toList();
    } else if (filtroEstado.value == 'offline') {
      lista = lista.where((s) => s['online'] == false).toList();
    } else if (filtroEstado.value == 'alerta') {
      lista = lista.where((s) => s['en_alerta'] == true).toList();
    }

    return lista;
  }

  int get sensoresOnline => sensores.where((s) => s['online'] == true).length;
  int get sensoresOffline => sensores.where((s) => s['online'] == false).length;
  int get sensoresAlerta =>
      sensores.where((s) => s['en_alerta'] == true).length;
  bool get hayAlertaActiva => sensores.any((s) => s['en_alerta'] == true);

  bool _estaOnline(dynamic ultimoReporte) {
    if (ultimoReporte == null) return false;
    if (ultimoReporte is! int || ultimoReporte <= 0) return false;

    final ultimaVez = DateTime.fromMillisecondsSinceEpoch(ultimoReporte * 1000);
    return DateTime.now().difference(ultimaVez).inSeconds < OFFLINE_THRESHOLD;
  }

  void _recalcularPresencia() {
    if (sensores.isEmpty) return;

    bool huboCambio = false;
    final actualizados = sensores.map((s) {
      final onlineAntes = s['online'] as bool? ?? false;
      final onlineAhora = _estaOnline(s['timestamp']);

      if (onlineAntes != onlineAhora) {
        huboCambio = true;
      }

      return {...s, 'online': onlineAhora};
    }).toList();

    if (huboCambio) {
      sensores.assignAll(actualizados);
      _guardarSensoresCache(actualizados);
    }
  }

  void escucharSensores() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    print("UID HOME: $uid");
    if (uid == null) {
      error.value = 'Usuario no autenticado';
      cargando.value = false;
      return;
    }

    try {
      final ref = FirebaseDatabase.instance.ref('usuarios/$uid/dispositivos');

      final sub = ref.onValue.listen(
        (event) {
          _reintentos = 0;
          //print("DATOS FIREBASE: ${event.snapshot.value}");
          _procesarSensores(event);
        },
        onError: (e) {
          print("ERROR FIREBASE: $e");
          _manejarError(e, 'sensores');
        },
      );

      _subs.add(sub);
    } catch (e) {
      _manejarError(e, 'sensores');
    }
  }

  void _procesarSensores(DatabaseEvent event) {
    final data = event.snapshot.value;

    if (data == null) {
      if (sensores.isEmpty) {
        final cached = _cargarSensoresCache();
        if (cached.isNotEmpty) sensores.value = cached;
      }
      cargando.value = false;
      return;
    }

    try {
      final dispositivosMap = Map<String, dynamic>.from(data as Map);
      final lista = <Map<String, dynamic>>[];

      dispositivosMap.forEach((deviceId, deviceData) {
        final device = Map<String, dynamic>.from(deviceData as Map);
        final info = device['info'] as Map? ?? {};
        final estado = device['estado'] as Map? ?? {};
        final ultimoReporte = estado['ultimo_reporte'];

        lista.add({
          'id': deviceId,
          'nombre': info['nombre'] ?? deviceId,
          'ubicacion': info['ubicacion'] ?? 'Sin ubicación',
          'ip': info['ip'] ?? '',
          'firmware': info['firmware'] ?? '',
          'rssi': estado['wifi_rssi'] ?? 0,
          'online': _estaOnline(ultimoReporte),
          'en_alerta': estado['en_alerta'] ?? false,
          'magnitud': (estado['magnitud_actual'] ?? 0).toDouble(),
          'timestamp': ultimoReporte ?? 0,
          'heap_libre': estado['heap_libre'] ?? 0,
        });
      });

      sensores.value = lista;
      _guardarSensoresCache(lista);
      cargando.value = false;
      error.value = '';
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        for (var sensor in lista) {
          final id = sensor['id'] as String;
          if (!_eventSubs.containsKey(id)) {
            _escucharSismosDispositivo(uid, id);
          }
        }
      }
    } catch (e) {
      error.value = 'Error al procesar sensores: $e';
    }
  }

  void escucharEventos() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    for (var sub in _eventSubs.values) {
      sub.cancel();
    }
    _eventSubs.clear();

    // Solo suscribir sensores ya conocidos.
    // Los sensores nuevos se suscriben desde _procesarSensores.
    for (var sensor in sensores) {
      _escucharSismosDispositivo(uid, sensor['id']);
    }
  }

  void _escucharSismosDispositivo(String uid, String deviceId) {
    final refSismos = FirebaseDatabase.instance
        .ref('usuarios/$uid/dispositivos/$deviceId/sismos')
        .limitToLast(10);

    final sub = refSismos.onValue.listen(
      (sismoEvent) {
        _procesarSismos(deviceId, sismoEvent);
      },
      onError: (e) {
        error('Error en sismos de $deviceId');
      },
    );

    _eventSubs[deviceId] = sub;
    _subs.add(sub);
  }

  void _procesarSismos(String deviceId, DatabaseEvent event) {
    final sismosData = event.snapshot.value;
    if (sismosData == null) return;

    try {
      final sismosMap = Map<String, dynamic>.from(sismosData as Map);
      final eventosNuevos = <String, Map<String, dynamic>>{};

      sismosMap.forEach((tsKey, sismoData) {
        final sismo = Map<String, dynamic>.from(sismoData as Map);
        eventosNuevos[tsKey] = {
          'id': tsKey,
          'nombre': sismo['device_name'] ?? deviceId,
          'device_id': sismo['device_id'] ?? deviceId,
          'movimiento': (sismo['magnitud_g'] ?? 0).toDouble(),
          'timestamp': sismo['timestamp'] ?? 0,
          'fecha': sismo['fecha'] ?? '',
          'confirmado': sismo['confirmado'] ?? false,
          'origen': sismo['origen'] ?? 'directo',
        };
      });

      // Combinar con los existentes sin reemplazar todo
      final unicos = <String, Map<String, dynamic>>{};
      for (var e in eventos) {
        unicos[e['id']] = e;
      }
      unicos.addAll(eventosNuevos);

      final listaFinal = unicos.values.toList();
      listaFinal.sort((a, b) => b['id'].compareTo(a['id']));
      final listaTruncada = listaFinal.length > MAX_EVENTOS
          ? listaFinal.sublist(0, MAX_EVENTOS)
          : listaFinal;

      // Solo actualizar si hay cambios reales
      if (eventos.isEmpty ||
          listaTruncada.length != eventos.length ||
          listaTruncada.first['id'] != eventos.first['id']) {
        eventos.assignAll(listaTruncada);
      }
    } catch (e) {
      error('Error procesando sismos');
    }
  }

  // ─── Cache ──────────────────────────────────────────
  void _guardarSensoresCache(List<Map<String, dynamic>> sensores) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if (uid == null) return;
    try {
      _storage.write('sensores_cache_$uid', sensores);
    } catch (e) {
      error('Error guardando caché: $e');
    }
  }

  List<Map<String, dynamic>> _cargarSensoresCache() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    if (uid == null) return [];
    try {
      final cached = _storage.read<List>('sensores_cache_$uid');
      if (cached != null && cached.isNotEmpty) {
        return cached.cast<Map<String, dynamic>>();
      }
    } catch (e) {
      error('Error cargando caché: $e');
    }
    return [];
  }

  // ─── Manejo de errores ─────────────────────────────
  void _manejarError(dynamic e, String contexto) {
    final msg = 'Error en $contexto: $e';
    error.value = msg;
    error(msg);

    if (_reintentos < MAX_REINTENTOS) {
      _reintentos++;
      Future.delayed(Duration(seconds: _reintentos * 2), () {
        if (!cargando.value) {
          if (contexto == 'sensores') {
            escucharSensores();
          } else {
            escucharEventos();
          }
        }
      });
    }
  }

  // ─── Refresh manual ──────────────────────────────────
  Future<void> refreshData() async {
    refrescando.value = true;
    try {
      cancelarStreams();
      _inicializar();
    } catch (e) {
      error('Error refrescando datos');
    } finally {
      refrescando.value = false;
    }
  }

  // ─── Limpieza ──────────────────────────────────────
  void cancelarStreams() {
    _timerPresencia?.cancel();
    _timerPresencia = null;

    for (final sub in _subs) {
      try {
        sub.cancel();
      } catch (_) {}
    }
    _subs.clear();

    for (var sub in _eventSubs.values) {
      try {
        sub.cancel();
      } catch (_) {}
    }
    _eventSubs.clear();
  }

  @override
  void onClose() {
    cancelarStreams();
    super.onClose();
    error('HomeController cerrado');
  }
}
