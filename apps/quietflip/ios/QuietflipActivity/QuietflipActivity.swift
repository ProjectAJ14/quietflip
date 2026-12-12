import ActivityKit
import SwiftUI
import WidgetKit

// The running timer or stopwatch on the lock screen and in the Dynamic
// Island. The app (through the live_activity plugin) decides what is shown;
// this only draws it. The time and the bar move by themselves: the system
// animates `Text(timerInterval:)` and `ProgressView(timerInterval:)`, so no
// update is needed per second.

@main
struct QuietflipActivityBundle: WidgetBundle {
  var body: some Widget {
    RunningActivityWidget()
  }
}

struct RunningActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: RunningActivityAttributes.self) { context in
      VStack(spacing: 12) {
        HStack(spacing: 8) {
          TitleLabel(title: context.state.title)
          Spacer(minLength: 8)
          DetailLabel(detail: context.state.detail)
        }
        TimeRow(id: context.attributes.id, state: context.state, stale: context.isStale)
        CountdownBar(state: context.state)
      }
      .padding(16)
      .background(ContainerRelativeShape().strokeBorder(Palette.ring, lineWidth: 1))
      .activityBackgroundTint(Palette.ground)
      .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          // Beside the camera a title is cut short ("Focus · R…"): a title
          // that does not fit there goes on its own line under it.
          TitleLabel(title: context.state.title)
            .dynamicIsland(verticalPlacement: .belowIfTooWide)
        }
        DynamicIslandExpandedRegion(.trailing) {
          DetailLabel(detail: context.state.detail)
        }
        DynamicIslandExpandedRegion(.bottom) {
          // No progress bar here: the island is at most 160 pt high, and the
          // title line and the cards fill it.
          TimeRow(id: context.attributes.id, state: context.state, stale: context.isStale)
        }
      } compactLeading: {
        BrandMark()
      } compactTrailing: {
        // A timer text takes all the room it is offered: fix its width.
        TimeText(state: context.state)
          .font(Palette.digits(size: 17))
          .monospacedDigit()
          .multilineTextAlignment(.trailing)
          .frame(width: context.state.fromAnHour ? 58 : 42, alignment: .trailing)
      } minimal: {
        BrandMark()
      }
    }
  }
}

// MARK: - Colours and type

private enum Palette {
  static let ground = Color.black
  static let ring = Color(hex: 0x2c2c2e)
  static let card = Color(hex: 0x161616)
  static let cardTop = Color(hex: 0x1e1e1e)
  static let lip = Color(hex: 0x2c2c2e)
  static let pin = Color(hex: 0x8e8e93)
  static let digit = Color(hex: 0xf5f5f5)
  static let secondary = Color(hex: 0xa1a1a1)
  static let button = Color(hex: 0x1c1c1e)
  static let track = Color(hex: 0x39393d)

  /// Barlow Condensed Bold, bundled with the extension (UIAppFonts).
  static func digits(size: CGFloat) -> Font {
    .custom("BarlowCondensed-Bold", fixedSize: size)
  }
}

extension Color {
  fileprivate init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xff) / 255,
      green: Double((hex >> 8) & 0xff) / 255,
      blue: Double(hex & 0xff) / 255)
  }
}

extension RunningActivityAttributes.ContentState {
  /// The whole hours of the time shown. Read when the view is built, which
  /// is at each update and when the activity goes stale.
  fileprivate var hours: Int {
    switch mode {
    case .countdown: return Int(max(0, (endsAt ?? .distantPast).timeIntervalSinceNow)) / 3600
    case .countUp: return Int(max(0, -(startedAt ?? .distantFuture).timeIntervalSinceNow)) / 3600
    case .paused: return (pausedSeconds ?? 0) / 3600
    }
  }

  /// Whether the time needs an hours field (`1:05:00`).
  fileprivate var fromAnHour: Bool { hours > 0 }

  /// The hours the cards show. A count up under an hour goes stale at the
  /// hour, which rebuilds the view; that rebuild can come a moment early, so
  /// a stale one is taken to have reached the hour.
  fileprivate func cardHours(stale: Bool) -> Int {
    mode == .countUp && stale ? max(hours, 1) : hours
  }

