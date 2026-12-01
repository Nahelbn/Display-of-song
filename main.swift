import AppKit
import SwiftUI
import CoreAudio
import Combine

// MARK: - Textes (6 langues)

enum Txt {
    static let table: [String: [String: String]] = [
        "sound":  ["fr": "Son", "en": "Sound", "es": "Sonido", "de": "Ton", "it": "Audio", "pt": "Som"],
        "mic":    ["fr": "Micro", "en": "Mic", "es": "Micro", "de": "Mikrofon", "it": "Microfono", "pt": "Microfone"],
        "output": ["fr": "SORTIE", "en": "OUTPUT", "es": "SALIDA", "de": "AUSGABE", "it": "USCITA", "pt": "SAÍDA"],
        "dyn":    ["fr": "Icône selon la lecture", "en": "Icon follows playback", "es": "Icono según lo que suena", "de": "Symbol folgt der Wiedergabe", "it": "Icona in base alla riproduzione", "pt": "Ícone conforme a reprodução"],
        "settings": ["fr": "Réglages", "en": "Settings", "es": "Ajustes", "de": "Einstellungen", "it": "Impostazioni", "pt": "Ajustes"],
        "language": ["fr": "LANGUE", "en": "LANGUAGE", "es": "IDIOMA", "de": "SPRACHE", "it": "LINGUA", "pt": "IDIOMA"],
        "auto": ["fr": "Automatique", "en": "Automatic", "es": "Automático", "de": "Automatisch", "it": "Automatico", "pt": "Automático"],
        "general": ["fr": "GÉNÉRAL", "en": "GENERAL", "es": "GENERAL", "de": "ALLGEMEIN", "it": "GENERALE", "pt": "GERAL"],
        "login": ["fr": "Ouvrir à la connexion", "en": "Open at login", "es": "Abrir al iniciar sesión", "de": "Bei Anmeldung öffnen", "it": "Apri all’accesso", "pt": "Abrir ao iniciar sessão"],
        "updates": ["fr": "MISES À JOUR", "en": "UPDATES", "es": "ACTUALIZACIONES", "de": "AKTUALISIERUNGEN", "it": "AGGIORNAMENTI", "pt": "ATUALIZAÇÕES"],
        "feed": ["fr": "Adresse https du fichier de mise à jour", "en": "https address of the update file", "es": "Dirección https del archivo de actualización", "de": "https-Adresse der Update-Datei", "it": "Indirizzo https del file di aggiornamento", "pt": "Endereço https do ficheiro de atualização"],
        "check": ["fr": "Rechercher", "en": "Check", "es": "Buscar", "de": "Suchen", "it": "Cerca", "pt": "Procurar"],
        "install": ["fr": "Installer", "en": "Install", "es": "Instalar", "de": "Installieren", "it": "Installa", "pt": "Instalar"],
        "checking": ["fr": "Recherche…", "en": "Checking…", "es": "Buscando…", "de": "Suche…", "it": "Ricerca…", "pt": "A procurar…"],
        "uptodate": ["fr": "Raccoe est à jour.", "en": "Raccoe is up to date.", "es": "Raccoe está al día.", "de": "Raccoe ist aktuell.", "it": "Raccoe è aggiornato.", "pt": "O Raccoe está atualizado."],
        "newer": ["fr": "Nouvelle version", "en": "New version", "es": "Nueva versión", "de": "Neue Version", "it": "Nuova versione", "pt": "Nova versão"],
        "working": ["fr": "Fabrication de la nouvelle version… Raccoe va se relancer (environ 1 minute).", "en": "Building the new version… Raccoe will restart (about 1 minute).", "es": "Compilando la nueva versión… Raccoe se reiniciará (1 minuto).", "de": "Neue Version wird erstellt… Raccoe startet neu (ca. 1 Minute).", "it": "Compilazione… Raccoe si riavvierà (circa 1 minuto).", "pt": "A compilar a nova versão… O Raccoe vai reiniciar (cerca de 1 minuto)."],
        "failed": ["fr": "La mise à jour a échoué. L’ancienne version reste en place.", "en": "The update failed. The old version stays in place.", "es": "La actualización falló. Se mantiene la versión anterior.", "de": "Das Update ist fehlgeschlagen. Die alte Version bleibt.", "it": "Aggiornamento non riuscito. Resta la versione precedente.", "pt": "A atualização falhou. Mantém-se a versão anterior."],
        "badfeed": ["fr": "Entre l’adresse https d’un fichier de mise à jour.", "en": "Enter the https address of an update file.", "es": "Introduce la dirección https de un archivo de actualización.", "de": "Gib die https-Adresse einer Update-Datei ein.", "it": "Inserisci l’indirizzo https di un file di aggiornamento.", "pt": "Introduz o endereço https de um ficheiro de atualização."],
        "unreadable": ["fr": "Fichier de mise à jour introuvable ou illisible.", "en": "Update file not found or unreadable.", "es": "Archivo de actualización no encontrado o ilegible.", "de": "Update-Datei nicht gefunden oder unlesbar.", "it": "File di aggiornamento non trovato o illeggibile.", "pt": "Ficheiro de atualização não encontrado ou ilegível."],
        "version": ["fr": "Version", "en": "Version", "es": "Versión", "de": "Version", "it": "Versione", "pt": "Versão"],
        "opensrc": ["fr": "Projet open source", "en": "Open-source project", "es": "Proyecto de código abierto", "de": "Open-Source-Projekt", "it": "Progetto open source", "pt": "Projeto de código aberto"],
        "quit":   ["fr": "Quitter", "en": "Quit", "es": "Salir", "de": "Beenden", "it": "Esci", "pt": "Sair"]
    ]
    static func t(_ key: String) -> String {
        let pref = UserDefaults.standard.string(forKey: "lang") ?? "auto"
        let sys = Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "en"
        let code = pref == "auto" ? sys : pref
        let row: [String: String] = table[key] ?? [:]
        return row[code] ?? row["en"] ?? key
    }
}

