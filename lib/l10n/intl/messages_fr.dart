// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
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
  String get localeName => 'fr';

  static String m0(count) =>
      "${Intl.plural(count, one: '${count} sélectionnée', other: '${count} sélectionnées')}";

  static String m1(name) => "${name} ajouté aux proxys locaux";

  static String m2(name) => "${name} est déjà dans les proxys locaux";

  static String m3(count, skipped) =>
      "${count} à ajouter, ${skipped} ignorés car déjà présents";

  static String m4(detail) => "Impossible d’effacer les données : ${detail}";

  static String m5(count) =>
      "${Intl.plural(count, one: 'Fermer la connexion active ? L\'application qui l\'utilise se reconnecte d\'elle-même, mais un téléchargement ou un appel en cours peut être coupé.', other: 'Fermer les ${count} connexions actives ? Les applications qui les utilisent se reconnectent d\'elles-mêmes, mais les téléchargements et appels en cours peuvent être coupés.')}";

  static String m6(count) => "Connexions affichées : ${count}";

  static String m7(field) => "${field} dans la liste";

  static String m8(number) => "nº ${number}";

  static String m9(method) => "Core answered ${method} with nothing";

  static String m10(code) =>
      "Windows a refusé d’exécuter FlClashCore.exe (erreur ${code}). Une stratégie de contrôle des applications, telle que Smart App Control ou AppLocker, bloque les programmes non signés ; autorisez FlClash dans cette stratégie ou désactivez-la, puis réessayez.";

  static String m11(method) => "Core did not answer ${method}";

  static String m12(method) => "Core method ${method} timed out";

  static String m13(method) => "Core is not connected for ${method}";

  static String m14(method) => "Unable to send ${method} to Core";

  static String m15(reason) =>
      "L’application a perdu la connexion au cœur : ${reason}";

  static String m16(name) =>
      "L’app n’a pas réussi à finir de démarrer deux fois de suite. Pour sortir de cette boucle, le profil ${name} a été désélectionné et la configuration automatique a été ignorée. Vous pouvez le sélectionner de nouveau à tout moment.";

  static String m17(url) => "Créer un profil à partir de ${url} ?";

  static String m18(count, label) =>
      "${Intl.plural(count, one: '1 règle SUB-RULE a été abandonnée, car les profils personnalisés ne prennent pas en charge les sous-règles', other: '${label} règles SUB-RULE ont été abandonnées, car les profils personnalisés ne prennent pas en charge les sous-règles')}";

  static String m19(message) =>
      "Le cœur ne peut pas analyser ce proxy : ${message}";

  static String m20(proxy, target) =>
      "${proxy} se connecte via ${target}, qui renvoie à ${proxy} ; la connexion boucle";

  static String m21(name) =>
      "Le nom ${name} est déjà utilisé par un autre proxy ou groupe de proxys";

  static String m22(path) =>
      "Les groupes de proxys se référencent mutuellement en boucle : ${path}";

  static String m23(name) =>
      "Le repli si vide doit être un proxy, mais ${name} n’existe pas ou est un groupe de proxys";

  static String m24(name, message) =>
      "${name} n’est pas une regex valide : ${message}";

  static String m25(name) => "Le proxy de connexion ${name} n’existe pas";

  static String m26(names) =>
      "Ces fournisseurs de proxys n’existent pas : ${names}";

  static String m27(names) =>
      "Ces proxys ou stratégies n’existent pas : ${names}";

  static String m28(name) =>
      "${name} est un nom de stratégie intégré et ne peut pas être utilisé ici";

  static String m29(count) =>
      "${count} éléments posent problème, et l’application de ce profil peut échouer";

  static String m30(count) =>
      "${Intl.plural(count, one: 'il y a 1 jour', other: 'il y a ${count} jours')}";

  static String m31(count) =>
      "${Intl.plural(count, other: 'il y a ${count} j')}";

  static String m32(label) =>
      "Voulez-vous vraiment supprimer les éléments sélectionnés (${label}) ?";

  static String m33(label) =>
      "Voulez-vous vraiment supprimer cet élément (${label}) ?";

  static String m34(label) => "Détails de ${label}";

  static String m35(name) =>
      "La connexion via ${name} renvoie au proxy qui l’utilise ; la connexion a donc été arrêtée";

  static String m36(count) => "Requêtes affichées : ${count}";

  static String m37(field) => "${field} dans la liste";

  static String m38(initiator) => "Demandée par ${initiator}";

  static String m39(label) => "${label} ne peut pas être vide";

  static String m40(label) => "${label} existe déjà";

  static String m41(reason) =>
      "The extension core did not receive the config: ${reason}";

  static String m42(count) =>
      "${count} éléments en échec. Appuyez pour afficher";

  static String m43(label, message) => "${label} : ${message}";

  static String m44(name) => "${name} est déjà à jour";

  static String m45(detail) => "Geo database update failed: ${detail}";

  static String m46(name) => "${name} mis à jour";

  static String m47(count) =>
      "${Intl.plural(count, one: '1 groupe', other: '${count} groupes')}";

  static String m48(count) => "${count} expirés";

  static String m49(action) =>
      "Déjà utilisé par « ${action} ». L’enregistrer le déplace ici.";

  static String m50(modifiers) =>
      "Incluez au moins l’une de ces touches : ${modifiers}";

  static String m51(count) =>
      "${Intl.plural(count, one: 'il y a 1 heure', other: 'il y a ${count} heures')}";

  static String m52(count) =>
      "${Intl.plural(count, other: 'il y a ${count} h')}";

  static String m53(encoding) =>
      "Impossible de décoder ${encoding}, les données sont affichées telles qu’envoyées.";

  static String m54(count) => "Requêtes affichées : ${count}";

  static String m55(field) => "${field} dans la liste";

  static String m56(count) =>
      "${Intl.plural(count, one: '1 requête HTTP', other: '${count} requêtes HTTP')}";

  static String m57(invalid, total) => "${invalid} sur ${total} invalides";

  static String m58(target) => "${target} n’est pas une stratégie valide";

  static String m59(proxyName) => "${proxyName} n’est pas un proxy valide";

  static String m60(providerName) =>
      "${providerName} n’est pas un fournisseur de proxys valide";

  static String m61(ruleSet) => "${ruleSet} n’est pas un jeu de règles valide";

  static String m62(subRule) => "${subRule} n’est pas un SUB_RULE valide";

  static String m63(count) =>
      "${Intl.plural(count, one: '1 élément', other: '${count} éléments')}";

  static String m64(request) => "Dernière : ${request}";

  static String m65(line, message) => "Ligne ${line} : ${message}";

  static String m66(index, count) => "${index} sur ${count}";

  static String m67(appName) =>
      "1. Ouvrez Réglages système > Confidentialité et sécurité\n2. Choisissez Service de localisation\n3. Trouvez ${appName} dans la liste et cochez-le\n\nUne fois terminé, revenez dans l’app pour continuer. Merci de votre coopération.";

  static String m68(label, max) =>
      "${label} ne doit pas dépasser ${max} caractères";

  static String m69(size) => "${size} libérés";

  static String m70(count) =>
      "${Intl.plural(count, one: 'il y a 1 minute', other: 'il y a ${count} minutes')}";

  static String m71(count) =>
      "${Intl.plural(count, other: 'il y a ${count} min')}";

  static String m72(fileName) =>
      "${fileName} est enregistré dans Téléchargements. Installez-le dans Paramètres › Sécurité › Chiffrement et identifiants › Installer un certificat › Certificat CA.";

  static String m73(command) =>
      "Chrome et Firefox ont leurs propres magasins de certificats, qui nécessitent certutil : ${command}";

  static String m74(values) => "Ajoute ${values}";

  static String m75(values) => "Ajoute ${values} en tête";

  static String m76(values) => "Remplacé par ${values}";

  static String m77(module) => "Remplacé par le module ${module}";

  static String m78(addresses) =>
      "Il ne déchiffre que le trafic de ces clients : ${addresses}. Avec TUN activé, les apps de cet appareil arrivent depuis l’adresse de TUN et peuvent donc être exclues.";

  static String m79(host) =>
      "Ajouter ${host} à la liste des noms d’hôte ? FlClash pourra lire ce qui lui est envoyé, cookies et mots de passe compris.";

  static String m80(host) =>
      "Ajouter -${host} en tête de la liste des noms d’hôte ? L’hôte ne sera alors plus jamais déchiffré.";

  static String m81(modules) => "Des modules : ${modules}";

  static String m82(size) => "Le fichier dépasse ${size} Mo";

  static String m83(size) =>
      "Dépasse ${size} Mo une fois décompressé ; affiché compressé";

  static String m84(stores) => "Pas encore dans : ${stores}";

  static String m85(requirement) =>
      "Le module exige ${requirement}, que cet appareil ne remplit pas ; il risque de ne pas fonctionner comme prévu.";

  static String m86(name) => "${name} changed its scripts and was turned off";

  static String m87(system) =>
      "Écrit pour ${system} ; certaines lignes peuvent ne pas correspondre aux applications de cet appareil.";

  static String m88(name) =>
      "Une mise à jour de ${name} a apporté des scripts ou des changements réseau que vous n\'avez pas acceptés";

  static String m89(count) =>
      "${Intl.plural(count, other: 'Les mises à jour de ${count} modules ont apporté des scripts ou des changements réseau que vous n\'avez pas acceptés')}";

  static String m90(name) =>
      "Impossible de supprimer l’ancien certificat, ${name}. Retirez-le vous-même des racines de confiance.";

  static String m91(name) =>
      "L’ancien certificat, ${name}, figure toujours parmi les certificats de confiance du système. Autorisez l’accès root à FlClash dans votre gestionnaire root puis régénérez-le, ou supprimez-y le module « FlClash MITM CA » et redémarrez.";

  static String m92(name) =>
      "Supprimez l’ancien certificat, ${name}, dans Paramètres › Sécurité › Chiffrement et identifiants › Identifiants de confiance › Utilisateur, puis installez le nouveau.";

  static String m93(name) =>
      "Android ne permet pas aux applications de supprimer les certificats utilisateur. Supprimez ${name} dans Paramètres › Sécurité › Chiffrement et identifiants › Identifiants de confiance › Utilisateur.";

  static String m94(section) =>
      "La section [${section}] n’est pas prise en charge";

  static String m95(hosts) =>
      "Une fois activé, les certificats des serveurs de ces hôtes ne sont plus vérifiés : un serveur qui se fait passer pour eux passera inaperçu : ${hosts}";

  static String m96(stores) => "Installé mais non approuvé dans : ${stores}";

  static String m97(value, port) =>
      "Le port mixte ne peut pas être ${value}, il a été remis à ${port}";

  static String m98(count) =>
      "${Intl.plural(count, one: 'il y a 1 mois', other: 'il y a ${count} mois')}";

  static String m99(count) =>
      "${Intl.plural(count, other: 'il y a ${count} m')}";

  static String m100(code) =>
      "Le serveur a refusé l’accès (HTTP ${code}). Le lien a peut-être expiré, ou les identifiants sont incorrects";

  static String m101(code) => "Le serveur a rejeté la requête (HTTP ${code})";

  static String m102(code) =>
      "Rien n’a été trouvé à cette adresse (HTTP ${code}). Vérifiez que l’URL est correcte";

  static String m103(detail) => "Échec de la requête réseau : ${detail}";

  static String m104(code) =>
      "Le serveur a rencontré un problème (HTTP ${code}). Réessayez plus tard";

  static String m105(label) => "Aucun élément (${label}) pour le moment";

  static String m106(label, min, max) =>
      "${label} doit être compris entre ${min} et ${max}";

  static String m107(label) => "${label} doit être un nombre";

  static String m108(label) => "${label} doit être compris entre 1024 et 49151";

  static String m109(port) => "Port ${port}";

  static String m110(uid) => "UID ${uid}";

  static String m111(days) =>
      "${Intl.plural(days, one: '1 jour restant', other: '${days} jours restants')}";

  static String m112(date, days) =>
      "Expire le ${date}, ${Intl.plural(days, one: '1 jour restant', other: '${days} jours restants')}";

  static String m113(time) => "Mis à jour ${time}";

  static String m114(label, profiles) =>
      "${label} est encore utilisé par ${profiles}, qui ne fonctionneront plus correctement s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m115(count, label) =>
      "${Intl.plural(count, one: '1 proxy', other: '${label} proxys')}";

  static String m116(name, count) => "${name} et autres (${count} proxys)";

  static String m117(removed) =>
      "Ces proxys seront supprimés : ${removed}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m118(removed, added) =>
      "Ces proxys seront supprimés : ${removed}. Ceux-ci seront ajoutés : ${added}. Une ligne dont le nom a changé compte comme un nouveau proxy, et les profils personnalisés qui nomment les proxys supprimés les signaleront comme manquants. Appliquer quand même ?";

  static String m119(label) =>
      "${label} est encore nommé par des règles, des groupes de proxys, des proxys de connexion, le DNS ou le NTP de ce profil, qui cesseront de fonctionner s’il est supprimé. Voulez-vous vraiment le supprimer ?";

  static String m120(count, label) =>
      "${Intl.plural(count, one: '1 groupe de proxys', other: '${label} groupes de proxys')}";

  static String m121(count, label) =>
      "${Intl.plural(count, one: '1 règle', other: '${label} règles')}";

  static String m122(appName) => "${appName} (mode sans échec)";

  static String m123(count) =>
      "${Intl.plural(count, one: '1 seconde', other: '${count} secondes')}";

  static String m124(count) => "${count} actifs";

  static String m125(count) =>
      "${Intl.plural(count, one: '1 problème', other: '${count} problèmes')}";

  static String m126(count) =>
      "${Intl.plural(count, one: '1 réglage', other: '${count} réglages')}";

  static String m127(link) => "Aucun proxy n’a pu être lu dans ${link}";

  static String m128(label) => "${label} doit être un seul élément";

  static String m129(path) =>
      "Core wrote a file outside its spill directory: ${path}";

  static String m130(value) => "Pic ${value}";

  static String m131(count) =>
      "${Intl.plural(count, one: '1 hit', other: '${count} hits')}";

  static String m132(value) => "Total ${value}";

  static String m133(transport) => "En-têtes ${transport}";

  static String m134(detail) => "The extension failed to start: ${detail}";

  static String m135(detail) => "The tunnel failed to start: ${detail}";

  static String m136(detail) => "The tunnel did not connect: ${detail}";

  static String m137(label) => "${label} doit être une URL";

  static String m138(date) => "Valide jusqu’au ${date}";

  static String m139(count) =>
      "${Intl.plural(count, one: 'il y a 1 an', other: 'il y a ${count} ans')}";

  static String m140(count) =>
      "${Intl.plural(count, other: 'il y a ${count} a')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("À propos"),
    "accessControl": MessageLookupByLibrary.simpleMessage("Contrôle d’accès"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Seules les apps sélectionnées passent par le VPN",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle d’accès des apps est désactivé",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Les apps sélectionnées sont exclues du VPN",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("Compte"),
    "action": MessageLookupByLibrary.simpleMessage("Action"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage(
      "Tester tous les délais",
    ),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("Mode direct"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("Mode global"),
    "actionMode": MessageLookupByLibrary.simpleMessage("Changer de mode"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("Mode règles"),
    "actionStart": MessageLookupByLibrary.simpleMessage("Démarrer/Arrêter"),
    "actionTun": MessageLookupByLibrary.simpleMessage("TUN"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour les profils",
    ),
    "actionView": MessageLookupByLibrary.simpleMessage("Afficher/Masquer"),
    "add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "addCondition": MessageLookupByLibrary.simpleMessage(
      "Ajouter une condition",
    ),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("Ajouter un proxy"),
    "addFilters": MessageLookupByLibrary.simpleMessage("Ajouter des filtres"),
    "addNodes": MessageLookupByLibrary.simpleMessage("Ajouter des nœuds"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter une entrée de remplacement",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Ajouter un profil"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Ajouter un groupe de proxys",
    ),
    "addRule": MessageLookupByLibrary.simpleMessage("Ajouter une règle"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage(
      "Ajouter un réglage",
    ),
    "addSsid": MessageLookupByLibrary.simpleMessage("Ajouter un SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage(
      "Ajouter aux proxys locaux",
    ),
    "addedRules": MessageLookupByLibrary.simpleMessage("Règles ajoutées"),
    "addedRulesAfterScript": MessageLookupByLibrary.simpleMessage(
      "Insérées après l\'exécution du script, avant les règles du profil",
    ),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage(
      "Paramètres supplémentaires",
    ),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("Préfixe du nom"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("Suffixe du nom"),
    "address": MessageLookupByLibrary.simpleMessage("Adresse"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une adresse WebDAV valide",
    ),
    "advancedConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration avancée",
    ),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage(
      "Profil chiffré",
    ),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("Clé secrète age"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "Ce profil est chiffré avec age et nécessite une clé secrète age pour être déchiffré",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("Accepter"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage(
      "Tous les proxys référencés",
    ),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "Tous les fournisseurs de proxys référencés",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage(
      "Autoriser les apps à contourner le VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("Autoriser le LAN"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("IP autorisées"),
    "alreadyInLocalProxies": m2,
    "alwaysFindProcess": MessageLookupByLibrary.simpleMessage(
      "Toujours rechercher le processus",
    ),
    "answers": MessageLookupByLibrary.simpleMessage("Réponses"),
    "app": MessageLookupByLibrary.simpleMessage("App"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle d’accès des apps",
    ),
    "appIconDesign": MessageLookupByLibrary.simpleMessage(
      "Conception de l’icône de l’app",
    ),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy local",
    ),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage(
      "Ajouter le DNS du système",
    ),
    "applied": MessageLookupByLibrary.simpleMessage("Appliqué"),
    "applyNow": MessageLookupByLibrary.simpleMessage("Appliquer maintenant"),
    "arguments": MessageLookupByLibrary.simpleMessage("Arguments"),
    "authentication": MessageLookupByLibrary.simpleMessage("Authentification"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Le proxy système n’est pas appliqué tant que l’authentification est activée.",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("Autoriser"),
    "authorized": MessageLookupByLibrary.simpleMessage("Autorisé"),
    "auto": MessageLookupByLibrary.simpleMessage("Auto"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher les mises à jour automatiquement",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer les connexions automatiquement",
    ),
    "autoInclude": MessageLookupByLibrary.simpleMessage(
      "Inclure automatiquement",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Lancement automatique"),
    "autoRun": MessageLookupByLibrary.simpleMessage("Démarrage automatique"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Le démarrage automatique active le proxy à l’ouverture de l’app.",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage(
      "Mise à jour automatique",
    ),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Retour"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage(
      "Flou d’arrière-plan",
    ),
    "backup": MessageLookupByLibrary.simpleMessage("Sauvegarde"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage(
      "Sauvegarde et restauration",
    ),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "Cette sauvegarde provient d’une version plus récente de l’app. Mettez l’app à jour avant de la restaurer",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("Sauvegarde réussie"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("Infos de base"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("Stratégies de base"),
    "batchImport": MessageLookupByLibrary.simpleMessage("Importation groupée"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage(
      "Un élément par ligne",
    ),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage(
      "Un lien par ligne",
    ),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage(
      "Une URL par ligne",
    ),
    "binaryData": MessageLookupByLibrary.simpleMessage("Données binaires"),
    "bind": MessageLookupByLibrary.simpleMessage("Lier"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("Mode liste noire"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("Bloquer QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("Réécriture du corps"),
    "brightness": MessageLookupByLibrary.simpleMessage("Luminosité"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Domaines contournés"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines contournés ne s’appliquent que si le proxy système est activé.",
    ),
    "bypassLocalWindowsOnly": MessageLookupByLibrary.simpleMessage(
      "Windows uniquement : noms d’hôte sans point",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Contourner les adresses privées",
    ),
    "cache": MessageLookupByLibrary.simpleMessage("Cache"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Algorithme de cache",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Le cache est corrompu. Le vider ?",
    ),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("Taille du cache"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Autorisez l’accès à l’appareil photo dans les réglages du système pour scanner des codes QR, ou choisissez une image de code QR dans l’album.",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de l’appareil photo requise",
    ),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Appareil photo indisponible",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage(
      "Tout désélectionner",
    ),
    "cannotSave": MessageLookupByLibrary.simpleMessage(
      "Enregistrement impossible",
    ),
    "certificate": MessageLookupByLibrary.simpleMessage("Certificate"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec du changement de proxy ; la sélection précédente a été rétablie",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage(
      "Changements majeurs",
    ),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage(
      "Corrections de bugs",
    ),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage(
      "Performances",
    ),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("Annulations"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage(
      "Vérifier les certificats TLS",
    ),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "Sans vérification TLS, les abonnements et les sauvegardes sont exposés aux attaques de l’homme du milieu.",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage(
      "Rechercher des mises à jour",
    ),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "L’app est déjà à jour",
    ),
    "cipher": MessageLookupByLibrary.simpleMessage("Chiffrement"),
    "clearAll": MessageLookupByLibrary.simpleMessage("Tout effacer"),
    "clearData": MessageLookupByLibrary.simpleMessage("Effacer les données"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "Cela supprime tous les profils, réglages et données locales, puis ferme l’app. Rouvrez-la pour repartir de zéro.",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("Vider le cache DNS"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage(
      "Échec du vidage du cache DNS",
    ),
    "clearSearch": MessageLookupByLibrary.simpleMessage("Effacer la recherche"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage(
      "Empreinte client",
    ),
    "clientSourceAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses des clients",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage(
      "Exporter vers le presse-papiers",
    ),
    "clipboardImport": MessageLookupByLibrary.simpleMessage(
      "Importer depuis le presse-papiers",
    ),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "Aucun nom de package valide dans le presse-papiers",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de copier dans le presse-papiers. La sélection est peut-être trop volumineuse",
    ),
    "close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "closeActiveConnections": MessageLookupByLibrary.simpleMessage(
      "Fermer toutes les connexions actives",
    ),
    "closeActiveConnectionsTip": m5,
    "closeConnection": MessageLookupByLibrary.simpleMessage(
      "Fermer la connexion",
    ),
    "closeConnections": MessageLookupByLibrary.simpleMessage(
      "Close connections",
    ),
    "closeConnectionsFailedTip": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t close the connections; the tunnel controller is unreachable",
    ),
    "closingTime": MessageLookupByLibrary.simpleMessage("Fermée à"),
    "color": MessageLookupByLibrary.simpleMessage("Couleur"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("Style de couleur"),
    "columns": MessageLookupByLibrary.simpleMessage("Colonnes"),
    "compact": MessageLookupByLibrary.simpleMessage("Compact"),
    "compatible": MessageLookupByLibrary.simpleMessage("Mode de compatibilité"),
    "condition": MessageLookupByLibrary.simpleMessage("Condition"),
    "conditionContains": MessageLookupByLibrary.simpleMessage("Contient"),
    "conditionEquals": MessageLookupByLibrary.simpleMessage("Égal à"),
    "conditionField": MessageLookupByLibrary.simpleMessage("Champ"),
    "conditionNotContains": MessageLookupByLibrary.simpleMessage(
      "Ne contient pas",
    ),
    "conditionNotEquals": MessageLookupByLibrary.simpleMessage("Différent de"),
    "conditionOr": MessageLookupByLibrary.simpleMessage("ou"),
    "conditionRows": MessageLookupByLibrary.simpleMessage(
      "Une par ligne, toutes les lignes",
    ),
    "conditionShows": m6,
    "conditionTip": MessageLookupByLibrary.simpleMessage(
      "Les conditions d’un même champ en demandent une seule, celles de champs différents toutes. La recherche accepte la même forme, par exemple host:github.com -app:chrome.",
    ),
    "conditionValuesIn": m7,
    "confirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment effacer toutes les données ?",
    ),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment supprimer ce groupe de proxys ?",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment quitter la fenêtre actuelle ?",
    ),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le plantage du cœur ?",
    ),
    "congestionControl": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion",
    ),
    "congestionController": MessageLookupByLibrary.simpleMessage(
      "Contrôle de congestion TCP",
    ),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôle de congestion TCP ne fonctionne qu’avec la pile mips.",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("Connecté"),
    "connecting": MessageLookupByLibrary.simpleMessage("Connexion…"),
    "connection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "connectionClosed": MessageLookupByLibrary.simpleMessage("Fermée"),
    "connectionEndCore": MessageLookupByLibrary.simpleMessage(
      "Fermée par le Core",
    ),
    "connectionEndFinished": MessageLookupByLibrary.simpleMessage("Terminée"),
    "connectionEndLocal": MessageLookupByLibrary.simpleMessage(
      "Fermée localement",
    ),
    "connectionEndRemote": MessageLookupByLibrary.simpleMessage(
      "Fermée par le distant",
    ),
    "connectionEndReset": MessageLookupByLibrary.simpleMessage("Réinitialisée"),
    "connectionInfo": MessageLookupByLibrary.simpleMessage("Infos"),
    "connectionPath": MessageLookupByLibrary.simpleMessage("Chemin"),
    "connectionRuleGlobal": MessageLookupByLibrary.simpleMessage("Mode global"),
    "connectionRuleIndex": m8,
    "connectionRuleNone": MessageLookupByLibrary.simpleMessage("Aucune règle"),
    "connectionStats": MessageLookupByLibrary.simpleMessage(
      "Statistiques de connexion",
    ),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct, requêtes récentes et requêtes DNS",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Connexions"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("Actives"),
    "connectionsAll": MessageLookupByLibrary.simpleMessage("Toutes"),
    "connectionsDecrypted": MessageLookupByLibrary.simpleMessage("Déchiffrées"),
    "connectionsFailed": MessageLookupByLibrary.simpleMessage("Échouées"),
    "connectivity": MessageLookupByLibrary.simpleMessage("Connectivité : "),
    "content": MessageLookupByLibrary.simpleMessage("Contenu"),
    "contentKind": MessageLookupByLibrary.simpleMessage("Type"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage(
      "Le contenu ne peut pas être vide",
    ),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage(
      "Gérer les règles ajoutées globales",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Copier"),
    "copyAnswers": MessageLookupByLibrary.simpleMessage("Copier les réponses"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("Copier en Base64"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("Copier en cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage(
      "Copier la destination",
    ),
    "copyDomain": MessageLookupByLibrary.simpleMessage("Copier le domaine"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Copier les variables d’environnement",
    ),
    "copyHost": MessageLookupByLibrary.simpleMessage("Copier l’hôte"),
    "copyLink": MessageLookupByLibrary.simpleMessage("Copier le lien"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("Copier la requête"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("Copier la réponse"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage(
      "Copier le corps de la réponse",
    ),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Copié avec succès"),
    "copySummary": MessageLookupByLibrary.simpleMessage("Copier le résumé"),
    "core": MessageLookupByLibrary.simpleMessage("Cœur"),
    "coreAnsweredNothing": m9,
    "coreBlockedByPolicyTip": m10,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows Smart App Control a bloqué FlClashCore.exe car il n’est pas signé. Ouvrez Sécurité Windows → Contrôle des applications et du navigateur → Paramètres de Smart App Control, choisissez Désactivé, puis relancez FlClash. Smart App Control ne peut pas être réactivé sans réinstaller Windows.",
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
    "coreRunning": MessageLookupByLibrary.simpleMessage("Cœur en marche"),
    "coreRunningDesc": MessageLookupByLibrary.simpleMessage(
      "L’application est connectée au cœur",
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
    "coreStarting": MessageLookupByLibrary.simpleMessage("Démarrage du cœur"),
    "coreStartingDesc": MessageLookupByLibrary.simpleMessage(
      "Connexion au cœur",
    ),
    "coreStatus": MessageLookupByLibrary.simpleMessage("État du cœur"),
    "coreStopFailed": MessageLookupByLibrary.simpleMessage(
      "Core failed to stop",
    ),
    "coreStopped": MessageLookupByLibrary.simpleMessage("Cœur arrêté"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage(
      "L’application a perdu la connexion au cœur",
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
    "country": MessageLookupByLibrary.simpleMessage("Région"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("Plantage détecté"),
    "crashDetectedTip": m16,
    "crashTest": MessageLookupByLibrary.simpleMessage("Test de plantage"),
    "create": MessageLookupByLibrary.simpleMessage("Créer"),
    "createProfileFromUrlTip": m17,
    "creationTime": MessageLookupByLibrary.simpleMessage("Date de création"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage(
      "Contient le bouton de démarrage et ne peut pas être retiré",
    ),
    "custom": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customColor": MessageLookupByLibrary.simpleMessage(
      "Couleur personnalisée",
    ),
    "customExit": MessageLookupByLibrary.simpleMessage("Sortie personnalisée"),
    "customImportDroppedSubRules": m18,
    "customIssueCoreRejected": m19,
    "customIssueDialerLoop": m20,
    "customIssueDuplicateName": m21,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage(
      "Le nom est vide",
    ),
    "customIssueGroupLoop": m22,
    "customIssueInvalidEmptyFallback": m23,
    "customIssueInvalidFilter": m24,
    "customIssueMissingDialer": m25,
    "customIssueMissingProviders": m26,
    "customIssueMissingProxies": m27,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy ni fournisseur de proxys n’est sélectionné ; le cœur rejette donc ce groupe",
    ),
    "customIssueReservedName": m28,
    "customIssuesSummary": m29,
    "customProfile": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "customResources": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "cut": MessageLookupByLibrary.simpleMessage("Couper"),
    "dark": MessageLookupByLibrary.simpleMessage("Sombre"),
    "dashboard": MessageLookupByLibrary.simpleMessage("Tableau de bord"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage(
      "Disponibles à l’ajout",
    ),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "Échec de l’enregistrement de la modification ; elle a été annulée",
    ),
    "daysAgo": m30,
    "daysAgoShort": m31,
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage(
      "Déchiffrer sans confiance locale",
    ),
    "decryption": MessageLookupByLibrary.simpleMessage("Déchiffrement"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Résout les noms des autres serveurs DNS. Adresses IP uniquement.",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection par défaut",
    ),
    "defaultText": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "La configuration doit être un mappage YAML avec un nom et un type",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("Délai"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("Échec"),
    "delayTest": MessageLookupByLibrary.simpleMessage("Test de délai"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration du test de latence",
    ),
    "delete": MessageLookupByLibrary.simpleMessage("Supprimer"),
    "deleteMultipTip": m32,
    "deleteTip": m33,
    "desc": MessageLookupByLibrary.simpleMessage(
      "Un client proxy multiplateforme basé sur ClashMeta, simple d’utilisation, open source et sans publicité.",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("Destination"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "GeoIP de destination",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "ASN de l’IP de destination",
    ),
    "details": m34,
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Repose sur une API tierce ; à titre indicatif uniquement",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Mode développeur"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Le mode développeur est activé.",
    ),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("Proxy de connexion"),
    "dialerProxyLoopStopped": m35,
    "dialog": MessageLookupByLibrary.simpleMessage("Boîte de dialogue"),
    "direct": MessageLookupByLibrary.simpleMessage("Direct"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Résout les domaines des connexions directes.",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage(
      "Désactiver le transfert ICMP",
    ),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Avec le transfert ICMP désactivé, le ping n’indique plus la latence réelle.",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage(
      "Désactiver le keep-alive TCP",
    ),
    "disableUDP": MessageLookupByLibrary.simpleMessage("Désactiver UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("Désactivé"),
    "discardChanges": MessageLookupByLibrary.simpleMessage(
      "Abandonner les modifications ?",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("Avertissement"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "Cette déclaration explique la nature, les risques et les responsabilités liés à l\'utilisation du Logiciel. Elle n\'ajoute aucune condition à la GPL-3.0 et ne limite aucun des droits que cette licence vous accorde, notamment ceux d\'exécuter, de copier, de modifier et de distribuer le Logiciel. En cas de divergence, la GPL-3.0 prévaut.",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage(
      "Rapport avec la licence open source",
    ),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "J\'ai lu et compris cette déclaration",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "Pour confirmer que vous avez compris, lisez la déclaration suivante et cochez la case ci-dessous :",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage(
      "Confirmer la déclaration",
    ),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "Cette déclaration peut être révisée dans les versions ultérieures ; chaque version contient celle qui s\'y applique.",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage(
      "Modifications de cette déclaration",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Avant d\'utiliser FlClash (« le Logiciel »), lisez attentivement cette déclaration et assurez-vous de bien la comprendre. Appuyer sur « Accepter » signifie que vous avez lu et compris ce qui suit. Si vous ne souhaitez pas continuer, appuyez sur « Quitter ».",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "Dans toute la mesure permise par la loi applicable, ni les développeurs ni aucun contributeur ne sauraient être tenus responsables de dommages directs, indirects, accessoires, spéciaux, punitifs ou consécutifs résultant de l’utilisation ou de l’impossibilité d’utiliser le Logiciel, y compris, sans s’y limiter, la perte de données, les dommages matériels, les pannes réseau, l’interruption d’activité, le manque à gagner ou tout litige qui en découlerait, même s’ils ont été avertis de la possibilité de tels dommages.",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage(
      "Limitation de responsabilité",
    ),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est open source sous licence GPL-3.0. Selon cette licence, vous pouvez l\'exécuter, l\'étudier, le modifier et le distribuer ; lorsque vous distribuez le Logiciel ou une version modifiée, vous devez également en fournir le code source sous GPL-3.0 et conserver les mentions de droits d\'auteur d\'origine.\n\nLes composants tiers du Logiciel, y compris le noyau Clash.Meta, suivent leurs propres licences. Les auteurs d\'origine ne sont pas responsables des problèmes liés aux versions modifiées ou distribuées par d\'autres.",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage(
      "Licence open source",
    ),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel ne fournit lui-même aucun serveur proxy, nœud, abonnement ni service d’accès au réseau, et n’a aucun partenariat, mandat ni lien de garantie avec un quelconque fournisseur de tels services.",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel ne collecte ni ne transmet vos URL d’abonnement, détails de nœuds, contenus de configuration, sites visités, historiques de connexion, contenus de trafic ou journaux. Ces données restent sur votre appareil et les développeurs n’y ont pas accès.\n\nLe Logiciel n’accède au réseau que lorsque vous utilisez une fonction qui en a besoin, par exemple pour récupérer l’URL d’abonnement que vous avez fournie lors de la mise à jour d’un profil, ou pour contacter GitHub lors de la recherche de mises à jour.\n\nLe Logiciel n’inclut aucun service d’analyse ni de rapport de plantage, sur aucune plateforme.",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage(
      "Collecte de données et confidentialité",
    ),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "Il vous incombe de vous assurer que l’utilisation du Logiciel est licite là où vous vivez, et vous assumez seul la responsabilité juridique de tout ce que vous faites avec lui et de ses conséquences.\n\nLes abonnements, nœuds et configurations que vous importez relèvent de votre choix. La licéité de leur source, la sécurité de leur contenu et la fiabilité de leur service sont une affaire entre vous et leurs fournisseurs.",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "Votre responsabilité",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage(
      "Saisissez la déclaration ci-dessus",
    ),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "Ne correspond pas à la déclaration",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "Pour confirmer que vous avez compris, saisissez la déclaration suivante en entier dans le champ ci-dessous :",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage(
      "Recopier la déclaration",
    ),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est un client proxy réseau open source construit sur le cœur Clash.Meta (mihomo). Il se limite à fournir des outils locaux tels que la gestion de la configuration, le routage par règles et le transfert du trafic.",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage(
      "Nature du logiciel",
    ),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "Les liens d’abonnement, fichiers de configuration, jeux de règles, scripts, ressources externes et liens externes sont tous fournis par des tiers. Les développeurs ne peuvent ni ne vont vérifier ou garantir leur légalité, leur exactitude, leur sécurité ou leur disponibilité.\n\nTout vol de données, perte financière, bannissement de compte ou autre dommage causé par un contenu tiers se règle entre vous et le tiers concerné ; les développeurs n’en assument aucune responsabilité.",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage(
      "Contenus tiers",
    ),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "Toute activité commerciale menée par quiconque avec le Logiciel, y compris la distribution payante, la vente groupée ou l\'utilisation au sein d\'un service commercial, est sans lien avec les développeurs du Logiciel, qui ne l\'approuvent, ne la soutiennent ni ne la garantissent.\n\nIl vous appartient de respecter les lois du pays ou de la région où vous vous trouvez, et vous assumez les conséquences de toute utilisation illégale du Logiciel.",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage(
      "À propos de l\'utilisation",
    ),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "Le Logiciel est fourni « tel quel » et « selon disponibilité », sans garantie d’aucune sorte, expresse ou implicite, y compris, sans s’y limiter, les garanties de qualité marchande, d’adéquation à un usage particulier, d’absence de contrefaçon, de disponibilité ininterrompue, d’absence d’erreurs ou d’absence de failles de sécurité.\n\nLes développeurs ne garantissent pas que le Logiciel répondra à vos besoins ni qu’il fonctionnera sans interruption ni erreur.",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage(
      "Absence de garantie",
    ),
    "disconnect": MessageLookupByLibrary.simpleMessage("Disconnect"),
    "disconnected": MessageLookupByLibrary.simpleMessage("Déconnecté"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Nouvelle version disponible",
    ),
    "dnsBlockedByRule": MessageLookupByLibrary.simpleMessage(
      "Bloquée par une règle",
    ),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("Cache DNS vidé"),
    "dnsConditionShows": m36,
    "dnsConditionTip": MessageLookupByLibrary.simpleMessage(
      "Les conditions d’un même champ en demandent une seule, celles de champs différents toutes.",
    ),
    "dnsConditionValuesIn": m37,
    "dnsFromHosts": MessageLookupByLibrary.simpleMessage("Depuis hosts"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Sans cette entrée, TUN détourne toutes les requêtes DNS vers le port 53 (any:53).",
    ),
    "dnsHijackList": MessageLookupByLibrary.simpleMessage("DNS hijack list"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("Détournement DNS"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Mode DNS"),
    "dnsNoSuchDomain": MessageLookupByLibrary.simpleMessage(
      "Le domaine n’existe pas",
    ),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées remplacent le DNS des profils URL et fichier.",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("Requêtes DNS"),
    "dnsQueryAskedBy": m38,
    "dnsQueryFields": MessageLookupByLibrary.simpleMessage("Requête"),
    "dnsRefused": MessageLookupByLibrary.simpleMessage(
      "Refusée par le serveur amont",
    ),
    "dnsServerFailure": MessageLookupByLibrary.simpleMessage(
      "Échec du serveur amont",
    ),
    "dnsTimedOut": MessageLookupByLibrary.simpleMessage("La requête a expiré"),
    "docked": MessageLookupByLibrary.simpleMessage("Ancrée"),
    "domain": MessageLookupByLibrary.simpleMessage("Domaine"),
    "done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "download": MessageLookupByLibrary.simpleMessage("Réception"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante de réception",
    ),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage(
      "Téléchargement de la mise à jour",
    ),
    "duration": MessageLookupByLibrary.simpleMessage("Durée"),
    "edit": MessageLookupByLibrary.simpleMessage("Modifier"),
    "editCondition": MessageLookupByLibrary.simpleMessage(
      "Modifier la condition",
    ),
    "editDashboard": MessageLookupByLibrary.simpleMessage(
      "Modifier le tableau de bord",
    ),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage(
      "Modifier les règles globales",
    ),
    "editProxy": MessageLookupByLibrary.simpleMessage("Modifier le proxy"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage(
      "Modifier le groupe de proxys",
    ),
    "editRule": MessageLookupByLibrary.simpleMessage("Modifier la règle"),
    "editSsid": MessageLookupByLibrary.simpleMessage("Modifier le SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage(
      "Éditeur indisponible",
    ),
    "elapsed": MessageLookupByLibrary.simpleMessage("Durée"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("Repli si vide"),
    "emptyTip": m39,
    "en": MessageLookupByLibrary.simpleMessage("Anglais"),
    "enabled": MessageLookupByLibrary.simpleMessage("Activé"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "Endpoint-independent NAT",
    ),
    "enforceRoutes": MessageLookupByLibrary.simpleMessage("Enforce Routes"),
    "entries": MessageLookupByLibrary.simpleMessage(" entrées"),
    "error": MessageLookupByLibrary.simpleMessage("Erreur"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("Détails de l’erreur"),
    "es": MessageLookupByLibrary.simpleMessage("Espagnol"),
    "exclude": MessageLookupByLibrary.simpleMessage(
      "Masquer des tâches récentes",
    ),
    "excludeAPNs": MessageLookupByLibrary.simpleMessage("Exclude APNs"),
    "excludeCellularServices": MessageLookupByLibrary.simpleMessage(
      "Exclude Cellular Services",
    ),
    "excludeDeviceCommunication": MessageLookupByLibrary.simpleMessage(
      "Exclude Device Communication",
    ),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage(
      "Ports de destination exclus",
    ),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("Filtre d’exclusion"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces exclues",
    ),
    "excludeLocalNetworks": MessageLookupByLibrary.simpleMessage(
      "Exclude Local Networks",
    ),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage(
      "Ports source exclus",
    ),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("SSID exclus"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "Lorsque vous êtes connecté à un Wi-Fi dont le SSID est exclu, l’état d’exécution de l’app change automatiquement.",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur exclus"),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("Quitter"),
    "exitDefault": MessageLookupByLibrary.simpleMessage("Par défaut"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage(
      "Quitter le plein écran",
    ),
    "exitNodes": MessageLookupByLibrary.simpleMessage("Nœuds de sortie"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("Statut attendu"),
    "expireTime": MessageLookupByLibrary.simpleMessage("Date d’expiration"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage(
      "Exporter le certificat",
    ),
    "exportFile": MessageLookupByLibrary.simpleMessage("Exporter le fichier"),
    "exportHar": MessageLookupByLibrary.simpleMessage("Exporter en HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Exporter les journaux"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage(
      "Exportation réussie",
    ),
    "extend": MessageLookupByLibrary.simpleMessage("Extension"),
    "extendScript": MessageLookupByLibrary.simpleMessage("Script d’extension"),
    "extensionConfigFailed": m41,
    "extensionConfigNotReceived": MessageLookupByLibrary.simpleMessage(
      "The extension core did not receive the config",
    ),
    "extensionCore": MessageLookupByLibrary.simpleMessage("Extension core"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Contrôleur externe",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Le contrôleur externe écoute sur le port 9090.",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage(
      "Secret du contrôleur externe",
    ),
    "externalControllerSecretMismatch": MessageLookupByLibrary.simpleMessage(
      "The controller secret is out of sync. Restart the tunnel to sync it again.",
    ),
    "externalControllerSyncFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t sync this change to the tunnel; it may not have applied",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Lien externe"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("Très grande"),
    "fade": MessageLookupByLibrary.simpleMessage("Fondu"),
    "failedCount": m42,
    "failedItem": m43,
    "failureDns": MessageLookupByLibrary.simpleMessage("Échec DNS"),
    "failureHandshake": MessageLookupByLibrary.simpleMessage(
      "Échec de la négociation",
    ),
    "failureOther": MessageLookupByLibrary.simpleMessage("Autre erreur"),
    "failureRefused": MessageLookupByLibrary.simpleMessage("Refusée"),
    "failureUnreachable": MessageLookupByLibrary.simpleMessage("Injoignable"),
    "fakeIpMapping": MessageLookupByLibrary.simpleMessage(
      "Correspondance fake-ip",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Filtre Fake-IP"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "Ces domaines reçoivent leur vraie IP au lieu d’une Fake-IP. En mode whitelist, eux seuls reçoivent une Fake-IP.",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage(
      "Mode du filtre Fake-IP",
    ),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Plage Fake-IP"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage(
      "Plage Fake-IP (IPv6)",
    ),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("TTL Fake-IP"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Utilisés à la place de Nameserver quand le filtre de repli juge sa réponse polluée.",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Filtre de repli"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Ces domaines sont résolus directement par Fallback.",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines de ces catégories GeoSite sont résolus directement par Fallback.",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Si Nameserver renvoie une IP de ces plages, la réponse de Fallback est utilisée.",
    ),
    "file": MessageLookupByLibrary.simpleMessage("Fichier"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Le fichier a été modifié. Enregistrer les modifications ?",
    ),
    "filter": MessageLookupByLibrary.simpleMessage("Filtrer"),
    "filters": MessageLookupByLibrary.simpleMessage("Filtres"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("Find process"),
    "floating": MessageLookupByLibrary.simpleMessage("Flottante"),
    "followSystem": MessageLookupByLibrary.simpleMessage("Suivre le système"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Police"),
    "fontSize": MessageLookupByLibrary.simpleMessage("Taille"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Forcer le mappage DNS",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Force DNS mapping also sniffs connections whose domain came from a DNS mapping.",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("Domaines forcés"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines forcés sont aussi analysés ; les autres connexions qui ont déjà un domaine sont laissées telles quelles.",
    ),
    "forceRestartCore": MessageLookupByLibrary.simpleMessage(
      "Forcer le redémarrage",
    ),
    "forceRestartCoreAsk": MessageLookupByLibrary.simpleMessage(
      "Forcer le redémarrage du cœur ?",
    ),
    "forceRestartCoreAskDesc": MessageLookupByLibrary.simpleMessage(
      "Les connexions en cours seront coupées",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment forcer le redémarrage du cœur ?",
    ),
    "fr": MessageLookupByLibrary.simpleMessage("Français"),
    "general": MessageLookupByLibrary.simpleMessage("Général"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées remplacent le réglage de chaque profil.",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage(
      "Générer le certificat",
    ),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m44,
    "geoUpdateFailed": m45,
    "geoUpdated": m46,
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Mode Geo à faible mémoire",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Global"),
    "go": MessageLookupByLibrary.simpleMessage("Aller"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration des règles ajoutées",
    ),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage(
      "Aller à la configuration du script",
    ),
    "grid": MessageLookupByLibrary.simpleMessage("Grille"),
    "groupBy": MessageLookupByLibrary.simpleMessage("Group by"),
    "groupCount": m47,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("groupes"),
    "groupTimeoutCount": m48,
    "handshake": MessageLookupByLibrary.simpleMessage("Négociation"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Mettre les modifications en cache ?",
    ),
    "hashByInUser": MessageLookupByLibrary.simpleMessage(
      "Hachage par utilisateur entrant",
    ),
    "headerRewrite": MessageLookupByLibrary.simpleMessage(
      "Réécriture d’en-têtes",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Contrôle d’état"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Service Helper indisponible ; le mode TUN ne peut pas être activé. Réinstallez FlClash pour le rétablir.",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("Hex"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("Masquer de la liste"),
    "hideIp": MessageLookupByLibrary.simpleMessage("Masquer l’IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage(
      "Masquer le mot de passe",
    ),
    "hideThisHost": MessageLookupByLibrary.simpleMessage("Masquer cet hôte"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Masquer les proxys expirés",
    ),
    "hopInterval": MessageLookupByLibrary.simpleMessage("Intervalle de saut"),
    "host": MessageLookupByLibrary.simpleMessage("Hôte"),
    "hostname": MessageLookupByLibrary.simpleMessage("Nom d’hôte"),
    "hosts": MessageLookupByLibrary.simpleMessage("Hosts"),
    "hotkeyConflictWith": m49,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "Les raccourcis globaux fonctionnent même lorsque la fenêtre est masquée. Appuyez sur une action pour enregistrer sa combinaison de touches.",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Gestion des raccourcis",
    ),
    "hotkeyNeedsModifier": m50,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("Non défini"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "Non enregistré, il est peut-être pris par une autre app",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("heures"),
    "hoursAgo": m51,
    "hoursAgoShort": m52,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpAnswerRedirect": MessageLookupByLibrary.simpleMessage("Redirigée"),
    "httpAnswerReject": MessageLookupByLibrary.simpleMessage("Rejetée"),
    "httpAnswerScript": MessageLookupByLibrary.simpleMessage(
      "Réponse de script",
    ),
    "httpBodyImage": MessageLookupByLibrary.simpleMessage("Image"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage(
      "Non enregistré faute de mémoire.",
    ),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "Lu comme Protobuf sans schéma : numéros de champ uniquement, types supposés.",
    ),
    "httpBodyText": MessageLookupByLibrary.simpleMessage("Texte"),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage(
      "Seul le début de ce corps a été enregistré.",
    ),
    "httpBodyUndecoded": m53,
    "httpCapture": MessageLookupByLibrary.simpleMessage("Capture HTTP"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "Records requests to the hosts listed under Hostname, to view in connection details. Records stay in memory only.",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage(
      "Nombre maximal d’enregistrements",
    ),
    "httpCaptureLimitDesc": MessageLookupByLibrary.simpleMessage(
      "The oldest records go first once this many are kept.",
    ),
    "httpCaptureMemoryOnly": MessageLookupByLibrary.simpleMessage(
      "Gardé en mémoire uniquement",
    ),
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "Rien n’est enregistré tant qu’aucun hôte n’est ajouté dans Nom d’hôte.",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage(
      "La capture est désactivée",
    ),
    "httpConditionShows": m54,
    "httpConditionTip": MessageLookupByLibrary.simpleMessage(
      "Les conditions d’un même champ en demandent une seule, celles de champs différents toutes.",
    ),
    "httpConditionValuesIn": m55,
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "Une requête peut contenir des cookies, des jetons, des mots de passe et le contenu de formulaires. Vérifiez ce que vous partagez, et avec qui.",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage(
      "Contient des données privées",
    ),
    "httpReceiving": MessageLookupByLibrary.simpleMessage("Réception"),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage(
      "L\'enregistrement de cette requête a été effacé",
    ),
    "httpRequestCount": m56,
    "httpRequests": MessageLookupByLibrary.simpleMessage("Requêtes HTTP"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "Les requêtes envoyées avant l\'activation de la capture, ou déjà effacées, ne sont pas listées.",
    ),
    "httpRequestsReadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire les requêtes",
    ),
    "httpRewritten": MessageLookupByLibrary.simpleMessage("Réécrites"),
    "httpTiming": MessageLookupByLibrary.simpleMessage("Temps"),
    "httpWaiting": MessageLookupByLibrary.simpleMessage(
      "Attente de la réponse",
    ),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage(
      "Déchiffrement HTTPS",
    ),
    "hue": MessageLookupByLibrary.simpleMessage("Teinte"),
    "icon": MessageLookupByLibrary.simpleMessage("Icône"),
    "iconRecords": MessageLookupByLibrary.simpleMessage(
      "Historique des icônes",
    ),
    "iconSets": MessageLookupByLibrary.simpleMessage("Jeux d’icônes"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Aucun jeu d’icônes pour le moment. Ajoutez-en dans Ressources des profils personnalisés → Jeux d’icônes",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Style des icônes"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("Pleines"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("Masquées"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("Simples"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("URL de l’icône"),
    "icons": MessageLookupByLibrary.simpleMessage("Cards"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Ignorer l’optimisation de la batterie",
    ),
    "import": MessageLookupByLibrary.simpleMessage("Importer"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "Ce fichier n’est pas une configuration importable",
    ),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "L’importation remplace les groupes de proxys, les règles et les réglages actuels de ce profil",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un fichier",
    ),
    "importFromLink": MessageLookupByLibrary.simpleMessage(
      "Importer depuis un lien",
    ),
    "importUrl": MessageLookupByLibrary.simpleMessage(
      "Importer depuis une URL",
    ),
    "inProgress": MessageLookupByLibrary.simpleMessage("En cours"),
    "inbound": MessageLookupByLibrary.simpleMessage("Entrant"),
    "includeAllNetworks": MessageLookupByLibrary.simpleMessage(
      "Include All Networks",
    ),
    "includeInterface": MessageLookupByLibrary.simpleMessage(
      "Interfaces incluses",
    ),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "Une fois défini, les interfaces exclues ne s’appliquent plus.",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("ID utilisateur inclus"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("N’expire jamais"),
    "init": MessageLookupByLibrary.simpleMessage("Initialisation"),
    "initFailed": MessageLookupByLibrary.simpleMessage("Échec du démarrage"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClash a rencontré une erreur au démarrage et ne peut pas continuer. Copiez les détails pour signaler le problème. Si cela se reproduit, effacer les données permet généralement de relancer l’app.",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("Initiateur"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("De"),
    "inputExitName": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom de la sortie",
    ),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage(
      "Saisissez le nom du groupe de proxys",
    ),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez le contenu de la règle",
    ),
    "installCertificate": MessageLookupByLibrary.simpleMessage(
      "Installer dans le système",
    ),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificat installé",
    ),
    "installUpdate": MessageLookupByLibrary.simpleMessage(
      "Installer la mise à jour",
    ),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "L’autorisation de la liste des apps a été refusée ; les apps installées ne peuvent donc pas être listées. Veuillez l’accorder manuellement dans les réglages du système.",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Ce système masque la liste des apps installées tant que l’autorisation n’est pas accordée. Accordez-la pour configurer le proxy par app.",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de la liste des apps requise",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage(
      "Polices installées",
    ),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage(
      "Sélection intelligente",
    ),
    "interfaceName": MessageLookupByLibrary.simpleMessage("Nom de l’interface"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage(
      "Interface sortante",
    ),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("Aucune"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage(
      "Personnalisée",
    ),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage(
      "Suivre la configuration",
    ),
    "internet": MessageLookupByLibrary.simpleMessage("Internet"),
    "interval": MessageLookupByLibrary.simpleMessage("Intervalle"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("IP du réseau local"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage(
      "Fichier de sauvegarde non valide",
    ),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une plage d’IP au format CIDR, par exemple 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "Une marque DSCP ne peut pas dépasser 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un domaine ou une adresse IP",
    ),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage(
      "Jeu d’icônes non valide",
    ),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage(
      "Ce n’est ni un lien d’abonnement ni un lien de partage de proxy",
    ),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez une adresse et un port, par exemple 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "Seuls tcp ou udp sont pris en charge",
    ),
    "invalidOfCount": m57,
    "invalidPolicy": m58,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez un port ou une plage, par exemple 443 ou 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "Ce code QR ne contient pas de lien de profil",
    ),
    "invalidProxy": m59,
    "invalidProxyProvider": m60,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "Saisissez des nombres ou des plages tels que 80 ou 8000-9000, séparés par /",
    ),
    "invalidRuleSet": m61,
    "invalidSubRule": m62,
    "ipAddress": MessageLookupByLibrary.simpleMessage("Adresse IP"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("Antécédents d’abus"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("Proxy"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("Indicateurs"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("Organisation"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de déterminer le type de l’IP",
    ),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("Bonne"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("Niveau"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("Normale"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage(
      "Vérifier à nouveau",
    ),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("À risque"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("Qualité"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("Réponse de"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("Sources"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage(
      "IP sortante différente",
    ),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("Aucun type"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage(
      "Limite de débit atteinte",
    ),
    "ipType": MessageLookupByLibrary.simpleMessage("Type"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("Entreprise"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("Centre de données"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("Réseau mobile"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("Résidentielle"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("Type inconnu"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("Version d’IP"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage(
      "Le trafic IPv6 n’est reçu que si IPv6 est activé.",
    ),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage(
      "Délai d’expiration IPv6 (ms)",
    ),
    "itemsCount": m63,
    "ja": MessageLookupByLibrary.simpleMessage("Japonais"),
    "justNow": MessageLookupByLibrary.simpleMessage("À l’instant"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage(
      "Inactivité keep-alive TCP",
    ),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Intervalle keep-alive TCP",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Clé"),
    "ko": MessageLookupByLibrary.simpleMessage("Coréen"),
    "label": MessageLookupByLibrary.simpleMessage("Libellé"),
    "language": MessageLookupByLibrary.simpleMessage("Langue"),
    "large": MessageLookupByLibrary.simpleMessage("Grande"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("Dernière mise à jour"),
    "latestHttpRequest": m64,
    "launchInterrupted": MessageLookupByLibrary.simpleMessage(
      "Démarrage inachevé",
    ),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "L’app s’est arrêtée de façon inattendue lors de son dernier démarrage. La configuration automatique a été ignorée pour ce lancement ; vous pouvez la démarrer manuellement pour réessayer.",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Disposition"),
    "light": MessageLookupByLibrary.simpleMessage("Clair"),
    "lineIssueTip": m65,
    "lineWrap": MessageLookupByLibrary.simpleMessage("Retour à la ligne"),
    "link": MessageLookupByLibrary.simpleMessage("Lien"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("Liquid Glass"),
    "list": MessageLookupByLibrary.simpleMessage("Liste"),
    "listen": MessageLookupByLibrary.simpleMessage("Écoute"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage(
      "Marque de routage d’écoute",
    ),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "La marque de routage d’écoute ne fonctionne que sous Linux.",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage(
      "Connexions en direct",
    ),
    "liveStatus": MessageLookupByLibrary.simpleMessage("État en direct"),
    "liveStatusPosition": m66,
    "liveStatusTest": MessageLookupByLibrary.simpleMessage(
      "Test des cartes d’état en direct",
    ),
    "loadBalance": MessageLookupByLibrary.simpleMessage("Load Balance"),
    "loading": MessageLookupByLibrary.simpleMessage("Chargement…"),
    "local": MessageLookupByLibrary.simpleMessage("Local"),
    "localImage": MessageLookupByLibrary.simpleMessage("Image locale"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "Autorisation du réseau local refusée : la pile gvisor est utilisée, le LAN est inaccessible.",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("Proxys locaux"),
    "locationPermission": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation",
    ),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "L’autorisation de localisation a été refusée ; le nom du Wi-Fi actuel ne peut donc pas être lu. Veuillez l’activer manuellement dans les réglages du système.",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Le système exige l’autorisation de localisation pour lire le nom du Wi-Fi. Sur Android, choisissez « Toujours autoriser », sinon le nom du Wi-Fi ne peut pas être lu lorsque l’app est en arrière-plan.",
    ),
    "locationPermissionGuide": m67,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Autorisation de localisation requise",
    ),
    "log": MessageLookupByLibrary.simpleMessage("Journal"),
    "logLevel": MessageLookupByLibrary.simpleMessage(
      "Niveau de journalisation",
    ),
    "logcat": MessageLookupByLibrary.simpleMessage("Logcat"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage(
      "Désactiver Logcat masque l’entrée Journaux.",
    ),
    "logs": MessageLookupByLibrary.simpleMessage("Journaux"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Journaux et diagnostic",
    ),
    "logsTest": MessageLookupByLibrary.simpleMessage("Test des journaux"),
    "loopback": MessageLookupByLibrary.simpleMessage(
      "Exemption de bouclage UWP",
    ),
    "loopbackDevice": MessageLookupByLibrary.simpleMessage("Loopback 10.7.0.1"),
    "loose": MessageLookupByLibrary.simpleMessage("Aérée"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("Mappage local"),
    "matchCase": MessageLookupByLibrary.simpleMessage("Respecter la casse"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage(
      "Faire correspondre l’IP source",
    ),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("Règles appliquées"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("Échecs maximum"),
    "maxLengthTip": m68,
    "maximize": MessageLookupByLibrary.simpleMessage("Agrandir"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage(
      "Mémoire résidente",
    ),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("App et partagée"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("Tas inactif"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("Tas utilisé"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage(
      "Le cœur n’est pas en cours d’exécution",
    ),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage(
      "Surcharge du runtime",
    ),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage(
      "Piles de goroutines",
    ),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "Estimation d’après la mémoire résidente du processus ; elle peut différer de ce qu’indique le système.",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "Le cœur s’exécute dans le processus de l’app. Sa part est estimée à partir des statistiques du runtime, et le reste compte comme mémoire de l’app et partagée.",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Infos mémoire"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Mémoire utilisée par l’app et le cœur",
    ),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("Mémoire libérée"),
    "memoryReleasedSize": m69,
    "messageTest": MessageLookupByLibrary.simpleMessage("Test de message"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Ceci est un message.",
    ),
    "method": MessageLookupByLibrary.simpleMessage("Méthode"),
    "minimize": MessageLookupByLibrary.simpleMessage("Réduire"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Réduire à la fermeture",
    ),
    "minutes": MessageLookupByLibrary.simpleMessage("minutes"),
    "minutesAgo": m70,
    "minutesAgoShort": m71,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage(
      "Ajouter un fichier local",
    ),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle de mappage local",
    ),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage(
      "Ajouter une règle de rejet",
    ),
    "mitmAndroidRootDesc": MessageLookupByLibrary.simpleMessage(
      "Sans root, seules les applications qui font confiance aux certificats utilisateur sont déchiffrées.",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("Pièces jointes"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "Les lignes désignent les pièces jointes par leur nom de fichier, comme script-path=a.js.",
    ),
    "mitmCannotRemove": MessageLookupByLibrary.simpleMessage(
      "Suppression impossible",
    ),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "Seules les applications qui font confiance aux certificats utilisateur, surtout les navigateurs, sont déchiffrées.",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "Exportez-le et faites-lui confiance sur les appareils à déchiffrer.",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Les navigateurs Flatpak nécessitent d’importer le certificat exporté à la main.",
    ),
    "mitmCertificateRefused": MessageLookupByLibrary.simpleMessage(
      "Certificat refusé par le client",
    ),
    "mitmCertificateSavedTip": m72,
    "mitmCertutilMissing": m73,
    "mitmChangeAppend": m74,
    "mitmChangeInsert": m75,
    "mitmChangeOverridesYours": MessageLookupByLibrary.simpleMessage(
      "Passe avant votre réglage",
    ),
    "mitmChangeReplace": m76,
    "mitmChangeReplacedBy": m77,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "Le client a refusé le certificat. Installez l’AC, ou excluez cet hôte si l’application épingle son certificat.",
    ),
    "mitmClientSourceRisk": m78,
    "mitmClientSourceTunTip": MessageLookupByLibrary.simpleMessage(
      "Avec TUN activé, incluez son adresse pour déchiffrer les apps de cet appareil.",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage(
      "Déchiffrer cet hôte",
    ),
    "mitmDecryptHostTip": m79,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "FlClash pourra lire tout ce qui est envoyé aux hôtes déchiffrés, cookies et mots de passe compris. N’activez cette option que pour les hôtes à réécrire.",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage(
      "Exclure du déchiffrement",
    ),
    "mitmExcludeHostTip": m80,
    "mitmExcluded": MessageLookupByLibrary.simpleMessage("Exclu"),
    "mitmExitModules": m81,
    "mitmFileTooLarge": m82,
    "mitmGrpcOverLimit": m83,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "A leading - excludes a host, and the first match decides.",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage("Lignes ignorées"),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "Root a été détecté : le certificat sera ajouté aux certificats de confiance du système sous forme de module Magisk, KernelSU ou APatch « FlClash MITM CA ». Toutes les applications de l’appareil lui feront alors confiance, et quiconque détient sa clé privée pourra déchiffrer le trafic HTTPS de l’appareil. Pour annuler, régénérez le certificat ou supprimez le module dans le gestionnaire root, puis redémarrez. Si root est refusé, il sera installé comme certificat utilisateur.",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "Root n’a pas été détecté : le certificat ne peut être installé que comme certificat utilisateur. Seules les applications qui font confiance aux certificats utilisateur, surtout les navigateurs, sont déchiffrées ; les autres échouent sur les hôtes listés, ne listez donc pas leurs hôtes. À partir d’Android 11, vous terminez l’installation vous-même dans les paramètres système.",
    ),
    "mitmIosSafariTrustSteps": MessageLookupByLibrary.simpleMessage(
      "Safari opened the certificate download. Tap \'Allow\', then install it from \'Downloaded Profile\' at the top of Settings, and turn on full trust in \'Settings → General → About → Certificate Trust Settings\'. A downloaded profile is deleted if it is not installed within 8 minutes.",
    ),
    "mitmIosTrustSteps": MessageLookupByLibrary.simpleMessage(
      "Install the certificate from Files, then enable full trust for it in Settings → General → About → Certificate Trust Settings.",
    ),
    "mitmMissingStores": m84,
    "mitmModule": MessageLookupByLibrary.simpleMessage("Module"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "Ce n’est ni un module Surge, ni un plugin Loon, ni un extrait Quantumult X, ni une surcharge Stash",
    ),
    "mitmModuleRequirementTip": m85,
    "mitmModuleRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Activer ce module ?",
    ),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Évaluées avant les règles du profil.",
    ),
    "mitmModuleScriptsChanged": m86,
    "mitmModuleSystemTip": m87,
    "mitmModuleTurnedOffDesc": m88,
    "mitmModuleUnreadableRisk": MessageLookupByLibrary.simpleMessage(
      "Le fichier du module est illisible, on ne sait donc pas ce qu\'il modifie. Ne l\'activez que si vous faites confiance à sa source.",
    ),
    "mitmModules": MessageLookupByLibrary.simpleMessage("Modules"),
    "mitmModulesTurnedOff": MessageLookupByLibrary.simpleMessage(
      "Modules désactivés",
    ),
    "mitmModulesTurnedOffDesc": m89,
    "mitmNetworkChanges": MessageLookupByLibrary.simpleMessage(
      "Réglages réseau",
    ),
    "mitmNetworkRisk": MessageLookupByLibrary.simpleMessage(
      "Tant qu’il est activé, il remplace ces réglages réseau.",
    ),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("Nouveau module"),
    "mitmOldCertificateLeftTip": m90,
    "mitmOldSystemCertificateLeftTip": m91,
    "mitmRemoveInSettings": MessageLookupByLibrary.simpleMessage(
      "Supprimer dans les Paramètres",
    ),
    "mitmRemoveIosProfileTip": MessageLookupByLibrary.simpleMessage(
      "The old profile stays in Settings → VPN & Device Management. Remove it there, restart the tunnel, then install and trust the new certificate.",
    ),
    "mitmRemoveOldCertificateTip": m92,
    "mitmRemoveSystemCertificateTip": MessageLookupByLibrary.simpleMessage(
      "Le module root « FlClash MITM CA » a ajouté le certificat au système. Autorisez l’accès root à FlClash dans votre gestionnaire root puis réessayez, ou supprimez-y le module et redémarrez.",
    ),
    "mitmRemoveUserCertificateTip": m93,
    "mitmRequestRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Les règles URL-REGEX et USER-AGENT agissent comme des réécritures d’URL, en HTTPS seulement pour les hôtes listés.",
    ),
    "mitmRestartTunnel": MessageLookupByLibrary.simpleMessage("Restart tunnel"),
    "mitmRestartTunnelTip": MessageLookupByLibrary.simpleMessage(
      "MITM changes take effect after the tunnel restarts.",
    ),
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "Le certificat prendra effet après le redémarrage de l’appareil.",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "Aucun Magisk, KernelSU ou APatch n’a été trouvé pour conserver le certificat. Installez-le de nouveau après le redémarrage de l’appareil.",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage(
      "Règles de routage",
    ),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "Ce module est une surcharge Stash : la règle a été copiée pour que vous l’ajoutiez à la main.",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage(
      "Exécuter maintenant",
    ),
    "mitmScriptCron": MessageLookupByLibrary.simpleMessage("Planifié"),
    "mitmScriptEvent": MessageLookupByLibrary.simpleMessage("Événement"),
    "mitmScriptGeneric": MessageLookupByLibrary.simpleMessage("Générique"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage(
      "Le script s\'est terminé sans sortie",
    ),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "Ses scripts lisent et modifient le trafic des hôtes qu\'ils ciblent, cookies et jetons compris, et peuvent envoyer leurs propres requêtes. Ne l\'activez que si vous faites confiance à sa source. Une fois activé, ses mises à jour s\'appliquent sans nouvelle demande.",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage(
      "Exécuter les scripts de ce module ?",
    ),
    "mitmSkipAppOnly": MessageLookupByLibrary.simpleMessage(
      "Fonction propre à l’app d’origine, sans équivalent dans FlClash",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage(
      "Les réécritures conditionnelles ne sont pas prises en charge",
    ),
    "mitmSkipDeviceRule": MessageLookupByLibrary.simpleMessage(
      "Cette règle a besoin d’informations sur l’appareil ou le réseau que FlClash ne peut pas lire",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage(
      "Désactivé par un argument",
    ),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage(
      "Cet événement n\'est pas pris en charge",
    ),
    "mitmSkipFinalRule": MessageLookupByLibrary.simpleMessage(
      "Les règles du module passent en premier ; une règle finale masquerait toutes les suivantes",
    ),
    "mitmSkipHttpRulePolicy": MessageLookupByLibrary.simpleMessage(
      "Les règles URL-REGEX et USER-AGENT n’acceptent qu’une stratégie REJECT",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage(
      "jq rewrites are not supported",
    ),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage(
      "JSON body rewrites are not supported",
    ),
    "mitmSkipManagedCa": MessageLookupByLibrary.simpleMessage(
      "FlClash gère le certificat de l’AC ; un module ne peut pas le modifier",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage(
      "Son fichier n’a pas encore été téléchargé",
    ),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "Only the DIRECT and REJECT policies are supported",
    ),
    "mitmSkipProxies": MessageLookupByLibrary.simpleMessage(
      "Un module ne peut pas modifier les proxys ni les groupes de proxys",
    ),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "Rewriting all headers as one text is not supported",
    ),
    "mitmSkipReflect": MessageLookupByLibrary.simpleMessage(
      "FlClash ne peut pas renvoyer les paquets à leur expéditeur",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "Le fichier que nomme cette ligne n’est pas joint ; utilisez une URL ou joignez-le",
    ),
    "mitmSkipRequirement": MessageLookupByLibrary.simpleMessage(
      "Cet appareil ne remplit pas la condition de cette ligne",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage(
      "Ce type de règle n’est pas pris en charge",
    ),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage(
      "Ce type de script n\'est pas pris en charge",
    ),
    "mitmSkipSection": m94,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage(
      "Ce réglage n’est pas pris en charge",
    ),
    "mitmSkipSkipVerifyAll": MessageLookupByLibrary.simpleMessage(
      "La vérification des certificats n’est pas désactivée pour tous les hôtes",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage(
      "Cette ligne est illisible",
    ),
    "mitmSkipVerifyRisk": m95,
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d’ajouter le certificat aux racines de confiance du système",
    ),
    "mitmSystemStoreRemoveFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de retirer le certificat des racines de confiance du système",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("Vérification…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage(
      "Non installé",
    ),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("Approuvé"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage(
      "Pas entièrement approuvé",
    ),
    "mitmUntrustedStores": m96,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Port mixte"),
    "mixedPortReset": m97,
    "mode": MessageLookupByLibrary.simpleMessage("Mode"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("Icône monochrome"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Monochrome"),
    "monthsAgo": m98,
    "monthsAgoShort": m99,
    "more": MessageLookupByLibrary.simpleMessage("Plus"),
    "name": MessageLookupByLibrary.simpleMessage("Nom"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Serveurs DNS utilisés par défaut, par ex. 223.5.5.5, tls://1.1.1.1 ou https://dns.google/dns-query.",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Les domaines correspondants utilisent le serveur DNS indiqué ici plutôt que Nameserver et Fallback.",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage(
      "Barre inférieure",
    ),
    "network": MessageLookupByLibrary.simpleMessage("Réseau"),
    "networkAccessDeniedError": m100,
    "networkBadResponseError": m101,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage(
      "La requête a été annulée",
    ),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "Impossible de se connecter au serveur. Vérifiez votre connexion réseau ou vos réglages de proxy",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "Impossible de résoudre l’adresse du serveur. Vérifiez que l’URL est correcte et que le DNS fonctionne",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("Nom du réseau"),
    "networkNotFoundError": m102,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "Trop de requêtes (HTTP 429). Patientez un instant puis réessayez",
    ),
    "networkRequestFailed": m103,
    "networkSecret": MessageLookupByLibrary.simpleMessage("Secret du réseau"),
    "networkServerError": m104,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Débit réseau"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage(
      "Prise en charge du trafic",
    ),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "La requête a expiré. Vérifiez votre réseau ou votre proxy, puis réessayez",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "Échec de la connexion sécurisée. Le certificat du serveur est peut-être invalide, ou la connexion est interceptée",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Type de réseau"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("Résultat suivant"),
    "no": MessageLookupByLibrary.simpleMessage("Non"),
    "noActiveConnections": MessageLookupByLibrary.simpleMessage(
      "Aucune connexion active",
    ),
    "noCachedDnsQueries": MessageLookupByLibrary.simpleMessage(
      "Aucune requête DNS servie par le cache",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("Aucune donnée"),
    "noFailedConnections": MessageLookupByLibrary.simpleMessage(
      "Aucune connexion échouée",
    ),
    "noFailedDnsQueries": MessageLookupByLibrary.simpleMessage(
      "Aucune requête DNS échouée",
    ),
    "noFailedHttpRequests": MessageLookupByLibrary.simpleMessage(
      "Aucune requête HTTP échouée",
    ),
    "noHttpRequests": MessageLookupByLibrary.simpleMessage(
      "Aucune requête pour l’instant",
    ),
    "noHttpRequestsHint": MessageLookupByLibrary.simpleMessage(
      "Cette connexion est déchiffrée, et ses requêtes HTTP s’afficheront ici",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("Aucune information"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage(
      "Ne plus me le rappeler",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Aucun réseau"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Apps sans réseau"),
    "noResolve": MessageLookupByLibrary.simpleMessage("Ne pas résoudre l’IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage(
      "Ne pas résoudre le nom d’hôte",
    ),
    "noRewrittenHttpRequests": MessageLookupByLibrary.simpleMessage(
      "Aucune requête HTTP réécrite",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "nodes": MessageLookupByLibrary.simpleMessage("Nœuds"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage(
      "Cette ressource externe n’est pas un fichier texte",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Aucun"),
    "notRunning": MessageLookupByLibrary.simpleMessage("À l’arrêt"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys actuel n’est pas sélectionnable",
    ),
    "now": MessageLookupByLibrary.simpleMessage("Maintenant"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de synchronisation (minutes)",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Ajoutez un profil pour commencer",
    ),
    "nullTip": m105,
    "numberRangeTip": m106,
    "numberTip": m107,
    "obfs": MessageLookupByLibrary.simpleMessage("Obfuscation"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("Hôte d’obfuscation"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("Mode d’obfuscation"),
    "obfsParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre d’obfuscation",
    ),
    "obfsPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe d’obfuscation",
    ),
    "onDemand": MessageLookupByLibrary.simpleMessage("À la demande"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Ne compter que le trafic proxy",
    ),
    "onlyThisApp": MessageLookupByLibrary.simpleMessage("Cette app seulement"),
    "onlyThisDomain": MessageLookupByLibrary.simpleMessage(
      "Ce domaine seulement",
    ),
    "openSettings": MessageLookupByLibrary.simpleMessage(
      "Ouvrir les paramètres",
    ),
    "optional": MessageLookupByLibrary.simpleMessage("Facultatif"),
    "options": MessageLookupByLibrary.simpleMessage("Options"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("URL d\'origine"),
    "other": MessageLookupByLibrary.simpleMessage("Autre"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Autres contributeurs",
    ),
    "outbound": MessageLookupByLibrary.simpleMessage("Sortant"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("Sortie"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("IP sortante"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Mode sortant"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Remplacer la destination",
    ),
    "overrideEntries": MessageLookupByLibrary.simpleMessage(
      "Entrées de remplacement",
    ),
    "overview": MessageLookupByLibrary.simpleMessage("Aperçu"),
    "owningConnection": MessageLookupByLibrary.simpleMessage("Connexion"),
    "pacMode": MessageLookupByLibrary.simpleMessage("Mode PAC"),
    "pacScript": MessageLookupByLibrary.simpleMessage("Script PAC"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage(
      "Analyser les IP seules",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Mot de passe"),
    "paste": MessageLookupByLibrary.simpleMessage("Coller"),
    "peers": MessageLookupByLibrary.simpleMessage("Pairs"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage(
      "Choisir dans l’album",
    ),
    "pinWindow": MessageLookupByLibrary.simpleMessage("Épingler la fenêtre"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Veuillez lier un WebDAV",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un nom de script",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Veuillez importer un code QR valide",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("Plugin"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage(
      "Chiffrement du plugin",
    ),
    "pluginHost": MessageLookupByLibrary.simpleMessage("Hôte du plugin"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("Mode du plugin"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage(
      "Mot de passe du plugin",
    ),
    "pluginPath": MessageLookupByLibrary.simpleMessage("Chemin du plugin"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage(
      "Nom d’utilisateur du plugin",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Port"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un autre port",
    ),
    "portHopping": MessageLookupByLibrary.simpleMessage("Saut de port"),
    "portTip": m108,
    "portValue": m109,
    "ports": MessageLookupByLibrary.simpleMessage("Ports"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("Clé prépartagée"),
    "preferred": MessageLookupByLibrary.simpleMessage("Préféré"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("Prérequis"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur une combinaison de touches",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Aperçu"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("Résultat précédent"),
    "privateKey": MessageLookupByLibrary.simpleMessage("Clé privée"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage(
      "Phrase secrète de la clé privée",
    ),
    "process": MessageLookupByLibrary.simpleMessage("Processus"),
    "processPath": MessageLookupByLibrary.simpleMessage("Chemin du processus"),
    "processUid": m110,
    "profile": MessageLookupByLibrary.simpleMessage("Profil"),
    "profileAppliedRestartTip": MessageLookupByLibrary.simpleMessage(
      "Profile applied. Tap to restart the tunnel.",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir un intervalle valide",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez saisir l’intervalle de mise à jour automatique",
        ),
    "profileDaysLeft": m111,
    "profileExpiresIn": m112,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Le profil a été modifié. Désactiver la mise à jour automatique ?",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir le nom du profil",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "S’applique uniquement à ce profil ; tout ce qui n’est pas ajouté utilise la valeur par défaut.",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Pour ce profil seulement ; prime sur les remplacements TUN des réglages réseau.",
    ),
    "profileUpdatedAt": m113,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir une URL de profil valide",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir l’URL du profil",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Profils"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Trier les profils"),
    "project": MessageLookupByLibrary.simpleMessage("Projet"),
    "protocol": MessageLookupByLibrary.simpleMessage("Protocole"),
    "protocolParam": MessageLookupByLibrary.simpleMessage(
      "Paramètre du protocole",
    ),
    "protocolVersion": MessageLookupByLibrary.simpleMessage(
      "Version du protocole",
    ),
    "providerInUse": m114,
    "providerUrlTip": MessageLookupByLibrary.simpleMessage(
      "Seuls les fournisseurs distants sont pris en charge",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Ressources externes"),
    "proxies": MessageLookupByLibrary.simpleMessage("Proxys"),
    "proxiesCount": m115,
    "proxiesProfileLabel": m116,
    "proxiesRemovedTip": m117,
    "proxiesReplacedTip": m118,
    "proxyChains": MessageLookupByLibrary.simpleMessage("Chaîne de proxys"),
    "proxyFolderAll": MessageLookupByLibrary.simpleMessage("All"),
    "proxyFolderLeafNodes": MessageLookupByLibrary.simpleMessage("Leaf Nodes"),
    "proxyFolderNodes": MessageLookupByLibrary.simpleMessage("Nodes"),
    "proxyFolderStrategy": MessageLookupByLibrary.simpleMessage("Strategy"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Groupe de proxys"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage(
      "Le groupe de proxys est vide",
    ),
    "proxyGroupInUse": m119,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "Les groupes s’affichent ici une fois le cœur démarré",
    ),
    "proxyGroupsCount": m120,
    "proxyNode": MessageLookupByLibrary.simpleMessage("Nœud"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de proxys",
    ),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Sert uniquement à résoudre les noms des serveurs proxy.",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Les noms de serveurs proxy correspondants utilisent le serveur DNS indiqué ici plutôt que Proxy Server Nameserver.",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("Type de proxy"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("Nettoyer le cache"),
    "publicKey": MessageLookupByLibrary.simpleMessage("Clé publique"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("Noir pur"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Mode noir pur"),
    "qrcode": MessageLookupByLibrary.simpleMessage("Code QR"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Scannez un code QR pour obtenir un profil",
    ),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "Ce lien est trop long pour un code QR. Utilisez Copier le lien.",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("Actions rapides"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("Modification rapide"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("Requêtes récentes"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("Suggestions"),
    "recordType": MessageLookupByLibrary.simpleMessage("Type d’enregistrement"),
    "recvMsgX": MessageLookupByLibrary.simpleMessage("Batch receive"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Port Redir"),
    "redo": MessageLookupByLibrary.simpleMessage("Rétablir"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage(
      "Régénérer le certificat",
    ),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "Le nouveau certificat remplace l’actuel, que FlClash retire des racines de confiance de cet appareil quand il le peut. Chaque autre appareil qui fait confiance à l’actuel doit installer le nouveau.",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("Regex"),
    "regexReplace": MessageLookupByLibrary.simpleMessage(
      "Remplacement par regex",
    ),
    "relatedConnections": MessageLookupByLibrary.simpleMessage(
      "Connexions liées",
    ),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("Libérer la mémoire"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la libération de la mémoire",
    ),
    "remote": MessageLookupByLibrary.simpleMessage("Distant"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Destination distante",
    ),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage(
      "Résolution DNS distante",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Retirer"),
    "removeCertificate": MessageLookupByLibrary.simpleMessage(
      "Supprimer le certificat",
    ),
    "removeCertificateSuccess": MessageLookupByLibrary.simpleMessage(
      "Certificat supprimé",
    ),
    "rename": MessageLookupByLibrary.simpleMessage("Renommer"),
    "replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Tout remplacer"),
    "request": MessageLookupByLibrary.simpleMessage("Requête"),
    "requestBody": MessageLookupByLibrary.simpleMessage("Corps de la requête"),
    "requestBodyMock": MessageLookupByLibrary.simpleMessage(
      "Remplacement du corps de la requête",
    ),
    "requestBodyReadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire le corps de la requête",
    ),
    "requestHeaders": MessageLookupByLibrary.simpleMessage(
      "En-têtes de requête",
    ),
    "requestPath": MessageLookupByLibrary.simpleMessage("Chemin"),
    "requests": MessageLookupByLibrary.simpleMessage("Requêtes"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage(
      "Requests and updates",
    ),
    "required": MessageLookupByLibrary.simpleMessage("Obligatoire"),
    "reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "Cette page contient des modifications. Voulez-vous vraiment réinitialiser ?",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment réinitialiser ?",
    ),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Intervalle de mise à jour automatique",
    ),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "L’intervalle de mise à jour automatique doit être supérieur à 0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("Ressources"),
    "respectRules": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles",
    ),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "Respecter les règles nécessite un Proxy Server Nameserver.",
    ),
    "response": MessageLookupByLibrary.simpleMessage("Réponse"),
    "responseBody": MessageLookupByLibrary.simpleMessage("Corps de la réponse"),
    "responseBodyReadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de lire le corps de la réponse",
    ),
    "responseCode": MessageLookupByLibrary.simpleMessage("Code de réponse"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage(
      "En-têtes de réponse",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Redémarrer"),
    "restartCore": MessageLookupByLibrary.simpleMessage("Redémarrer le cœur"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment redémarrer le cœur ?",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Restaurer"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage(
      "Restaurer toutes les données",
    ),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage(
      "Restaurer uniquement les profils",
    ),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie de restauration",
    ),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage(
      "Compatible",
    ),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage("Écraser"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Restauration réussie",
    ),
    "result": MessageLookupByLibrary.simpleMessage("Résultat"),
    "retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("Adresses de route"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de route exclues",
    ),
    "routingMark": MessageLookupByLibrary.simpleMessage("Marque de routage"),
    "ru": MessageLookupByLibrary.simpleMessage("Russe"),
    "rule": MessageLookupByLibrary.simpleMessage("Règle"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique ET",
    ),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au domaine complet",
    ),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un mot-clé de domaine",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une regex de domaine",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à un suffixe de domaine",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspondance par caractères génériques ; seuls * et ? sont pris en charge",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la marque DSCP (entrant UDP tproxy uniquement)",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports de destination",
    ),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP",
    ),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond aux domaines de Geosite",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom entrant",
    ),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au port entrant",
    ),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au type entrant",
    ),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom d’utilisateur entrant ; séparez plusieurs noms par /",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP",
    ),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP ; IP-CIDR6 n’est qu’un alias",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP",
    ),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à toutes les requêtes, sans condition",
    ),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à TCP ou UDP",
    ),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique NON",
    ),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage(
      "Règle logique OU",
    ),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au nom du processus ; correspond au nom du paquet sur Android",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au nom du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au chemin complet du processus",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par regex au chemin du processus",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond par caractères génériques au chemin du processus ; seuls * et ? sont pris en charge",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au nom de rematch ; séparez plusieurs noms par /",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "Référence un jeu de règles ; nécessite rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond au code pays de l’IP source",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ASN de l’IP source",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage d’adresses IP source",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à une plage de suffixes d’IP source",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à la plage de ports source",
    ),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond vers une sous-règle ; attention aux parenthèses",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "Correspond à l’ID d’utilisateur Linux",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("La règle est vide"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "Les règles doivent former une liste YAML avec une règle par élément, par exemple - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BitTorrent en direct",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "Bloquer DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage(
      "Bloquer le bouclage du proxy",
    ),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("Bloquer QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("Bloquer STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage(
      "LAN en direct",
    ),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple et Microsoft en direct",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage(
      "Fournisseurs de règles",
    ),
    "ruleSet": MessageLookupByLibrary.simpleMessage("Jeu de règles"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles ne contient aucune entrée exploitable",
    ),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Ce fichier mrs est illisible",
    ),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "Le jeu de règles mélange des domaines et des plages d’IP : son type est indéterminable",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Cible de la règle"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "La règle doit commencer par un type pris en charge, par exemple DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("Règles"),
    "rulesCount": m121,
    "runTime": MessageLookupByLibrary.simpleMessage("Durée d’exécution"),
    "running": MessageLookupByLibrary.simpleMessage("En cours d’exécution"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Configuration d’exécution",
    ),
    "safeMode": MessageLookupByLibrary.simpleMessage("Mode sans échec"),
    "safeModeAppTitle": m122,
    "saturation": MessageLookupByLibrary.simpleMessage("Saturation"),
    "save": MessageLookupByLibrary.simpleMessage("Enregistrer"),
    "saveChanges": MessageLookupByLibrary.simpleMessage(
      "Enregistrer les modifications ?",
    ),
    "script": MessageLookupByLibrary.simpleMessage("Script"),
    "scriptDidNotReturnConfig": MessageLookupByLibrary.simpleMessage(
      "script did not return a configuration object",
    ),
    "scriptFailed": MessageLookupByLibrary.simpleMessage("Le script a échoué"),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage(
      "Défiler jusqu’à la sélection",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "seconds": MessageLookupByLibrary.simpleMessage("secondes"),
    "secondsCount": m123,
    "secretKey": MessageLookupByLibrary.simpleMessage("Clé"),
    "sectionsInEffect": m124,
    "select": MessageLookupByLibrary.simpleMessage("Sélectionner"),
    "selectAll": MessageLookupByLibrary.simpleMessage("Tout sélectionner"),
    "selectConnection": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez une connexion",
    ),
    "selectConnectionHint": MessageLookupByLibrary.simpleMessage(
      "Sa chronologie, ses requêtes HTTP et les détails de la connexion s’affichent ici",
    ),
    "selectDnsQuery": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez une requête DNS",
    ),
    "selectDnsQueryHint": MessageLookupByLibrary.simpleMessage(
      "Ses réponses, son serveur amont et les connexions liées s’affichent ici",
    ),
    "selectHttpRequest": MessageLookupByLibrary.simpleMessage(
      "Sélectionnez une requête",
    ),
    "selectHttpRequestHint": MessageLookupByLibrary.simpleMessage(
      "Sa requête, sa réponse et ses temps s’affichent ici",
    ),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner un jeu de règles",
    ),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage(
      "Veuillez sélectionner une stratégie de répartition",
    ),
    "send": MessageLookupByLibrary.simpleMessage("Envoyer"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage(
      "Envoyer depuis le téléphone",
    ),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "Importer le lien envoyé depuis le téléphone ?",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Cet appareil n\'est connecté à aucun réseau local",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "Lien d\'abonnement ou lien de partage de proxy",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "Envoyé. Confirmez l\'importation sur l\'autre appareil.",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "Envoyer un lien à FlClash",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Pour recevoir un lien depuis le téléphone, FlClash a besoin de l\'autorisation Appareils à proximité, qui lui donne accès au réseau local. Activez-la dans les paramètres de l\'application.",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "Scannez le code avec l\'appareil photo du téléphone, puis collez le lien dans la page qui s\'ouvre. Les deux appareils doivent être sur le même réseau.",
    ),
    "sendMsgX": MessageLookupByLibrary.simpleMessage("Batch send"),
    "server": MessageLookupByLibrary.simpleMessage("Serveur"),
    "serviceAbnormalCount": m125,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage(
      "Tout est disponible",
    ),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("Disponible"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("Bloqué"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("Tout vérifier"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage(
      "Bientôt disponible",
    ),
    "serviceDidNotStart": MessageLookupByLibrary.simpleMessage(
      "The service did not start",
    ),
    "serviceDidNotStop": MessageLookupByLibrary.simpleMessage(
      "The service did not stop",
    ),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage(
      "FAI non autorisé",
    ),
    "serviceFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la vérification",
    ),
    "serviceManage": MessageLookupByLibrary.simpleMessage("Gérer les services"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage(
      "Contenus originaux uniquement",
    ),
    "servicePending": MessageLookupByLibrary.simpleMessage("Non vérifié"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage(
      "Accès restreint",
    ),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage(
      "Affiché sur le tableau de bord",
    ),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("État des services"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("Indisponible"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage(
      "Région non prise en charge",
    ),
    "settingEntries": MessageLookupByLibrary.simpleMessage("réglages"),
    "settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "settingsCount": m126,
    "shareLinkUnreadable": m127,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage(
      "Aucun proxy n’a pu être lu dans les liens",
    ),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "Scannez avec FlClash sur un autre appareil pour importer ce profil.",
    ),
    "show": MessageLookupByLibrary.simpleMessage("Afficher"),
    "showEnvBanner": MessageLookupByLibrary.simpleMessage(
      "Show environment watermark",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("Réduire"),
    "showMore": MessageLookupByLibrary.simpleMessage("Développer"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "Bouton Arrêter dans la notification",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage(
      "Afficher le mot de passe",
    ),
    "sidebar": MessageLookupByLibrary.simpleMessage("Barre latérale"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage(
      "Lancement silencieux",
    ),
    "singleImport": MessageLookupByLibrary.simpleMessage("Importation unique"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "Saisissez un seul lien ici ; pour en modifier plusieurs, utilisez la modification rapide de la liste",
    ),
    "singleValueTip": m128,
    "size": MessageLookupByLibrary.simpleMessage("Taille"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Ignorer la vérification du certificat",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Domaines ignorés"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses de destination ignorées",
    ),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage(
      "Ignorer la vérification du certificat serveur",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Adresses sources ignorées",
    ),
    "skipVerifyHostname": MessageLookupByLibrary.simpleMessage(
      "Hôtes sans vérification de certificat",
    ),
    "slide": MessageLookupByLibrary.simpleMessage("Glissement"),
    "sliders": MessageLookupByLibrary.simpleMessage("Curseurs"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("Protocoles"),
    "sniffer": MessageLookupByLibrary.simpleMessage("Sniffer"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Port SOCKS"),
    "softStyle": MessageLookupByLibrary.simpleMessage("Doux"),
    "sort": MessageLookupByLibrary.simpleMessage("Trier"),
    "source": MessageLookupByLibrary.simpleMessage("Source"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP source"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Proxy spécial"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Règles spéciales"),
    "spectrum": MessageLookupByLibrary.simpleMessage("Spectre"),
    "speed": MessageLookupByLibrary.simpleMessage("Débit"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage(
      "Statistiques de débit",
    ),
    "spillOutsideDirectory": m129,
    "splitStrategy": MessageLookupByLibrary.simpleMessage(
      "Stratégie de répartition",
    ),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage(
      "La stratégie de répartition ne peut pas être vide",
    ),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("Les SSID sont vides"),
    "stackMode": MessageLookupByLibrary.simpleMessage("Mode de pile"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("Trace de pile"),
    "standard": MessageLookupByLibrary.simpleMessage("Standard"),
    "start": MessageLookupByLibrary.simpleMessage("Démarrer"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("Partir de zéro"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Démarrage du VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage(
      "Démarrage et arrière-plan",
    ),
    "status": MessageLookupByLibrary.simpleMessage("État"),
    "statusCode": MessageLookupByLibrary.simpleMessage("Code d’état"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Si DNS est désactivé, le DNS du système est utilisé.",
    ),
    "stop": MessageLookupByLibrary.simpleMessage("Arrêter"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("Arrêter"),
    "stopUpdateDownloadDesc": MessageLookupByLibrary.simpleMessage(
      "Ce qui est déjà téléchargé est supprimé",
    ),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage(
      "Arrêter le téléchargement de la mise à jour ?",
    ),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Arrêt du VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("Stratégie"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("Route stricte"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Avec IPv6 désactivé, la route stricte bloque aussi les connexions IPv6 de cet appareil.",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Style"),
    "submit": MessageLookupByLibrary.simpleMessage("Valider"),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage(
      "Infos d’abonnement",
    ),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Saisissez votre mot de passe pour sudo",
    ),
    "suspended": MessageLookupByLibrary.simpleMessage("Suspendu…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("Changer de profil"),
    "sync": MessageLookupByLibrary.simpleMessage("Synchroniser"),
    "system": MessageLookupByLibrary.simpleMessage("Système"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Apps système"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Proxy système"),
    "tab": MessageLookupByLibrary.simpleMessage("Onglet"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage(
      "Animation des onglets",
    ),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage(
      "Appuyez sur l’icône pour réessayer",
    ),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage(
      "Appuyez pour autoriser",
    ),
    "target": MessageLookupByLibrary.simpleMessage("Cible"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP simultané"),
    "testInterval": MessageLookupByLibrary.simpleMessage("Intervalle de test"),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL de test"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage(
      "Tester à l’utilisation",
    ),
    "textScale": MessageLookupByLibrary.simpleMessage("Taille du texte"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage(
      "Le texte de l’app ressemblera à ceci",
    ),
    "theme": MessageLookupByLibrary.simpleMessage("Thème"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Couleur du thème"),
    "themeMode": MessageLookupByLibrary.simpleMessage("Mode du thème"),
    "tight": MessageLookupByLibrary.simpleMessage("Serrée"),
    "time": MessageLookupByLibrary.simpleMessage("Heure"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage(
      "Time to first byte",
    ),
    "timeline": MessageLookupByLibrary.simpleMessage("Chronologie"),
    "timeout": MessageLookupByLibrary.simpleMessage("Expiré"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("Teinté"),
    "tip": MessageLookupByLibrary.simpleMessage("Astuce"),
    "toggle": MessageLookupByLibrary.simpleMessage("Basculer"),
    "tolerance": MessageLookupByLibrary.simpleMessage("Tolérance"),
    "tools": MessageLookupByLibrary.simpleMessage("Outils"),
    "torch": MessageLookupByLibrary.simpleMessage("Lampe torche"),
    "total": MessageLookupByLibrary.simpleMessage("Total"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("Reçu"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Trafic total"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("Envoyé"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Port TProxy"),
    "traffic": MessageLookupByLibrary.simpleMessage("Trafic"),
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
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "transport": MessageLookupByLibrary.simpleMessage("Transport"),
    "transportHeaders": m133,
    "trustCertificate": MessageLookupByLibrary.simpleMessage(
      "Trust certificate",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("TUN"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "TUN n’a pas pu être autorisé et a donc été désactivé.",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "TUN ne fonctionne qu’en mode administrateur.",
    ),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "Les entrées ajoutées remplacent celles de tous les profils ; celles d’un profil personnalisé priment.",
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
    "turnOff": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "turnOn": MessageLookupByLibrary.simpleMessage("Activer"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("Mode de relais UDP"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("Délai UDP"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Le délai UDP est en secondes et ne fonctionne qu’avec les piles gvisor, system et mixed.",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("Ultra"),
    "undo": MessageLookupByLibrary.simpleMessage("Annuler"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("Délai unifié"),
    "unknown": MessageLookupByLibrary.simpleMessage("Inconnu"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau inconnue",
    ),
    "unmaximize": MessageLookupByLibrary.simpleMessage("Restaurer"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Sans nom"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage(
      "Désépingler la fenêtre",
    ),
    "update": MessageLookupByLibrary.simpleMessage("Mettre à jour"),
    "updateChannel": MessageLookupByLibrary.simpleMessage(
      "Canal de mise à jour",
    ),
    "updateChannelPre": MessageLookupByLibrary.simpleMessage("Préversion"),
    "updateChannelStable": MessageLookupByLibrary.simpleMessage("Stable"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible de télécharger la mise à jour.",
    ),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "Téléchargement de la mise à jour lancé. Suivez la progression sur le tableau de bord.",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage(
      "Test de téléchargement de mise à jour",
    ),
    "updateFailed": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour",
    ),
    "updateFileMissing": MessageLookupByLibrary.simpleMessage(
      "La publication ne contient pas le fichier de mise à jour. Téléchargez-le depuis la page de publication.",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'installer la mise à jour. Vous pouvez la télécharger depuis la page de publication.",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage(
      "La mise à jour téléchargée n\'a pas pu être vérifiée.",
    ),
    "updateReady": MessageLookupByLibrary.simpleMessage("Mise à jour prête"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage(
      "La mise à jour est téléchargée. Touchez pour l’installer.",
    ),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "FlClash se ferme pour installer la mise à jour et se rouvre une fois terminée.",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("Envoi"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage(
      "Bande passante d’envoi",
    ),
    "upstream": MessageLookupByLibrary.simpleMessage("Serveur amont"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("Réécriture d’URL"),
    "urlTip": m137,
    "useHosts": MessageLookupByLibrary.simpleMessage("Utiliser hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Utiliser les hosts du système",
    ),
    "usedShort": MessageLookupByLibrary.simpleMessage("utilisé"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("Trafic utilisé"),
    "userAgent": MessageLookupByLibrary.simpleMessage("User-Agent"),
    "username": MessageLookupByLibrary.simpleMessage("Nom d’utilisateur"),
    "validUntil": m138,
    "value": MessageLookupByLibrary.simpleMessage("Valeur"),
    "view": MessageLookupByLibrary.simpleMessage("Afficher"),
    "viewAll": MessageLookupByLibrary.simpleMessage("Tout afficher"),
    "viewHttp": MessageLookupByLibrary.simpleMessage("Voir le HTTP"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("IPv4 virtuelle"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("Vif"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "La configuration liée au VPN a changé. Appuyez pour redémarrer",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "L\'autorisation VPN n\'a pas été accordée, le VPN n\'a donc pas démarré. Un VPN permanent défini pour une autre application l\'empêche aussi.",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "Le service VPN n\'a pas pu démarrer.",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Configuration WebDAV",
    ),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("Mode liste blanche"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système",
    ),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Écrire dans le système n’a aucun effet sur Android.",
    ),
    "yearsAgo": m139,
    "yearsAgoShort": m140,
    "yes": MessageLookupByLibrary.simpleMessage("Oui"),
    "zhCN": MessageLookupByLibrary.simpleMessage("Chinois simplifié"),
  };
}