  /// Whether a countdown has run out (the app, when it is alive, ends the
  /// activity; this is what shows when it is not).
  fileprivate func isOver(stale: Bool) -> Bool {
    guard mode == .countdown else { return false }
    let left = (endsAt ?? .distantPast).timeIntervalSinceNow
    return left <= 0 || (stale && left < Self.early)
  }

  /// How early a stale rebuild is still taken as having reached its moment.
  private static let early: TimeInterval = 5
}

// MARK: - Title row

/// A flip card in outline: a rounded rectangle with its split line.
private struct BrandMark: View {
  var body: some View {
    RoundedRectangle(cornerRadius: 4)
      .strokeBorder(Color.white, lineWidth: 1.5)
      .overlay(Rectangle().fill(Color.white).frame(height: 1.5))
      .frame(width: 18, height: 18)
      .accessibilityHidden(true)
  }
}

private struct TitleLabel: View {
  let title: String

  var body: some View {
    HStack(spacing: 8) {
      BrandMark()
      Text(title)
        .font(.system(size: 15, weight: .semibold))
        .foregroundColor(.white)
        .lineLimit(1)
    }
  }
}

private struct DetailLabel: View {
  let detail: String?

  var body: some View {
    if let detail = detail {
      Text(detail)
        .font(.system(size: 13))
        .foregroundColor(Palette.secondary)
        .lineLimit(1)
    }
  }
}

// MARK: - Time

/// The time as text that the system keeps moving (static when paused).
private struct TimeText: View {
  let state: RunningActivityAttributes.ContentState

  var body: some View {
    switch state.mode {
    case .countdown:
      let end = state.endsAt ?? Date()
      Text(timerInterval: min(state.startedAt ?? end, end)...end, countsDown: true)
        .foregroundColor(Palette.digit)
    case .countUp:
      Text(timerInterval: (state.startedAt ?? Date())...Date.distantFuture, countsDown: false)
        .foregroundColor(Palette.digit)
    case .paused:
      Text(Self.clock(state.pausedSeconds ?? 0))
        .foregroundColor(Palette.secondary)
    }
  }

  /// As the system prints a running timer: `0:05`, `7:15`, `1:05:00`.
  static func clock(_ seconds: Int) -> String {
    let (h, m, s) = (seconds / 3600, seconds / 60 % 60, seconds % 60)
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
  }
}

/// The flip cards with the time over them, then the buttons.
private struct TimeRow: View {
  let id: String
  let state: RunningActivityAttributes.ContentState
  let stale: Bool

  var body: some View {
    HStack(spacing: 8) {
      FlipTime(state: state, stale: stale)
      Spacer(minLength: 4)
      // Nothing is left to pause or reset once a countdown has run out.
      if !state.isOver(stale: stale) {
        ForEach(Array(state.actions.prefix(2).enumerated()), id: \.offset) { index, action in
          ActionButton(activity: id, action: action, primary: index == 0)
        }
      }
    }
  }
}

/// The time as `H:MM:SS` text for the cards, moved by the system (static
/// when paused).
///
/// The system only pads the minutes (`09`) when the text has an hours
/// field, so under an hour the running time is shown one hour off
/// (`1:09:03`): the cards' mask hides the `1:`. A countdown would then run
/// on past its end, so one that is over is drawn as zeros; the activity
/// goes stale at its end, which rebuilds this view.
///
/// A countdown from an hour up would lose its hours field on the way
/// down, and nothing rebuilds the view at that moment. So it is shown ten
/// hours off (`11:00:25`, later `10:59:59`): the text keeps one shape to
/// its end, `FlipTime` hides the first digit and draws a `0` there.
private struct CardTime: View {
  let state: RunningActivityAttributes.ContentState
  let pad: TimeInterval
  let over: Bool