// MARK: - CoreAudio

enum HAL {
    static let system = AudioObjectID(kAudioObjectSystemObject)

    static func addr(_ selector: AudioObjectPropertySelector,
                     _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal,
                     _ element: AudioObjectPropertyElement = kAudioObjectPropertyElementMain) -> AudioObjectPropertyAddress {
        return AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: element)
    }

    static func getU32(_ id: AudioObjectID, _ address: AudioObjectPropertyAddress) -> UInt32? {
        var a = address
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        let status = AudioObjectGetPropertyData(id, &a, 0, nil, &size, &value)
        return status == noErr ? value : nil
    }

    static func setU32(_ id: AudioObjectID, _ address: AudioObjectPropertyAddress, _ value: UInt32) -> Bool {
        var a = address
        var v = value
        return AudioObjectSetPropertyData(id, &a, 0, nil, UInt32(MemoryLayout<UInt32>.size), &v) == noErr
    }

    static func getF32(_ id: AudioObjectID, _ address: AudioObjectPropertyAddress) -> Float? {
        var a = address
        var value: Float32 = 0
        var size = UInt32(MemoryLayout<Float32>.size)
        let status = AudioObjectGetPropertyData(id, &a, 0, nil, &size, &value)
        return status == noErr ? value : nil
    }

    static func setF32(_ id: AudioObjectID, _ address: AudioObjectPropertyAddress, _ value: Float) -> Bool {
        var a = address
        var v = Float32(value)
        return AudioObjectSetPropertyData(id, &a, 0, nil, UInt32(MemoryLayout<Float32>.size), &v) == noErr
    }

    static func devices() -> [AudioDeviceID] {
        var a = addr(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &a, 0, nil, &size) == noErr, size > 0 else { return [] }
        let count = Int(size) / MemoryLayout<AudioDeviceID>.size
        var ids = [AudioDeviceID](repeating: 0, count: count)
        guard AudioObjectGetPropertyData(system, &a, 0, nil, &size, &ids) == noErr else { return [] }
        return ids
    }

    static func name(_ id: AudioDeviceID) -> String {
        var a = addr(kAudioObjectPropertyName)
        var ref: Unmanaged<CFString>? = nil
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = withUnsafeMutablePointer(to: &ref) { ptr in
            AudioObjectGetPropertyData(id, &a, 0, nil, &size, ptr)
        }
        if status == noErr, let r = ref { return r.takeRetainedValue() as String }
        return "?"
    }

    static func hasStreams(_ id: AudioDeviceID, output: Bool) -> Bool {
        var a = addr(kAudioDevicePropertyStreams, output ? kAudioDevicePropertyScopeOutput : kAudioDevicePropertyScopeInput)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size) == noErr else { return false }
        return size > 0
    }

    static func defaultDevice(output: Bool) -> AudioDeviceID {
        let sel = output ? kAudioHardwarePropertyDefaultOutputDevice : kAudioHardwarePropertyDefaultInputDevice
        return getU32(system, addr(sel)) ?? 0
    }

    static func setDefault(_ id: AudioDeviceID) {
        var a = addr(kAudioHardwarePropertyDefaultOutputDevice)
        var d = id
        _ = AudioObjectSetPropertyData(system, &a, 0, nil, UInt32(MemoryLayout<AudioDeviceID>.size), &d)
    }

    static func volume(_ id: AudioDeviceID, output: Bool) -> Float? {
        let scope = output ? kAudioDevicePropertyScopeOutput : kAudioDevicePropertyScopeInput
        if let v = getF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 0)) { return v }
        let l = getF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 1))
        let r = getF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 2))
        if l == nil && r == nil { return nil }
        let a: Float = l ?? r ?? 0
        let b: Float = r ?? l ?? 0
        return (a + b) / 2
    }

    static func setVolume(_ id: AudioDeviceID, _ value: Float, output: Bool) {
        let scope = output ? kAudioDevicePropertyScopeOutput : kAudioDevicePropertyScopeInput
        if setF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 0), value) { return }
        _ = setF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 1), value)
        _ = setF32(id, addr(kAudioDevicePropertyVolumeScalar, scope, 2), value)
    }

    static func isRunning(_ id: AudioDeviceID) -> Bool {
        return (getU32(id, addr(kAudioDevicePropertyDeviceIsRunningSomewhere)) ?? 0) != 0
    }

    static func muted(_ id: AudioDeviceID) -> Bool? {
        guard let v = getU32(id, addr(kAudioDevicePropertyMute, kAudioDevicePropertyScopeOutput, 0)) else { return nil }
        return v != 0
    }

    static func setMuted(_ id: AudioDeviceID, _ on: Bool) -> Bool {
        return setU32(id, addr(kAudioDevicePropertyMute, kAudioDevicePropertyScopeOutput, 0), on ? 1 : 0)
    }
}

