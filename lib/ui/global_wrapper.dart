import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:teraschool/model/model.dart';
import 'package:universal_web/js_interop.dart';
import 'package:universal_web/web.dart' as web; // Use package:web

import '../controller/controllers.dart';
import '../reference/reference.dart';

class GlobalWrapper extends StatefulWidget {
  final Widget child;
  const GlobalWrapper({super.key, required this.child});

  @override
  State<GlobalWrapper> createState() => _GlobalWrapperState();
}

class _GlobalWrapperState extends State<GlobalWrapper> {
  Rxn<UserModel> user = Get.find<UserController>().userData;
  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();
  final SettingController settingController = Get.find<SettingController>();

  @override
  void initState() {
    super.initState();
    // Update title, favicon, and manifest when the widget initializes
    if (kIsWeb) {
      if (settingController.generalSettings.value != null) {
        _updatePageTitleFaviconAndManifest();
      }
      // Listen to schoolSetting changes
      ever(settingController.generalSettings, (_) => _updatePageTitleFaviconAndManifest());
    }
  }

  void _updatePageTitleFaviconAndManifest() {
    final name = settingController.generalSettings.value?.name ?? ' ';
    final faviconUrl = settingController.generalSettings.value?.logo ?? '';
    final metaDescription = settingController.generalSettings.value?.description ?? '';

    // Update page title
    web.document.title = name;

    // Update favicon
    var favicon = web.document.querySelector("link[rel~='icon']") as web.HTMLLinkElement?;
    if (favicon == null) {
      favicon = web.document.createElement('link') as web.HTMLLinkElement;
      favicon.rel = 'icon';
      favicon.type = 'image/x-icon';
      web.document.head?.append(favicon); // Non-nullable append
    }
    favicon.href = faviconUrl;

    // Update meta description
    var meta = web.document.querySelector("meta[name='description']") as web.HTMLMetaElement?;
    if (meta == null) {
      meta = web.document.createElement('meta') as web.HTMLMetaElement;
      meta.name = 'description';
      web.document.head?.append(meta); // Non-nullable append
    }
    meta.content = metaDescription;

    // Update manifest dynamically (JavaScript only)
    _updateManifest(name, faviconUrl, metaDescription);
  }

  void _updateManifest(String name, String iconUrl, String description) {
    // Define the dynamic manifest content
    final manifest = {
      'name': name,
      'short_name': name,
      'start_url': '.',
      'display': 'standalone',
      'background_color': '#0175C2',
      'theme_color': '#0175C2',
      'description': description,
      'orientation': 'portrait-primary',
      'prefer_related_applications': false,
      'icons': [
        {
          'src': iconUrl.isNotEmpty ? iconUrl : 'icons/Icon-512.png',
          'sizes': '512x512',
          'type': 'image/png',
        },
        {
          'src': iconUrl.isNotEmpty ? iconUrl : 'icons/Icon-192.png',
          'sizes': '192x192',
          'type': 'image/png',
        },
      ],
    };

    // Convert manifest to JSON string
    final manifestJson = jsonEncode(manifest);

    try {
      // Create a Blob with the manifest content
      final blobParts = <JSAny>[manifestJson as JSAny].toJS;
      final blob = web.Blob(
        blobParts,
        web.BlobPropertyBag(type: 'application/json'),
      );

      // Create a Blob URL
      final manifestUrl = web.URL.createObjectURL(blob);

      // Update or create the manifest link in the DOM
      var manifestLink = web.document.querySelector("link[rel='manifest']") as web.HTMLLinkElement?;
      if (manifestLink == null) {
        manifestLink = web.document.createElement('link') as web.HTMLLinkElement;
        manifestLink.rel = 'manifest';
        web.document.head?.append(manifestLink); // Non-nullable append
      }
      manifestLink.href = manifestUrl;
    } catch (e) {
      debugPrint('Failed to update manifest: $e (possibly Wasm environment)');
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
