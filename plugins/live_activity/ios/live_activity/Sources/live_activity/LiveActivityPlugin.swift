import ActivityKit
import Flutter
import UIKit

/// Starts, updates and ends Live Activities, and turns the URLs their
/// buttons open into presses for Dart.
public class LiveActivityPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
  private let channel: FlutterMethodChannel
  /// Whether Dart has asked for presses; until then the latest is kept.
  private var listening = false
  private var pending: [String: String]?

  init(channel: FlutterMethodChannel) {
    self.channel = channel
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "live.iajaykumar.live_activity", binaryMessenger: registrar.messenger())
    let instance = LiveActivityPlugin(channel: channel)
    registrar.addMethodCallDelegate(instance, channel: channel)
    registrar.addSceneDelegate(instance)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isSupported":
      if #available(iOS 16.2, *) {
        result(ActivityAuthorizationInfo().areActivitiesEnabled)
      } else {
        result(false)
      }
    case "listen":
      listening = true
      result(pending)
      pending = nil
    case "show":
      guard #available(iOS 16.2, *) else { return result(Self.unsupported) }
      guard let arguments = call.arguments as? [String: Any],
        let id = arguments["id"] as? String, !id.isEmpty,
        let state = Self.state(arguments)
      else {
        return result(FlutterError(code: "bad_args", message: "show: \(call.arguments ?? "nil")", details: nil))
      }
      Task { @MainActor in
        do {
          try await Self.show(id: id, state: state)
          result(nil)
        } catch {
          result(FlutterError(code: "show_failed", message: "\(error)", details: nil))
        }
      }
    case "end":
      guard #available(iOS 16.2, *) else { return result(nil) }
      guard let id = call.arguments as? String else {
        return result(FlutterError(code: "bad_args", message: "end: \(call.arguments ?? "nil")", details: nil))
      }
      Task { @MainActor in
        // Also one left over from an earlier launch of the app.
        for activity in Activity<RunningActivityAttributes>.activities where activity.attributes.id == id {
          await activity.end(nil, dismissalPolicy: .immediate)
        }
        result(nil)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private static let unsupported = FlutterError(
    code: "unsupported", message: "Live Activities need iOS 16.2", details: nil)

  @available(iOS 16.2, *)
  private static func state(_ arguments: [String: Any]) -> RunningActivityAttributes.ContentState? {
    func date(_ key: String) -> Date? {
      (arguments[key] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue / 1000) }
    }
    guard let title = arguments["title"] as? String,
      let mode = (arguments["mode"] as? String).flatMap(RunningActivityAttributes.ContentState.Mode.init),
      let actions = arguments["actions"] as? [[String: String]]
    else { return nil }
    let state = RunningActivityAttributes.ContentState(
      title: title,
      detail: arguments["detail"] as? String,
      mode: mode,
      startedAt: date("startedAt"),
      endsAt: date("endsAt"),
      pausedSeconds: (arguments["pausedSeconds"] as? NSNumber)?.intValue,
      actions: actions.compactMap { action in
        guard let id = action["id"], let label = action["label"] else { return nil }
        return .init(id: id, label: label)
      })
    // Each mode needs its own times, or the widget has nothing to draw.
    switch mode {
    case .countdown: return state.startedAt != nil && state.endsAt != nil ? state : nil
    case .countUp: return state.startedAt != nil ? state : nil
    case .paused: return state.pausedSeconds != nil ? state : nil
    }
  }

  @available(iOS 16.2, *)
  @MainActor
  private static func show(id: String, state: RunningActivityAttributes.ContentState) async throws {
    // The system redraws a stale activity: at the end of a countdown (the
    // widget then shows zeros and drops the buttons), and when a count up
    // reaches an hour (the widget then adds its hours card).
    let stale: Date?
    switch state.mode {
    case .countdown: stale = state.endsAt
    case .countUp: stale = state.startedAt.map { $0.addingTimeInterval(3600) }.flatMap { $0 > Date() ? $0 : nil }
    case .paused: stale = nil
    }
    let content = ActivityContent(state: state, staleDate: stale)
    // Activities outlive the app, so the system's list is the only record.
    let running = Activity<RunningActivityAttributes>.activities.filter {
      $0.attributes.id == id && $0.activityState != .ended && $0.activityState != .dismissed
    }
    if let activity = running.first {
      await activity.update(content)
    } else {
      _ = try Activity.request(attributes: RunningActivityAttributes(id: id), content: content, pushType: nil)
    }
  }

  // MARK: - Button URLs

  /// A URL that starts the app arrives here, before Dart runs. Returning
  /// true keeps Flutter from sending it to the router as a deep link.
  public func scene(
    _ scene: UIScene, willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    return consume(connectionOptions?.urlContexts ?? [])
  }

  public func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    return consume(URLContexts)
  }

  /// The press a button's URL stands for; nil for any other URL.
  private static func press(from url: URL) -> [String: String]? {
    guard #available(iOS 16.1, *), url.scheme == RunningActivityAttributes.urlScheme,
      let id = url.host, let action = url.pathComponents.last(where: { $0 != "/" })
    else { return nil }
    return ["id": id, "action": action]
  }

  /// Whether one of the URLs was a button's; other URLs stay with Flutter
  /// and the other plugins.
  private func consume(_ contexts: Set<UIOpenURLContext>) -> Bool {
    guard let press = contexts.lazy.compactMap({ Self.press(from: $0.url) }).first else {
      return false
    }
    if listening {
      channel.invokeMethod("press", arguments: press)
    } else {
      pending = press
    }
    return true
  }
}