// MARK: - Apparence propre à chaque macOS

struct Look {
    let pill: CGFloat
    let radius: CGFloat
    let border: Double
    let padding: CGFloat
    let icon: CGFloat

    // Choisie d'après la version de macOS en cours : elle suit toute seule chaque mise à jour du système.
    static let current: Look = {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        if v.majorVersion >= 26 { return Look(pill: 46, radius: 14, border: 0.2, padding: 18, icon: 17) }
        if v.majorVersion >= 13 { return Look(pill: 40, radius: 8, border: 0.08, padding: 16, icon: 15) }
        return Look(pill: 36, radius: 6, border: 0, padding: 14, icon: 14)
    }()
}

// MARK: - Logo, interfaces, ouverture à la connexion

enum Logo {
    static func image() -> NSImage {
        let img = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            let path = NSBezierPath()
            func p(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
                return NSPoint(x: (x - 216) * 0.025157 + 9, y: (y - 298) * 0.025157 + 9)
            }
            path.move(to: p(12.18, 62.24))
            path.curve(to: p(8.09, 500.07), controlPoint1: p(-19.11, 131.63), controlPoint2: p(83.58, 313.3))
            path.curve(to: p(160.82, 333.53), controlPoint1: p(-40.67, 620.7), controlPoint2: p(144.93, 415.06))
            path.curve(to: p(111.38, 118.04), controlPoint1: p(176.71, 252), controlPoint2: p(13.65, 47.81))
            path.curve(to: p(337.38, 155.64), controlPoint1: p(209.1, 188.28), controlPoint2: p(298.38, 118.36))
            path.curve(to: p(301.79, 339.2), controlPoint1: p(376.38, 192.92), controlPoint2: p(370.11, 276.77))
            path.curve(to: p(208.56, 588.14), controlPoint1: p(232.9, 402.16), controlPoint2: p(123.77, 597.3))
            path.curve(to: p(432.82, 352.12), controlPoint1: p(293.35, 578.98), controlPoint2: p(415.59, 454.64))
            path.curve(to: p(380.02, 33.85), controlPoint1: p(450.05, 249.6), controlPoint2: p(419.52, 78.58))
            path.curve(to: p(200.42, 47.66), controlPoint1: p(340.52, -10.88), controlPoint2: p(267, 100.43))
            path.curve(to: p(12.18, 62.24), controlPoint1: p(105.49, -27.59), controlPoint2: p(43.47, -7.15))
            path.close()
            NSColor.black.setFill()
            path.fill()
            return true
        }
        img.isTemplate = true
        return img
    }
}

enum LoginItem {
    static var url: URL {
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents/fr.raccoe.app.plist")
    }

    static var isOn: Bool { return FileManager.default.fileExists(atPath: url.path) }

    static func set(_ on: Bool) {
        if !on {
            try? FileManager.default.removeItem(at: url)
            return
        }
        guard let exe = Bundle.main.executablePath else { return }
        let d: [String: Any] = ["Label": "fr.raccoe.app", "ProgramArguments": [exe], "RunAtLoad": true]
        guard let data = try? PropertyListSerialization.data(fromPropertyList: d, format: .xml, options: 0) else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url)
    }
}

// MARK: - Mises à jour

func runStatus(_ path: String, _ args: [String]) -> Int32 {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: path)
    p.arguments = args
    p.standardOutput = Pipe()
    p.standardError = Pipe()
    do { try p.run() } catch { return -1 }
    p.waitUntilExit()
    return p.terminationStatus
}

final class Updater: ObservableObject {
    static let shared = Updater()

    enum Phase { case idle, checking, available, working, failed, upToDate }

    @Published var phase: Phase = .idle
    @Published var message: String = ""
    static var repo: String {
        return ((Bundle.main.object(forInfoDictionaryKey: "RaccoeRepo") as? String) ?? "").trimmingCharacters(in: .whitespaces)
    }

