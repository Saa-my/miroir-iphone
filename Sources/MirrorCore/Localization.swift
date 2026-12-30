import Foundation

public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case english = "en"
    case french = "fr"
    case spanish = "es"
    case german = "de"
    case italian = "it"
    case portuguese = "pt"
    case japanese = "ja"
    case simplifiedChinese = "zh-Hans"

    public var id: String { rawValue }

    public var nativeName: String {
        switch self {
        case .english: "English"
        case .french: "Français"
        case .spanish: "Español"
        case .german: "Deutsch"
        case .italian: "Italiano"
        case .portuguese: "Português"
        case .japanese: "日本語"
        case .simplifiedChinese: "简体中文"
        }
    }

    public static func resolve(preferredLanguages: [String]) -> AppLanguage {
        for rawTag in preferredLanguages {
            let tag = rawTag
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "_", with: "-")
                .lowercased()
            guard !tag.isEmpty else { continue }

            if matches(tag, prefix: "en") { return .english }
            if matches(tag, prefix: "fr") { return .french }
            if matches(tag, prefix: "es") { return .spanish }
            if matches(tag, prefix: "de") { return .german }
            if matches(tag, prefix: "it") { return .italian }
            if matches(tag, prefix: "pt") { return .portuguese }
            if matches(tag, prefix: "ja") { return .japanese }
            if matches(tag, prefix: "zh-hans")
                || matches(tag, prefix: "zh-cn")
                || matches(tag, prefix: "zh-sg")
                || matches(tag, prefix: "zh")
            {
                return .simplifiedChinese
            }
        }
        return .english
    }

    private static func matches(_ normalizedTag: String, prefix: String) -> Bool {
        normalizedTag == prefix || normalizedTag.hasPrefix("\(prefix)-")
    }
}

public enum LanguageSelection: Equatable, Sendable {
    case system
    case explicit(AppLanguage)

    private static let systemStorageValue = "system"

    public var storageValue: String {
        switch self {
        case .system:
            Self.systemStorageValue
        case .explicit(let language):
            language.rawValue
        }
    }

    public init(storageValue: String?) {
        guard let raw = storageValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !raw.isEmpty,
              raw != Self.systemStorageValue,
              let language = AppLanguage(rawValue: raw)
        else {
            self = .system
            return
        }
        self = .explicit(language)
    }

    public func resolved(preferredLanguages: [String]) -> AppLanguage {
        switch self {
        case .system:
            AppLanguage.resolve(preferredLanguages: preferredLanguages)
        case .explicit(let language):
            language
        }
    }
}

public enum AppStringKey: String, CaseIterable, Sendable {
    case appName
    case menuMirror
    case menuRotate90
    case menuFitWindow
    case menuUnmuteAudio
    case menuMuteAudio
    case menuAlwaysOnTop
    case menuDisableAlwaysOnTop
    case menuScreenshot
    case menuScanForIPhone
    case menuLanguage
    case languageSystemDefault

    case overlayUSBCConnectionAccessibility
    case overlaySwitchUSBDeviceHelp
    case overlayRotateHelp
    case overlayFitWindowAccessibility
    case overlayFitWindowHelp
    case overlayUnmuteAudioHelp
    case overlayMuteAudioHelp
    case overlayAudioVolume
    case overlayAlwaysOnTopHelp
    case overlayTakeScreenshotAccessibility
    case overlayScreenshotHelp

    case toastScreenshotSaved
    case toastRevealButton
    case toastRevealHelp

    case waitingTitle
    case waitingSubtitle
    case waitingStep1
    case waitingStep2
    case waitingStep3
    case waitingScanButton
    case waitingScanHelp

    case connectingSubtitle

    case permissionTitleRequesting
    case permissionTitleRequired
    case permissionOpenSettingsButton
    case permissionRecheckButton
    case permissionExplanationNotDetermined
    case permissionExplanationDenied
    case permissionExplanationRestricted
    case permissionExplanationAuthorized

    case errorRetryButton
    case errorTitlePermissionDenied
    case errorTitleDeviceUnavailable
    case errorTitleSessionSetupFailed
    case errorTitleSessionRuntime
    case errorTitleScreenshotFailed
    case errorScreenshotGeneric

    case captureErrorEngineUnavailable
    case captureErrorNoActiveStream
    case captureErrorScreenshotSuperseded
    case captureErrorUnexpectedSession
    case captureErrorAddInputFailed
    case captureErrorAddOutputFailed
    case captureErrorScreenshotCancelled
    case captureErrorFrameUnavailable
    case captureErrorFrameConversionFailed
    case captureErrorPNGPrepFailed
    case captureErrorPNGEncodeFailed
}

public enum LocalizedStrings {
    public static func text(_ key: AppStringKey, language: AppLanguage) -> String {
        switch language {
        case .english: english(key)
        case .french: french(key)
        case .spanish: spanish(key)
        case .german: german(key)
        case .italian: italian(key)
        case .portuguese: portuguese(key)
        case .japanese: japanese(key)
        case .simplifiedChinese: simplifiedChinese(key)
        }
    }

    public static func connectingTitle(deviceName: String, language: AppLanguage) -> String {
        switch language {
        case .english: "Connecting to \(deviceName)..."
        case .french: "Connexion à \(deviceName)…"
        case .spanish: "Conectando a \(deviceName)..."
        case .german: "Verbindung mit \(deviceName)..."
        case .italian: "Connessione a \(deviceName)..."
        case .portuguese: "Conectando a \(deviceName)..."
        case .japanese: "\(deviceName)に接続中…"
        case .simplifiedChinese: "正在连接到 \(deviceName)…"
        }
    }

    public static func devicePickerAccessibility(deviceName: String, language: AppLanguage) -> String {
        switch language {
        case .english: "Connected device: \(deviceName). Choose another USB device"
        case .french: "Appareil connecté : \(deviceName). Choisir un autre appareil USB"
        case .spanish: "Dispositivo conectado: \(deviceName). Elegir otro dispositivo USB"
        case .german: "Verbundenes Gerät: \(deviceName). Anderes USB-Gerät auswählen"
        case .italian: "Dispositivo connesso: \(deviceName). Scegli un altro dispositivo USB"
        case .portuguese: "Dispositivo conectado: \(deviceName). Escolher outro dispositivo USB"
        case .japanese: "接続中のデバイス：\(deviceName)。別のUSBデバイスを選択"
        case .simplifiedChinese: "已连接设备：\(deviceName)。选择其他 USB 设备"
        }
    }

