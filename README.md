<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/banner-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/banner-light.svg">
  <img alt="Miroir iPhone, retransmission filaire USB-C pour macOS Apple Silicon" src="docs/banner-light.svg" width="960">
</picture>

# Miroir iPhone

Cette application macOS affiche l'écran d'un iPhone connecté par câble USB-C, sans Wi-Fi ni AirPlay. Elle lit le flux vidéo muxé fourni par CoreMediaIO et l'envoie directement au GPU via `AVSampleBufferDisplayLayer`.

## Ce que fait l'application

Une fois l'iPhone branché et déverrouillé, la fenêtre affiche son écran en temps réel et regroupe les commandes dans une barre flottante qui s'efface pendant le visionnage.

- Détecte automatiquement les iPhone et iPad connectés en USB-C en excluant AirPlay, Bluetooth, Continuity Camera et les webcams classiques.
- Bascule entre plusieurs appareils USB depuis le sélecteur de la barre flottante.
- Affiche la résolution active et la cadence d'images mesurée chaque seconde.
- Pivote l'image par quarts de tour et ajuste la taille de la fenêtre au ratio courant.
- Restitue le son de l'iPhone via CoreAudio avec un réglage de volume, coupé par défaut à l'ouverture.
- Enregistre des captures d'écran PNG dans `~/Pictures/Miroir iPhone` et les copie dans le presse-papiers.
- Épingle la fenêtre au-dessus des autres applications à la demande.

## Prérequis

Pour compiler et utiliser l'application sur votre Mac, réunissez les éléments suivants.

- macOS 14 Sonoma ou version ultérieure sur Mac Apple Silicon, architecture `arm64`.
- Xcode Command Line Tools avec Swift 6.
- Un câble USB-C ou USB-C vers Lightning prenant en charge le transfert de données.
- L'autorisation **Appareil photo** accordée à **Miroir iPhone** dans **Réglages Système > Confidentialité et sécurité > Appareil photo**.

## Compilation et installation

Clonez le dépôt puis lancez le script d'assemblage.

```bash
git clone https://github.com/Saa-my/miroir-iphone.git
cd miroir-iphone
./scripts/build-app.sh
```

Le script `scripts/build-app.sh` exécute quatre étapes.

1. Compile la cible `iPhoneMirrorApp` en mode release avec Swift Package Manager.
2. Génère l'icône `AppIcon.icns` à l'aide de `scripts/generate-icon.swift`.
3. Assemble `dist/Miroir iPhone.app`, vérifie `Info.plist` avec `plutil -lint`, puis applique une signature ad-hoc avec `codesign --force --deep --sign -`.
4. Copie le bundle dans `~/Applications/Miroir iPhone.app` lorsque ce dossier est accessible en écriture.

Ouvrez ensuite l'application depuis le Finder ou depuis le terminal.

```bash
open ~/Applications/"Miroir iPhone.app"
```

## Première connexion

Suivez ces quatre étapes lors du premier lancement.

1. Ouvrez **Miroir iPhone** depuis `~/Applications` ou `dist/Miroir iPhone.app`.
2. Validez la demande d'accès à l'appareil photo affichée par macOS. Le système expose les écrans iOS branchés en USB comme des périphériques vidéo.
3. Branchez l'iPhone au Mac avec le câble USB-C puis déverrouillez l'appareil.
4. Touchez **Faire confiance** sur l'iPhone si l'invite système apparaît. Le flux vidéo démarre dès que la connexion USB est prête.

## Raccourcis clavier

Toutes les commandes du menu **Miroir** répondent aux raccourcis suivants.

| Raccourci | Commande | Action |
| --- | --- | --- |
| `Cmd+R` | Pivoter de 90° | Fait pivoter l'image de 90 degrés dans le sens horaire. |
| `Cmd+0` | Ajuster la fenêtre | Redimensionne la fenêtre au ratio de l'écran affiché. |
| `Cmd+M` | Activer ou couper le son | Active ou coupe la restitution audio de l'iPhone. |
| `Cmd+T` | Toujours au premier plan | Maintient la fenêtre au-dessus des autres fenêtres. |
| `Cmd+S` | Capture d'écran | Enregistre une image PNG et la copie dans le presse-papiers pendant la diffusion. |
| `Cmd+Shift+R` | Rechercher un iPhone | Relance la détection des appareils USB ou réessaie après une erreur. |