    @Published var feed: String = UserDefaults.standard.string(forKey: "updateFeed")
        ?? (Updater.repo.isEmpty ? "" : "https://api.github.com/repos/" + Updater.repo + "/releases/latest") {
        didSet { UserDefaults.standard.set(feed, forKey: "updateFeed") }
    }

    private var zipURL = ""
    private var sha = ""
    private var logPath: String { return NSTemporaryDirectory() + "raccoe-update.log" }

    static var current: String {
        return (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0"
    }

    static func newer(_ a: String, than b: String) -> Bool {
        let x: [Int] = a.split(separator: ".").map { Int($0.filter { $0.isNumber }) ?? 0 }
        let y: [Int] = b.split(separator: ".").map { Int($0.filter { $0.isNumber }) ?? 0 }
        let n = max(x.count, y.count)
        for i in 0..<n {
            let u = i < x.count ? x[i] : 0
            let v = i < y.count ? y[i] : 0
            if u != v { return u > v }
        }
        return false
    }

    private func set(_ ph: Phase, _ msg: String) {
        DispatchQueue.main.async {
            self.phase = ph
            self.message = msg
        }
    }

    // Fichier JSON : {"version":"3.2","url":"https://…/Raccoe.zip","sha256":"…"} ou une « release » GitHub.
    private func parse(_ data: Data) -> (String, String, String)? {
        guard let o = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        var v: String = (o["version"] as? String) ?? (o["tag_name"] as? String) ?? ""
        if v.hasPrefix("v") { v.removeFirst() }
        var u: String = (o["url"] as? String) ?? ""
        if u.isEmpty, let assets = o["assets"] as? [[String: Any]] {
            for a in assets {
                if let b = a["browser_download_url"] as? String, b.hasSuffix(".zip") { u = b; break }
            }
        }
        if v.isEmpty || u.isEmpty { return nil }
        return (v, u, ((o["sha256"] as? String) ?? "").lowercased())
    }

    func check() {
        let f = feed.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let u = URL(string: f), u.scheme == "https" else {
            set(.failed, Txt.t("badfeed"))
            return
        }
        set(.checking, Txt.t("checking"))
        var req = URLRequest(url: u, timeoutInterval: 10)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let d = data, let r = self.parse(d) else {
                self.set(.failed, Txt.t("unreadable"))
                return
            }
            self.zipURL = r.1
            self.sha = r.2
            if Updater.newer(r.0, than: Updater.current) {
                self.set(.available, Txt.t("newer") + " " + r.0)
            } else {
                self.set(.upToDate, Txt.t("uptodate"))
            }
        }.resume()
    }

    func install() {
        guard phase == .available, let zu = URL(string: zipURL), zu.scheme == "https" else { return }
        set(.working, Txt.t("working"))
        let root = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("raccoe-update", isDirectory: true)
        try? FileManager.default.removeItem(at: root)
        try? FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        URLSession.shared.downloadTask(with: URLRequest(url: zu, timeoutInterval: 120)) { tmp, resp, err in
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            guard let tmp = tmp, err == nil, code == 200 else {
                self.set(.failed, Txt.t("failed"))
                return
            }
            let zip = root.appendingPathComponent("Raccoe.zip")
            do { try FileManager.default.moveItem(at: tmp, to: zip) } catch {
                self.set(.failed, Txt.t("failed"))
                return
            }
            if !self.sha.isEmpty {
                let out = shell("/usr/bin/shasum", ["-a", "256", zip.path]) ?? ""
                let got = String(out.split(separator: " ").first ?? "").lowercased()
                if got != self.sha {
                    self.set(.failed, Txt.t("failed"))
                    return
                }
            }
            let src = root.appendingPathComponent("src", isDirectory: true)
            guard runStatus("/usr/bin/ditto", ["-x", "-k", zip.path, src.path]) == 0,
                  let folder = self.findInstaller(src) else {
                self.set(.failed, Txt.t("failed"))
                return
            }
            let script = "cd \"$1\" && chmod +x ./Installer.command && RACCOE_AUTO=1 nohup /bin/bash ./Installer.command > \"$2\" 2>&1 &"
            if runStatus("/bin/sh", ["-c", script, "sh", folder.path, self.logPath]) != 0 {
                self.set(.failed, Txt.t("failed"))
            }
        }.resume()
    }

    private func findInstaller(_ dir: URL) -> URL? {
        guard let en = FileManager.default.enumerator(at: dir, includingPropertiesForKeys: nil) else { return nil }
        for case let u as URL in en where u.lastPathComponent == "Installer.command" {
            let folder = u.deletingLastPathComponent()
            if FileManager.default.fileExists(atPath: folder.appendingPathComponent("Sources/main.swift").path) { return folder }
        }
        return nil
    }
}

// MARK: - Modèle

struct OutDevice: Identifiable, Equatable {
    let id: AudioDeviceID
    let name: String
}

