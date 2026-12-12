import CoreGraphics
import Foundation

// Everything the Live Activity decides, as plain values: which cards, what
// text, where the digits land, which buttons. Like
// RunningActivityAttributes.swift it is compiled into two modules: this
// plugin (whose `show` picks the stale date here) and the app's widget
// extension (whose views only read these values). Keep it to Foundation and
// CoreGraphics, with no SwiftUI, UIKit or Flutter, and never read the clock
// here: every function takes `now`, so the XCTest suite in the app's
// `RunnerTests` can pin each case.

@available(iOS 16.1, *)
extension RunningActivityAttributes.ContentState {
  /// How early a stale rebuild is still taken as having reached its moment.
  static let early: TimeInterval = 5

  /// The whole hours of the time shown. Read when the view is built, which
  /// is at each update and when the activity goes stale.
  func hours(now: Date) -> Int {
    switch mode {
    case .countdown: return Int(max(0, (endsAt ?? .distantPast).timeIntervalSince(now))) / 3600
    case .countUp: return Int(max(0, now.timeIntervalSince(startedAt ?? .distantFuture))) / 3600
    case .paused: return (pausedSeconds ?? 0) / 3600
    }
  }

  /// Whether the time needs an hours field (`1:05:00`).
  func fromAnHour(now: Date) -> Bool { hours(now: now) > 0 }

  /// The hours the cards show. A count up under an hour goes stale at the
  /// hour, which rebuilds the view; that rebuild can come a moment early, so
  /// a stale one is taken to have reached the hour.
  func cardHours(now: Date, stale: Bool) -> Int {
    mode == .countUp && stale ? max(hours(now: now), 1) : hours(now: now)
  }

  /// Whether a countdown has run out (the app, when it is alive, ends the
  /// activity; this is what shows when it is not).
  func isOver(now: Date, stale: Bool) -> Bool {
    guard mode == .countdown else { return false }
    let left = (endsAt ?? .distantPast).timeIntervalSince(now)
    return left <= 0 || (stale && left < Self.early)
  }

  /// The buttons drawn: at most two, and none once a countdown has run out
  /// (nothing is left to pause or reset).
  func buttons(now: Date, stale: Bool) -> [Action] {
    isOver(now: now, stale: stale) ? [] : Array(actions.prefix(2))
  }

  /// How wide the compact island's time is: a timer text takes all the room
  /// it is offered, so its width is fixed.
  func compactWidth(now: Date) -> CGFloat { fromAnHour(now: now) ? 58 : 42 }

  /// The interval a running time counts over, with its end (a countdown) or
  /// its start (a count up) moved by `pad`; nil when paused.
  func interval(pad: TimeInterval, now: Date) -> (range: ClosedRange<Date>, countsDown: Bool)? {
    switch mode {
    case .countdown:
      let end = endsAt ?? now
      return (min(startedAt ?? end, end)...end.addingTimeInterval(pad), true)
    case .countUp:
      return ((startedAt ?? now).addingTimeInterval(-pad)...Date.distantFuture, false)
    case .paused:
      return nil
    }
  }

  /// When the system should redraw the activity: at the end of a countdown
  /// (the widget then shows zeros and drops the buttons), and when a count
  /// up reaches an hour (the widget then adds its hours card).
  func staleDate(now: Date) -> Date? {
    switch mode {
    case .countdown: return endsAt
    case .countUp: return startedAt.map { $0.addingTimeInterval(3600) }.flatMap { $0 > now ? $0 : nil }
    case .paused: return nil
    }
  }

  /// As the system prints a running timer: `0:05`, `7:15`, `1:05:00`.
  static func clock(_ seconds: Int) -> String {
    let (h, m, s) = (seconds / 3600, seconds / 60 % 60, seconds % 60)
    return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
  }
}

@available(iOS 16.1, *)
extension RunningActivityAttributes.ContentState.Action {
  /// The SF Symbol drawn on the button.
  var symbol: String {
    switch id {
    case "pause": return "pause.fill"
    case "resume": return "play.fill"
    case "reset": return "arrow.counterclockwise"
    case "lap": return "flag.fill"
    default: return "circle.fill"
    }
  }
}