    public static func coreMediaIODenied(status: Int32, language: AppLanguage) -> String {
        switch language {
        case .english: "CoreMediaIO refused to enable USB screen devices (code \(status))."
        case .french: "CoreMediaIO a refusé l'activation des écrans USB (code \(status))."
        case .spanish: "CoreMediaIO rechazó activar las pantallas USB (código \(status))."
        case .german: "CoreMediaIO hat die Aktivierung von USB-Bildschirmen abgelehnt (Code \(status))."
        case .italian: "CoreMediaIO ha rifiutato l'attivazione degli schermi USB (codice \(status))."
        case .portuguese: "O CoreMediaIO recusou ativar as telas USB (código \(status))."
        case .japanese: "CoreMediaIOがUSB画面デバイスの有効化を拒否しました（コード \(status)）。"
        case .simplifiedChinese: "CoreMediaIO 拒绝启用 USB 屏幕设备（错误码 \(status)）。"
        }
    }

    public static func screenshotSaveFailed(detail: String, language: AppLanguage) -> String {
        switch language {
        case .english: "Could not save screenshot: \(detail)"
        case .french: "Impossible d'enregistrer la capture : \(detail)"
        case .spanish: "No se pudo guardar la captura: \(detail)"
        case .german: "Bildschirmfoto konnte nicht gespeichert werden: \(detail)"
        case .italian: "Impossibile salvare lo screenshot: \(detail)"
        case .portuguese: "Não foi possível salvar a captura: \(detail)"
        case .japanese: "スクリーンショットを保存できませんでした：\(detail)"
        case .simplifiedChinese: "无法保存截屏：\(detail)"
        }
    }

    public static func errorTitle(error: MirrorError, language: AppLanguage) -> String {
        switch error {
        case .permissionDenied:
            text(.errorTitlePermissionDenied, language: language)
        case .deviceUnavailable:
            text(.errorTitleDeviceUnavailable, language: language)
        case .sessionSetupFailed:
            text(.errorTitleSessionSetupFailed, language: language)
        case .sessionRuntimeError:
            text(.errorTitleSessionRuntime, language: language)
        case .screenshotFailed:
            text(.errorTitleScreenshotFailed, language: language)
        }
    }

    public static func errorDetail(
        error: MirrorError,
        deviceName: String?,
        language: AppLanguage
    ) -> String {
        let prefix = devicePrefix(deviceName: deviceName, language: language)

        switch error {
        case .permissionDenied:
            switch language {
            case .english:
                return "Allow camera access in System Settings, then try again."
            case .french:
                return "Autorisez l'accès caméra dans Réglages Système puis réessayez."
            case .spanish:
                return "Permite el acceso a la cámara en Ajustes del Sistema y vuelve a intentarlo."
            case .german:
                return "Erlaube den Kamerazugriff in den Systemeinstellungen und versuche es erneut."
            case .italian:
                return "Consenti l'accesso alla fotocamera in Impostazioni di Sistema, poi riprova."
            case .portuguese:
                return "Permita o acesso à câmera nos Ajustes do Sistema e tente novamente."
            case .japanese:
                return "システム設定でカメラへのアクセスを許可してから、もう一度お試しください。"
            case .simplifiedChinese:
                return "请在系统设置中允许相机访问权限，然后重试。"
            }

        case .deviceUnavailable:
            switch language {
            case .english:
                return "\(prefix)The device was disconnected or locked. Check the USB-C cable and unlock your iPhone."
            case .french:
                return "\(prefix)L'appareil a été déconnecté ou verrouillé. Vérifiez le câble USB-C et déverrouillez l'iPhone."
            case .spanish:
                return "\(prefix)El dispositivo se desconectó o se bloqueó. Comprueba el cable USB-C y desbloquea el iPhone."
            case .german:
                return "\(prefix)Das Gerät wurde getrennt oder gesperrt. Prüfe das USB-C-Kabel und entsperre das iPhone."
            case .italian:
                return "\(prefix)Il dispositivo è stato scollegato o bloccato. Controlla il cavo USB-C e sblocca l'iPhone."
            case .portuguese:
                return "\(prefix)O dispositivo foi desconectado ou bloqueado. Verifique o cabo USB-C e desbloqueie o iPhone."
            case .japanese:
                return "\(prefix)デバイスが切断されたかロックされています。USB-Cケーブルを確認し、iPhoneのロックを解除してください。"
            case .simplifiedChinese:
                return "\(prefix)设备已断开连接或已锁定。请检查 USB-C 数据线并解锁 iPhone。"
            }

        case .sessionSetupFailed(let reason):
            switch language {
            case .english:
                return "\(prefix)\(reason) Unplug and reconnect the USB-C cable if the issue persists."
            case .french:
                return "\(prefix)\(reason) Débranchez puis rebranchez le câble USB-C si le problème persiste."
            case .spanish:
                return "\(prefix)\(reason) Desconecta y vuelve a conectar el cable USB-C si el problema continúa."
            case .german:
                return "\(prefix)\(reason) Trenne das USB-C-Kabel und verbinde es erneut, falls das Problem weiterhin besteht."
            case .italian:
                return "\(prefix)\(reason) Scollega e ricollega il cavo USB-C se il problema persiste."
            case .portuguese:
                return "\(prefix)\(reason) Desconecte e reconecte o cabo USB-C se o problema persistir."
            case .japanese:
                return "\(prefix)\(reason) 問題が解決しない場合は、USB-Cケーブルを抜き差ししてください。"
            case .simplifiedChinese:
                return "\(prefix)\(reason) 如果问题仍然存在，请拔下并重新连接 USB-C 数据线。"
            }

        case .sessionRuntimeError(let reason):
            switch language {
            case .english:
                return "\(prefix)\(reason) Click Retry to restart the stream."
            case .french:
                return "\(prefix)\(reason) Cliquez sur Réessayer pour relancer le flux."
            case .spanish:
                return "\(prefix)\(reason) Haz clic en Reintentar para reiniciar la transmisión."
            case .german:
                return "\(prefix)\(reason) Klicke auf Erneut versuchen, um den Stream neu zu starten."
            case .italian:
                return "\(prefix)\(reason) Fai clic su Riprova per riavviare il flusso."
            case .portuguese:
                return "\(prefix)\(reason) Clique em Tentar novamente para reiniciar a transmissão."
            case .japanese:
                return "\(prefix)\(reason) ストリームを再開するには「再試行」をクリックしてください。"
            case .simplifiedChinese:
                return "\(prefix)\(reason) 点击“重试”以重新启动视频流。"
            }

        case .screenshotFailed(let reason):
            return reason
        }
    }