final class Mixer: ObservableObject {
    @Published var outputs: [OutDevice] = []
    @Published var current: AudioDeviceID = 0
    @Published var volume: Float = 0
    @Published var muted: Bool = false
    @Published var micVolume: Float? = nil

    @Published var dynamicIcon: Bool = (UserDefaults.standard.object(forKey: "dynIcon") as? Bool) ?? true {
        didSet { UserDefaults.standard.set(dynamicIcon, forKey: "dynIcon") }
    }
    @Published var lang: String = UserDefaults.standard.string(forKey: "lang") ?? "auto" {
        didSet { UserDefaults.standard.set(lang, forKey: "lang") }
    }
    @Published var page: Int = 0
    var accent: Color { return Color.accentColor }
    var dragging = false
    private var savedVolume: Float = 0.5

    func refresh() {
        let all = HAL.devices()
        var outs: [OutDevice] = []
        for id in all where HAL.hasStreams(id, output: true) {
            let n = HAL.name(id)
            if n.hasPrefix("CADefaultDeviceAggregate") { continue }
            outs.append(OutDevice(id: id, name: n))
        }
        if outs != outputs { outputs = outs }

        let cur = HAL.defaultDevice(output: true)
        if cur != current { current = cur }
        if dragging { return }

        if let v = HAL.volume(cur, output: true), abs(v - volume) > 0.001 { volume = v }
        let m: Bool = HAL.muted(cur) ?? (HAL.volume(cur, output: true) == 0)
        if m != muted { muted = m }

        let mic = HAL.defaultDevice(output: false)
        let mv: Float? = mic == 0 ? nil : HAL.volume(mic, output: false)
        if mv != micVolume { micVolume = mv }
    }

    func setVolume(_ v: Float) {
        let value = min(1, max(0, v))
        volume = value
        if muted && value > 0 {
            muted = false
            _ = HAL.setMuted(current, false)
        }
        HAL.setVolume(current, value, output: true)
    }

    func toggleMute() {
        if HAL.muted(current) != nil {
            let target = !muted
            if HAL.setMuted(current, target) { muted = target }
        } else if muted {
            muted = false
            setVolume(savedVolume)
        } else {
            savedVolume = volume > 0 ? volume : 0.5
            muted = true
            HAL.setVolume(current, 0, output: true)
        }
    }

    func setMic(_ v: Float) {
        let value = min(1, max(0, v))
        micVolume = value
        let mic = HAL.defaultDevice(output: false)
        if mic != 0 { HAL.setVolume(mic, value, output: false) }
    }

    func select(_ id: AudioDeviceID) {
        HAL.setDefault(id)
        current = id
        dragging = false
        refresh()
    }
}

// MARK: - Vues

enum Haptic {
    static func tap() {
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .default)
    }
}

struct Pill: View {
    let icon: String
    let title: String
    let value: Float
    let onSet: (Float) -> Void
    let onIcon: () -> Void
    let onDrag: (Bool) -> Void
    var tint: Color = Color.primary

    private var height: CGFloat { return Look.current.pill }

    var body: some View {
        GeometryReader { g in
            self.track(g.size.width)
        }
        .frame(height: height)
    }

