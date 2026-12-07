import UIKit
import Capacitor
import FirebaseCore
import FirebaseMessaging

// KRONAXIS · Infinity Mais (07/12/2026): igual ao modelo do Capacitor + Firebase para os avisos no celular.
// A configuração do Firebase vem do Info.plist (gravada na montagem a partir do Secret GOOGLE_SERVICE_INFO_PLIST).
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let i = Bundle.main.infoDictionary ?? [:]
        if let appId = i["KXFirebaseAppID"] as? String, let sender = i["KXFirebaseSenderID"] as? String, !appId.isEmpty, FirebaseApp.app() == nil {
            let o = FirebaseOptions(googleAppID: appId, gcmSenderID: sender)
            o.apiKey = i["KXFirebaseAPIKey"] as? String
            o.projectID = i["KXFirebaseProjectID"] as? String
            o.bundleID = Bundle.main.bundleIdentifier ?? ""
            FirebaseApp.configure(options: o)
        }
        // pede à Apple o endereço do aparelho logo ao abrir (não mostra nada ao cliente; a permissão dos avisos é pedida pelo app)
        application.registerForRemoteNotifications()
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        ApplicationDelegateProxy.shared.application(application, supportedInterfaceOrientationsFor: window)
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // entrega o endereço do aparelho (APNs) ao Firebase sem depender da troca automática de métodos
        if FirebaseApp.app() != nil { Messaging.messaging().apnsToken = deviceToken }
        NotificationCenter.default.post(name: .capacitorDidRegisterForRemoteNotifications, object: deviceToken)
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        NotificationCenter.default.post(name: .capacitorDidFailToRegisterForRemoteNotifications, object: error)
    }
}