## Architecture et latence

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/pipeline-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/pipeline-light.svg">
  <img alt="Pipeline vidéo zéro copie de l'iPhone en USB-C jusqu'à AVSampleBufferDisplayLayer" src="docs/pipeline-light.svg" width="960">
</picture>

Le paquet Swift défini dans `Package.swift` sépare la logique métier de l'interface macOS en deux cibles.

- `MirrorCore` regroupe les types du domaine `DeviceID`, `MirrorDevice`, `VideoAspect` et `DisplayPreferences`, la machine à états pure `MirrorReducer`, le calcul de géométrie `WindowGeometry` et l'adaptateur `SampleBufferDisplay`. Ce module n'importe ni AppKit ni SwiftUI.
- `iPhoneMirrorApp` réunit le pont `CoreMediaIOBridge`, le moteur de capture `CaptureEngine`, le contrôleur `@Observable` `MirrorController` et les vues SwiftUI `MirrorRootView` et `ControlOverlayBar`.

Au démarrage, `CoreMediaIOBridge.enableScreenCaptureDevices()` active `kCMIOHardwarePropertyAllowScreenCaptureDevices` sur l'objet système CoreMediaIO. macOS publie alors les flux vidéo muxés des appareils iOS relayés par `usbmuxd` dans `AVCaptureDevice.DiscoverySession`.

Pour éviter les copies mémoire inutiles, `CaptureEngine` règle `AVCaptureVideoDataOutput.videoSettings` sur `nil` et `alwaysDiscardsLateVideoFrames` sur `true`, avec une file `DispatchQueue` configurée en QoS `userInteractive`. Le moteur conserve ainsi le format de pixels natif sans conversion couleur sur le CPU.

À chaque trame reçue, `SampleBufferDisplay.enqueueImmediate` crée une copie légère du `CMSampleBuffer` qui réutilise le même tampon de pixels, ajoute l'attribut `kCMSampleAttachmentKey_DisplayImmediately`, puis l'envoie à `AVSampleBufferDisplayLayer` via `AVSampleBufferVideoRenderer`. Le GPU affiche chaque image dès son arrivée sans attendre son horodatage de présentation.

La sortie audio `AVCaptureAudioPreviewOutput` fonctionne en parallèle sur la même `AVCaptureSession`. L'encodage PNG via `CIContext` et `CGImageDestination` ne s'exécute qu'au moment où vous déclenchez `Cmd+S`.

## Tests

Exécutez la suite Swift Testing depuis la racine du dépôt.

```bash
swift test
```

Les 9 tests de `Tests/MirrorCoreTests/MirrorCoreTests.swift` vérifient les comportements suivants.

- Le nettoyage et le rejet des chaînes vides dans `DeviceID`.
- L'acceptation d'un iPhone USB direct dans `MirrorDevice.parseWiredUSB`.
- L'acceptation d'un appareil muxé DAL dont `transportType` vaut `0`.
- Le rejet d'AirPlay, Bluetooth, Bluetooth LE, Continuity Camera, des webcams non muxées et des identifiants vides.
- La validation des dimensions et les rotations par quarts de tour dans `VideoAspect`.
- L'ajustement de fenêtre `WindowGeometry.fittedSize` en portrait, en paysage et sur petit écran.
- Le cycle complet de `MirrorReducer`, des permissions système jusqu'à la reconnexion et aux erreurs.
- L'activation réelle de `kCMIOHardwarePropertyAllowScreenCaptureDevices` sur CoreMediaIO.
- La préparation d'une trame vidéo immédiate et son rendu sur `AVSampleBufferDisplayLayer` via `SampleBufferDisplay.enqueueImmediate`.

## Licence

Distribué sous licence MIT. Consultez [LICENSE](LICENSE) pour le texte complet.
