import ActivityKit
import Foundation

// Compiled into two modules: this plugin (which starts, updates and ends the
// activity) and the app's widget extension (which draws it). ActivityKit
// matches the two by type name and by the coded shape, so there is one file
// and the extension target references it by path. Keep it free of Flutter
// and UIKit.

/// One running thing (a countdown, a stopwatch) shown as a Live Activity.
@available(iOS 16.1, *)
struct RunningActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    enum Mode: String, Codable {
      case countdown, countUp, paused
    }

    struct Action: Codable, Hashable {
      /// Comes back in the URL and picks the icon: pause, resume, reset, lap.
      var id: String
      /// What VoiceOver reads.
      var label: String
    }

    var title: String
    var detail: String?
    var mode: Mode
    var startedAt: Date?
    var endsAt: Date?
    var pausedSeconds: Int?
    var actions: [Action]
  }

  /// Which activity this is; at most one is shown per id.
  var id: String

  /// A button is a link `<scheme>://<activity id>/<action id>`; the app
  /// declares the scheme in its Info.plist and the plugin consumes the URL.
  static let urlScheme = "quietflip-activity"

  static func url(id: String, action: String) -> URL? {
    var parts = URLComponents()
    parts.scheme = urlScheme
    parts.host = id
    parts.path = "/" + action
    return parts.url
  }
}