    private static func devicePrefix(deviceName: String?, language: AppLanguage) -> String {
        guard let deviceName, !deviceName.isEmpty else { return "" }
        switch language {
        case .french:
            return "\(deviceName) : "
        case .japanese, .simplifiedChinese:
            return "\(deviceName)："
        case .english, .spanish, .german, .italian, .portuguese:
            return "\(deviceName): "
        }
    }

    private static func english(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "iPhone Mirror"
        case .menuMirror: "Mirror"
        case .menuRotate90: "Rotate 90°"
        case .menuFitWindow: "Fit Window"
        case .menuUnmuteAudio: "Unmute Audio"
        case .menuMuteAudio: "Mute Audio"
        case .menuAlwaysOnTop: "Always on Top"
        case .menuDisableAlwaysOnTop: "Disable Always on Top"
        case .menuScreenshot: "Take Screenshot"
        case .menuScanForIPhone: "Scan for iPhone"
        case .menuLanguage: "Language"
        case .languageSystemDefault: "System Default"

        case .overlayUSBCConnectionAccessibility: "Wired USB-C connection"
        case .overlaySwitchUSBDeviceHelp: "Switch USB device"
        case .overlayRotateHelp: "Rotate 90° (⌘R)"
        case .overlayFitWindowAccessibility: "Fit window to iPhone aspect ratio"
        case .overlayFitWindowHelp: "Fit Window (⌘0)"
        case .overlayUnmuteAudioHelp: "Unmute Audio (⌘M)"
        case .overlayMuteAudioHelp: "Mute Audio (⌘M)"
        case .overlayAudioVolume: "Audio volume"
        case .overlayAlwaysOnTopHelp: "Always on Top (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Take a screenshot"
        case .overlayScreenshotHelp: "Take Screenshot (⌘S)"

        case .toastScreenshotSaved: "Screenshot saved and copied"
        case .toastRevealButton: "Show"
        case .toastRevealHelp: "Reveal screenshot in Finder"

        case .waitingTitle: "Connect your iPhone over USB-C"
        case .waitingSubtitle: "Direct wired connection without Wi-Fi or AirPlay for minimal latency."
        case .waitingStep1: "Connect the USB-C cable to your Mac"
        case .waitingStep2: "Unlock your iPhone"
        case .waitingStep3: "Tap \"Trust\" on your iPhone if prompted"
        case .waitingScanButton: "Scan"
        case .waitingScanHelp: "Scan for an iPhone connected over USB-C (⌘⇧R)"

        case .connectingSubtitle: "Initializing USB-C video stream"

        case .permissionTitleRequesting: "Camera Permission Requested"
        case .permissionTitleRequired: "Camera Access Required by macOS"
        case .permissionOpenSettingsButton: "Open System Settings"
        case .permissionRecheckButton: "Check Again"
        case .permissionExplanationNotDetermined:
            "macOS exposes a wired iPhone screen as a video capture device. Approve the system prompt to start detecting your device."
        case .permissionExplanationDenied:
            "macOS requires Camera permission to read the wired USB video stream from your iPhone. Enable iPhone Mirror in System Settings › Privacy & Security › Camera."
        case .permissionExplanationRestricted:
            "Camera access is restricted on this Mac by a device profile or Screen Time. Check your system privacy settings."
        case .permissionExplanationAuthorized: "Permission granted."

        case .errorRetryButton: "Retry"
        case .errorTitlePermissionDenied: "Permission Denied"
        case .errorTitleDeviceUnavailable: "iPhone Not Found"
        case .errorTitleSessionSetupFailed: "Unable to Start Capture"
        case .errorTitleSessionRuntime: "Video Stream Interrupted"
        case .errorTitleScreenshotFailed: "Screenshot Failed"
        case .errorScreenshotGeneric: "Screenshot failed."

        case .captureErrorEngineUnavailable: "Capture engine unavailable."
        case .captureErrorNoActiveStream: "No active video stream."
        case .captureErrorScreenshotSuperseded: "Screenshot replaced by a newer request."
        case .captureErrorUnexpectedSession: "Unexpected video session error."
        case .captureErrorAddInputFailed: "Could not connect the USB video input."
        case .captureErrorAddOutputFailed: "Could not attach the video output."
        case .captureErrorScreenshotCancelled: "Screenshot cancelled: stream stopped."
        case .captureErrorFrameUnavailable: "Video frame unavailable for capture."
        case .captureErrorFrameConversionFailed: "Could not convert the video frame."
        case .captureErrorPNGPrepFailed: "Could not initialize PNG encoding."
        case .captureErrorPNGEncodeFailed: "PNG encoding failed."
        }
    }

    private static func french(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "Miroir iPhone"
        case .menuMirror: "Miroir"
        case .menuRotate90: "Pivoter de 90°"
        case .menuFitWindow: "Ajuster la fenêtre"
        case .menuUnmuteAudio: "Activer le son"
        case .menuMuteAudio: "Couper le son"
        case .menuAlwaysOnTop: "Toujours au premier plan"
        case .menuDisableAlwaysOnTop: "Désactiver toujours au premier plan"
        case .menuScreenshot: "Capture d'écran"
        case .menuScanForIPhone: "Rechercher un iPhone"
        case .menuLanguage: "Langue"
        case .languageSystemDefault: "Langue du système"

        case .overlayUSBCConnectionAccessibility: "Connexion filaire USB-C"
        case .overlaySwitchUSBDeviceHelp: "Changer d'appareil USB"
        case .overlayRotateHelp: "Pivoter de 90° (⌘R)"
        case .overlayFitWindowAccessibility: "Ajuster la fenêtre au ratio de l'iPhone"
        case .overlayFitWindowHelp: "Ajuster la fenêtre (⌘0)"
        case .overlayUnmuteAudioHelp: "Activer le son (⌘M)"
        case .overlayMuteAudioHelp: "Couper le son (⌘M)"
        case .overlayAudioVolume: "Volume audio"
        case .overlayAlwaysOnTopHelp: "Toujours au premier plan (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Prendre une capture d'écran"
        case .overlayScreenshotHelp: "Capture d'écran (⌘S)"

        case .toastScreenshotSaved: "Capture enregistrée et copiée"
        case .toastRevealButton: "Afficher"
        case .toastRevealHelp: "Afficher la capture dans le Finder"

        case .waitingTitle: "Branchez votre iPhone en USB-C"
        case .waitingSubtitle: "Connexion filaire directe sans Wi-Fi ni AirPlay, pour une latence minimale."
        case .waitingStep1: "Brancher le câble USB-C sur votre Mac"
        case .waitingStep2: "Déverrouiller l'iPhone"
        case .waitingStep3: "Toucher « Faire confiance » sur l'iPhone si demandé"
        case .waitingScanButton: "Rechercher"
        case .waitingScanHelp: "Rechercher un iPhone connecté en USB-C (⌘⇧R)"

        case .connectingSubtitle: "Initialisation du flux vidéo USB-C"

        case .permissionTitleRequesting: "Autorisation caméra demandée"
        case .permissionTitleRequired: "Accès caméra requis par macOS"
        case .permissionOpenSettingsButton: "Ouvrir Réglages Système"
        case .permissionRecheckButton: "Vérifier à nouveau"
        case .permissionExplanationNotDetermined:
            "macOS expose l'écran de l'iPhone en USB comme périphérique vidéo. Validez la demande système pour démarrer la détection."
        case .permissionExplanationDenied:
            "macOS exige l'autorisation Appareil photo pour lire le flux vidéo USB de l'iPhone. Activez Miroir iPhone dans Réglages Système › Confidentialité et sécurité › Appareil photo."
        case .permissionExplanationRestricted:
            "L'accès à l'appareil photo est restreint sur ce Mac par un profil ou Temps d'écran. Vérifiez les réglages de confidentialité système."
        case .permissionExplanationAuthorized: "Autorisation accordée."

        case .errorRetryButton: "Réessayer"
        case .errorTitlePermissionDenied: "Autorisation refusée"
        case .errorTitleDeviceUnavailable: "iPhone introuvable"
        case .errorTitleSessionSetupFailed: "Impossible de démarrer la capture"
        case .errorTitleSessionRuntime: "Flux vidéo interrompu"
        case .errorTitleScreenshotFailed: "Échec de la capture d'écran"
        case .errorScreenshotGeneric: "Échec de la capture d'écran."

        case .captureErrorEngineUnavailable: "Moteur de capture indisponible."
        case .captureErrorNoActiveStream: "Aucun flux vidéo actif."
        case .captureErrorScreenshotSuperseded: "Capture remplacée par une nouvelle demande."
        case .captureErrorUnexpectedSession: "Erreur inattendue de la session vidéo."
        case .captureErrorAddInputFailed: "Impossible de connecter l'entrée vidéo USB."
        case .captureErrorAddOutputFailed: "Impossible d'attacher la sortie vidéo."
        case .captureErrorScreenshotCancelled: "Capture annulée : flux arrêté."
        case .captureErrorFrameUnavailable: "Trame vidéo indisponible pour la capture."
        case .captureErrorFrameConversionFailed: "Impossible de convertir la trame vidéo."
        case .captureErrorPNGPrepFailed: "Impossible de préparer l'encodage PNG."
        case .captureErrorPNGEncodeFailed: "Échec de l'encodage PNG."
        }
    }

    private static func spanish(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "Espejo iPhone"
        case .menuMirror: "Espejo"
        case .menuRotate90: "Girar 90°"
        case .menuFitWindow: "Ajustar ventana"
        case .menuUnmuteAudio: "Activar sonido"
        case .menuMuteAudio: "Silenciar"
        case .menuAlwaysOnTop: "Siempre visible"
        case .menuDisableAlwaysOnTop: "Desactivar siempre visible"
        case .menuScreenshot: "Captura de pantalla"
        case .menuScanForIPhone: "Buscar iPhone"
        case .menuLanguage: "Idioma"
        case .languageSystemDefault: "Predeterminado del sistema"

        case .overlayUSBCConnectionAccessibility: "Conexión por cable USB-C"
        case .overlaySwitchUSBDeviceHelp: "Cambiar dispositivo USB"
        case .overlayRotateHelp: "Girar 90° (⌘R)"
        case .overlayFitWindowAccessibility: "Ajustar la ventana a la proporción del iPhone"
        case .overlayFitWindowHelp: "Ajustar ventana (⌘0)"
        case .overlayUnmuteAudioHelp: "Activar sonido (⌘M)"
        case .overlayMuteAudioHelp: "Silenciar (⌘M)"
        case .overlayAudioVolume: "Volumen de audio"
        case .overlayAlwaysOnTopHelp: "Siempre visible (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Hacer una captura de pantalla"
        case .overlayScreenshotHelp: "Captura de pantalla (⌘S)"

        case .toastScreenshotSaved: "Captura guardada y copiada"
        case .toastRevealButton: "Mostrar"
        case .toastRevealHelp: "Mostrar captura en el Finder"

        case .waitingTitle: "Conecta tu iPhone por USB-C"
        case .waitingSubtitle: "Conexión directa por cable sin Wi-Fi ni AirPlay, con latencia mínima."
        case .waitingStep1: "Conecta el cable USB-C a tu Mac"
        case .waitingStep2: "Desbloquea el iPhone"
        case .waitingStep3: "Toca «Confiar» en el iPhone si se solicita"
        case .waitingScanButton: "Buscar"
        case .waitingScanHelp: "Buscar un iPhone conectado por USB-C (⌘⇧R)"

        case .connectingSubtitle: "Iniciando el flujo de vídeo USB-C"

        case .permissionTitleRequesting: "Permiso de cámara solicitado"
        case .permissionTitleRequired: "macOS requiere acceso a la cámara"
        case .permissionOpenSettingsButton: "Abrir Ajustes del Sistema"
        case .permissionRecheckButton: "Comprobar de nuevo"
        case .permissionExplanationNotDetermined:
            "macOS expone la pantalla del iPhone por USB como un dispositivo de vídeo. Acepta la solicitud del sistema para iniciar la detección."
        case .permissionExplanationDenied:
            "macOS requiere permiso de Cámara para leer el flujo de vídeo USB del iPhone. Activa Espejo iPhone en Ajustes del Sistema › Privacidad y seguridad › Cámara."
        case .permissionExplanationRestricted:
            "El acceso a la cámara está restringido en este Mac por un perfil o Tiempo de uso. Revisa los ajustes de privacidad del sistema."
        case .permissionExplanationAuthorized: "Permiso concedido."

        case .errorRetryButton: "Reintentar"
        case .errorTitlePermissionDenied: "Permiso denegado"
        case .errorTitleDeviceUnavailable: "iPhone no encontrado"
        case .errorTitleSessionSetupFailed: "No se pudo iniciar la captura"
        case .errorTitleSessionRuntime: "Flujo de vídeo interrumpido"
        case .errorTitleScreenshotFailed: "Error al capturar la pantalla"
        case .errorScreenshotGeneric: "Error al capturar la pantalla."

        case .captureErrorEngineUnavailable: "Motor de captura no disponible."
        case .captureErrorNoActiveStream: "No hay ningún flujo de vídeo activo."
        case .captureErrorScreenshotSuperseded: "Captura reemplazada por una solicitud más reciente."
        case .captureErrorUnexpectedSession: "Error inesperado de la sesión de vídeo."
        case .captureErrorAddInputFailed: "No se pudo conectar la entrada de vídeo USB."
        case .captureErrorAddOutputFailed: "No se pudo adjuntar la salida de vídeo."
        case .captureErrorScreenshotCancelled: "Captura cancelada: flujo detenido."
        case .captureErrorFrameUnavailable: "Fotograma de vídeo no disponible para la captura."
        case .captureErrorFrameConversionFailed: "No se pudo convertir el fotograma de vídeo."
        case .captureErrorPNGPrepFailed: "No se pudo preparar la codificación PNG."
        case .captureErrorPNGEncodeFailed: "Error al codificar la imagen PNG."
        }
    }

    private static func german(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "iPhone-Spiegel"
        case .menuMirror: "Spiegeln"
        case .menuRotate90: "Um 90° drehen"
        case .menuFitWindow: "Fenster anpassen"
        case .menuUnmuteAudio: "Ton aktivieren"
        case .menuMuteAudio: "Ton stummschalten"
        case .menuAlwaysOnTop: "Immer im Vordergrund"
        case .menuDisableAlwaysOnTop: "Immer im Vordergrund deaktivieren"
        case .menuScreenshot: "Bildschirmfoto"
        case .menuScanForIPhone: "Nach iPhone suchen"
        case .menuLanguage: "Sprache"
        case .languageSystemDefault: "Systemsprache"

        case .overlayUSBCConnectionAccessibility: "Kabelgebundene USB-C-Verbindung"
        case .overlaySwitchUSBDeviceHelp: "USB-Gerät wechseln"
        case .overlayRotateHelp: "Um 90° drehen (⌘R)"
        case .overlayFitWindowAccessibility: "Fenster an das Seitenverhältnis des iPhones anpassen"
        case .overlayFitWindowHelp: "Fenster anpassen (⌘0)"
        case .overlayUnmuteAudioHelp: "Ton aktivieren (⌘M)"
        case .overlayMuteAudioHelp: "Ton stummschalten (⌘M)"
        case .overlayAudioVolume: "Audiolautstärke"
        case .overlayAlwaysOnTopHelp: "Immer im Vordergrund (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Bildschirmfoto aufnehmen"
        case .overlayScreenshotHelp: "Bildschirmfoto (⌘S)"

        case .toastScreenshotSaved: "Bildschirmfoto gesichert und kopiert"
        case .toastRevealButton: "Anzeigen"
        case .toastRevealHelp: "Bildschirmfoto im Finder anzeigen"

        case .waitingTitle: "iPhone per USB-C verbinden"
        case .waitingSubtitle: "Direkte Kabelverbindung ohne WLAN oder AirPlay für minimale Latenz."
        case .waitingStep1: "USB-C-Kabel mit deinem Mac verbinden"
        case .waitingStep2: "iPhone entsperren"
        case .waitingStep3: "Auf dem iPhone bei Aufforderung auf „Vertrauen“ tippen"
        case .waitingScanButton: "Suchen"
        case .waitingScanHelp: "Nach einem per USB-C verbundenen iPhone suchen (⌘⇧R)"

        case .connectingSubtitle: "USB-C-Videostream wird gestartet"

        case .permissionTitleRequesting: "Kamerazugriff angefordert"
        case .permissionTitleRequired: "Kamerazugriff von macOS erforderlich"
        case .permissionOpenSettingsButton: "Systemeinstellungen öffnen"
        case .permissionRecheckButton: "Erneut prüfen"
        case .permissionExplanationNotDetermined:
            "macOS stellt den Bildschirm eines per USB verbundenen iPhones als Videogerät bereit. Bestätige die Systemabfrage, um die Erkennung zu starten."
        case .permissionExplanationDenied:
            "macOS benötigt die Kameraberechtigung, um den USB-Videostream des iPhones zu lesen. Aktiviere iPhone-Spiegel unter Systemeinstellungen › Datenschutz & Sicherheit › Kamera."
        case .permissionExplanationRestricted:
            "Der Kamerazugriff ist auf diesem Mac durch ein Profil oder die Bildschirmzeit eingeschränkt. Prüfe die Datenschutzeinstellungen."
        case .permissionExplanationAuthorized: "Berechtigung erteilt."

        case .errorRetryButton: "Erneut versuchen"
        case .errorTitlePermissionDenied: "Berechtigung verweigert"
        case .errorTitleDeviceUnavailable: "iPhone nicht gefunden"
        case .errorTitleSessionSetupFailed: "Aufnahme konnte nicht gestartet werden"
        case .errorTitleSessionRuntime: "Videostream unterbrochen"
        case .errorTitleScreenshotFailed: "Bildschirmfoto fehlgeschlagen"
        case .errorScreenshotGeneric: "Bildschirmfoto fehlgeschlagen."

        case .captureErrorEngineUnavailable: "Aufnahme-Engine nicht verfügbar."
        case .captureErrorNoActiveStream: "Kein aktiver Videostream."
        case .captureErrorScreenshotSuperseded: "Bildschirmfoto durch eine neuere Anfrage ersetzt."
        case .captureErrorUnexpectedSession: "Unerwarteter Fehler der Videositzung."
        case .captureErrorAddInputFailed: "USB-Videoeingang konnte nicht verbunden werden."
        case .captureErrorAddOutputFailed: "Videoausgang konnte nicht hinzugefügt werden."
        case .captureErrorScreenshotCancelled: "Bildschirmfoto abgebrochen: Stream gestoppt."
        case .captureErrorFrameUnavailable: "Videobild für die Aufnahme nicht verfügbar."
        case .captureErrorFrameConversionFailed: "Videobild konnte nicht konvertiert werden."
        case .captureErrorPNGPrepFailed: "PNG-Kodierung konnte nicht vorbereitet werden."
        case .captureErrorPNGEncodeFailed: "PNG-Kodierung fehlgeschlagen."
        }
    }

    private static func italian(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "Specchio iPhone"
        case .menuMirror: "Specchio"
        case .menuRotate90: "Ruota di 90°"
        case .menuFitWindow: "Adatta finestra"
        case .menuUnmuteAudio: "Attiva audio"
        case .menuMuteAudio: "Disattiva audio"
        case .menuAlwaysOnTop: "Sempre in primo piano"
        case .menuDisableAlwaysOnTop: "Disattiva sempre in primo piano"
        case .menuScreenshot: "Acquisisci screenshot"
        case .menuScanForIPhone: "Cerca iPhone"
        case .menuLanguage: "Lingua"
        case .languageSystemDefault: "Predefinita di sistema"

        case .overlayUSBCConnectionAccessibility: "Connessione cablata USB-C"
        case .overlaySwitchUSBDeviceHelp: "Cambia dispositivo USB"
        case .overlayRotateHelp: "Ruota di 90° (⌘R)"
        case .overlayFitWindowAccessibility: "Adatta la finestra alle proporzioni dell'iPhone"
        case .overlayFitWindowHelp: "Adatta finestra (⌘0)"
        case .overlayUnmuteAudioHelp: "Attiva audio (⌘M)"
        case .overlayMuteAudioHelp: "Disattiva audio (⌘M)"
        case .overlayAudioVolume: "Volume audio"
        case .overlayAlwaysOnTopHelp: "Sempre in primo piano (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Acquisisci uno screenshot"
        case .overlayScreenshotHelp: "Acquisisci screenshot (⌘S)"

        case .toastScreenshotSaved: "Screenshot salvato e copiato"
        case .toastRevealButton: "Mostra"
        case .toastRevealHelp: "Mostra lo screenshot nel Finder"

        case .waitingTitle: "Collega il tuo iPhone via USB-C"
        case .waitingSubtitle: "Connessione diretta via cavo senza Wi-Fi né AirPlay, con latenza minima."
        case .waitingStep1: "Collega il cavo USB-C al tuo Mac"
        case .waitingStep2: "Sblocca l'iPhone"
        case .waitingStep3: "Tocca «Autorizza» sull'iPhone se richiesto"
        case .waitingScanButton: "Cerca"
        case .waitingScanHelp: "Cerca un iPhone collegato via USB-C (⌘⇧R)"

        case .connectingSubtitle: "Avvio del flusso video USB-C"

        case .permissionTitleRequesting: "Autorizzazione fotocamera richiesta"
        case .permissionTitleRequired: "Accesso alla fotocamera richiesto da macOS"
        case .permissionOpenSettingsButton: "Apri Impostazioni di Sistema"
        case .permissionRecheckButton: "Controlla di nuovo"
        case .permissionExplanationNotDetermined:
            "macOS espone lo schermo dell'iPhone via USB come dispositivo video. Conferma la richiesta di sistema per avviare il rilevamento."
        case .permissionExplanationDenied:
            "macOS richiede l'autorizzazione Fotocamera per leggere il flusso video USB dell'iPhone. Abilita Specchio iPhone in Impostazioni di Sistema › Privacy e sicurezza › Fotocamera."
        case .permissionExplanationRestricted:
            "L'accesso alla fotocamera è limitato su questo Mac da un profilo o da Tempo di utilizzo. Controlla le impostazioni sulla privacy di sistema."
        case .permissionExplanationAuthorized: "Autorizzazione concessa."

        case .errorRetryButton: "Riprova"
        case .errorTitlePermissionDenied: "Autorizzazione negata"
        case .errorTitleDeviceUnavailable: "iPhone non trovato"
        case .errorTitleSessionSetupFailed: "Impossibile avviare la cattura"
        case .errorTitleSessionRuntime: "Flusso video interrotto"
        case .errorTitleScreenshotFailed: "Screenshot non riuscito"
        case .errorScreenshotGeneric: "Screenshot non riuscito."

        case .captureErrorEngineUnavailable: "Motore di cattura non disponibile."
        case .captureErrorNoActiveStream: "Nessun flusso video attivo."
        case .captureErrorScreenshotSuperseded: "Screenshot sostituito da una nuova richiesta."
        case .captureErrorUnexpectedSession: "Errore imprevisto della sessione video."
        case .captureErrorAddInputFailed: "Impossibile collegare l'ingresso video USB."
        case .captureErrorAddOutputFailed: "Impossibile collegare l'uscita video."
        case .captureErrorScreenshotCancelled: "Screenshot annullato: flusso interrotto."
        case .captureErrorFrameUnavailable: "Fotogramma video non disponibile per lo screenshot."
        case .captureErrorFrameConversionFailed: "Impossibile convertire il fotogramma video."
        case .captureErrorPNGPrepFailed: "Impossibile preparare la codifica PNG."
        case .captureErrorPNGEncodeFailed: "Codifica PNG non riuscita."
        }
    }

    private static func portuguese(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "Espelho iPhone"
        case .menuMirror: "Espelho"
        case .menuRotate90: "Girar 90°"
        case .menuFitWindow: "Ajustar janela"
        case .menuUnmuteAudio: "Ativar áudio"
        case .menuMuteAudio: "Silenciar áudio"
        case .menuAlwaysOnTop: "Sempre no topo"
        case .menuDisableAlwaysOnTop: "Desativar sempre no topo"
        case .menuScreenshot: "Captura de tela"
        case .menuScanForIPhone: "Buscar iPhone"
        case .menuLanguage: "Idioma"
        case .languageSystemDefault: "Padrão do sistema"

        case .overlayUSBCConnectionAccessibility: "Conexão com fio USB-C"
        case .overlaySwitchUSBDeviceHelp: "Trocar dispositivo USB"
        case .overlayRotateHelp: "Girar 90° (⌘R)"
        case .overlayFitWindowAccessibility: "Ajustar a janela à proporção do iPhone"
        case .overlayFitWindowHelp: "Ajustar janela (⌘0)"
        case .overlayUnmuteAudioHelp: "Ativar áudio (⌘M)"
        case .overlayMuteAudioHelp: "Silenciar áudio (⌘M)"
        case .overlayAudioVolume: "Volume do áudio"
        case .overlayAlwaysOnTopHelp: "Sempre no topo (⌘T)"
        case .overlayTakeScreenshotAccessibility: "Fazer captura de tela"
        case .overlayScreenshotHelp: "Captura de tela (⌘S)"

        case .toastScreenshotSaved: "Captura salva e copiada"
        case .toastRevealButton: "Mostrar"
        case .toastRevealHelp: "Mostrar captura no Finder"

        case .waitingTitle: "Conecte seu iPhone via USB-C"
        case .waitingSubtitle: "Conexão direta por cabo sem Wi-Fi ou AirPlay, com latência mínima."
        case .waitingStep1: "Conecte o cabo USB-C ao seu Mac"
        case .waitingStep2: "Desbloqueie o iPhone"
        case .waitingStep3: "Toque em “Confiar” no iPhone se solicitado"
        case .waitingScanButton: "Buscar"
        case .waitingScanHelp: "Buscar um iPhone conectado via USB-C (⌘⇧R)"

        case .connectingSubtitle: "Iniciando o fluxo de vídeo USB-C"

        case .permissionTitleRequesting: "Permissão de câmera solicitada"
        case .permissionTitleRequired: "Acesso à câmera exigido pelo macOS"
        case .permissionOpenSettingsButton: "Abrir Ajustes do Sistema"
        case .permissionRecheckButton: "Verificar novamente"
        case .permissionExplanationNotDetermined:
            "O macOS expõe a tela do iPhone por USB como um dispositivo de vídeo. Confirme a solicitação do sistema para iniciar a detecção."
        case .permissionExplanationDenied:
            "O macOS exige permissão de Câmera para ler o fluxo de vídeo USB do iPhone. Ative Espelho iPhone em Ajustes do Sistema › Privacidade e Segurança › Câmera."
        case .permissionExplanationRestricted:
            "O acesso à câmera está restrito neste Mac por um perfil ou pelo Tempo de Uso. Verifique os ajustes de privacidade do sistema."
        case .permissionExplanationAuthorized: "Permissão concedida."

        case .errorRetryButton: "Tentar novamente"
        case .errorTitlePermissionDenied: "Permissão negada"
        case .errorTitleDeviceUnavailable: "iPhone não encontrado"
        case .errorTitleSessionSetupFailed: "Não foi possível iniciar a captura"
        case .errorTitleSessionRuntime: "Fluxo de vídeo interrompido"
        case .errorTitleScreenshotFailed: "Falha na captura de tela"
        case .errorScreenshotGeneric: "Falha na captura de tela."

        case .captureErrorEngineUnavailable: "Mecanismo de captura indisponível."
        case .captureErrorNoActiveStream: "Nenhum fluxo de vídeo ativo."
        case .captureErrorScreenshotSuperseded: "Captura substituída por uma nova solicitação."
        case .captureErrorUnexpectedSession: "Erro inesperado na sessão de vídeo."
        case .captureErrorAddInputFailed: "Não foi possível conectar a entrada de vídeo USB."
        case .captureErrorAddOutputFailed: "Não foi possível conectar a saída de vídeo."
        case .captureErrorScreenshotCancelled: "Captura cancelada: fluxo interrompido."
        case .captureErrorFrameUnavailable: "Quadro de vídeo indisponível para captura."
        case .captureErrorFrameConversionFailed: "Não foi possível converter o quadro de vídeo."
        case .captureErrorPNGPrepFailed: "Não foi possível preparar a codificação PNG."
        case .captureErrorPNGEncodeFailed: "Falha na codificação PNG."
        }
    }

    private static func japanese(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "iPhoneミラー"
        case .menuMirror: "ミラー"
        case .menuRotate90: "90°回転"
        case .menuFitWindow: "ウインドウを合わせる"
        case .menuUnmuteAudio: "音声をオン"
        case .menuMuteAudio: "音声をミュート"
        case .menuAlwaysOnTop: "常に手前に表示"
        case .menuDisableAlwaysOnTop: "常に手前に表示を解除"
        case .menuScreenshot: "スクリーンショット"
        case .menuScanForIPhone: "iPhoneを再検索"
        case .menuLanguage: "言語"
        case .languageSystemDefault: "システムのデフォルト"

        case .overlayUSBCConnectionAccessibility: "有線USB-C接続"
        case .overlaySwitchUSBDeviceHelp: "USBデバイスを切り替え"
        case .overlayRotateHelp: "90°回転 (⌘R)"
        case .overlayFitWindowAccessibility: "iPhoneの縦横比に合わせてウインドウを調整"
        case .overlayFitWindowHelp: "ウインドウを合わせる (⌘0)"
        case .overlayUnmuteAudioHelp: "音声をオン (⌘M)"
        case .overlayMuteAudioHelp: "音声をミュート (⌘M)"
        case .overlayAudioVolume: "音量"
        case .overlayAlwaysOnTopHelp: "常に手前に表示 (⌘T)"
        case .overlayTakeScreenshotAccessibility: "スクリーンショットを撮影"
        case .overlayScreenshotHelp: "スクリーンショット (⌘S)"

        case .toastScreenshotSaved: "スクリーンショットを保存してコピーしました"
        case .toastRevealButton: "表示"
        case .toastRevealHelp: "Finderでスクリーンショットを表示"

        case .waitingTitle: "iPhoneをUSB-Cで接続"
        case .waitingSubtitle: "Wi-FiやAirPlayを使わない有線直接接続で低遅延に表示します。"
        case .waitingStep1: "USB-CケーブルをMacに接続"
        case .waitingStep2: "iPhoneのロックを解除"
        case .waitingStep3: "確認が表示されたらiPhoneで「信頼」をタップ"
        case .waitingScanButton: "検索"
        case .waitingScanHelp: "USB-C接続のiPhoneを検索 (⌘⇧R)"

        case .connectingSubtitle: "USB-Cビデオストリームを初期化中"

        case .permissionTitleRequesting: "カメラへのアクセスを要求中"
        case .permissionTitleRequired: "macOSでカメラへのアクセスが必要です"
        case .permissionOpenSettingsButton: "システム設定を開く"
        case .permissionRecheckButton: "再確認"
        case .permissionExplanationNotDetermined:
            "macOSはUSB接続されたiPhoneの画面をビデオデバイスとして扱います。検出を開始するにはシステムダイアログを許可してください。"
        case .permissionExplanationDenied:
            "iPhoneのUSBビデオストリームを読み取るにはカメラ権限が必要です。システム設定 › プライバシーとセキュリティ › カメラ で iPhoneミラー を有効にしてください。"
        case .permissionExplanationRestricted:
            "このMacではプロファイルまたはスクリーンタイムによりカメラへのアクセスが制限されています。システムのプライバシー設定を確認してください。"
        case .permissionExplanationAuthorized: "権限が許可されました。"

        case .errorRetryButton: "再試行"
        case .errorTitlePermissionDenied: "アクセスが拒否されました"
        case .errorTitleDeviceUnavailable: "iPhoneが見つかりません"
        case .errorTitleSessionSetupFailed: "キャプチャを開始できません"
        case .errorTitleSessionRuntime: "ビデオストリームが中断されました"
        case .errorTitleScreenshotFailed: "スクリーンショットに失敗しました"
        case .errorScreenshotGeneric: "スクリーンショットに失敗しました。"

        case .captureErrorEngineUnavailable: "キャプチャエンジンが利用できません。"
        case .captureErrorNoActiveStream: "アクティブなビデオストリームがありません。"
        case .captureErrorScreenshotSuperseded: "新しい要求によりスクリーンショットが置き換えられました。"
        case .captureErrorUnexpectedSession: "ビデオセッションで予期しないエラーが発生しました。"
        case .captureErrorAddInputFailed: "USBビデオ入力を接続できませんでした。"
        case .captureErrorAddOutputFailed: "ビデオ出力を接続できませんでした。"
        case .captureErrorScreenshotCancelled: "ストリームが停止したためスクリーンショットをキャンセルしました。"
        case .captureErrorFrameUnavailable: "キャプチャ用のビデオフレームを取得できませんでした。"
        case .captureErrorFrameConversionFailed: "ビデオフレームを変換できませんでした。"
        case .captureErrorPNGPrepFailed: "PNGエンコードを準備できませんでした。"
        case .captureErrorPNGEncodeFailed: "PNGエンコードに失敗しました。"
        }
    }

    private static func simplifiedChinese(_ key: AppStringKey) -> String {
        switch key {
        case .appName: "iPhone 镜像"
        case .menuMirror: "镜像"
        case .menuRotate90: "顺时针旋转 90°"
        case .menuFitWindow: "适配窗口大小"
        case .menuUnmuteAudio: "取消静音"
        case .menuMuteAudio: "静音"
        case .menuAlwaysOnTop: "始终置顶"
        case .menuDisableAlwaysOnTop: "取消始终置顶"
        case .menuScreenshot: "截屏"
        case .menuScanForIPhone: "搜索 iPhone"
        case .menuLanguage: "语言"
        case .languageSystemDefault: "跟随系统"

        case .overlayUSBCConnectionAccessibility: "USB-C 有线连接"
        case .overlaySwitchUSBDeviceHelp: "切换 USB 设备"
        case .overlayRotateHelp: "顺时针旋转 90° (⌘R)"
        case .overlayFitWindowAccessibility: "按 iPhone 画面比例调整窗口"
        case .overlayFitWindowHelp: "适配窗口大小 (⌘0)"
        case .overlayUnmuteAudioHelp: "取消静音 (⌘M)"
        case .overlayMuteAudioHelp: "静音 (⌘M)"
        case .overlayAudioVolume: "音频音量"
        case .overlayAlwaysOnTopHelp: "始终置顶 (⌘T)"
        case .overlayTakeScreenshotAccessibility: "拍摄截屏"
        case .overlayScreenshotHelp: "截屏 (⌘S)"

        case .toastScreenshotSaved: "截屏已保存并复制"
        case .toastRevealButton: "显示"
        case .toastRevealHelp: "在访达中显示截屏"

        case .waitingTitle: "通过 USB-C 连接你的 iPhone"
        case .waitingSubtitle: "无需 Wi-Fi 或隔空播放，有线直连实现极低延迟。"
        case .waitingStep1: "将 USB-C 数据线连接到你的 Mac"
        case .waitingStep2: "解锁你的 iPhone"
        case .waitingStep3: "如有提示，在 iPhone 上轻点“信任”"
        case .waitingScanButton: "搜索"
        case .waitingScanHelp: "搜索通过 USB-C 连接的 iPhone (⌘⇧R)"

        case .connectingSubtitle: "正在初始化 USB-C 视频流"

        case .permissionTitleRequesting: "正在请求相机权限"
        case .permissionTitleRequired: "macOS 需要相机访问权限"
        case .permissionOpenSettingsButton: "打开系统设置"
        case .permissionRecheckButton: "重新检查"
        case .permissionExplanationNotDetermined:
            "macOS 会将通过 USB 连接的 iPhone 屏幕识别为视频采集设备。请允许系统权限提示以开始检测。"
        case .permissionExplanationDenied:
            "macOS 需要相机权限才能读取 iPhone 的 USB 视频流。请在 系统设置 › 隐私与安全性 › 相机 中启用“iPhone 镜像”。"
        case .permissionExplanationRestricted:
            "此 Mac 上的相机访问已被描述文件或屏幕使用时间限制。请检查系统隐私设置。"
        case .permissionExplanationAuthorized: "已授予权限。"

        case .errorRetryButton: "重试"
        case .errorTitlePermissionDenied: "权限被拒绝"
        case .errorTitleDeviceUnavailable: "未找到 iPhone"
        case .errorTitleSessionSetupFailed: "无法启动采集"
        case .errorTitleSessionRuntime: "视频流已中断"
        case .errorTitleScreenshotFailed: "截屏失败"
        case .errorScreenshotGeneric: "截屏失败。"

        case .captureErrorEngineUnavailable: "采集引擎不可用。"
        case .captureErrorNoActiveStream: "当前没有活动的视频流。"
        case .captureErrorScreenshotSuperseded: "截屏请求已被新的请求取代。"
        case .captureErrorUnexpectedSession: "视频会话发生意外错误。"
        case .captureErrorAddInputFailed: "无法连接 USB 视频输入。"
        case .captureErrorAddOutputFailed: "无法连接视频输出。"
        case .captureErrorScreenshotCancelled: "截屏已取消：视频流已停止。"
        case .captureErrorFrameUnavailable: "无法获取用于截屏的视频帧。"
        case .captureErrorFrameConversionFailed: "无法转换视频帧。"
        case .captureErrorPNGPrepFailed: "无法初始化 PNG 编码。"
        case .captureErrorPNGEncodeFailed: "PNG 编码失败。"
        }
    }
}