  var body: some View {
    switch state.mode {
    case .countdown:
      let end = state.endsAt ?? Date()
      if over {
        Text(verbatim: "0:00:00").foregroundColor(Palette.digit)
      } else {
        Text(
          timerInterval: min(state.startedAt ?? end, end)...end.addingTimeInterval(pad),
          countsDown: true
        )
        .foregroundColor(Palette.digit)
      }
    case .countUp:
      let start = (state.startedAt ?? Date()).addingTimeInterval(-pad)
      Text(timerInterval: start...Date.distantFuture, countsDown: false)
        .foregroundColor(Palette.digit)
    case .paused:
      let t = state.pausedSeconds ?? 0
      Text(verbatim: String(format: "%d:%02d:%02d", t / 3600, t / 60 % 60, t % 60))
        .foregroundColor(Palette.secondary)
    }
  }
}

/// The time on flip cards: minutes and seconds, with an hours card before
/// them from an hour. No colons: each card shows its own two digits.
private struct FlipTime: View {
  let state: RunningActivityAttributes.ContentState
  let stale: Bool
  // True on the dimmed, always-on lock screen. There the system redraws a
  // running time once a minute and prints its seconds as `--`.
  @Environment(\.isLuminanceReduced) private var dimmed

  // The line box (1.0 em above the baseline, 0.2 below) centres lower than
  // the digits (0.7 em tall): lift them onto the fold.
  private static let lift: CGFloat = 0.05
  // How far `--` pulls the digits right when dimmed (measured on screen,
  // the same at both card sizes).
  private static let dashShift: CGFloat = 6
  // Room left of the cards for the text the mask hides (`1:`).
  private static let overflow: CGFloat = 64

  var body: some View {
    let hours = state.cardHours(stale: stale)
    let over = state.isOver(stale: stale)
    // Three cards leave no room for the buttons at full size: with an hours
    // card everything is a little smaller.
    let scale: CGFloat = hours > 0 ? 0.85 : 1
    let card = CGSize(width: 76 * scale, height: 80 * scale)
    let gap = 8 * scale
    let size = 60 * scale
    // Barlow Condensed Bold: every digit is 0.498 em wide (tabular), the
    // colon 0.275 em. One text view cannot be split over the cards, so the
    // letter spacing is chosen to put the pairs one card pitch apart (2
    // digits + the colon + 3 spacings = card + gap). That lands each colon
    // in a gap, where the mask hides it.
    let digit = size * 0.498
    let colon = size * 0.275
    let spacing = (card.width + gap - 2 * digit - colon) / 3
    // From a card's edge to a centred pair of digits.
    let margin = (card.width - 2 * digit - spacing) / 2
    // What the mask cuts off each card's sides, so no part of a colon
    // shows; the digits stay clear of it (`margin` is wider).
    let trim = 4 * scale
    let cards = hours > 0 ? 3 : 2
    let widths = Array(repeating: card.width, count: cards)
    let width = card.width * CGFloat(cards) + gap * CGFloat(cards - 1)
    // Dimmed, a running time has no seconds: that card stays empty.
    // A countdown that is over is plain zeros, seconds included.
    let noSeconds = dimmed && state.mode != .paused && !over
    // A running countdown from an hour up is shown ten hours off (see
    // `CardTime`); the app's longest timer is under two hours.
    let tenPad = state.mode == .countdown && hours > 0 && hours < 10 && !over
    // Where the hidden first digit ends on the hours card.
    let tens = margin + digit + spacing / 2 - (noSeconds ? Self.dashShift : 0)
    ZStack {
      HStack(spacing: gap) {
        ForEach(widths.indices, id: \.self) { CardBack().frame(width: widths[$0]) }
      }
      // Right-aligned, so each pair stays on its card. Kerning also follows
      // the last digit, hence one spacing less on that side. Never add
      // `fixedSize()`: a timer text then draws nothing.
      CardTime(state: state, pad: tenPad ? 36000 : hours == 0 ? 3600 : 0, over: over)
        .font(Palette.digits(size: size))
        .monospacedDigit()
        .kerning(spacing)
        .lineLimit(1)
        .multilineTextAlignment(.trailing)
        .frame(width: width + Self.overflow, alignment: .trailing)
        .padding(.trailing, margin - spacing)
        .frame(width: width, alignment: .trailing)
        .offset(x: noSeconds ? -Self.dashShift : 0, y: -size * Self.lift)
        .mask {
          HStack(spacing: gap) {
            ForEach(widths.indices, id: \.self) { index in
              Rectangle()
                .padding(.trailing, trim)
                .padding(.leading, tenPad && index == 0 ? tens : trim)
                .frame(width: widths[index])
                .opacity(noSeconds && index == widths.count - 1 ? 0 : 1)
            }
          }
        }
      // The system prints hours under ten as one digit: the zero before it
      // is drawn here, so every card holds two digits.
      // ponytail: chosen when the view is built; a countdown that drops from
      // ten hours to nine shows ` 9` until the next update.
      if hours > 0 && hours < 10 {
        Text(verbatim: "0")
          .font(Palette.digits(size: size))
          .foregroundColor(state.mode == .paused ? Palette.secondary : Palette.digit)
          .frame(width: digit)
          .padding(.leading, margin)
          .frame(width: width, alignment: .leading)
          // Not part of the timer text, so `--` never moves it.
          .offset(y: -size * Self.lift)
          .accessibilityHidden(true)
      }
      HStack(spacing: gap) {
        ForEach(widths.indices, id: \.self) { CardFront().frame(width: widths[$0]) }
      }
    }
    .frame(width: width, height: card.height)
    // Time reads left to right in every language; a mirrored layout would
    // put the digits on the wrong cards.
    .environment(\.layoutDirection, .leftToRight)
    // VoiceOver would read the text the mask hides (an hour too many under
    // an hour): it gets the true time.
    .accessibilityRepresentation { TimeText(state: state) }
  }
}

