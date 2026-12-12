import ActivityKit
import SwiftUI
import WidgetKit

// The running timer or stopwatch on the lock screen and in the Dynamic
// Island. The app (through the live_activity plugin) decides what is shown;
// this only draws it. The time and the bar move by themselves: the system
// animates `Text(timerInterval:)` and `ProgressView(timerInterval:)`, so no
// update is needed per second.
//
// Every decision (which cards, what text, where the digits land, which
// buttons) is made in the plugin's RunningActivityLayout.swift, which this
// target compiles by reference and which has unit tests. The views here
// only read it: put new arithmetic or conditions there, not here.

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
          .frame(width: context.state.compactWidth(now: Date()), alignment: .trailing)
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
    if let running = state.interval(pad: 0, now: Date()) {
      Text(timerInterval: running.range, countsDown: running.countsDown)
        .foregroundColor(Palette.digit)
    } else {
      Text(RunningActivityAttributes.ContentState.clock(state.pausedSeconds ?? 0))
        .foregroundColor(Palette.secondary)
    }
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
      // None once a countdown has run out.
      let buttons = state.buttons(now: Date(), stale: stale)
      ForEach(Array(buttons.enumerated()), id: \.offset) { index, action in
        ActionButton(activity: id, action: action, primary: index == 0)
      }
    }
  }
}

/// The time as `H:MM:SS` text for the cards, moved by the system (static
/// when paused or over). `CardLayout` says which text and why.
private struct CardTime: View {
  let state: RunningActivityAttributes.ContentState
  let layout: CardLayout
  let now: Date

  var body: some View {
    if let text = layout.fixedText {
      Text(verbatim: text)
        .foregroundColor(state.mode == .paused ? Palette.secondary : Palette.digit)
    } else if let running = state.interval(pad: layout.pad, now: now) {
      Text(timerInterval: running.range, countsDown: running.countsDown)
        .foregroundColor(Palette.digit)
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

  var body: some View {
    let now = Date()
    let layout = CardLayout(state: state, now: now, stale: stale, dimmed: dimmed)
    let cards = 0..<layout.cards
    let lift = -layout.size * CardLayout.lift
    ZStack {
      HStack(spacing: layout.gap) {
        ForEach(cards, id: \.self) { _ in CardBack().frame(width: layout.card.width) }
      }
      // Right-aligned, so each pair stays on its card. Never add
      // `fixedSize()`: a timer text then draws nothing.
      CardTime(state: state, layout: layout, now: now)
        .font(Palette.digits(size: layout.size))
        .monospacedDigit()
        .kerning(layout.spacing)
        .lineLimit(1)
        .multilineTextAlignment(.trailing)
        .frame(width: layout.width + CardLayout.overflow, alignment: .trailing)
        .padding(.trailing, layout.trailing)
        .frame(width: layout.width, alignment: .trailing)
        .offset(x: layout.shift, y: lift)
        .mask {
          HStack(spacing: layout.gap) {
            ForEach(cards, id: \.self) { index in
              Rectangle()
                .padding(.trailing, layout.trim)
                .padding(.leading, layout.maskLeading(card: index))
                .frame(width: layout.card.width)
                .opacity(layout.isHidden(card: index) ? 0 : 1)
            }
          }
        }
      // The system prints hours under ten as one digit: the zero before it
      // is drawn here, so every card holds two digits.
      // ponytail: chosen when the view is built; a countdown that drops from
      // ten hours to nine shows ` 9` until the next update.
      if layout.leadingZero {
        Text(verbatim: "0")
          .font(Palette.digits(size: layout.size))
          .foregroundColor(state.mode == .paused ? Palette.secondary : Palette.digit)
          .frame(width: layout.digit)
          .padding(.leading, layout.margin)
          .frame(width: layout.width, alignment: .leading)
          // Not part of the timer text, so `--` never moves it.
          .offset(y: lift)
          .accessibilityHidden(true)
      }
      HStack(spacing: layout.gap) {
        ForEach(cards, id: \.self) { _ in CardFront().frame(width: layout.card.width) }
      }
    }
    .frame(width: layout.width, height: layout.card.height)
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

  var body: some View {
    if let url = RunningActivityAttributes.url(id: activity, action: action.id) {
      Link(destination: url) {
        Image(systemName: action.symbol)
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