    private func track(_ w: CGFloat) -> some View {
        let fill: CGFloat = height + (w - height) * CGFloat(value)
        return ZStack(alignment: .leading) {
            Capsule().fill(Color.primary.opacity(0.07))
            Capsule().stroke(Color.primary.opacity(Look.current.border), lineWidth: 0.5)
            Capsule().fill(tint.opacity(0.35)).frame(width: fill)
            Color.clear
                .contentShape(Rectangle())
                .gesture(dragGesture(w))
            HStack(spacing: 0) {
                Button(action: { Haptic.tap(); onIcon() }) {
                    Image(systemName: icon)
                        .font(.system(size: Look.current.icon, weight: .medium))
                        .frame(width: height, height: height)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .allowsHitTesting(false)
                Spacer()
                Text("\(Int((value * 100).rounded()))")
                    .font(.system(size: 12, weight: .regular).monospacedDigit())
                    .foregroundColor(.secondary)
                    .padding(.trailing, 16)
                    .allowsHitTesting(false)
            }
        }
    }

    private func dragGesture(_ w: CGFloat) -> some Gesture {
        return DragGesture(minimumDistance: 0)
            .onChanged { drag in
                onDrag(true)
                let raw: CGFloat = (drag.location.x - height) / max(1, w - height)
                let v: Float = Float(min(1, max(0, raw)))
                if v != value && (v == 0 || v == 1) { Haptic.tap() }
                onSet(v)
            }
            .onEnded { _ in onDrag(false) }
    }
}

struct DeviceRow: View {
    let device: OutDevice
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .opacity(selected ? 1 : 0)
                    .frame(width: 14)
                Text(device.name)
                    .font(.system(size: 13))
                    .lineLimit(1)
                Spacer()
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(RoundedRectangle(cornerRadius: Look.current.radius).fill(Color.primary.opacity(selected ? 0.08 : 0)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct RootView: View {
    @ObservedObject var m: Mixer
    @ObservedObject var up: Updater = Updater.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if m.page == 0 {
                mixerPage
            } else {
                SettingsView(m: m, up: up)
            }
        }
        .padding(Look.current.padding)
        .frame(width: 300)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(nsImage: Logo.image())
                .renderingMode(.template)
                .frame(width: 18, height: 18)
            Text("Raccoe").font(.system(size: 13, weight: .semibold))
            Spacer()
            Button(action: { m.page = 1 }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "gearshape.fill").font(.system(size: 13, weight: .medium))
                    if up.phase == .available {
                        Circle().fill(Color.red).frame(width: 7, height: 7).offset(x: 3, y: -3)
                    }
                }
            }
            .buttonStyle(.plain)
            .foregroundColor(.secondary)
            .help(Txt.t("settings"))
        }
    }

    private var mixerPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            Pill(icon: (m.muted || m.volume == 0) ? "speaker.slash.fill" : "speaker.wave.2.fill",
                 title: Txt.t("sound"),
                 value: m.muted ? 0 : m.volume,
                 onSet: { v in m.setVolume(v) },
                 onIcon: { m.toggleMute() },
                 onDrag: { d in m.dragging = d },
                 tint: m.accent)
            micPill
            Text(Txt.t("output"))
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.top, 4)
                .padding(.leading, 8)
            VStack(spacing: 2) {
                ForEach(m.outputs) { d in
                    DeviceRow(device: d, selected: d.id == m.current, action: { m.select(d.id) })
                }
            }
        }
    }

    @ViewBuilder private var micPill: some View {
        if let mv = m.micVolume {
            Pill(icon: "mic.fill",
                 title: Txt.t("mic"),
                 value: mv,
                 onSet: { v in m.setMic(v) },
                 onIcon: { m.setMic(mv > 0 ? 0 : 0.7) },
                 onDrag: { d in m.dragging = d },
                 tint: m.accent)
        }
    }
}

struct SettingsView: View {
    @ObservedObject var m: Mixer
    @ObservedObject var up: Updater
    @State private var login: Bool = LoginItem.isOn

    private let langs: [(String, String)] = [("fr", "Français"), ("en", "English"), ("es", "Español"),
                                             ("de", "Deutsch"), ("it", "Italiano"), ("pt", "Português")]

    private func caption(_ k: String) -> some View {
        return Text(Txt.t(k)).font(.system(size: 10, weight: .semibold)).foregroundColor(.secondary)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Button(action: { m.page = 0 }) {
                    Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold))
                }
                .buttonStyle(.plain)
                Text(Txt.t("settings")).font(.system(size: 13, weight: .semibold))
                Spacer()
            }
            appearanceSection
            generalSection
            updatesSection
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            caption("language")
            Picker("", selection: $m.lang) {
                Text(Txt.t("auto")).tag("auto")
                ForEach(langs, id: \.0) { l in Text(l.1).tag(l.0) }
            }
            .labelsHidden()
        }
    }

    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            caption("general")
            Toggle(Txt.t("dyn"), isOn: $m.dynamicIcon).toggleStyle(.switch).font(.system(size: 12))
            Toggle(Txt.t("login"), isOn: Binding(get: { login }, set: { v in login = v; LoginItem.set(v) }))
                .toggleStyle(.switch).font(.system(size: 12))
        }
    }

    private var updatesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            caption("updates")
            TextField(Txt.t("feed"), text: $up.feed)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 11))
            HStack(spacing: 8) {
                Button(Txt.t("check")) { up.check() }
                if up.phase == .available {
                    Button(Txt.t("install")) { up.install() }
                }
                Spacer()
                if !Updater.repo.isEmpty {
                    Button(Txt.t("opensrc")) {
                        if let u = URL(string: "https://github.com/" + Updater.repo) { NSWorkspace.shared.open(u) }
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                }
                Text(Txt.t("version") + " " + Updater.current).font(.system(size: 11)).foregroundColor(.secondary)
            }
            if !up.message.isEmpty {
                Text(up.message)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Icône qui suit la lecture

func shell(_ path: String, _ args: [String], timeout: TimeInterval = 4) -> String? {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: path)
    p.arguments = args
    let out = Pipe()
    p.standardOutput = out
    p.standardError = Pipe()
    do { try p.run() } catch { return nil }
    let killer = DispatchWorkItem { if p.isRunning { p.terminate() } }
    DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: killer)
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    killer.cancel()
    let text = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return text.isEmpty ? nil : text
}

func osa(_ script: String) -> String? {
    return shell("/usr/bin/osascript", ["-e", script])
}

