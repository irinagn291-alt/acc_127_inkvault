import Alamofire
import OneSignalFramework
import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        AppConfiguration.serverBaseURL = "https://iosapp-inkvault.pro"

        OneSignal.initialize("2157461f-6a82-44f7-a8eb-9ae7fe27dbb8", withLaunchOptions: launchOptions)
        OneSignal.Notifications.requestPermission({ _ in }, fallbackToSettings: false)
        application.registerForRemoteNotifications()

        return true
    }
}
