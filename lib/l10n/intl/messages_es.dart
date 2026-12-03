// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a es locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'es';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} seleccionada', other: '${count} seleccionadas')}";

  static String m1(name) => "${name} añadido a proxies locales";

  static String m2(name) => "${name} ya está en proxies locales";

  static String m3(count, skipped) =>
      "${count} por añadir, ${skipped} omitidos por ya existir";

  static String m4(detail) => "No se pudieron borrar los datos: ${detail}";

  static String m5(count) =>
      "${Intl.plural(count, one: '¿Cerrar la conexión activa? La app que la usa se vuelve a conectar sola, pero una descarga o llamada en curso puede cortarse.', other: '¿Cerrar las ${count} conexiones activas? Las apps que las usan se vuelven a conectar solas, pero las descargas y llamadas en curso pueden cortarse.')}";

  static String m6(count) => "Conexiones mostradas: ${count}";

  static String m7(field) => "${field} en la lista";

  static String m8(number) => "n.º ${number}";

  static String m9(method) => "Core answered ${method} with nothing";

  static String m10(code) =>
      "Windows se negó a ejecutar FlClashCore.exe (error ${code}). Una directiva de control de aplicaciones, como Smart App Control o AppLocker, bloquea los programas sin firmar; permite FlClash en esa directiva o desactívala e inténtalo de nuevo.";

  static String m11(method) => "Core did not answer ${method}";

  static String m12(method) => "Core method ${method} timed out";

  static String m13(method) => "Core is not connected for ${method}";

  static String m14(method) => "Unable to send ${method} to Core";

  static String m15(reason) =>
      "La app perdió la conexión con el núcleo: ${reason}";

  static String m16(name) =>
      "La app no pudo terminar de iniciarse dos veces seguidas. Para romper el ciclo, se ha deseleccionado el perfil ${name} y se ha omitido la configuración automática. Puedes volver a seleccionarlo en cualquier momento.";

  static String m17(url) => "¿Quieres crear un perfil a partir de ${url}?";

  static String m18(count, label) =>
      "${Intl.plural(count, one: 'Se descartó 1 regla SUB-RULE, porque los perfiles personalizados no admiten subreglas', other: 'Se descartaron ${label} reglas SUB-RULE, porque los perfiles personalizados no admiten subreglas')}";

  static String m19(message) =>
      "El núcleo no puede interpretar este proxy: ${message}";

  static String m20(proxy, target) =>
      "${proxy} marca a través de ${target}, que lleva de vuelta a ${proxy}, por lo que la marcación entra en bucle";

  static String m21(name) =>
      "El nombre ${name} ya lo usa otro proxy o grupo de proxies";

  static String m22(path) =>
      "Los grupos de proxies se referencian entre sí en bucle: ${path}";

  static String m23(name) =>
      "El respaldo si está vacío debe ser un proxy, pero ${name} no existe o es un grupo de proxies";

  static String m24(name, message) =>
      "${name} no es una expresión regular válida: ${message}";

  static String m25(name) => "El proxy de marcación ${name} no existe";

  static String m26(names) =>
      "Estos proveedores de proxies no existen: ${names}";

  static String m27(names) => "Estos proxies o políticas no existen: ${names}";

  static String m28(name) =>
      "${name} es un nombre de política integrada y no se puede usar aquí";

  static String m29(count) =>
      "${count} elementos tienen problemas, y aplicar este perfil puede fallar";

  static String m30(count) =>
      "${Intl.plural(count, one: 'hace 1 día', other: 'hace ${count} días')}";

  static String m31(count) => "${Intl.plural(count, other: 'hace ${count} d')}";

  static String m32(label) =>
      "¿Seguro que quieres eliminar los elementos seleccionados (${label})?";

  static String m33(label) =>
      "¿Seguro que quieres eliminar este elemento (${label})?";

  static String m34(label) => "Detalles de ${label}";

  static String m35(name) =>
      "La marcación a través de ${name} lleva de vuelta al proxy que lo usa, por lo que se detuvo la conexión";

  static String m36(count) => "Consultas mostradas: ${count}";

  static String m37(field) => "${field} en la lista";

  static String m38(initiator) => "Solicitada por ${initiator}";

  static String m39(label) => "${label} no puede estar vacío";

  static String m40(label) => "${label} ya existe";

  static String m41(reason) =>
      "The extension core did not receive the config: ${reason}";

  static String m42(count) => "${count} elementos fallaron. Toca para ver";

  static String m43(label, message) => "${label}: ${message}";

  static String m44(name) => "${name} ya está actualizado";

  static String m45(detail) => "Geo database update failed: ${detail}";

  static String m46(name) => "${name} actualizado";

  static String m47(count) =>
      "${Intl.plural(count, one: '1 grupo', other: '${count} grupos')}";

  static String m48(count) => "${count} sin respuesta";

  static String m49(action) =>
      "Ya lo usa “${action}”. Al guardar, pasará a este.";

  static String m50(modifiers) =>
      "Incluye al menos una de estas teclas: ${modifiers}";

  static String m51(count) =>
      "${Intl.plural(count, one: 'hace 1 hora', other: 'hace ${count} horas')}";

  static String m52(count) => "${Intl.plural(count, other: 'hace ${count} h')}";

  static String m53(encoding) =>
      "No se pudo decodificar ${encoding}, así que se muestran los datos tal como se enviaron.";

  static String m54(count) => "Solicitudes mostradas: ${count}";

  static String m55(field) => "${field} en la lista";

  static String m56(count) =>
      "${Intl.plural(count, one: '1 solicitud HTTP', other: '${count} solicitudes HTTP')}";

  static String m57(invalid, total) => "${invalid} de ${total} no válidos";

  static String m58(target) => "${target} no es una política válida";

  static String m59(proxyName) => "${proxyName} no es un proxy válido";

  static String m60(providerName) =>
      "${providerName} no es un proveedor de proxies válido";

  static String m61(ruleSet) => "${ruleSet} no es un conjunto de reglas válido";

  static String m62(subRule) => "${subRule} no es una SUB_RULE válida";

  static String m63(count) =>
      "${Intl.plural(count, one: '1 elemento', other: '${count} elementos')}";

  static String m64(request) => "Última: ${request}";

  static String m65(line, message) => "Línea ${line}: ${message}";

  static String m66(index, count) => "${index} de ${count}";

  static String m67(appName) =>
      "1. Abre Ajustes del sistema > Privacidad y seguridad\n2. Elige Servicios de localización\n3. Busca ${appName} en la lista y márcalo\n\nCuando termines, vuelve a la app para continuar. Gracias por tu colaboración.";

  static String m68(label, max) =>
      "${label} debe tener como máximo ${max} caracteres";

  static String m69(size) => "Liberado: ${size}";

  static String m70(count) =>
      "${Intl.plural(count, one: 'hace 1 minuto', other: 'hace ${count} minutos')}";

  static String m71(count) =>
      "${Intl.plural(count, other: 'hace ${count} min')}";

  static String m72(fileName) =>
      "Se guardó ${fileName} en Descargas. Instálalo en Ajustes › Seguridad › Cifrado y credenciales › Instalar un certificado › Certificado de CA.";

  static String m73(command) =>
      "Chrome y Firefox tienen sus propios almacenes de certificados, que necesitan certutil: ${command}";

  static String m74(values) => "Añade ${values}";

  static String m75(values) => "Añade ${values} al principio";

  static String m76(values) => "Se sustituye por ${values}";

  static String m77(module) => "Lo anula el módulo ${module}";

  static String m78(addresses) =>
      "Solo descifra el tráfico de estos clientes: ${addresses}. Con TUN activado, las apps de este dispositivo llegan desde la dirección de TUN, así que pueden quedar fuera.";

  static String m79(host) =>
      "¿Añadir ${host} a la lista de nombres de host? FlClash podrá leer lo que se le envíe, incluidas cookies y contraseñas.";

  static String m80(host) =>
      "¿Añadir -${host} al principio de la lista de nombres de host? El host ya no se descifrará nunca.";

  static String m81(modules) => "De los módulos: ${modules}";

  static String m82(size) => "El archivo supera los ${size} MB";

  static String m83(size) =>
      "Descomprimido supera ${size} MB; se muestra comprimido";

  static String m84(stores) => "Aún no está en: ${stores}";

  static String m85(requirement) =>
      "El módulo requiere ${requirement}, que este dispositivo no cumple; puede que no funcione como se espera.";

  static String m86(name) => "${name} changed its scripts and was turned off";

  static String m87(system) =>
      "Escrito para ${system}; algunas líneas pueden no coincidir con las apps de este dispositivo.";

  static String m88(name) =>
      "Una actualización de ${name} trajo scripts o cambios de red que no has aceptado";

  static String m89(count) =>
      "${Intl.plural(count, other: 'Las actualizaciones de ${count} módulos trajeron scripts o cambios de red que no has aceptado')}";

  static String m90(name) =>
      "No se pudo quitar el certificado antiguo, ${name}. Quítalo tú de las raíces de confianza.";

  static String m91(name) =>
      "El certificado antiguo, ${name}, sigue entre los certificados de confianza del sistema. Permite el acceso root a FlClash en tu gestor de root y vuelve a generarlo, o elimina allí el módulo «FlClash MITM CA» y reinicia.";

  static String m92(name) =>
      "Quita el certificado antiguo, ${name}, en Ajustes › Seguridad › Cifrado y credenciales › Credenciales de confianza › Usuario, y después instala el nuevo.";

  static String m93(name) =>
      "Android no permite que las apps quiten certificados de usuario. Quita ${name} en Ajustes › Seguridad › Cifrado y credenciales › Credenciales de confianza › Usuario.";

  static String m94(section) => "La sección [${section}] no es compatible";

  static String m95(hosts) =>
      "Al activarlo, deja de verificarse el certificado de los servidores de estos hosts, así que un servidor que se haga pasar por ellos pasará desapercibido: ${hosts}";

  static String m96(stores) => "Instalado pero sin confianza en: ${stores}";

  static String m97(value, port) =>
      "El puerto mixto no puede ser ${value}, se restableció a ${port}";

  static String m98(count) =>
      "${Intl.plural(count, one: 'hace 1 mes', other: 'hace ${count} meses')}";

  static String m99(count) => "${Intl.plural(count, other: 'hace ${count} m')}";

  static String m100(code) =>
      "El servidor denegó el acceso (HTTP ${code}). Puede que el enlace haya caducado o que las credenciales sean incorrectas";

  static String m101(code) => "El servidor rechazó la solicitud (HTTP ${code})";

  static String m102(code) =>
      "No se encontró nada en esta dirección (HTTP ${code}). Comprueba que la URL sea correcta";

  static String m103(detail) => "Falló la solicitud de red: ${detail}";

  static String m104(code) =>
      "El servidor tuvo un problema (HTTP ${code}). Inténtalo de nuevo más tarde";

  static String m105(label) => "Aún no hay ningún elemento (${label})";

  static String m106(label, min, max) =>
      "${label} debe estar entre ${min} y ${max}";

  static String m107(label) => "${label} debe ser un número";

  static String m108(label) => "${label} debe estar entre 1024 y 49151";

  static String m109(port) => "Puerto ${port}";

  static String m110(uid) => "UID ${uid}";

  static String m111(days) =>
      "${Intl.plural(days, one: 'Queda 1 día', other: 'Quedan ${days} días')}";

  static String m112(date, days) =>
      "Vence el ${date}, ${Intl.plural(days, one: 'queda 1 día', other: 'quedan ${days} días')}";

  static String m113(time) => "Actualizado ${time}";

  static String m114(label, profiles) =>
      "${label} sigue en uso en ${profiles}, que dejarán de funcionar correctamente si se elimina. ¿Seguro que quieres eliminarlo?";

  static String m115(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxies')}";

  static String m116(name, count) => "${name} y otros (${count} proxies)";

  static String m117(removed) =>
      "Se eliminarán estos proxies: ${removed}. Una línea cuyo nombre cambió cuenta como un proxy nuevo, y los perfiles personalizados que mencionen los eliminados los marcarán como ausentes. ¿Aplicar de todos modos?";

  static String m118(removed, added) =>
      "Se eliminarán estos proxies: ${removed}. Se añadirán estos: ${added}. Una línea cuyo nombre cambió cuenta como un proxy nuevo, y los perfiles personalizados que mencionen los eliminados los marcarán como ausentes. ¿Aplicar de todos modos?";

  static String m119(label) =>
      "${label} sigue mencionado por reglas, grupos de proxies, proxies de marcación, DNS o NTP de este perfil, que dejarán de funcionar si se elimina. ¿Seguro que quieres eliminarlo?";

  static String m120(count, label) =>
      "${Intl.plural(count, one: '1 grupo de proxies', other: '${label} grupos de proxies')}";

  static String m121(count, label) =>
      "${Intl.plural(count, one: '1 regla', other: '${label} reglas')}";

  static String m122(appName) => "${appName} (Modo seguro)";

  static String m123(count) =>
      "${Intl.plural(count, one: '1 segundo', other: '${count} segundos')}";

  static String m124(count) => "${count} en vigor";

  static String m125(count) =>
      "${Intl.plural(count, one: '1 problema', other: '${count} problemas')}";

  static String m126(count) =>
      "${Intl.plural(count, one: '1 ajuste', other: '${count} ajustes')}";

  static String m127(link) => "No se pudo leer ningún proxy de ${link}";

  static String m128(label) => "${label} debe ser un solo elemento";

  static String m129(path) =>
      "Core wrote a file outside its spill directory: ${path}";

  static String m130(value) => "Pico: ${value}";

  static String m131(count) =>
      "${Intl.plural(count, one: '1 hit', other: '${count} hits')}";

  static String m132(value) => "Total: ${value}";

  static String m133(transport) => "Encabezados ${transport}";

  static String m134(detail) => "The extension failed to start: ${detail}";

  static String m135(detail) => "The tunnel failed to start: ${detail}";

  static String m136(detail) => "The tunnel did not connect: ${detail}";

  static String m137(label) => "${label} debe ser una URL";

  static String m138(date) => "Válido hasta el ${date}";

  static String m139(count) =>
      "${Intl.plural(count, one: 'hace 1 año', other: 'hace ${count} años')}";

  static String m140(count) =>
      "${Intl.plural(count, other: 'hace ${count} a')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("Acerca de"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Control de acceso"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Solo las apps seleccionadas usan la VPN",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "El control de acceso de apps está desactivado",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Las apps seleccionadas quedan excluidas de la VPN",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("Cuenta"),
    "action": MessageLookupByLibrary.simpleMessage("Acción"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage(
      "Probar la latencia de todos",
    ),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Modo directo"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Modo global"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Cambiar modo"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("Proxy del sistema"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Modo regla"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Iniciar/Detener"),
    "actionTun": MessageLookupByLibrary.simpleMessage("TUN"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Actualizar perfiles",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Mostrar/Ocultar"),
    "add": MessageLookupByLibrary.simpleMessage("Añadir"),
    "addCondition": MessageLookupByLibrary.simpleMessage("Añadir condición"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Añadir proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Añadir filtros"),
    "addNodes": MessageLookupByLibrary.simpleMessage("Añadir nodos"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Añadir entrada de sobrescritura",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Añadir perfil"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Añadir grupo de proxies",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Añadir regla"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("Añadir ajuste"),
    "addSsid": MessageLookupByLibrary.simpleMessage("Añadir SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Añadir a proxies locales",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Reglas añadidas"),
    "addedRulesAfterScript": MessageLookupByLibrary.simpleMessage(
      "Se insertan tras ejecutar el script, antes de las reglas del perfil",
    ),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Parámetros adicionales",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage(
      "Prefijo del nombre",
    ),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage(
      "Sufijo del nombre",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Dirección"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Introduce una dirección WebDAV válida",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Configuración avanzada",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Perfil cifrado",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage(
      "Clave secreta de age",
    ),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "Este perfil está cifrado con age y necesita una clave secreta de age para descifrarse",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("Aceptar"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "Todos los proxies referenciados",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Todos los proveedores de proxies referenciados",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Permitir que las apps eludan la VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Permitir LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("IP permitidas"),
    "alreadyInLocalProxies": m2,
    "alwaysFindProcess": MessageLookupByLibrary.simpleMessage(
      "Buscar siempre el proceso",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("Respuestas"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Control de acceso de apps",
    ),
    "appIconDesign": MessageLookupByLibrary.simpleMessage(
      "Diseño del icono de la app",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage(
      "No hay proxies locales",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Añadir DNS del sistema",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Aplicado"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Aplicar ahora"),
    "arguments": MessageLookupByLibrary.simpleMessage("Argumentos"),
    "authentication": MessageLookupByLibrary.simpleMessage("Autenticación"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "El proxy del sistema no se aplica mientras la autenticación esté activada.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Autorizar"),
    "authorized": MessageLookupByLibrary.simpleMessage("Autorizado"),
    "auto": MessageLookupByLibrary.simpleMessage("Automático"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Buscar actualizaciones automáticamente",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Cerrar conexiones automáticamente",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage(
      "Incluir automáticamente",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Inicio automático"),
    "autoRun": MessageLookupByLibrary.simpleMessage("Ejecución automática"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "La ejecución automática inicia el proxy al abrir la app.",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage(
      "Actualización automática",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalo de actualización automática",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Atrás"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage(
      "Desenfoque de fondo",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Copia de seguridad"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Copia de seguridad y restauración",
    ),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "Esta copia de seguridad procede de una versión más reciente de la app. Actualiza la app antes de restaurarla",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Copia de seguridad completada",
    ),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Información básica"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage(
      "Estrategias básicas",
    ),
    "batchImport": MessageLookupByLibrary.simpleMessage("Importar en lote"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage(
      "Un elemento por línea",
    ),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "Un enlace por línea",
    ),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "Una URL por línea",
    ),
    "binaryData": MessageLookupByLibrary.simpleMessage("Datos binarios"),
    "bind": MessageLookupByLibrary.simpleMessage("Vincular"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Modo lista negra"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("Bloquear QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage(
      "Reescritura del cuerpo",
    ),
    "brightness": MessageLookupByLibrary.simpleMessage("Brillo"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Dominios excluidos"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Los dominios excluidos solo se aplican mientras el proxy del sistema esté activado.",
    ),
    "bypassLocalWindowsOnly": MessageLookupByLibrary.simpleMessage(
      "Solo Windows: nombres de host sin punto",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Omitir direcciones privadas",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Caché"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Algoritmo de caché",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "La caché está dañada. ¿Borrarla?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Tamaño de caché"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Permite el acceso a la cámara en los ajustes del sistema para escanear códigos QR, o elige una imagen de código QR del álbum.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Se requiere permiso de cámara",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Cámara no disponible",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancelar"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage(
      "Deseleccionar todo",
    ),
    "cannotSave": MessageLookupByLibrary.simpleMessage("No se puede guardar"),
    "certificate": MessageLookupByLibrary.simpleMessage("Certificate"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "No se pudo cambiar de proxy; se ha restaurado la selección anterior",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Cambios incompatibles",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("Novedades"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("Correcciones"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("Rendimiento"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Reversiones"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage(
      "Verificar certificados TLS",
    ),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Con la verificación TLS desactivada, las suscripciones y las copias de seguridad quedan expuestas a ataques de intermediario.",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage(
      "Buscar actualizaciones",
    ),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "La app ya está actualizada",
    ),
    "cipher": MessageLookupByLibrary.simpleMessage("Cifrado"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Borrar todo"),
    "clearData": MessageLookupByLibrary.simpleMessage("Borrar datos"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "Esto elimina todos los perfiles, ajustes y datos locales, y luego cierra la app. Ábrela de nuevo para empezar de cero.",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage(
      "Borrar la caché DNS",
    ),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo borrar la caché DNS",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Borrar búsqueda"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Huella del cliente",
    ),
    "clientSourceAddress": MessageLookupByLibrary.simpleMessage(
      "Direcciones de clientes",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Exportar al portapapeles",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Importar desde el portapapeles",
    ),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "No hay nombres de paquete válidos en el portapapeles",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo copiar al portapapeles. Puede que la selección sea demasiado grande",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Cerrar"),
    "closeActiveConnections": MessageLookupByLibrary.simpleMessage(
      "Cerrar todas las conexiones activas",
    ),
    "closeActiveConnectionsTip": m5,
    "closeConnection": MessageLookupByLibrary.simpleMessage("Cerrar conexión"),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Close connections",
    ),
    "closeConnectionsFailedTip": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t close the connections; the tunnel controller is unreachable",
    ),
    "closingTime": MessageLookupByLibrary.simpleMessage("Cerrada a las"),
    "color": MessageLookupByLibrary.simpleMessage("Color"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Estilo de color"),
    "columns": MessageLookupByLibrary.simpleMessage("Columnas"),
    "compact": MessageLookupByLibrary.simpleMessage("Compacto"),
    "compatible": MessageLookupByLibrary.simpleMessage(
      "Modo de compatibilidad",
    ),
    "condition": MessageLookupByLibrary.simpleMessage("Condición"),
    "conditionContains": MessageLookupByLibrary.simpleMessage("Contiene"),
    "conditionEquals": MessageLookupByLibrary.simpleMessage("Igual a"),
    "conditionField": MessageLookupByLibrary.simpleMessage("Campo"),
    "conditionNotContains": MessageLookupByLibrary.simpleMessage("No contiene"),
    "conditionNotEquals": MessageLookupByLibrary.simpleMessage("Distinto de"),
    "conditionOr": MessageLookupByLibrary.simpleMessage("o"),
    "conditionRows": MessageLookupByLibrary.simpleMessage(
      "Una por fila, todas las filas",
    ),
    "conditionShows": m6,
    "conditionTip": MessageLookupByLibrary.simpleMessage(
      "Las condiciones de un mismo campo se cumplen con una de ellas; las de campos distintos, todas. La búsqueda admite la misma forma, como host:github.com -app:chrome.",
    ),
    "conditionValuesIn": m7,
    "confirm": MessageLookupByLibrary.simpleMessage("Confirmar"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres borrar todos los datos?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres eliminar este grupo de proxies?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres salir de la ventana actual?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres forzar el fallo del núcleo?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Control de congestión",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Control de congestión TCP",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "El control de congestión TCP solo funciona con la pila mips.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Conectado"),
    "connecting": MessageLookupByLibrary.simpleMessage("Conectando…"),
    "connection": MessageLookupByLibrary.simpleMessage("Conexión"),
    "connectionClosed": MessageLookupByLibrary.simpleMessage("Cerrada"),
    "connectionEndCore": MessageLookupByLibrary.simpleMessage(
      "Cerrada por el Core",
    ),
    "connectionEndFinished": MessageLookupByLibrary.simpleMessage("Terminada"),
    "connectionEndLocal": MessageLookupByLibrary.simpleMessage(
      "Cerrada localmente",
    ),
    "connectionEndRemote": MessageLookupByLibrary.simpleMessage(
      "Cerrada por el remoto",
    ),
    "connectionEndReset": MessageLookupByLibrary.simpleMessage("Restablecida"),
    "connectionInfo": MessageLookupByLibrary.simpleMessage("Información"),
    "connectionPath": MessageLookupByLibrary.simpleMessage("Ruta"),
    "connectionRuleGlobal": MessageLookupByLibrary.simpleMessage("Modo global"),
    "connectionRuleIndex": m8,
    "connectionRuleNone": MessageLookupByLibrary.simpleMessage("Sin regla"),
    "connectionStats": MessageLookupByLibrary.simpleMessage(
      "Estadísticas de conexión",
    ),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Conexiones activas, solicitudes recientes y consultas DNS",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Conexiones"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Activas"),
    "connectionsAll": MessageLookupByLibrary.simpleMessage("Todas"),
    "connectionsDecrypted": MessageLookupByLibrary.simpleMessage("Descifradas"),
    "connectionsFailed": MessageLookupByLibrary.simpleMessage("Fallidas"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Conectividad: "),
    "content": MessageLookupByLibrary.simpleMessage("Contenido"),
    "contentKind": MessageLookupByLibrary.simpleMessage("Tipo"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "El contenido no puede estar vacío",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Controlar las reglas añadidas globales",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copiar"),
    "copyAnswers": MessageLookupByLibrary.simpleMessage("Copiar respuestas"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("Copiar como Base64"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("Copiar como cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage("Copiar destino"),
    "copyDomain": MessageLookupByLibrary.simpleMessage("Copiar dominio"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copiar variables de entorno",
    ),
    "copyHost": MessageLookupByLibrary.simpleMessage("Copiar host"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copiar enlace"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("Copiar solicitud"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("Copiar respuesta"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage(
      "Copiar cuerpo de la respuesta",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage(
      "Copiado correctamente",
    ),
    "copySummary": MessageLookupByLibrary.simpleMessage("Copiar resumen"),
    "core": MessageLookupByLibrary.simpleMessage("Núcleo"),
    "coreAnsweredNothing": m9,
    "coreBlockedByPolicyTip": m10,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Smart App Control de Windows bloqueó FlClashCore.exe porque no está firmado. Abre Seguridad de Windows → Control de aplicaciones y navegador → Configuración de Smart App Control, elige Desactivado y vuelve a iniciar FlClash. Smart App Control no se puede volver a activar sin reinstalar Windows.",
    ),
    "coreDidNotAnswer": m11,
    "coreEmptyResult": MessageLookupByLibrary.simpleMessage(
      "Core answered with nothing",
    ),
    "coreLifecycleClosed": MessageLookupByLibrary.simpleMessage(
      "Core is closed",
    ),
    "coreLifecycleError": MessageLookupByLibrary.simpleMessage(
      "Core lifecycle error",
    ),
    "coreMethodTimedOut": m12,
    "coreNoResponse": MessageLookupByLibrary.simpleMessage(
      "Core did not respond",
    ),
    "coreNotConnected": m13,
    "corePeerPidMismatch": MessageLookupByLibrary.simpleMessage(
      "Peer process mismatch",
    ),
    "coreProcessCleanupFailed": MessageLookupByLibrary.simpleMessage(
      "Process cleanup failed",
    ),
    "coreProcessExitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Core process exit unconfirmed",
    ),
    "coreRpcClientClosed": MessageLookupByLibrary.simpleMessage(
      "Core RPC client is closed",
    ),
    "coreRunning": MessageLookupByLibrary.simpleMessage("Núcleo en ejecución"),
    "coreRunningDesc": MessageLookupByLibrary.simpleMessage(
      "La app está conectada al núcleo",
    ),
    "coreSendFailed": m14,
    "coreSessionMismatch": MessageLookupByLibrary.simpleMessage(
      "Session mismatch",
    ),
    "coreSpillOutsideDirectory": MessageLookupByLibrary.simpleMessage(
      "Core wrote a file outside its spill directory",
    ),
    "coreStartFailed": MessageLookupByLibrary.simpleMessage(
      "Core failed to start",
    ),
    "coreStarting": MessageLookupByLibrary.simpleMessage("Iniciando núcleo"),
    "coreStartingDesc": MessageLookupByLibrary.simpleMessage(
      "Conectando con el núcleo",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Estado del núcleo"),
    "coreStopFailed": MessageLookupByLibrary.simpleMessage(
      "Core failed to stop",
    ),
    "coreStopped": MessageLookupByLibrary.simpleMessage("Núcleo detenido"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage(
      "La app perdió la conexión con el núcleo",
    ),
    "coreStoppedWithReason": m15,
    "coreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "Core transport disconnected",
    ),
    "coreTransportFailed": MessageLookupByLibrary.simpleMessage(
      "Core transport failed",
    ),
    "coreUnavailable": MessageLookupByLibrary.simpleMessage(
      "Core is not connected",
    ),
    "coreUnexpectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "Core disconnected unexpectedly",
    ),
    "country": MessageLookupByLibrary.simpleMessage("Región"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Fallo detectado"),
    "crashDetectedTip": m16,
    "crashTest": MessageLookupByLibrary.simpleMessage("Prueba de fallo"),
    "create": MessageLookupByLibrary.simpleMessage("Crear"),
    "createProfileFromUrlTip": m17,
    "creationTime": MessageLookupByLibrary.simpleMessage("Fecha de creación"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Contiene el botón de inicio y no se puede quitar",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Personalizado"),
    "customColor": MessageLookupByLibrary.simpleMessage("Color personalizado"),
    "customExit": MessageLookupByLibrary.simpleMessage("Salida personalizada"),
    "customImportDroppedSubRules": m18,
    "customIssueCoreRejected": m19,
    "customIssueDialerLoop": m20,
    "customIssueDuplicateName": m21,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "El nombre está vacío",
    ),
    "customIssueGroupLoop": m22,
    "customIssueInvalidEmptyFallback": m23,
    "customIssueInvalidFilter": m24,
    "customIssueMissingDialer": m25,
    "customIssueMissingProviders": m26,
    "customIssueMissingProxies": m27,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "No hay proxies ni proveedores de proxies seleccionados, por lo que el núcleo rechaza este grupo",
    ),
    "customIssueReservedName": m28,
    "customIssuesSummary": m29,
    "customProfile": MessageLookupByLibrary.simpleMessage("Personalizado"),
    "customResources": MessageLookupByLibrary.simpleMessage("Personalizado"),
    "cut": MessageLookupByLibrary.simpleMessage("Cortar"),
    "dark": MessageLookupByLibrary.simpleMessage("Oscuro"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Panel"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Disponibles para añadir",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "No se pudo guardar el cambio; se ha revertido",
    ),
    "daysAgo": m30,
    "daysAgoShort": m31,
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "Descifrar sin confianza local",
    ),
    "decryption": MessageLookupByLibrary.simpleMessage("Descifrado"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resuelve los nombres de los demás servidores DNS. Solo direcciones IP.",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Selección predeterminada",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Predeterminado"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "La configuración debe ser un mapa YAML con un nombre y un tipo",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Latencia"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Fallido"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Prueba de latencia"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Tiempo de espera de la prueba de latencia",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Eliminar"),
    "deleteMultipTip": m32,
    "deleteTip": m33,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Un cliente proxy multiplataforma basado en ClashMeta, sencillo de usar, de código abierto y sin anuncios.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destino"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "GeoIP de destino",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "ASN de la IP de destino",
    ),
    "details": m34,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Depende de una API de terceros; solo con fines informativos",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Modo desarrollador"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "El modo desarrollador está activado.",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Proxy de marcación"),
    "dialerProxyLoopStopped": m35,
    "dialog": MessageLookupByLibrary.simpleMessage("Diálogo"),
    "direct": MessageLookupByLibrary.simpleMessage("Directo"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Resuelve los dominios de las conexiones directas.",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Desactivar reenvío ICMP",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Con el reenvío ICMP desactivado, ping ya no muestra la latencia real.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Desactivar keep-alive TCP",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Desactivar UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Desactivado"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "¿Descartar los cambios?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Aviso legal"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "Esta declaración explica la naturaleza, los riesgos y las responsabilidades del uso del Software. No es un término adicional a la GPL-3.0 ni limita ninguno de los derechos que esa licencia te otorga, incluidos los de ejecutar, copiar, modificar y distribuir el Software. Si ambas difieren, prevalece la GPL-3.0.",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "Relación con la licencia de código abierto",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "He leído y entiendo esta declaración",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "Para confirmar que lo entiendes, lee la siguiente declaración y marca la casilla de abajo:",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage(
      "Confirma la declaración",
    ),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "Esta declaración puede revisarse en versiones posteriores; cada versión incluye la que le corresponde.",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Cambios en esta declaración",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Antes de usar FlClash («el Software»), lee atentamente esta declaración y asegúrate de entenderla. Tocar «Aceptar» significa que has leído y entendido lo que sigue. Si no quieres continuar, toca «Salir».",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "En la máxima medida permitida por la ley aplicable, ni los desarrolladores ni ningún colaborador serán responsables de ningún daño directo, indirecto, incidental, especial, punitivo o emergente derivado del uso o de la imposibilidad de usar el Software, incluidos, entre otros, la pérdida de datos, los daños al dispositivo, los fallos de red, la interrupción de la actividad, el lucro cesante o cualquier disputa legal resultante, incluso si se les hubiera advertido de la posibilidad de tales daños.",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Limitación de responsabilidad",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "El Software es de código abierto bajo la licencia GPL-3.0. Según esa licencia puedes ejecutarlo, estudiarlo, modificarlo y distribuirlo; al distribuir el Software o una versión modificada, debes proporcionar también su código fuente bajo GPL-3.0 y conservar los avisos de derechos de autor originales.\n\nLos componentes de terceros del Software, incluido el núcleo Clash.Meta, siguen sus propias licencias. Los autores originales no son responsables de los problemas de las versiones modificadas o distribuidas por otros.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "Licencia de código abierto",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "El Software en sí no proporciona ningún servidor proxy, nodo, suscripción ni servicio de acceso a la red, y no mantiene ninguna relación de asociación, representación ni garantía con ningún proveedor de dichos servicios.",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "El Software no recopila ni sube tus URL de suscripción, los detalles de los nodos, el contenido de las configuraciones, los sitios web visitados, los registros de conexión, el contenido del tráfico ni los registros. Estos datos permanecen en tu dispositivo y los desarrolladores no tienen acceso a ellos.\n\nEl Software solo accede a la red cuando usas una función que lo necesita, como obtener la URL de suscripción que indicaste al actualizar un perfil o conectarse a GitHub al buscar actualizaciones.\n\nEl Software no incluye ningún servicio de analítica ni de informes de fallos en ninguna plataforma.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Recopilación de datos y privacidad",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "Eres responsable de asegurarte de que el uso del Software sea legal donde vives, y asumes tú solo la responsabilidad legal de todo lo que hagas con él y de sus consecuencias.\n\nLas suscripciones, los nodos y las configuraciones que importas son decisión tuya. Que su origen sea legal, su contenido seguro y su servicio fiable es un asunto entre tú y sus proveedores.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Tu responsabilidad",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage(
      "Escribe la declaración anterior",
    ),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "No coincide con la declaración",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "Para confirmar que lo entiendes, escribe la siguiente declaración completa en el campo de abajo:",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage(
      "Repite la declaración",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "El Software es un cliente proxy de red de código abierto basado en el núcleo Clash.Meta (mihomo). Solo ofrece herramientas locales como la gestión de configuración, el enrutamiento basado en reglas y el reenvío de tráfico.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Naturaleza del software",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "Los enlaces de suscripción, los archivos de configuración, los conjuntos de reglas, los scripts, los recursos externos y los enlaces externos los proporcionan terceros. Los desarrolladores no pueden revisar ni garantizar, ni lo hacen, su legalidad, exactitud, seguridad o disponibilidad.\n\nCualquier fuga de datos, pérdida económica, bloqueo de cuenta u otra pérdida causada por contenido de terceros debe resolverse entre tú y el tercero; los desarrolladores no asumen ninguna responsabilidad por ello.",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "Contenido de terceros",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "Cualquier actividad comercial que alguien realice con el Software, incluida la distribución de pago, la venta en paquete o su uso como parte de un servicio comercial, no tiene relación con los desarrolladores del Software, que no la respaldan, apoyan ni garantizan.\n\nEres responsable de cumplir las leyes del país o región donde te encuentres y asumes las consecuencias de cualquier uso ilegal del Software.",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage(
      "Sobre el uso",
    ),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "El Software se proporciona “tal cual” y “según disponibilidad”, sin garantía de ningún tipo, expresa o implícita, incluidas, entre otras, las garantías de comerciabilidad, idoneidad para un fin concreto, no infracción, disponibilidad ininterrumpida, ausencia de errores o ausencia de vulnerabilidades de seguridad.\n\nLos desarrolladores no garantizan que el Software satisfaga tus necesidades ni que funcione sin interrupciones ni errores.",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage(
      "Sin garantía",
    ),
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "disconnected": MessageLookupByLibrary.simpleMessage("Desconectado"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Nueva versión disponible",
    ),
    "dnsBlockedByRule": MessageLookupByLibrary.simpleMessage(
      "Bloqueada por una regla",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage(
      "Caché DNS borrada",
    ),
    "dnsConditionShows": m36,
    "dnsConditionTip": MessageLookupByLibrary.simpleMessage(
      "Las condiciones de un mismo campo se cumplen con una de ellas; las de campos distintos, todas.",
    ),
    "dnsConditionValuesIn": m37,
    "dnsFromHosts": MessageLookupByLibrary.simpleMessage("Desde hosts"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Sin esta entrada, TUN secuestra todas las consultas DNS al puerto 53 (any:53).",
    ),
    "dnsHijackList": MessageLookupByLibrary.simpleMessage("DNS hijack list"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("Secuestro de DNS"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Modo DNS"),
    "dnsNoSuchDomain": MessageLookupByLibrary.simpleMessage(
      "El dominio no existe",
    ),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Las entradas añadidas sustituyen el DNS de los perfiles de URL y de archivo.",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("Consultas DNS"),
    "dnsQueryAskedBy": m38,
    "dnsQueryFields": MessageLookupByLibrary.simpleMessage("Consulta"),
    "dnsRefused": MessageLookupByLibrary.simpleMessage(
      "Rechazada por el servidor ascendente",
    ),
    "dnsServerFailure": MessageLookupByLibrary.simpleMessage(
      "Fallo del servidor ascendente",
    ),
    "dnsTimedOut": MessageLookupByLibrary.simpleMessage(
      "La consulta agotó el tiempo",
    ),
    "docked": MessageLookupByLibrary.simpleMessage("Fija"),
    "domain": MessageLookupByLibrary.simpleMessage("Dominio"),
    "done": MessageLookupByLibrary.simpleMessage("Hecho"),
    "download": MessageLookupByLibrary.simpleMessage("Descarga"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Ancho de banda de descarga",
    ),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage(
      "Descargando actualización",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Duración"),
    "edit": MessageLookupByLibrary.simpleMessage("Editar"),
    "editCondition": MessageLookupByLibrary.simpleMessage("Editar condición"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("Editar panel"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Editar reglas globales",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Editar proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Editar grupo de proxies",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Editar regla"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Editar SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Editor no disponible",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Tardó"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage(
      "Respaldo si está vacío",
    ),
    "emptyTip": m39,
    "en": MessageLookupByLibrary.simpleMessage("Inglés"),
    "enabled": MessageLookupByLibrary.simpleMessage("Activado"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent NAT",
    ),
    "enforceRoutes": MessageLookupByLibrary.simpleMessage("Enforce Routes"),
    "entries": MessageLookupByLibrary.simpleMessage(" entradas"),
    "error": MessageLookupByLibrary.simpleMessage("Error"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Detalles del error"),
    "es": MessageLookupByLibrary.simpleMessage("Español"),
    "exclude": MessageLookupByLibrary.simpleMessage(
      "Ocultar de aplicaciones recientes",
    ),
    "excludeAPNs": MessageLookupByLibrary.simpleMessage("Exclude APNs"),
    "excludeCellularServices": MessageLookupByLibrary.simpleMessage(
      "Exclude Cellular Services",
    ),
    "excludeDeviceCommunication": MessageLookupByLibrary.simpleMessage(
      "Exclude Device Communication",
    ),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Puertos de destino excluidos",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage(
      "Filtro de exclusión",
    ),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces excluidas",
    ),
    "excludeLocalNetworks": MessageLookupByLibrary.simpleMessage(
      "Exclude Local Networks",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Puertos de origen excluidos",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("Excluir SSID"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "Al conectarte a una red Wi-Fi con un SSID excluido, el estado de ejecución de la app cambia automáticamente.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage(
      "ID de usuario excluidos",
    ),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("Salir"),
    "exitDefault": MessageLookupByLibrary.simpleMessage("Predeterminado"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage(
      "Salir de pantalla completa",
    ),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Nodos de salida"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Estado esperado"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Fecha de vencimiento"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage(
      "Exportar certificado",
    ),
    "exportFile": MessageLookupByLibrary.simpleMessage("Exportar archivo"),
    "exportHar": MessageLookupByLibrary.simpleMessage("Exportar HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Exportar registros"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "Exportación completada",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Extensión"),
    "extendScript": MessageLookupByLibrary.simpleMessage("Script de extensión"),
    "extensionConfigFailed": m41,
    "extensionConfigNotReceived": MessageLookupByLibrary.simpleMessage(
      "The extension core did not receive the config",
    ),
    "extensionCore": MessageLookupByLibrary.simpleMessage("Extension core"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Controlador externo",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "El controlador externo escucha en el puerto 9090.",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "Clave del controlador externo",
    ),
    "externalControllerSecretMismatch": MessageLookupByLibrary.simpleMessage(
      "The controller secret is out of sync. Restart the tunnel to sync it again.",
    ),
    "externalControllerSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t sync this change to the tunnel; it may not have applied",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Enlace externo"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Muy grande"),
    "fade": MessageLookupByLibrary.simpleMessage("Fundido"),
    "failedCount": m42,
    "failedItem": m43,
    "failureDns": MessageLookupByLibrary.simpleMessage("Error de DNS"),
    "failureHandshake": MessageLookupByLibrary.simpleMessage(
      "Error de negociación",
    ),
    "failureOther": MessageLookupByLibrary.simpleMessage("Otro error"),
    "failureRefused": MessageLookupByLibrary.simpleMessage("Rechazada"),
    "failureUnreachable": MessageLookupByLibrary.simpleMessage("Inalcanzable"),
    "fakeIpMapping": MessageLookupByLibrary.simpleMessage("Asignación fake-ip"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Filtro Fake-IP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Estos dominios reciben su IP real en lugar de una Fake-IP. En modo whitelist, solo ellos reciben Fake-IP.",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Modo de filtro Fake-IP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Rango Fake-IP"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Rango Fake-IP (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("TTL de Fake-IP"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Se usan en lugar de Nameserver cuando el filtro de respaldo considera contaminada su respuesta.",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage(
      "Filtro de respaldo",
    ),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Estos dominios se resuelven directamente con Fallback.",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Los dominios de estas categorías GeoSite se resuelven directamente con Fallback.",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Si Nameserver devuelve una IP de estos rangos, se usa la respuesta de Fallback.",
    ),
    "file": MessageLookupByLibrary.simpleMessage("Archivo"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "El archivo se ha modificado. ¿Guardar los cambios?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filtro"),
    "filters": MessageLookupByLibrary.simpleMessage("Filtros"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "floating": MessageLookupByLibrary.simpleMessage("Flotante"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Seguir el sistema"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Familia de fuente"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Tamaño"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("Forzar mapeo DNS"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping also sniffs connections whose domain came from a DNS mapping.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Forzar dominios"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Los dominios forzados también se analizan; las demás conexiones que ya tienen dominio se dejan como están.",
    ),
    "forceRestartCore": MessageLookupByLibrary.simpleMessage("Forzar reinicio"),
    "forceRestartCoreAsk": MessageLookupByLibrary.simpleMessage(
      "¿Forzar el reinicio del núcleo?",
    ),
    "forceRestartCoreAskDesc": MessageLookupByLibrary.simpleMessage(
      "Las conexiones en curso se cortarán",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres forzar el reinicio del núcleo?",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("Francés"),
    "general": MessageLookupByLibrary.simpleMessage("General"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Las entradas añadidas sustituyen el ajuste de cada perfil.",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage(
      "Generar certificado",
    ),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m44,
    "geoUpdateFailed": m45,
    "geoUpdated": m46,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Modo geo de poca memoria",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Ir"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Descargar"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Ir a la configuración de las reglas añadidas",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Ir a la configuración del script",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Cuadrícula"),
    "groupBy": MessageLookupByLibrary.simpleMessage("Group by"),
    "groupCount": m47,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("grupos"),
    "groupTimeoutCount": m48,
    "handshake": MessageLookupByLibrary.simpleMessage("Negociación"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "¿Guardar los cambios en la caché?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hash por usuario de entrada",
    ),
    "headerRewrite": MessageLookupByLibrary.simpleMessage(
      "Reescritura de cabeceras",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage(
      "Comprobación de estado",
    ),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "El servicio auxiliar (Helper) no está disponible; no se puede activar el modo TUN. Reinstala FlClash para restaurarlo.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Ocultar de la lista"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Ocultar IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Ocultar contraseña"),
    "hideThisHost": MessageLookupByLibrary.simpleMessage("Ocultar este host"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Ocultar proxies sin respuesta",
    ),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Intervalo de salto"),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostname": MessageLookupByLibrary.simpleMessage("Nombre de host"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hotkeyConflictWith": m49,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Los atajos globales funcionan incluso con la ventana oculta. Toca una acción para grabar su combinación de teclas.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Gestión de atajos",
    ),
    "hotkeyNeedsModifier": m50,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Sin asignar"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "No registrado; puede que otra app lo esté usando",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("horas"),
    "hoursAgo": m51,
    "hoursAgoShort": m52,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpAnswerRedirect": MessageLookupByLibrary.simpleMessage("Redirigida"),
    "httpAnswerReject": MessageLookupByLibrary.simpleMessage("Rechazada"),
    "httpAnswerScript": MessageLookupByLibrary.simpleMessage(
      "Respuesta de script",
    ),
    "httpBodyImage": MessageLookupByLibrary.simpleMessage("Imagen"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "No se registró por falta de memoria.",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "Leído como Protobuf sin esquema: solo números de campo, y los tipos son supuestos.",
    ),
    "httpBodyText": MessageLookupByLibrary.simpleMessage("Texto"),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "Solo se registró el comienzo de este cuerpo.",
    ),
    "httpBodyUndecoded": m53,
    "httpCapture": MessageLookupByLibrary.simpleMessage("Captura HTTP"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "Records requests to the hosts listed under Hostname, to view in connection details. Records stay in memory only.",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage(
      "Máximo de registros",
    ),
    "httpCaptureLimitDesc": MessageLookupByLibrary.simpleMessage(
      "The oldest records go first once this many are kept.",
    ),
    "httpCaptureMemoryOnly": MessageLookupByLibrary.simpleMessage(
      "Solo se guarda en memoria",
    ),
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "No se registra nada hasta que añadas hosts en Nombre de host.",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage(
      "La captura está desactivada",
    ),
    "httpConditionShows": m54,
    "httpConditionTip": MessageLookupByLibrary.simpleMessage(
      "Las condiciones de un mismo campo se cumplen con una de ellas; las de campos distintos, todas.",
    ),
    "httpConditionValuesIn": m55,
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "Una solicitud puede llevar cookies, tokens, contraseñas y contenido de formularios. Revisa qué compartes y con quién.",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Contiene datos privados",
    ),
    "httpReceiving": MessageLookupByLibrary.simpleMessage("Recepción"),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "El registro de esta solicitud se ha borrado",
    ),
    "httpRequestCount": m56,
    "httpRequests": MessageLookupByLibrary.simpleMessage("Solicitudes HTTP"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "Las solicitudes enviadas antes de activar la captura, o ya borradas, no aparecen.",
    ),
    "httpRequestsReadFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudieron leer las solicitudes",
    ),
    "httpRewritten": MessageLookupByLibrary.simpleMessage("Reescritas"),
    "httpTiming": MessageLookupByLibrary.simpleMessage("Tiempos"),
    "httpWaiting": MessageLookupByLibrary.simpleMessage("Esperando respuesta"),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage("Descifrado HTTPS"),
    "hue": MessageLookupByLibrary.simpleMessage("Tono"),
    "icon": MessageLookupByLibrary.simpleMessage("Icono"),
    "iconRecords": MessageLookupByLibrary.simpleMessage("Registros de iconos"),
    "iconSets": MessageLookupByLibrary.simpleMessage("Conjuntos de iconos"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Aún no hay conjuntos de iconos. Añádelos en Recursos de perfil personalizado → Conjuntos de iconos",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Estilo de icono"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Relleno"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Oculto"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Simple"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL del icono"),
    "icons": MessageLookupByLibrary.simpleMessage("Cards"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignorar optimización de batería",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Importar"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "Este archivo no es una configuración importable",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "Al importar se reemplazan los grupos de proxies, las reglas y los ajustes que tiene ahora este perfil",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage(
      "Importar desde archivo",
    ),
    "importFromLink": MessageLookupByLibrary.simpleMessage(
      "Importar desde enlace",
    ),
    "importUrl": MessageLookupByLibrary.simpleMessage("Importar desde URL"),
    "inProgress": MessageLookupByLibrary.simpleMessage("En curso"),
    "inbound": MessageLookupByLibrary.simpleMessage("Entrada"),
    "includeAllNetworks": MessageLookupByLibrary.simpleMessage(
      "Include All Networks",
    ),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces incluidas",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Una vez definido, las interfaces excluidas dejan de aplicarse.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage(
      "ID de usuario incluidos",
    ),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("No caduca"),
    "init": MessageLookupByLibrary.simpleMessage("Inicio"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Error al iniciar"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClash encontró un error al iniciarse y no puede continuar. Copia los detalles para informar del problema. Si sigue ocurriendo, borrar los datos suele permitir que la app vuelva a iniciarse.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Origen de la solicitud"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("De"),
    "inputExitName": MessageLookupByLibrary.simpleMessage(
      "Introduce el nombre de la salida",
    ),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Introduce el nombre del grupo de proxies",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Introduce el contenido de la regla",
    ),
    "installCertificate": MessageLookupByLibrary.simpleMessage(
      "Instalar en el sistema",
    ),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificado instalado",
    ),
    "installUpdate": MessageLookupByLibrary.simpleMessage(
      "Instalar actualización",
    ),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "Se denegó el permiso de lista de apps, por lo que no se pueden mostrar las apps instaladas. Concédelo manualmente en los ajustes del sistema.",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Este sistema oculta la lista de apps instaladas hasta que se concede el permiso. Autorízalo para configurar el proxy por app.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Se requiere permiso de lista de apps",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage(
      "Fuentes instaladas",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Selección inteligente",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Nombre de interfaz"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Interfaz de salida",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Ninguna"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage(
      "Personalizada",
    ),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Seguir configuración",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Intervalo"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP de intranet"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Archivo de copia de seguridad no válido",
    ),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Introduce un rango de IP en formato CIDR, como 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "Una marca DSCP no puede superar 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Introduce un dominio o una dirección IP",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "No es un conjunto de iconos válido",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "No es un enlace de suscripción ni un enlace para compartir proxies",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Introduce una dirección y un puerto, como 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Solo se admite tcp o udp",
    ),
    "invalidOfCount": m57,
    "invalidPolicy": m58,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Introduce un puerto o un rango como 443 u 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "Este código QR no contiene un enlace de perfil",
    ),
    "invalidProxy": m59,
    "invalidProxyProvider": m60,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Introduce números o rangos como 80 u 8000-9000, separados por /",
    ),
    "invalidRuleSet": m61,
    "invalidSubRule": m62,
    "ipAddress": MessageLookupByLibrary.simpleMessage("Dirección IP"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Historial de abusos"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Indicadores"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organización"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo determinar el tipo de IP",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Buena"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Nivel"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normal"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage(
      "Comprobar de nuevo",
    ),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("Arriesgada"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("Calidad"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("Respondido por"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Fuentes"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "IP de salida distinta",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Sin tipo"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Límite de solicitudes",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Tipo"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Empresarial"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Centro de datos"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Red móvil"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Residencial"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("Tipo desconocido"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("Versión de IP"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "El tráfico IPv6 solo se recibe mientras IPv6 esté activado.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage(
      "Tiempo de espera IPv6 (ms)",
    ),
    "itemsCount": m63,
    "ja": MessageLookupByLibrary.simpleMessage("Japonés"),
    "justNow": MessageLookupByLibrary.simpleMessage("Ahora mismo"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "Inactividad de keep-alive TCP",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Intervalo de keep-alive TCP",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Clave"),
    "ko": MessageLookupByLibrary.simpleMessage("Coreano"),
    "label": MessageLookupByLibrary.simpleMessage("Etiqueta"),
    "language": MessageLookupByLibrary.simpleMessage("Idioma"),
    "large": MessageLookupByLibrary.simpleMessage("Grande"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Última actualización"),
    "latestHttpRequest": m64,
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "El inicio no se completó",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "La última vez, la app se cerró inesperadamente mientras se iniciaba. En este inicio se ha omitido la configuración automática; puedes iniciarla manualmente para reintentarlo.",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Diseño"),
    "light": MessageLookupByLibrary.simpleMessage("Claro"),
    "lineIssueTip": m65,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Ajuste de línea"),
    "link": MessageLookupByLibrary.simpleMessage("Enlace"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("Liquid Glass"),
    "list": MessageLookupByLibrary.simpleMessage("Lista"),
    "listen": MessageLookupByLibrary.simpleMessage("Escucha"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Marca de enrutamiento de escucha",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "La marca de enrutamiento de escucha solo funciona en Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Conexiones activas",
    ),
    "liveStatus": MessageLookupByLibrary.simpleMessage("Estado en vivo"),
    "liveStatusPosition": m66,
    "liveStatusTest": MessageLookupByLibrary.simpleMessage(
      "Prueba de tarjetas de estado en vivo",
    ),
    "loadBalance": MessageLookupByLibrary.simpleMessage("Load Balance"),
    "loading": MessageLookupByLibrary.simpleMessage("Cargando…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localImage": MessageLookupByLibrary.simpleMessage("Imagen local"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Permiso de red local denegado: con la pila gvisor, la LAN no es accesible.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Proxies locales"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Permiso de ubicación",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "Se denegó el permiso de ubicación, por lo que no se puede leer el nombre de la red Wi-Fi actual. Activa el permiso de ubicación manualmente en los ajustes del sistema.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "El sistema requiere el permiso de ubicación para leer el nombre de la red Wi-Fi. En Android elige “Permitir todo el tiempo”; de lo contrario, no se podrá leer el nombre de la red Wi-Fi mientras la app esté en segundo plano.",
    ),
    "locationPermissionGuide": m67,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Se requiere permiso de ubicación",
    ),
    "log": MessageLookupByLibrary.simpleMessage("Registro"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Nivel de registro"),
    "logcat": MessageLookupByLibrary.simpleMessage("Logcat"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Si desactivas Logcat, se oculta la entrada de registros.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Registros"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Registros y diagnóstico",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("Prueba de registros"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "Exención de loopback de UWP",
    ),
    "loopbackDevice": MessageLookupByLibrary.simpleMessage("Loopback 10.7.0.1"),
    "loose": MessageLookupByLibrary.simpleMessage("Amplio"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("Mapeo local"),
    "matchCase": MessageLookupByLibrary.simpleMessage(
      "Coincidir mayúsculas y minúsculas",
    ),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage(
      "Coincidir con IP de origen",
    ),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("Reglas aplicadas"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Máximo de fallos"),
    "maxLengthTip": m68,
    "maximize": MessageLookupByLibrary.simpleMessage("Maximizar"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Memoria residente",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App y compartida"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Heap inactivo"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Heap en uso"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "El núcleo no se está ejecutando",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Sobrecarga del runtime",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage(
      "Pilas de goroutines",
    ),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimado a partir de la memoria residente del proceso; puede diferir de lo que indica el sistema.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "El núcleo se ejecuta dentro del proceso de la app. Su parte se estima a partir de las estadísticas del runtime, y el resto cuenta como memoria de la app y compartida.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage(
      "Información de memoria",
    ),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Memoria que usan la app y el núcleo",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Memoria liberada"),
    "memoryReleasedSize": m69,
    "messageTest": MessageLookupByLibrary.simpleMessage("Prueba de mensaje"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Esto es un mensaje.",
    ),
    "method": MessageLookupByLibrary.simpleMessage("Método"),
    "minimize": MessageLookupByLibrary.simpleMessage("Minimizar"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Minimizar al salir",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("minutos"),
    "minutesAgo": m70,
    "minutesAgoShort": m71,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage(
      "Añadir un archivo local",
    ),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "Añadir una regla de mapeo local",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage(
      "Añadir una regla de rechazo",
    ),
    "mitmAndroidRootDesc": MessageLookupByLibrary.simpleMessage(
      "Sin root, solo se descifran las apps que confían en certificados de usuario.",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("Adjuntos"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "Las líneas hacen referencia a los adjuntos por nombre de archivo, como script-path=a.js.",
    ),
    "mitmCannotRemove": MessageLookupByLibrary.simpleMessage(
      "No se puede quitar",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "Solo se descifran las apps que confían en certificados de usuario, sobre todo los navegadores.",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "Expórtalo y confía en él en los dispositivos que quieras descifrar.",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Los navegadores Flatpak necesitan que importes el certificado exportado a mano.",
    ),
    "mitmCertificateRefused": MessageLookupByLibrary.simpleMessage(
      "El cliente rechazó el certificado",
    ),
    "mitmCertificateSavedTip": m72,
    "mitmCertutilMissing": m73,
    "mitmChangeAppend": m74,
    "mitmChangeInsert": m75,
    "mitmChangeOverridesYours": MessageLookupByLibrary.simpleMessage(
      "Se impone a tu ajuste",
    ),
    "mitmChangeReplace": m76,
    "mitmChangeReplacedBy": m77,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "El cliente rechazó el certificado. Instala la CA o excluye este host si la app fija su certificado.",
    ),
    "mitmClientSourceRisk": m78,
    "mitmClientSourceTunTip": MessageLookupByLibrary.simpleMessage(
      "Con TUN activado, incluye su dirección para descifrar las apps de este dispositivo.",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage(
      "Descifrar este host",
    ),
    "mitmDecryptHostTip": m79,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "FlClash podrá leer todo lo que se envíe a los hosts descifrados, incluidas cookies y contraseñas. Actívalo solo para los hosts que quieras reescribir.",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage(
      "Excluir del descifrado",
    ),
    "mitmExcludeHostTip": m80,
    "mitmExcluded": MessageLookupByLibrary.simpleMessage("Excluido"),
    "mitmExitModules": m81,
    "mitmFileTooLarge": m82,
    "mitmGrpcOverLimit": m83,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "A leading - excludes a host, and the first match decides.",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage(
      "Líneas ignoradas",
    ),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "Se detectó root: el certificado se añadirá a los certificados de confianza del sistema como el módulo de Magisk, KernelSU o APatch «FlClash MITM CA». Todas las apps del dispositivo confiarán en él, y quien tenga su clave privada podrá descifrar el tráfico HTTPS del dispositivo. Para deshacerlo, regenera el certificado o quita el módulo en el gestor de root y reinicia. Si se deniega root, se instalará como certificado de usuario.",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "No se detectó root: el certificado solo puede instalarse como certificado de usuario. Solo se descifran las apps que confían en certificados de usuario, sobre todo los navegadores; las demás fallan en los hosts que indiques, así que no indiques sus hosts. Desde Android 11 terminas la instalación tú mismo en los ajustes del sistema.",
    ),
    "mitmIosSafariTrustSteps": MessageLookupByLibrary.simpleMessage(
      "Safari opened the certificate download. Tap \'Allow\', then install it from \'Downloaded Profile\' at the top of Settings, and turn on full trust in \'Settings → General → About → Certificate Trust Settings\'. A downloaded profile is deleted if it is not installed within 8 minutes.",
    ),
    "mitmIosTrustSteps": MessageLookupByLibrary.simpleMessage(
      "Install the certificate from Files, then enable full trust for it in Settings → General → About → Certificate Trust Settings.",
    ),
    "mitmMissingStores": m84,
    "mitmModule": MessageLookupByLibrary.simpleMessage("Módulo"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "No es un módulo de Surge, un plugin de Loon, un fragmento de Quantumult X ni una sobrescritura de Stash",
    ),
    "mitmModuleRequirementTip": m85,
    "mitmModuleRiskTitle": MessageLookupByLibrary.simpleMessage(
      "¿Activar este módulo?",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Se evalúan antes que las reglas del perfil.",
    ),
    "mitmModuleScriptsChanged": m86,
    "mitmModuleSystemTip": m87,
    "mitmModuleTurnedOffDesc": m88,
    "mitmModuleUnreadableRisk": MessageLookupByLibrary.simpleMessage(
      "No se pudo leer el archivo del módulo, así que no se sabe qué cambia. Actívalo solo si confías en su origen.",
    ),
    "mitmModules": MessageLookupByLibrary.simpleMessage("Módulos"),
    "mitmModulesTurnedOff": MessageLookupByLibrary.simpleMessage(
      "Módulos desactivados",
    ),
    "mitmModulesTurnedOffDesc": m89,
    "mitmNetworkChanges": MessageLookupByLibrary.simpleMessage(
      "Ajustes de red",
    ),
    "mitmNetworkRisk": MessageLookupByLibrary.simpleMessage(
      "Mientras está activado, sustituye estos ajustes de red.",
    ),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("Nuevo módulo"),
    "mitmOldCertificateLeftTip": m90,
    "mitmOldSystemCertificateLeftTip": m91,
    "mitmRemoveInSettings": MessageLookupByLibrary.simpleMessage(
      "Quitar en Ajustes",
    ),
    "mitmRemoveIosProfileTip": MessageLookupByLibrary.simpleMessage(
      "The old profile stays in Settings → VPN & Device Management. Remove it there, restart the tunnel, then install and trust the new certificate.",
    ),
    "mitmRemoveOldCertificateTip": m92,
    "mitmRemoveSystemCertificateTip": MessageLookupByLibrary.simpleMessage(
      "El módulo root «FlClash MITM CA» añadió el certificado al sistema. Permite el acceso root a FlClash en tu gestor de root y vuelve a intentarlo, o elimina allí el módulo y reinicia.",
    ),
    "mitmRemoveUserCertificateTip": m93,
    "mitmRequestRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Las reglas URL-REGEX y USER-AGENT funcionan como reescrituras de URL; en HTTPS, solo para los hosts de la lista.",
    ),
    "mitmRestartTunnel": MessageLookupByLibrary.simpleMessage("Restart tunnel"),
    "mitmRestartTunnelTip": MessageLookupByLibrary.simpleMessage(
      "MITM changes take effect after the tunnel restarts.",
    ),
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "El certificado se aplicará después de reiniciar el dispositivo.",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "No se encontró Magisk, KernelSU ni APatch para conservar el certificado. Vuelve a instalarlo después de reiniciar el dispositivo.",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Reglas de enrutamiento",
    ),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "Este módulo es una sobrescritura de Stash, así que la regla se copió para que la añadas a mano.",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage("Ejecutar ahora"),
    "mitmScriptCron": MessageLookupByLibrary.simpleMessage("Programado"),
    "mitmScriptEvent": MessageLookupByLibrary.simpleMessage("Evento"),
    "mitmScriptGeneric": MessageLookupByLibrary.simpleMessage("Genérico"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "El script terminó sin salida",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "Sus scripts leen y modifican el tráfico de los hosts que coinciden, incluidas las cookies y los tokens, y pueden enviar sus propias solicitudes. Actívalo solo si confías en su origen. Una vez activado, sus actualizaciones se aplican sin volver a preguntar.",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "¿Ejecutar los scripts de este módulo?",
    ),
    "mitmSkipAppOnly": MessageLookupByLibrary.simpleMessage(
      "Es una función propia de la app original que FlClash no tiene",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "Las reescrituras condicionales no son compatibles",
    ),
    "mitmSkipDeviceRule": MessageLookupByLibrary.simpleMessage(
      "Esta regla necesita datos del dispositivo o de la red que FlClash no puede leer",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage(
      "Desactivado por un argumento",
    ),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage(
      "Este evento no es compatible",
    ),
    "mitmSkipFinalRule": MessageLookupByLibrary.simpleMessage(
      "Las reglas del módulo van primero, así que una regla final ocultaría todas las siguientes",
    ),
    "mitmSkipHttpRulePolicy": MessageLookupByLibrary.simpleMessage(
      "Las reglas URL-REGEX y USER-AGENT solo admiten una política REJECT",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage(
      "jq rewrites are not supported",
    ),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "JSON body rewrites are not supported",
    ),
    "mitmSkipManagedCa": MessageLookupByLibrary.simpleMessage(
      "FlClash gestiona el certificado de la CA; un módulo no puede cambiarlo",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Su archivo aún no se ha descargado",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "Only the DIRECT and REJECT policies are supported",
    ),
    "mitmSkipProxies": MessageLookupByLibrary.simpleMessage(
      "Un módulo no puede cambiar proxies ni grupos de proxies",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "Rewriting all headers as one text is not supported",
    ),
    "mitmSkipReflect": MessageLookupByLibrary.simpleMessage(
      "FlClash no puede devolver los paquetes a su remitente",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "El archivo que nombra esta línea no está adjunto; usa una URL o adjúntalo",
    ),
    "mitmSkipRequirement": MessageLookupByLibrary.simpleMessage(
      "Este dispositivo no cumple el requisito de esta línea",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage(
      "Este tipo de regla no es compatible",
    ),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "Este tipo de script no es compatible",
    ),
    "mitmSkipSection": m94,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage(
      "Este ajuste no es compatible",
    ),
    "mitmSkipSkipVerifyAll": MessageLookupByLibrary.simpleMessage(
      "No se desactiva la verificación de certificados para todos los hosts",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage(
      "No se puede leer esta línea",
    ),
    "mitmSkipVerifyRisk": m95,
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo añadir el certificado a las raíces de confianza del sistema",
    ),
    "mitmSystemStoreRemoveFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo quitar el certificado de las raíces de confianza del sistema",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("Comprobando…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage(
      "No instalado",
    ),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("De confianza"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage(
      "Sin confianza completa",
    ),
    "mitmUntrustedStores": m96,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Puerto mixto"),
    "mixedPortReset": m97,
    "mode": MessageLookupByLibrary.simpleMessage("Modo"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Icono monocromo"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monocromo"),
    "monthsAgo": m98,
    "monthsAgoShort": m99,
    "more": MessageLookupByLibrary.simpleMessage("Más"),
    "name": MessageLookupByLibrary.simpleMessage("Nombre"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Servidores DNS predeterminados, como 223.5.5.5, tls://1.1.1.1 o https://dns.google/dns-query.",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Los dominios coincidentes usan el servidor DNS indicado aquí en lugar de Nameserver y Fallback.",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage(
      "Barra inferior",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Red"),
    "networkAccessDeniedError": m100,
    "networkBadResponseError": m101,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "Se canceló la solicitud",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "No se pudo conectar con el servidor. Comprueba tu conexión de red o los ajustes del proxy",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "No se pudo resolver la dirección del servidor. Comprueba que la URL sea correcta y que el DNS funcione",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Nombre de la red"),
    "networkNotFoundError": m102,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Demasiadas solicitudes (HTTP 429). Espera un momento e inténtalo de nuevo",
    ),
    "networkRequestFailed": m103,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Clave de la red"),
    "networkServerError": m104,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Velocidad de red"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage(
      "Control del tráfico",
    ),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "Se agotó el tiempo de espera de la solicitud. Comprueba tu red o el proxy e inténtalo de nuevo",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Falló la conexión segura. Puede que el certificado del servidor no sea válido o que la conexión esté siendo interceptada",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Tipo de red"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Coincidencia siguiente"),
    "no": MessageLookupByLibrary.simpleMessage("No"),
    "noActiveConnections": MessageLookupByLibrary.simpleMessage(
      "No hay conexiones activas",
    ),
    "noCachedDnsQueries": MessageLookupByLibrary.simpleMessage(
      "No hay consultas DNS respondidas desde la caché",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("Sin datos"),
    "noFailedConnections": MessageLookupByLibrary.simpleMessage(
      "No hay conexiones fallidas",
    ),
    "noFailedDnsQueries": MessageLookupByLibrary.simpleMessage(
      "No hay consultas DNS fallidas",
    ),
    "noFailedHttpRequests": MessageLookupByLibrary.simpleMessage(
      "No hay solicitudes HTTP fallidas",
    ),
    "noHttpRequests": MessageLookupByLibrary.simpleMessage(
      "Aún no hay solicitudes",
    ),
    "noHttpRequestsHint": MessageLookupByLibrary.simpleMessage(
      "Esta conexión está descifrada y sus solicitudes HTTP aparecerán aquí",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("Sin información"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage(
      "No volver a recordármelo",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Sin red"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Apps sin red"),
    "noResolve": MessageLookupByLibrary.simpleMessage("No resolver IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "No resolver nombre de host",
    ),
    "noRewrittenHttpRequests": MessageLookupByLibrary.simpleMessage(
      "No hay solicitudes HTTP reescritas",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage(
      "No hay resultados",
    ),
    "nodes": MessageLookupByLibrary.simpleMessage("Nodos"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "Este recurso externo no es un archivo de texto",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Ninguno"),
    "notRunning": MessageLookupByLibrary.simpleMessage("Detenido"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "No se puede seleccionar el grupo de proxies actual",
    ),
    "now": MessageLookupByLibrary.simpleMessage("Ahora"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalo de sincronización (minutos)",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Añade un perfil para empezar",
    ),
    "nullTip": m105,
    "numberRangeTip": m106,
    "numberTip": m107,
    "obfs": MessageLookupByLibrary.simpleMessage("Ofuscación"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Host de ofuscación"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Modo de ofuscación"),
    "obfsParam": MessageLookupByLibrary.simpleMessage(
      "Parámetro de ofuscación",
    ),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Contraseña de ofuscación",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("Bajo demanda"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Contar solo el tráfico del proxy",
    ),
    "onlyThisApp": MessageLookupByLibrary.simpleMessage("Solo esta app"),
    "onlyThisDomain": MessageLookupByLibrary.simpleMessage("Solo este dominio"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Abrir ajustes"),
    "optional": MessageLookupByLibrary.simpleMessage("Opcional"),
    "options": MessageLookupByLibrary.simpleMessage("Opciones"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("URL original"),
    "other": MessageLookupByLibrary.simpleMessage("Otros"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Otros colaboradores",
    ),
    "outbound": MessageLookupByLibrary.simpleMessage("Salida"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Salida"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("IP de salida"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Modo de salida"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Sobrescribir destino",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage(
      "Entradas de sobrescritura",
    ),
    "overview": MessageLookupByLibrary.simpleMessage("Resumen"),
    "owningConnection": MessageLookupByLibrary.simpleMessage("Conexión"),
    "pacMode": MessageLookupByLibrary.simpleMessage("Modo PAC"),
    "pacScript": MessageLookupByLibrary.simpleMessage("Script PAC"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Analizar IP pura"),
    "password": MessageLookupByLibrary.simpleMessage("Contraseña"),
    "paste": MessageLookupByLibrary.simpleMessage("Pegar"),
    "peers": MessageLookupByLibrary.simpleMessage("Pares"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("Elegir del álbum"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Fijar ventana"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("Vincula WebDAV"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Introduce un nombre para el script",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Sube un código QR válido",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Complemento"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage(
      "Cifrado del complemento",
    ),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Host del complemento"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Modo del complemento"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage(
      "Contraseña del complemento",
    ),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Ruta del complemento"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage(
      "Usuario del complemento",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Puerto"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Introduce un puerto diferente",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Salto de puertos"),
    "portTip": m108,
    "portValue": m109,
    "ports": MessageLookupByLibrary.simpleMessage("Puertos"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Clave precompartida"),
    "preferred": MessageLookupByLibrary.simpleMessage("Preferido"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Requisitos previos"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Pulsa una combinación de teclas",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Vista previa"),
    "previousMatch": MessageLookupByLibrary.simpleMessage(
      "Coincidencia anterior",
    ),
    "privateKey": MessageLookupByLibrary.simpleMessage("Clave privada"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Frase de contraseña de la clave privada",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Proceso"),
    "processPath": MessageLookupByLibrary.simpleMessage("Ruta del proceso"),
    "processUid": m110,
    "profile": MessageLookupByLibrary.simpleMessage("Perfil"),
    "profileAppliedRestartTip": MessageLookupByLibrary.simpleMessage(
      "Profile applied. Tap to restart the tunnel.",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("Introduce un intervalo válido"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Introduce el intervalo de actualización automática",
        ),
    "profileDaysLeft": m111,
    "profileExpiresIn": m112,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "El perfil se ha modificado. ¿Desactivar la actualización automática?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Introduce el nombre del perfil",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Se aplica solo a este perfil; lo que no añadas usa su valor predeterminado.",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Solo para este perfil; tiene prioridad sobre las sobrescrituras de TUN de los ajustes de red.",
    ),
    "profileUpdatedAt": m113,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Introduce una URL de perfil válida",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Introduce la URL del perfil",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Perfiles"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Ordenar perfiles"),
    "project": MessageLookupByLibrary.simpleMessage("Proyecto"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocolo"),
    "protocolParam": MessageLookupByLibrary.simpleMessage(
      "Parámetro del protocolo",
    ),
    "protocolVersion": MessageLookupByLibrary.simpleMessage(
      "Versión del protocolo",
    ),
    "providerInUse": m114,
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Solo se admiten proveedores remotos",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Recursos externos"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxies"),
    "proxiesCount": m115,
    "proxiesProfileLabel": m116,
    "proxiesRemovedTip": m117,
    "proxiesReplacedTip": m118,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Cadena de proxies"),
    "proxyFolderAll": MessageLookupByLibrary.simpleMessage("All"),
    "proxyFolderLeafNodes": MessageLookupByLibrary.simpleMessage("Leaf Nodes"),
    "proxyFolderNodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "proxyFolderStrategy": MessageLookupByLibrary.simpleMessage("Strategy"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Grupo de proxies"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "El grupo de proxies está vacío",
    ),
    "proxyGroupInUse": m119,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Los grupos aparecen aquí cuando se inicia el núcleo",
    ),
    "proxyGroupsCount": m120,
    "proxyNode": MessageLookupByLibrary.simpleMessage("Nodo"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "Proveedores de proxies",
    ),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Solo resuelve los nombres de los servidores proxy.",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Los nombres de servidores proxy coincidentes usan el servidor DNS indicado aquí en lugar de Proxy Server Nameserver.",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Tipo de proxy"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Depurar caché"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Clave pública"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Negro puro"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Modo negro puro"),
    "qrcode": MessageLookupByLibrary.simpleMessage("Código QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Escanea un código QR para obtener un perfil",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "Este enlace es demasiado largo para un código QR. Usa Copiar enlace.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Acciones rápidas"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Edición rápida"),
    "recentRequests": MessageLookupByLibrary.simpleMessage(
      "Solicitudes recientes",
    ),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Sugeridos"),
    "recordType": MessageLookupByLibrary.simpleMessage("Tipo de registro"),
    "recvMsgX": MessageLookupByLibrary.simpleMessage("Batch receive"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Puerto Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("Rehacer"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage(
      "Regenerar certificado",
    ),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "El nuevo certificado sustituye al actual, que FlClash quita de las raíces de confianza de este dispositivo cuando puede. Cada otro dispositivo que confía en el actual tiene que instalar el nuevo.",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("Expresión regular"),
    "regexReplace": MessageLookupByLibrary.simpleMessage("Reemplazo por regex"),
    "relatedConnections": MessageLookupByLibrary.simpleMessage(
      "Conexiones relacionadas",
    ),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Liberar memoria"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo liberar la memoria",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Remoto"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("Destino remoto"),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Resolución DNS remota",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Quitar"),
    "removeCertificate": MessageLookupByLibrary.simpleMessage(
      "Quitar certificado",
    ),
    "removeCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificado quitado",
    ),
    "rename": MessageLookupByLibrary.simpleMessage("Renombrar"),
    "replace": MessageLookupByLibrary.simpleMessage("Reemplazar"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Reemplazar todo"),
    "request": MessageLookupByLibrary.simpleMessage("Solicitud"),
    "requestBody": MessageLookupByLibrary.simpleMessage(
      "Cuerpo de la solicitud",
    ),
    "requestBodyMock": MessageLookupByLibrary.simpleMessage(
      "Sustitución del cuerpo de la solicitud",
    ),
    "requestBodyReadFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo leer el cuerpo de la solicitud",
    ),
    "requestHeaders": MessageLookupByLibrary.simpleMessage(
      "Encabezados de solicitud",
    ),
    "requestPath": MessageLookupByLibrary.simpleMessage("Ruta"),
    "requests": MessageLookupByLibrary.simpleMessage("Solicitudes"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requests and updates",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Obligatorio"),
    "reset": MessageLookupByLibrary.simpleMessage("Restablecer"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "Esta página tiene cambios. ¿Seguro que quieres restablecer?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres restablecer?",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalo de actualización automática",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "El intervalo de actualización automática debe ser mayor que 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Recursos"),
    "respectRules": MessageLookupByLibrary.simpleMessage("Respetar reglas"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respetar reglas requiere un Proxy Server Nameserver.",
    ),
    "response": MessageLookupByLibrary.simpleMessage("Respuesta"),
    "responseBody": MessageLookupByLibrary.simpleMessage(
      "Cuerpo de la respuesta",
    ),
    "responseBodyReadFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo leer el cuerpo de la respuesta",
    ),
    "responseCode": MessageLookupByLibrary.simpleMessage("Código de respuesta"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage(
      "Encabezados de respuesta",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Reiniciar"),
    "restartCore": MessageLookupByLibrary.simpleMessage("Reiniciar núcleo"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "¿Seguro que quieres reiniciar el núcleo?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restaurar"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage(
      "Restaurar todos los datos",
    ),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage(
      "Restaurar solo los perfiles",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage(
      "Estrategia de restauración",
    ),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage(
      "Sobrescribir",
    ),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Restauración completada",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Resultado"),
    "retry": MessageLookupByLibrary.simpleMessage("Reintentar"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Direcciones de ruta"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Direcciones excluidas de la ruta",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage(
      "Marca de enrutamiento",
    ),
    "ru": MessageLookupByLibrary.simpleMessage("Ruso"),
    "rule": MessageLookupByLibrary.simpleMessage("Regla"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Regla lógica AND",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el dominio completo",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con una palabra clave del dominio",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con una expresión regular de dominio",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un sufijo de dominio",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Coincidencia con comodines; solo se admiten * y ?",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con la marca DSCP (solo entrada UDP de tproxy)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el rango de puertos de destino",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el código de país de la IP",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con los dominios de Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el nombre de la entrada",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el puerto de entrada",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el tipo de entrada",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el nombre de usuario de entrada; separa varios usuarios con /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el ASN de la IP",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un rango de direcciones IP; IP-CIDR6 es solo un alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un rango de direcciones IP",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un rango de sufijo de IP",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con todas las solicitudes, sin necesidad de condiciones",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con TCP o UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Regla lógica NOT",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("Regla lógica OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el nombre del proceso; en Android coincide con el nombre del paquete",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con una expresión regular del nombre del proceso; en Android coincide con el nombre del paquete",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con comodines en el nombre del proceso; solo se admiten * y ?",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con la ruta completa del proceso",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con una expresión regular de la ruta del proceso",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con comodines en la ruta del proceso; solo se admiten * y ?",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el nombre de rematch; separa varios nombres con /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Hace referencia a un conjunto de reglas; requiere rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el código de país de la IP de origen",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el ASN de la IP de origen",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un rango de direcciones IP de origen",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con un rango de sufijo de IP de origen",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el rango de puertos de origen",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con una subregla; cuidado con los paréntesis",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Coincide con el ID de usuario de Linux",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("La regla está vacía"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "Las reglas deben ser una lista YAML con una regla por elemento, por ejemplo - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent directo",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Bloquear DNS sobre TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Bloquear bucle del proxy",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage(
      "Bloquear QUIC",
    ),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage(
      "Bloquear STUN",
    ),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("LAN directa"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple y Microsoft directos",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "Proveedores de reglas",
    ),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Conjunto de reglas"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "El conjunto de reglas no tiene entradas utilizables",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "No se puede leer este archivo mrs",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "El conjunto de reglas mezcla dominios y rangos de IP, por lo que no se puede determinar su tipo",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Destino de la regla"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "La regla debe empezar con un tipo admitido, por ejemplo DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Reglas"),
    "rulesCount": m121,
    "runTime": MessageLookupByLibrary.simpleMessage("Tiempo de ejecución"),
    "running": MessageLookupByLibrary.simpleMessage("En ejecución"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Configuración de ejecución",
    ),
    "safeMode": MessageLookupByLibrary.simpleMessage("Modo seguro"),
    "safeModeAppTitle": m122,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturación"),
    "save": MessageLookupByLibrary.simpleMessage("Guardar"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "¿Guardar los cambios?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptDidNotReturnConfig": MessageLookupByLibrary.simpleMessage(
      "script did not return a configuration object",
    ),
    "scriptFailed": MessageLookupByLibrary.simpleMessage("El script falló"),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Ir a la selección",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Buscar"),
    "seconds": MessageLookupByLibrary.simpleMessage("segundos"),
    "secondsCount": m123,
    "secretKey": MessageLookupByLibrary.simpleMessage("Clave"),
    "sectionsInEffect": m124,
    "select": MessageLookupByLibrary.simpleMessage("Seleccionar"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Seleccionar todo"),
    "selectConnection": MessageLookupByLibrary.simpleMessage(
      "Selecciona una conexión",
    ),
    "selectConnectionHint": MessageLookupByLibrary.simpleMessage(
      "Aquí aparecerán su cronología, sus solicitudes HTTP y los datos de la conexión",
    ),
    "selectDnsQuery": MessageLookupByLibrary.simpleMessage(
      "Selecciona una consulta",
    ),
    "selectDnsQueryHint": MessageLookupByLibrary.simpleMessage(
      "Aquí aparecerán las respuestas, el servidor ascendente y las conexiones relacionadas",
    ),
    "selectHttpRequest": MessageLookupByLibrary.simpleMessage(
      "Selecciona una solicitud",
    ),
    "selectHttpRequestHint": MessageLookupByLibrary.simpleMessage(
      "Aquí aparecerán su solicitud, su respuesta y sus tiempos",
    ),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Selecciona un conjunto de reglas",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Selecciona una estrategia de división",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Enviar"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage(
      "Enviar desde el teléfono",
    ),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "¿Importar el enlace enviado desde el teléfono?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Este dispositivo no está conectado a una red local",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Enlace de suscripción o enlace para compartir un proxy",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Enviado. Confirma la importación en el otro dispositivo.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Enviar un enlace a FlClash",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Para recibir un enlace desde el teléfono, FlClash necesita el permiso Dispositivos cercanos, que le da acceso a la red local. Actívalo en los ajustes de la aplicación.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Escanea el código con la cámara del teléfono y pega el enlace en la página que se abre. Ambos dispositivos deben estar en la misma red.",
    ),
    "sendMsgX": MessageLookupByLibrary.simpleMessage("Batch send"),
    "server": MessageLookupByLibrary.simpleMessage("Servidor"),
    "serviceAbnormalCount": m125,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "Todo disponible",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Bloqueado"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Comprobar todo"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("Próximamente"),
    "serviceDidNotStart": MessageLookupByLibrary.simpleMessage(
      "The service did not start",
    ),
    "serviceDidNotStop": MessageLookupByLibrary.simpleMessage(
      "The service did not stop",
    ),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "ISP no permitido",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage(
      "Error en la comprobación",
    ),
    "serviceManage": MessageLookupByLibrary.simpleMessage(
      "Gestionar servicios",
    ),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Solo originales",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Sin comprobar"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Acceso restringido",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Se muestra en el panel",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage(
      "Estado del servicio",
    ),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("No disponible"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Región no compatible",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("ajustes"),
    "settings": MessageLookupByLibrary.simpleMessage("Ajustes"),
    "settingsCount": m126,
    "shareLinkUnreadable": m127,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "No se pudo leer ningún proxy de los enlaces",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Escanea con FlClash en otro dispositivo para importar este perfil.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Mostrar"),
    "showEnvBanner": MessageLookupByLibrary.simpleMessage(
      "Show environment watermark",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Contraer"),
    "showMore": MessageLookupByLibrary.simpleMessage("Expandir"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Botón de detener en la notificación",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Mostrar contraseña"),
    "sidebar": MessageLookupByLibrary.simpleMessage("Barra lateral"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Inicio silencioso"),
    "singleImport": MessageLookupByLibrary.simpleMessage("Importar uno"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Introduce aquí un solo enlace; para varios, usa la edición rápida de la lista",
    ),
    "singleValueTip": m128,
    "size": MessageLookupByLibrary.simpleMessage("Tamaño"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Omitir verificación de certificado",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Omitir dominios"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Omitir direcciones de destino",
    ),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "Omitir la verificación del certificado del servidor",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Omitir direcciones de origen",
    ),
    "skipVerifyHostname": MessageLookupByLibrary.simpleMessage(
      "Hosts sin verificación de certificado",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Deslizar"),
    "sliders": MessageLookupByLibrary.simpleMessage("Reguladores"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocolos"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Puerto SOCKS"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Suave"),
    "sort": MessageLookupByLibrary.simpleMessage("Ordenar"),
    "source": MessageLookupByLibrary.simpleMessage("Origen"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP de origen"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Proxy especial"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Reglas especiales"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Espectro"),
    "speed": MessageLookupByLibrary.simpleMessage("Velocidad"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage(
      "Estadísticas de velocidad",
    ),
    "spillOutsideDirectory": m129,
    "splitStrategy": MessageLookupByLibrary.simpleMessage(
      "Estrategia de división",
    ),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "La estrategia de división no puede estar vacía",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("No hay SSID"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Modo de pila"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Seguimiento de pila"),
    "standard": MessageLookupByLibrary.simpleMessage("Estándar"),
    "start": MessageLookupByLibrary.simpleMessage("Iniciar"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage(
      "Empezar desde cero",
    ),
    "startVpn": MessageLookupByLibrary.simpleMessage("Iniciando VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Inicio y segundo plano",
    ),
    "status": MessageLookupByLibrary.simpleMessage("Estado"),
    "statusCode": MessageLookupByLibrary.simpleMessage("Código de estado"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Con DNS desactivado, se usa el DNS del sistema.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Detener"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Detener"),
    "stopUpdateDownloadDesc": MessageLookupByLibrary.simpleMessage(
      "Se borra lo ya descargado",
    ),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "¿Detener la descarga de la actualización?",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Deteniendo VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Estrategia"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Ruta estricta"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Con IPv6 desactivado, la ruta estricta también bloquea las conexiones IPv6 de este dispositivo.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Estilo"),
    "submit": MessageLookupByLibrary.simpleMessage("Enviar"),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Información de la suscripción",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Introduce tu contraseña para sudo",
    ),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspendido…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Cambiar de perfil"),
    "sync": MessageLookupByLibrary.simpleMessage("Sincronizar"),
    "system": MessageLookupByLibrary.simpleMessage("Sistema"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Apps del sistema"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Proxy del sistema"),
    "tab": MessageLookupByLibrary.simpleMessage("Pestaña"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage(
      "Animación de pestañas",
    ),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Toca el icono para reintentar",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage(
      "Toca para autorizar",
    ),
    "target": MessageLookupByLibrary.simpleMessage("Destino"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP concurrente"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Intervalo de prueba"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL de prueba"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("Probar al usarse"),
    "textScale": MessageLookupByLibrary.simpleMessage("Escala del texto"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Así se verá el texto en la app",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Tema"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Color del tema"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Modo del tema"),
    "tight": MessageLookupByLibrary.simpleMessage("Ajustado"),
    "time": MessageLookupByLibrary.simpleMessage("Hora"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage(
      "Time to first byte",
    ),
    "timeline": MessageLookupByLibrary.simpleMessage("Cronología"),
    "timeout": MessageLookupByLibrary.simpleMessage("Tiempo agotado"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Tintado"),
    "tip": MessageLookupByLibrary.simpleMessage("Consejo"),
    "toggle": MessageLookupByLibrary.simpleMessage("Alternar"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolerancia"),
    "tools": MessageLookupByLibrary.simpleMessage("Herramientas"),
    "torch": MessageLookupByLibrary.simpleMessage("Linterna"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Descargado"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Tráfico total"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Subido"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Puerto TProxy"),
    "traffic": MessageLookupByLibrary.simpleMessage("Tráfico"),
    "trafficPeak": m130,
    "trafficStatistics": MessageLookupByLibrary.simpleMessage(
      "Traffic statistics",
    ),
    "trafficStatisticsClear": MessageLookupByLibrary.simpleMessage(
      "Clear statistics",
    ),
    "trafficStatisticsClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Clearing removes the last 90 days of traffic records and the total uptime. This can\'t be undone.",
    ),
    "trafficStatisticsDay": MessageLookupByLibrary.simpleMessage("Day"),
    "trafficStatisticsDesc": MessageLookupByLibrary.simpleMessage(
      "Daily, weekly and monthly traffic by rule, domain and proxy",
    ),
    "trafficStatisticsHits": m131,
    "trafficStatisticsMonth": MessageLookupByLibrary.simpleMessage("Month"),
    "trafficStatisticsNext": MessageLookupByLibrary.simpleMessage("Next"),
    "trafficStatisticsNoData": MessageLookupByLibrary.simpleMessage(
      "No traffic recorded yet. Keep the tunnel on and come back after some connections close.",
    ),
    "trafficStatisticsOverview": MessageLookupByLibrary.simpleMessage(
      "Traffic summary",
    ),
    "trafficStatisticsPrevious": MessageLookupByLibrary.simpleMessage(
      "Previous",
    ),
    "trafficStatisticsProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "trafficStatisticsRankings": MessageLookupByLibrary.simpleMessage(
      "Rankings",
    ),
    "trafficStatisticsRefresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "trafficStatisticsRuleHits": MessageLookupByLibrary.simpleMessage(
      "Rule hits",
    ),
    "trafficStatisticsToday": MessageLookupByLibrary.simpleMessage("Today"),
    "trafficStatisticsTrend": MessageLookupByLibrary.simpleMessage("Trend"),
    "trafficStatisticsUptime": MessageLookupByLibrary.simpleMessage("Uptime"),
    "trafficStatisticsWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "trafficTotal": m132,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Uso de tráfico"),
    "transport": MessageLookupByLibrary.simpleMessage("Transporte"),
    "transportHeaders": m133,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust certificate",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo autorizar TUN, por lo que se desactivó.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "TUN solo funciona en modo administrador.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Las entradas añadidas sustituyen las de todos los perfiles; las de un perfil personalizado tienen prioridad.",
    ),
    "tunnelStartConfigDisabled": MessageLookupByLibrary.simpleMessage(
      "The VPN configuration is disabled. Allow FlClash VPN in Settings.",
    ),
    "tunnelStartConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "The VPN configuration is invalid or stale. Try turning the VPN off and on again.",
    ),
    "tunnelStartExtensionFailed": m134,
    "tunnelStartFailed": MessageLookupByLibrary.simpleMessage(
      "The tunnel failed to start",
    ),
    "tunnelStartFailedDetail": m135,
    "tunnelStartNotStarted": MessageLookupByLibrary.simpleMessage(
      "The tunnel did not connect",
    ),
    "tunnelStartNotStartedDetail": m136,
    "turnOff": MessageLookupByLibrary.simpleMessage("Desactivar"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Activar"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage(
      "Modo de retransmisión UDP",
    ),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("Tiempo de espera UDP"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "El tiempo de espera UDP se indica en segundos y solo funciona con las pilas gvisor, system y mixed.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "undo": MessageLookupByLibrary.simpleMessage("Deshacer"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Latencia unificada"),
    "unknown": MessageLookupByLibrary.simpleMessage("Desconocido"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Error de red desconocido",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restaurar tamaño"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Sin nombre"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("Desfijar ventana"),
    "update": MessageLookupByLibrary.simpleMessage("Actualizar"),
    "updateChannel": MessageLookupByLibrary.simpleMessage(
      "Canal de actualización",
    ),
    "updateChannelPre": MessageLookupByLibrary.simpleMessage(
      "Versión preliminar",
    ),
    "updateChannelStable": MessageLookupByLibrary.simpleMessage("Estable"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo descargar la actualización.",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "Se inició la descarga de la actualización. Consulta el progreso en el panel.",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "Prueba de descarga de actualización",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage("Error al actualizar"),
    "updateFileMissing": MessageLookupByLibrary.simpleMessage(
      "La versión no incluye el archivo de actualización. Descárgalo desde la página de la versión.",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo instalar la actualización. Puedes descargarla desde la página de la versión.",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "No se pudo verificar la actualización descargada.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("Actualización lista"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "La actualización se descargó. Toca para instalarla.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "FlClash se cerrará para instalar la actualización y se volverá a abrir al terminar.",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Subida"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Ancho de banda de subida",
    ),
    "upstream": MessageLookupByLibrary.simpleMessage("Servidor ascendente"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("Reescritura de URL"),
    "urlTip": m137,
    "useHosts": MessageLookupByLibrary.simpleMessage("Usar hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Usar hosts del sistema",
    ),
    "usedShort": MessageLookupByLibrary.simpleMessage("usado"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Tráfico usado"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("Usuario"),
    "validUntil": m138,
    "value": MessageLookupByLibrary.simpleMessage("Valor"),
    "view": MessageLookupByLibrary.simpleMessage("Ver"),
    "viewAll": MessageLookupByLibrary.simpleMessage("Ver todo"),
    "viewHttp": MessageLookupByLibrary.simpleMessage("Ver HTTP"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("IPv4 virtual"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vivo"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "La configuración de la VPN cambió. Toca para reiniciar",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "No se concedió el permiso de VPN, así que la VPN no se inició. Una VPN siempre activa configurada en otra app también lo impide.",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "No se pudo iniciar el servicio VPN.",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Configuración de WebDAV",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Modo lista blanca"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage(
      "Escribir en el sistema",
    ),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Escribir en el sistema no tiene efecto en Android.",
    ),
    "yearsAgo": m139,
    "yearsAgoShort": m140,
    "yes": MessageLookupByLibrary.simpleMessage("Sí"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Chino simplificado"),
  };
}