func fetch(_ urlString: String) -> Data? {
    guard let u = URL(string: urlString) else { return nil }
    var req = URLRequest(url: u, timeoutInterval: 5)
    req.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15", forHTTPHeaderField: "User-Agent")
    req.setValue("CONSENT=YES+1; SOCS=CAI", forHTTPHeaderField: "Cookie")
    let sem = DispatchSemaphore(value: 0)
    var result: Data? = nil
    URLSession.shared.dataTask(with: req) { d, _, _ in
        result = d
        sem.signal()
    }.resume()
    _ = sem.wait(timeout: .now() + 6)
    return result
}

final class NowIcon {
    struct Browser { let bundle: String; let app: String; let tab: String }
    static let browsers: [Browser] = [
        Browser(bundle: "com.apple.Safari", app: "Safari", tab: "current tab"),
        Browser(bundle: "com.google.Chrome", app: "Google Chrome", tab: "active tab"),
        Browser(bundle: "com.brave.Browser", app: "Brave Browser", tab: "active tab"),
        Browser(bundle: "com.microsoft.edgemac", app: "Microsoft Edge", tab: "active tab"),
        Browser(bundle: "company.thebrowser.Browser", app: "Arc", tab: "active tab")
    ]
    static let platforms: [String] = [
        "netflix.com", "disneyplus.com", "primevideo.com", "twitch.tv", "max.com", "tv.apple.com",
        "canalplus.com", "crunchyroll.com", "open.spotify.com", "soundcloud.com", "deezer.com", "music.youtube.com"
    ]

    var onChange: ((NSImage?) -> Void)?
    private var busy = false
    private var lastKey = "?"
    private var cache: [String: NSImage] = [:]

    func reset() { lastKey = "?" }

    func poll() {
        if busy { return }
        busy = true
        DispatchQueue.global(qos: .utility).async {
            let r = self.compute()
            DispatchQueue.main.async {
                self.busy = false
                if r.0 == self.lastKey { return }
                self.lastKey = r.0
                self.onChange?(r.1.map { NowIcon.square($0) })
            }
        }
    }

    static func square(_ img: NSImage) -> NSImage {
        let out = NSImage(size: NSSize(width: 18, height: 18))
        out.lockFocus()
        let r = NSRect(x: 1, y: 1, width: 16, height: 16)
        NSBezierPath(roundedRect: r, xRadius: 4, yRadius: 4).addClip()
        img.draw(in: r, from: .zero, operation: .sourceOver, fraction: 1)
        out.unlockFocus()
        out.isTemplate = false
        return out
    }

    private func cached(_ key: String, _ make: () -> NSImage?) -> (String, NSImage?) {
        if let c = cache[key] { return (key, c) }
        if let m = make() {
            if cache.count > 40 { cache.removeAll() }
            cache[key] = m
            return (key, m)
        }
        return (key + "!", nil)
    }

    private func compute() -> (String, NSImage?) {
        guard HAL.isRunning(HAL.defaultDevice(output: true)) else { return ("none", nil) }
        let apps = NSWorkspace.shared.runningApplications
        func app(_ b: String) -> NSRunningApplication? { return apps.first { $0.bundleIdentifier == b } }

        // 1. Lecteurs de musique : la pochette.
        if let a = app("com.apple.Music"),
           let r = osa("try\ntell application \"Music\" to if player state is playing then return \"playing|\" & (name of current track) & (artist of current track)\nend try"),
           r.hasPrefix("playing|") {
            return cached("m:" + r) { NowIcon.musicCover() ?? a.icon }
        }
        if let a = app("com.spotify.client"),
           let r = osa("try\ntell application \"Spotify\" to if player state is playing then return (artwork url of current track) & \"|\" & (id of current track)\nend try"),
           let url = r.split(separator: "|").first {
            return cached("s:" + r) {
                if let d = fetch(String(url)), let i = NSImage(data: d) { return i }
                return a.icon
            }
        }

        // 2. Navigateurs : créateur de la vidéo, plateforme, sinon l'app.
        for b in NowIcon.browsers {
            guard let ba = app(b.bundle) else { continue }
            let script = "try\ntell application \"" + b.app + "\" to return URL of " + b.tab + " of front window\nend try"
            guard let url = osa(script), let host = URL(string: url)?.host else { continue }
            let isYT: Bool = (host.hasSuffix("youtube.com") && !host.hasPrefix("music.") && url.contains("/watch")) || host == "youtu.be"
            if isYT {
                let res = cached("y:" + url) { NowIcon.creator(url) }
                if res.1 != nil { return res }
            }
            for p in NowIcon.platforms where host.hasSuffix(p) {
                let res = cached("p:" + p) { () -> NSImage? in
                    if let d = fetch("https://www.google.com/s2/favicons?domain=" + p + "&sz=64"), let i = NSImage(data: d) { return i }
                    return nil
                }
                if res.1 != nil { return res }
            }
            if NSWorkspace.shared.frontmostApplication?.bundleIdentifier == b.bundle {
                return cached("a:" + b.bundle) { ba.icon }
            }
        }
        return ("other", nil)
    }

