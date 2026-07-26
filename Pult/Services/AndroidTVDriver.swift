import AndroidTVRemoteControl
import Foundation
import Security

final class AndroidTVDriver: TVDriving {
    var eventHandler: ((TVDriverEvent) -> Void)?

    private let queue = DispatchQueue(label: "com.pult.android-tv-driver")
    private let cryptoManager: CryptoManager
    private let pairingManager: PairingManager
    private let remoteManager: RemoteManager

    private var currentDevice: TVDevice?
    private var shouldAttemptPairing = false
    private var pairingAttempted = false
    private var wasConnected = false
    private var reportedModel: String?

    init(bundle: Bundle = .main) {
        let cryptoManager = CryptoManager()
        cryptoManager.clientPublicCertificate = {
            guard let url = bundle.url(
                forResource: "pult-client",
                withExtension: "der"
            ) else {
                return .Error(
                    .loadCertFromURLError(CertificateResourceError.missingPublicCertificate)
                )
            }

            return CertManager().getSecKey(url)
        }

        let tlsManager = TLSManager {
            guard let url = bundle.url(
                forResource: "pult-client",
                withExtension: "p12"
            ) else {
                return .Error(
                    .loadCertFromURLError(CertificateResourceError.missingIdentity)
                )
            }

            return CertManager().cert(url, "")
        }

        tlsManager.secTrustClosure = { trust in
            cryptoManager.serverPublicCertificate = {
                guard let key = SecTrustCopyKey(trust) else {
                    return .Error(.secTrustCopyKeyError)
                }
                return .Result(key)
            }
        }

        let version = bundle.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "0.1.0"
        let build = bundle.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "1"

        self.cryptoManager = cryptoManager
        pairingManager = PairingManager(tlsManager, cryptoManager)
        remoteManager = RemoteManager(
            tlsManager,
            CommandNetwork.DeviceInfo("iPhone", "Apple", version, "Pult", build)
        )

        wireCallbacks()
    }

    func connect(to device: TVDevice, pairingIfNeeded: Bool) {
        queue.async {
            self.remoteManager.disconnect()
            self.pairingManager.disconnect()
            self.currentDevice = device
            self.shouldAttemptPairing = pairingIfNeeded
            self.pairingAttempted = false
            self.wasConnected = false
            self.reportedModel = nil
            self.emit(.connecting)
            self.remoteManager.connect(device.host, timeout: 8)
        }
    }

    func submitPairingCode(_ code: String) {
        queue.async {
            self.pairingManager.sendSecret(code.uppercased())
        }
    }

    func send(_ command: RemoteCommand) {
        queue.async {
            guard self.wasConnected else {
                self.emit(.disconnected("Reconnect to your TV before sending a command."))
                return
            }

            self.remoteManager.send(KeyPress(command.androidTVKey))
        }
    }

    func disconnect() {
        queue.async {
            self.wasConnected = false
            self.shouldAttemptPairing = false
            self.remoteManager.disconnect()
            self.pairingManager.disconnect()
        }
    }

    private func wireCallbacks() {
        remoteManager.stateChanged = { [weak self] state in
            self?.queue.async {
                self?.handleRemoteState(state)
            }
        }

        pairingManager.stateChanged = { [weak self] state in
            self?.queue.async {
                self?.handlePairingState(state)
            }
        }
    }

    private func handleRemoteState(_ state: RemoteManager.RemoteState) {
        switch state {
        case .paired:
            wasConnected = true
            emit(.connected(model: reportedModel ?? currentDevice?.name))

        case .fisrtConfigMessageReceived(let deviceInfo):
            reportedModel = deviceInfo.model

        case .error(let error):
            if wasConnected {
                wasConnected = false
                emit(.disconnected(Self.userMessage(for: error)))
            } else if shouldAttemptPairing, !pairingAttempted,
                      let currentDevice {
                pairingAttempted = true
                emit(.pairingStarted)
                pairingManager.connect(
                    currentDevice.host,
                    "Pult",
                    "iPhone",
                    timeout: 8
                )
            } else {
                emit(.connectionFailed(Self.userMessage(for: error)))
            }

        default:
            break
        }
    }

    private func handlePairingState(_ state: PairingManager.PairingState) {
        switch state {
        case .waitingCode:
            emit(.awaitingPairingCode)

        case .successPaired:
            guard let currentDevice else {
                return
            }

            shouldAttemptPairing = false
            emit(.connecting)
            remoteManager.connect(currentDevice.host, timeout: 8)

        case .error(let error):
            emit(.pairingFailed(Self.userMessage(for: error)))

        default:
            break
        }
    }

    private func emit(_ event: TVDriverEvent) {
        DispatchQueue.main.async {
            self.eventHandler?(event)
        }
    }

    private static func userMessage(
        for error: AndroidTVRemoteControlError
    ) -> String {
        switch error {
        case .wrongCode, .secretNotSuccess:
            return "That code did not match. Start pairing again and enter the new code."
        case .invalidCode:
            return "Enter the six-character code shown on your TV."
        case .connectionWaitingError, .connectionFailed:
            return "Pult could not reach the TV. Make sure both devices are on the same Wi-Fi network."
        case .connectionCanceled:
            return "The TV ended the connection."
        case .loadCertFromURLError, .createCertFromDataError,
             .secPKCS12ImportNotSuccess, .unexpectedCertData,
             .extractCFTypeRefError, .secIdentityCreateError:
            return "Pult could not load its secure pairing identity."
        default:
            return "The TV connection failed. Please try again."
        }
    }
}

private enum CertificateResourceError: LocalizedError {
    case missingPublicCertificate
    case missingIdentity

    var errorDescription: String? {
        switch self {
        case .missingPublicCertificate:
            return "pult-client.der is missing"
        case .missingIdentity:
            return "pult-client.p12 is missing"
        }
    }
}

private extension RemoteCommand {
    var androidTVKey: Key {
        switch self {
        case .up:
            return .KEYCODE_DPAD_UP
        case .down:
            return .KEYCODE_DPAD_DOWN
        case .left:
            return .KEYCODE_DPAD_LEFT
        case .right:
            return .KEYCODE_DPAD_RIGHT
        case .select:
            return .KEYCODE_DPAD_CENTER
        case .back:
            return .KEYCODE_BACK
        case .home:
            return .KEYCODE_HOME
        case .volumeUp:
            return .KEYCODE_VOLUME_UP
        case .volumeDown:
            return .KEYCODE_VOLUME_DOWN
        case .mute:
            return .KEYCODE_VOLUME_MUTE
        case .playPause:
            return .KEYCODE_MEDIA_PLAY_PAUSE
        }
    }
}
