'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "1685341d502364f3f62f1c2c432ddae9",
"assets/AssetManifest.bin.json": "af2db984473d03dc51ea7e2aa9df7787",
"assets/AssetManifest.json": "5f313e1462492f2e41ed94d40b8332d7",
"assets/assets/1.png": "011a033c9d8e873a0759322bcba4345c",
"assets/assets/54960780.png": "87829afc29dcbcc9eb5f486f225c6d1b",
"assets/assets/about.png": "b1750d5f695107188eb7b7fa68797524",
"assets/assets/add-contact.png": "4ef8688d7728a31adaa750489ba5c249",
"assets/assets/alan-logo-icon-white.svg": "9de0856cab56773103a52353bea85e6d",
"assets/assets/alarm.png": "b563208d5bfc55a01f49ac3673c56ee3",
"assets/assets/ambulance.png": "367412e0c712156093f7dd77ded4a138",
"assets/assets/army.png": "230727250ec288c8a8fe9859781141c6",
"assets/assets/bg-spy.jpg": "2d2af16a2ea29520239151d5c7a40da9",
"assets/assets/bg-top.png": "2f9f06cb525cf62dea863e184dccfa5e",
"assets/assets/bk_women.png": "28e48a7fa3c2e771b33426a16f9bf6f2",
"assets/assets/blossoms.json": "fdf70b13ca20bc37810daed2972a5e72",
"assets/assets/bus-stop.png": "a689f60fcdb81e0fd4aa41e8c16b117b",
"assets/assets/call.png": "ea25528697074d64fa9698863146ac7f",
"assets/assets/camera.png": "c6d6709c0f7b4512bd11bf8a42fe7233",
"assets/assets/card.png": "e0ae60983185f4c2d787a01cfa73f0da",
"assets/assets/contact.png": "f9c2d98118e33a97f393bfe54d3e8922",
"assets/assets/emergency.mp3": "2ef4c47d74d50c6fc88e4d623cc1093d",
"assets/assets/ezgif.com-gif-maker.png": "09f99dd0b922140e3c3409d2282ab223",
"assets/assets/flame.png": "1b744b858fcdfbd01c79888ae4e1548a",
"assets/assets/home.png": "83984123aa217ea30308a6d8456f64b7",
"assets/assets/hospital.png": "ab8c0791365e32d86509cc489da286ff",
"assets/assets/icons/alert1.png": "f02ab5f09e8353c06cbdc8851b78899f",
"assets/assets/icons/announcement.png": "f70e9c392ff05b74183ee96e85319933",
"assets/assets/icons/book.png": "2af32a6d4b4c297d25e2eb2309faca3b",
"assets/assets/icons/files.png": "49b641b6dd248ef36e45b21c7b80df70",
"assets/assets/icons/notes.png": "52bf0d4693b8cc714b50afc87dd57294",
"assets/assets/icons/phone.png": "bf637fdc4ee33c638d052f07f40e8bac",
"assets/assets/icons/sos_icon1.png": "80ed46b4dbabc3e184e165692f808a63",
"assets/assets/indian.png": "e6b1d7753ac2f85878eb84279be51fec",
"assets/assets/info.png": "a45b11e0a5bc3b45c1ba001b32b156ff",
"assets/assets/information.png": "c2cff8791ca8b5bbcd64faa04cd15bff",
"assets/assets/liveloc.png": "60c16c000aa45f56ed5c28ca9f214797",
"assets/assets/logo.png": "9ec59f982442330feae4ac918e179466",
"assets/assets/mapImage.jpg": "5e48c9b2e598bfb0bce6f7d20eadcad2",
"assets/assets/metro.png": "5772a2a419b46d95e409bb4e5f1978cf",
"assets/assets/ola.png": "5a597e3cc463511d52c72721e61555c3",
"assets/assets/pharmacy.png": "c5d1fd8e2b643918a7bb29cac83958d4",
"assets/assets/phone_red.png": "f03396a53f7b645d7e2b493b81b36c2d",
"assets/assets/pin.png": "49bac3fae91e135740b9dd32b8344698",
"assets/assets/police-badge.png": "e67ce9fa687751e72b28f778ef470bf4",
"assets/assets/rapido.png": "b564c5aa79b0793fd89f6284b748b187",
"assets/assets/reading.json": "d3fbdc3bd0acfa5bbf87b1899423d9b8",
"assets/assets/route.jpg": "759bfbaaa56fe2c7694ecfde943c0a36",
"assets/assets/routes.json": "2870f963d20a11b37cf080f178d25f40",
"assets/assets/scream.png": "42135618a2ceeb5eb0be32f3ee654c3c",
"assets/assets/self.png": "c9139277553b8ed26009f50d91cc71c9",
"assets/assets/settings.png": "67899f8ec12a8f715589744d1de4ede8",
"assets/assets/shake.png": "d49698a14d84cb5e6912503c4049d323",
"assets/assets/share.png": "1894418ad6335e879c49cc809ebb7c5a",
"assets/assets/siren.png": "ff0a1363dbf895ed7bb063bdbf778378",
"assets/assets/spy.png": "4cd3ed9ad6d8b5c49f84168d5ceb6751",
"assets/assets/uber.png": "d01416812100945414a07796a2078d71",
"assets/assets/un.png": "86e8c0ce5087cca854e96f9509361e76",
"assets/assets/user.png": "5405d77c51fb46a0cbf26cb96fe4da4d",
"assets/assets/women.jpg": "8904b8ac29c962820ecfe1cbcce039a8",
"assets/assets/women.png": "1cd37abc62c8df6f27ca3ac781c12e58",
"assets/assets/wosafe_logo.png": "ce7d5f0a9a5276ae8837af575d384361",
"assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"assets/fonts/MaterialIcons-Regular.otf": "7927b608d9e417148c52fc4429140d6f",
"assets/NOTICES": "b46d3d06c88f1ab6de8350dd078d18fa",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/packages/fluttertoast/assets/toastify.css": "a85675050054f179444bc5ad70ffc635",
"assets/packages/fluttertoast/assets/toastify.js": "56e2c9cedd97f10e7e5f1cebd85d53e3",
"assets/packages/flutter_inappwebview/assets/t_rex_runner/t-rex.css": "5a8d0222407e388155d7d1395a75d5b9",
"assets/packages/flutter_inappwebview/assets/t_rex_runner/t-rex.html": "16911fcc170c8af1c5457940bd0bf055",
"assets/packages/flutter_inappwebview_web/assets/web/web_support.js": "ffd063c5ddbbe185f778e7e41fdceb31",
"assets/packages/wakelock_plus/assets/no_sleep.js": "7748a45cd593f33280669b29c2c8919a",
"assets/packages/youtube_player_flutter/assets/speedometer.webp": "50448630e948b5b3998ae5a5d112622b",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"canvaskit/canvaskit.js": "140ccb7d34d0a55065fbd422b843add6",
"canvaskit/canvaskit.js.symbols": "58832fbed59e00d2190aa295c4d70360",
"canvaskit/canvaskit.wasm": "07b9f5853202304d3b0749d9306573cc",
"canvaskit/chromium/canvaskit.js": "5e27aae346eee469027c80af0751d53d",
"canvaskit/chromium/canvaskit.js.symbols": "193deaca1a1424049326d4a91ad1d88d",
"canvaskit/chromium/canvaskit.wasm": "24c77e750a7fa6d474198905249ff506",
"canvaskit/skwasm.js": "1ef3ea3a0fec4569e5d531da25f34095",
"canvaskit/skwasm.js.symbols": "0088242d10d7e7d6d2649d1fe1bda7c1",
"canvaskit/skwasm.wasm": "264db41426307cfc7fa44b95a7772109",
"canvaskit/skwasm_heavy.js": "413f5b2b2d9345f37de148e2544f584f",
"canvaskit/skwasm_heavy.js.symbols": "3c01ec03b5de6d62c34e17014d1decd3",
"canvaskit/skwasm_heavy.wasm": "8034ad26ba2485dab2fd49bdd786837b",
"favicon.png": "5dcef449791fa27946b3d35ad8803796",
"flutter.js": "888483df48293866f9f41d3d9274a779",
"flutter_bootstrap.js": "d093cda0d12e9f66026f50b014e33506",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"index.html": "533b4ea0efd78e56b7a25f65f3b4a2cc",
"/": "533b4ea0efd78e56b7a25f65f3b4a2cc",
"main.dart.js": "ca1bfb7323c202ee9f909324ca5807d9",
"manifest.json": "967a08701b4e5448671260ba1b0e8772",
"version.json": "84834a25bdeba9cf1d008739129daa89"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