    private static func musicCover() -> NSImage? {
        let path = NSTemporaryDirectory() + "raccoe-art.dat"
        let script = "try\ntell application \"Music\" to set d to raw data of artwork 1 of current track\nset f to open for access POSIX file \"" + path + "\" with write permission\nset eof f to 0\nwrite d to f\nclose access f\nreturn \"ok\"\nend try"
        guard osa(script) == "ok", let data = FileManager.default.contents(atPath: path) else { return nil }
        return NSImage(data: data)
    }

    private static func creator(_ videoURL: String) -> NSImage? {
        guard let enc = videoURL.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let d = fetch("https://www.youtube.com/oembed?format=json&url=" + enc),
              let obj = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
              let author = obj["author_url"] as? String,
              let page = fetch(author),
              let html = String(data: page, encoding: .utf8),
              let re = try? NSRegularExpression(pattern: "<meta property=\"og:image\" content=\"([^\"]+)\""),
              let m = re.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let r = Range(m.range(at: 1), in: html),
              let img = fetch(String(html[r])) else { return nil }
        return NSImage(data: img)
    }
}

// MARK: - App

final class AppDelegate: NSObject, NSApplicationDelegate {
    let mixer = Mixer()
    var item: NSStatusItem?
    let popover = NSPopover()
    var timer: Timer?
    var bag = Set<AnyCancellable>()
    let now = NowIcon()
    var playIcon: NSImage? = nil

    func applicationDidFinishLaunching(_ notification: Notification) {
        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.target = self
        status.button?.action = #selector(toggle(_:))
        status.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        item = status

        let host = NSHostingController(rootView: RootView(m: mixer))
        popover.contentViewController = host
        popover.behavior = .transient
        popover.animates = true

        checkSystemChange()
        mixer.refresh()
        now.onChange = { [weak self] img in
            self?.playIcon = img
            self?.updateIcon()
        }
        now.poll()
        updateIcon()

        mixer.$outputs.dropFirst().sink { [weak self] _ in
            DispatchQueue.main.async { self?.resize() }
        }.store(in: &bag)
        mixer.$page.dropFirst().sink { [weak self] _ in
            DispatchQueue.main.async { self?.resize() }
        }.store(in: &bag)
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
            if !Updater.shared.feed.isEmpty { Updater.shared.check() }
        }

        let t = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.mixer.refresh()
            self?.updateIcon()
        }
        RunLoop.main.add(t, forMode: .common)
        let t2 = Timer(timeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.mixer.dynamicIcon {
                self.now.poll()
            } else if self.playIcon != nil {
                self.playIcon = nil
                self.now.reset()
                self.updateIcon()
            }
        }
        RunLoop.main.add(t2, forMode: .common)
        timer = t
    }

    // Après une mise à jour de macOS : la version est relevée, et l'app se refabrique pour le nouveau système.
    func checkSystemChange() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        let now = String(v.majorVersion) + "." + String(v.minorVersion)
        let ud = UserDefaults.standard
        let last = ud.string(forKey: "lastOS")
        ud.set(now, forKey: "lastOS")
        guard let l = last, l != now else { return }
        let lastMajor = l.split(separator: ".").first.map { String($0) } ?? ""
        if lastMajor == String(v.majorVersion) { return }
        let dir = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Raccoe/source")
        guard FileManager.default.fileExists(atPath: dir.appendingPathComponent("Installer.command").path) else { return }
        let script = "cd \"$1\" && RACCOE_AUTO=1 nohup /bin/bash ./Installer.command > /dev/null 2>&1 &"
        _ = runStatus("/bin/sh", ["-c", script, "sh", dir.path])
    }

    func updateIcon() {
        if mixer.dynamicIcon, let p = playIcon {
            item?.button?.image = p
            return
        }
        item?.button?.image = Logo.image()
    }

    func resize() {
        guard let v = popover.contentViewController?.view else { return }
        v.layoutSubtreeIfNeeded()
        let s = v.fittingSize
        if s.height > 80 { popover.contentSize = NSSize(width: 300, height: s.height) }
    }

    @objc func quit() { NSApp.terminate(nil) }

    @objc func toggle(_ sender: Any?) {
        if let ev = NSApp.currentEvent, ev.type == .rightMouseUp, let b = item?.button {
            let menu = NSMenu()
            let quitItem = NSMenuItem(title: Txt.t("quit"), action: #selector(quit), keyEquivalent: "q")
            quitItem.target = self
            menu.addItem(quitItem)
            NSMenu.popUpContextMenu(menu, with: ev, for: b)
            return
        }
        if popover.isShown {
            popover.performClose(nil)
        } else if let b = item?.button {
            mixer.page = 0
            mixer.refresh()
            resize()
            popover.show(relativeTo: b.bounds, of: b, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