/// A flip card's ground: lighter above the fold.
private struct CardBack: View {
  var body: some View {
    VStack(spacing: 0) {
      Palette.cardTop
      Palette.card
    }
    .clipShape(RoundedRectangle(cornerRadius: 14))
  }
}

/// What lies over the digits: the fold, and a hinge pin at each end.
private struct CardFront: View {
  var body: some View {
    ZStack {
      VStack(spacing: 0) {
        Palette.ground.frame(height: 2)
        Palette.lip.frame(height: 1)
      }
      HStack {
        Hinge()
        Spacer()
        Hinge()
      }
    }
    .accessibilityHidden(true)
  }
}

private struct Hinge: View {
  var body: some View {
    Palette.ground
      .frame(width: 4, height: 10)
      .overlay(Capsule().fill(Palette.pin).frame(width: 3, height: 8))
  }
}

// MARK: - Buttons

/// Opens the app, which acts on the press (the plugin reads the URL).
private struct ActionButton: View {
  let activity: String
  let action: RunningActivityAttributes.ContentState.Action
  let primary: Bool

  private var symbol: String {
    switch action.id {
    case "pause": return "pause.fill"
    case "resume": return "play.fill"
    case "reset": return "arrow.counterclockwise"
    case "lap": return "flag.fill"
    default: return "circle.fill"
    }
  }

  var body: some View {
    if let url = RunningActivityAttributes.url(id: activity, action: action.id) {
      Link(destination: url) {
        Image(systemName: symbol)
          .font(.system(size: 17, weight: .semibold))
          .foregroundColor(primary ? .black : .white)
          .frame(maxWidth: primary ? .infinity : 44)
          .frame(height: 44)
          .background(
            RoundedRectangle(cornerRadius: 10).fill(primary ? Color.white : Palette.button))
      }
      .accessibilityLabel(action.label)
    }
  }
}

// MARK: - Progress

/// How far a running countdown is; nothing for the other modes.
private struct CountdownBar: View {
  let state: RunningActivityAttributes.ContentState

  var body: some View {
    if state.mode == .countdown, let start = state.startedAt, let end = state.endsAt, start < end {
      ProgressView(
        timerInterval: start...end, countsDown: false,
        label: { EmptyView() }, currentValueLabel: { EmptyView() }
      )
      .progressViewStyle(.linear)
      .tint(.white)
      // The system bar is 4 pt high and only its fill can be tinted.
      .scaleEffect(x: 1, y: 1.5, anchor: .center)
      .frame(height: 6)
      .background(Palette.track)
      .clipShape(Capsule())
      .accessibilityHidden(true)
    }
  }
}