/// The time on flip cards: minutes and seconds, with an hours card before
/// them from an hour. One timer text lies over the cards as `H:MM:SS`; its
/// letter spacing puts each pair of digits on its card and each colon in a
/// gap, where a mask the shape of the cards hides it.
///
/// The system only pads the minutes (`09`) when the text has an hours
/// field, so under an hour the running time is shown one hour off
/// (`1:09:03`): the mask hides the `1:`. A countdown would then run on past
/// its end, so one that is over is drawn as zeros; the activity goes stale
/// at its end, which rebuilds the view.
///
/// A countdown from an hour up would lose its hours field on the way down,
/// and nothing rebuilds the view at that moment. So it is shown ten hours
/// off (`11:00:25`, later `10:59:59`): the text keeps one shape to its end,
/// the mask hides the first digit and the view draws a `0` there.
@available(iOS 16.1, *)
struct CardLayout {
  /// The line box (1.0 em above the baseline, 0.2 below) centres lower than
  /// the digits (0.7 em tall): lift them onto the fold.
  static let lift: CGFloat = 0.05
  /// How far `--` pulls the digits right when dimmed (measured on screen,
  /// the same at both card sizes).
  static let dashShift: CGFloat = 6
  /// Room left of the cards for the text the mask hides (`1:`).
  static let overflow: CGFloat = 64

  /// The hours the cards show.
  let hours: Int
  /// Whether a countdown has run out.
  let over: Bool
  /// Three cards leave no room for the buttons at full size: with an hours
  /// card everything is a little smaller.
  let scale: CGFloat
  let card: CGSize
  let gap: CGFloat
  /// The font size.
  let size: CGFloat
  /// Barlow Condensed Bold: every digit is 0.498 em wide (tabular), the
  /// colon 0.275 em.
  let digit: CGFloat
  let colon: CGFloat
  /// One text view cannot be split over the cards, so the letter spacing is
  /// chosen to put the pairs one card pitch apart (2 digits + the colon + 3
  /// spacings = card + gap). That lands each colon in a gap.
  let spacing: CGFloat
  /// From a card's edge to a centred pair of digits.
  let margin: CGFloat
  /// What the mask cuts off each card's sides, so no part of a colon shows;
  /// the digits stay clear of it (`margin` is wider).
  let trim: CGFloat
  /// How many cards: three with an hours card, else two.
  let cards: Int
  /// The cards and the gaps between them.
  let width: CGFloat
  /// Dimmed (the always-on lock screen), the system prints a running time's
  /// seconds as `--`: that card stays empty. A countdown that is over is
  /// plain zeros, seconds included.
  let noSeconds: Bool
  /// A running countdown with 1 to 9 hours left is shown ten hours off; the
  /// app's longest timer is under two hours.
  let tenPad: Bool
  /// Where the hidden first digit ends on the hours card.
  let tens: CGFloat
  /// How far the running time is moved so the text keeps its shape.
  let pad: TimeInterval
  /// The time as fixed text (a countdown that is over, a paused time); nil
  /// while the system moves it (`interval(pad:now:)` on the state).
  let fixedText: String?
  /// The system prints hours under ten as one digit: the view draws the
  /// zero before it, so every card holds two digits.
  let leadingZero: Bool

  init(state: RunningActivityAttributes.ContentState, now: Date, stale: Bool, dimmed: Bool) {
    hours = state.cardHours(now: now, stale: stale)
    over = state.isOver(now: now, stale: stale)
    scale = hours > 0 ? 0.85 : 1
    card = CGSize(width: 76 * scale, height: 80 * scale)
    gap = 8 * scale
    size = 60 * scale
    digit = size * 0.498
    colon = size * 0.275
    spacing = (card.width + gap - 2 * digit - colon) / 3
    margin = (card.width - 2 * digit - spacing) / 2
    trim = 4 * scale
    cards = hours > 0 ? 3 : 2
    width = card.width * CGFloat(cards) + gap * CGFloat(cards - 1)
    noSeconds = dimmed && state.mode != .paused && !over
    tenPad = state.mode == .countdown && hours > 0 && hours < 10 && !over
    tens = margin + digit + spacing / 2 - (noSeconds ? Self.dashShift : 0)
    pad = tenPad ? 36000 : hours == 0 ? 3600 : 0
    switch state.mode {
    case .countdown:
      fixedText = over ? "0:00:00" : nil
    case .countUp:
      fixedText = nil
    case .paused:
      let t = state.pausedSeconds ?? 0
      fixedText = String(format: "%d:%02d:%02d", t / 3600, t / 60 % 60, t % 60)
    }
    leadingZero = hours > 0 && hours < 10
  }

  /// The text is right-aligned, so each pair stays on its card. Kerning
  /// also follows the last digit, hence one spacing less on that side.
  var trailing: CGFloat { margin - spacing }

  /// How far the timer text is moved sideways: `--` is narrower than two
  /// digits, which pulls the right-aligned text to the right.
  var shift: CGFloat { noSeconds ? -Self.dashShift : 0 }

  /// What the mask cuts off the left of a card: the trim, or on the hours
  /// card of a ten-hours-off countdown everything up to its second digit.
  func maskLeading(card index: Int) -> CGFloat {
    tenPad && index == 0 ? tens : trim
  }

  /// Whether the mask hides the whole card (the seconds, when dimmed).
  func isHidden(card index: Int) -> Bool {
    noSeconds && index == cards - 1
  }
}
