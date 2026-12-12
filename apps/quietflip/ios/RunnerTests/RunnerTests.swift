import XCTest

@testable import live_activity

// The Live Activity's decisions: what the live_activity plugin's
// RunningActivityLayout.swift works out for the widget extension's views
// (cards, text, digit positions, buttons), and what the plugin reads from a
// `show` call and from a button's URL. The rendered views and the
// ActivityKit calls are not tested here: they need a device.
//
// Run from apps/quietflip/ios:
//   xcodebuild test -workspace Runner.xcworkspace -scheme Runner \
//     -destination 'platform=iOS Simulator,name=<an installed iPhone>' \
//     -only-testing:RunnerTests CODE_SIGNING_ALLOWED=NO

@available(iOS 16.2, *)
private typealias State = RunningActivityAttributes.ContentState

@available(iOS 16.2, *)
private let now = Date(timeIntervalSince1970: 1_800_000_000)

@available(iOS 16.2, *)
private let actions = ["pause", "reset", "lap"].map { State.Action(id: $0, label: $0.capitalized) }

/// A countdown with `left` seconds to go.
@available(iOS 16.2, *)
private func countdown(left: TimeInterval) -> State {
  State(
    title: "Timer", mode: .countdown, startedAt: now.addingTimeInterval(left - 7200),
    endsAt: now.addingTimeInterval(left), actions: actions)
}

/// A count up that has run for `elapsed` seconds.
@available(iOS 16.2, *)
private func countUp(elapsed: TimeInterval) -> State {
  State(title: "Stopwatch", mode: .countUp, startedAt: now.addingTimeInterval(-elapsed), actions: actions)
}

@available(iOS 16.2, *)
private func paused(_ seconds: Int?) -> State {
  State(title: "Timer", mode: .paused, pausedSeconds: seconds, actions: actions)
}

@available(iOS 16.2, *)
private func layout(_ state: State, stale: Bool = false, dimmed: Bool = false) -> CardLayout {
  CardLayout(state: state, now: now, stale: stale, dimmed: dimmed)
}

@available(iOS 16.2, *)
final class RunningActivityStateTests: XCTestCase {
  /// Seconds shown -> whole hours, around one hour and ten.
  private let edges: [(seconds: Int, hours: Int)] = [
    (3599, 0), (3600, 1), (3601, 1), (35999, 9), (36000, 10),
  ]

  func testHoursAndCardsAroundOneHourAndTen() {
    for (seconds, hours) in edges {
      let states = [
        countdown(left: TimeInterval(seconds)), countUp(elapsed: TimeInterval(seconds)), paused(seconds),
      ]
      for state in states {
        let name = "\(state.mode) \(seconds)"
        XCTAssertEqual(state.hours(now: now), hours, name)
        XCTAssertEqual(state.fromAnHour(now: now), hours > 0, name)
        XCTAssertEqual(state.compactWidth(now: now), hours > 0 ? 58 : 42, name)
        XCTAssertEqual(layout(state).hours, hours, name)
        XCTAssertEqual(layout(state).cards, hours > 0 ? 3 : 2, name)
        XCTAssertEqual(layout(state).leadingZero, (1...9).contains(hours), name)
      }
    }
  }

  func testHoursAreZeroWithoutATimeOrBeforeTheStart() {
    XCTAssertEqual(State(title: "", mode: .countdown, actions: []).hours(now: now), 0)
    XCTAssertEqual(State(title: "", mode: .countUp, actions: []).hours(now: now), 0)
    XCTAssertEqual(paused(nil).hours(now: now), 0)
    XCTAssertEqual(countdown(left: -5000).hours(now: now), 0)
    XCTAssertEqual(countUp(elapsed: -5000).hours(now: now), 0)
  }

  func testACountdownIsOverFromItsEnd() {
    XCTAssertFalse(countdown(left: 1).isOver(now: now, stale: false))
    XCTAssertTrue(countdown(left: 0).isOver(now: now, stale: false))
    XCTAssertTrue(countdown(left: -1).isOver(now: now, stale: false))
    XCTAssertTrue(State(title: "", mode: .countdown, actions: []).isOver(now: now, stale: false))
  }

  func testAStaleCountdownIsOverUpToFiveSecondsEarly() {
    XCTAssertEqual(State.early, 5)
    XCTAssertTrue(countdown(left: 4.9).isOver(now: now, stale: true))
    XCTAssertFalse(countdown(left: 5).isOver(now: now, stale: true))
    XCTAssertFalse(countdown(left: 4.9).isOver(now: now, stale: false))
  }

  func testOnlyACountdownIsEverOver() {
    for stale in [false, true] {
      XCTAssertFalse(countUp(elapsed: 99999).isOver(now: now, stale: stale))
      XCTAssertFalse(paused(0).isOver(now: now, stale: stale))
    }
  }

  func testAStaleCountUpShowsAtLeastOneHour() {
    XCTAssertEqual(countUp(elapsed: 3590).cardHours(now: now, stale: false), 0)
    XCTAssertEqual(countUp(elapsed: 3590).cardHours(now: now, stale: true), 1)
    XCTAssertEqual(countUp(elapsed: 7300).cardHours(now: now, stale: true), 2)
    XCTAssertEqual(layout(countUp(elapsed: 3590), stale: true).cards, 3)
    // Stale means something else for the other modes.
    XCTAssertEqual(countdown(left: 600).cardHours(now: now, stale: true), 0)
    XCTAssertEqual(paused(600).cardHours(now: now, stale: true), 0)
  }

  func testButtonsAtMostTwoAndNoneWhenOver() {
    XCTAssertEqual(countdown(left: 60).buttons(now: now, stale: false).map(\.id), ["pause", "reset"])
    XCTAssertEqual(countdown(left: 0).buttons(now: now, stale: false), [])
    XCTAssertEqual(countdown(left: 3).buttons(now: now, stale: true), [])
    XCTAssertEqual(countUp(elapsed: 60).buttons(now: now, stale: true).count, 2)
    var one = paused(60)
    one.actions = [actions[0]]
    XCTAssertEqual(one.buttons(now: now, stale: false), [actions[0]])
    one.actions = []
    XCTAssertEqual(one.buttons(now: now, stale: false), [])
  }

  func testClockPrintsAsTheSystemDoes() {
    XCTAssertEqual(State.clock(0), "0:00")
    XCTAssertEqual(State.clock(5), "0:05")
    XCTAssertEqual(State.clock(435), "7:15")
    XCTAssertEqual(State.clock(3599), "59:59")
    XCTAssertEqual(State.clock(3900), "1:05:00")
    XCTAssertEqual(State.clock(36000), "10:00:00")
  }

  func testEveryButtonIdHasItsSymbol() {
    let symbols = [
      "pause": "pause.fill", "resume": "play.fill", "reset": "arrow.counterclockwise",
      "lap": "flag.fill", "anything else": "circle.fill",
    ]
    for (id, symbol) in symbols {
      XCTAssertEqual(State.Action(id: id, label: "").symbol, symbol, id)
    }
  }

  func testStaleDatePerMode() {
    XCTAssertEqual(countdown(left: 90).staleDate(now: now), now.addingTimeInterval(90))
    XCTAssertNil(State(title: "", mode: .countdown, actions: []).staleDate(now: now))
    // A count up goes stale when it reaches the hour, if that is ahead.
    XCTAssertEqual(countUp(elapsed: 600).staleDate(now: now), now.addingTimeInterval(3000))
    XCTAssertNil(countUp(elapsed: 3600).staleDate(now: now))
    XCTAssertNil(countUp(elapsed: 7200).staleDate(now: now))
    XCTAssertNil(State(title: "", mode: .countUp, actions: []).staleDate(now: now))
    XCTAssertNil(paused(600).staleDate(now: now))
  }

  func testTheIntervalARunningTimeCountsOver() throws {
    let down = try XCTUnwrap(countdown(left: 600).interval(pad: 3600, now: now))
    XCTAssertTrue(down.countsDown)
    XCTAssertEqual(down.range, now.addingTimeInterval(600 - 7200)...now.addingTimeInterval(600 + 3600))

    // A start after the end, or none, is taken as the end.
    var odd = countdown(left: 600)
    odd.startedAt = now.addingTimeInterval(900)
    XCTAssertEqual(odd.interval(pad: 0, now: now)?.range, now.addingTimeInterval(600)...now.addingTimeInterval(600))
    odd.startedAt = nil
    XCTAssertEqual(odd.interval(pad: 0, now: now)?.range, now.addingTimeInterval(600)...now.addingTimeInterval(600))
    odd.endsAt = nil
    XCTAssertEqual(odd.interval(pad: 60, now: now)?.range, now...now.addingTimeInterval(60))

    let up = try XCTUnwrap(countUp(elapsed: 600).interval(pad: 3600, now: now))
    XCTAssertFalse(up.countsDown)
    XCTAssertEqual(up.range, now.addingTimeInterval(-600 - 3600)...Date.distantFuture)
    let unstarted = State(title: "", mode: .countUp, actions: [])
    XCTAssertEqual(unstarted.interval(pad: 0, now: now)?.range, now...Date.distantFuture)

    XCTAssertNil(paused(600).interval(pad: 0, now: now))
  }
}

@available(iOS 16.2, *)
final class CardLayoutTests: XCTestCase {
  private let exact: CGFloat = 1e-9

  func testTheTextIsPaddedSoItKeepsOneShape() {
    // Under an hour: one hour off, so the system pads the minutes.
    XCTAssertEqual(layout(countdown(left: 1800)).pad, 3600)
    XCTAssertEqual(layout(countUp(elapsed: 1800)).pad, 3600)
    // A running countdown with 1 to 9 hours left: ten hours off.
    for left in [3600.0, 5400, 35999] {
      XCTAssertEqual(layout(countdown(left: left)).pad, 36000, "\(left)")
      XCTAssertTrue(layout(countdown(left: left)).tenPad, "\(left)")
    }
    // Ten hours or more, and a count up from an hour: as it is.
    XCTAssertEqual(layout(countdown(left: 36000)).pad, 0)
    XCTAssertFalse(layout(countdown(left: 36000)).tenPad)
    XCTAssertEqual(layout(countUp(elapsed: 5400)).pad, 0)
    XCTAssertFalse(layout(countUp(elapsed: 5400)).tenPad)
    XCTAssertFalse(layout(countdown(left: 1800)).tenPad)
    XCTAssertFalse(layout(paused(5400)).tenPad)
    // A running time has no fixed text.
    XCTAssertNil(layout(countdown(left: 1800)).fixedText)
    XCTAssertNil(layout(countUp(elapsed: 1800)).fixedText)
  }

  func testACountdownThatIsOverIsStaticZeros() {
    for over in [layout(countdown(left: 0)), layout(countdown(left: -30)), layout(countdown(left: 3), stale: true)] {
      XCTAssertTrue(over.over)
      XCTAssertEqual(over.fixedText, "0:00:00")
      XCTAssertFalse(over.tenPad)
      XCTAssertEqual(over.cards, 2)
    }
    XCTAssertFalse(layout(countdown(left: 3)).over)
  }

  func testAPausedTimeIsFixedTextWithAnHoursField() {
    XCTAssertEqual(layout(paused(1800)).fixedText, "0:30:00")
    XCTAssertEqual(layout(paused(3909)).fixedText, "1:05:09")
    XCTAssertEqual(layout(paused(36000)).fixedText, "10:00:00")
    XCTAssertEqual(layout(paused(nil)).fixedText, "0:00:00")
    XCTAssertEqual(layout(paused(1800)).pad, 3600)
    XCTAssertEqual(layout(paused(3909)).pad, 0)
  }

  func testNoSecondsOnlyWhenDimmedAndRunning() {
    let cases: [(State, Bool, Bool, Bool)] = [
      // state, stale, dimmed -> no seconds
      (countdown(left: 60), false, true, true),
      (countdown(left: 60), false, false, false),
      (countUp(elapsed: 60), false, true, true),
      (countUp(elapsed: 60), false, false, false),
      (paused(60), false, true, false),
      (paused(60), false, false, false),
      (countdown(left: 0), false, true, false),
      (countdown(left: 0), false, false, false),
      (countdown(left: 3), true, true, false),
    ]
    for (state, stale, dimmed, expected) in cases {
      let cards = layout(state, stale: stale, dimmed: dimmed)
      let name = "\(state.mode) stale \(stale) dimmed \(dimmed)"
      XCTAssertEqual(cards.noSeconds, expected, name)
      XCTAssertEqual(cards.shift, expected ? -6 : 0, name)
      // Only the last card (the seconds) is hidden.
      XCTAssertEqual((0..<cards.cards).map(cards.isHidden(card:)), [false, expected], name)
    }
    let three = layout(countUp(elapsed: 5400), dimmed: true)
    XCTAssertEqual((0..<3).map(three.isHidden(card:)), [false, false, true])
  }

  func testTheDrawnZeroOnlyForOneToNineHours() {
    XCTAssertFalse(layout(countdown(left: 3599)).leadingZero)
    XCTAssertTrue(layout(countdown(left: 3600)).leadingZero)
    XCTAssertTrue(layout(countUp(elapsed: 35999)).leadingZero)
    XCTAssertFalse(layout(paused(36000)).leadingZero)
    // A stale count up just short of the hour already has its hours card.
    XCTAssertTrue(layout(countUp(elapsed: 3590), stale: true).leadingZero)
  }

  func testSizesAtBothScales() {
    let full = layout(paused(1800))
    XCTAssertEqual(full.scale, 1)
    XCTAssertEqual(full.card, CGSize(width: 76, height: 80))
    XCTAssertEqual(full.gap, 8)
    XCTAssertEqual(full.size, 60)
    XCTAssertEqual(full.trim, 4)
    XCTAssertEqual(full.width, 160, accuracy: exact)

    let small = layout(paused(5400))
    XCTAssertEqual(small.scale, 0.85)
    XCTAssertEqual(small.card.width, 64.6, accuracy: exact)
    XCTAssertEqual(small.card.height, 68, accuracy: exact)
    XCTAssertEqual(small.gap, 6.8, accuracy: exact)
    XCTAssertEqual(small.size, 51, accuracy: exact)
    XCTAssertEqual(small.trim, 3.4, accuracy: exact)
    XCTAssertEqual(small.width, 3 * 64.6 + 2 * 6.8, accuracy: exact)

    XCTAssertEqual(CardLayout.lift, 0.05)
    XCTAssertEqual(CardLayout.dashShift, 6)
    XCTAssertEqual(CardLayout.overflow, 64)
  }

  /// The timer text is one right-aligned run of glyphs, each followed by
  /// the letter spacing. These work out where its glyphs land from the
  /// font's widths, and compare that with where the cards are.
  func testEveryPairOfDigitsLandsOnItsCardAndEveryColonBetween() {
    for cards in [layout(paused(1800)), layout(paused(5400)), layout(countdown(left: 5400), dimmed: true)] {
      let name = "\(cards.cards) cards"
      // Barlow Condensed Bold's widths, in em.
      XCTAssertEqual(cards.digit, cards.size * 0.498, accuracy: exact, name)
      XCTAssertEqual(cards.colon, cards.size * 0.275, accuracy: exact, name)

      let pitch = cards.card.width + cards.gap
      let pair = 2 * cards.digit + cards.spacing
      // Two digits, the colon and three spacings are one card pitch.
      XCTAssertEqual(pair + cards.colon + 2 * cards.spacing, pitch, accuracy: exact, name)
      XCTAssertEqual(cards.width, CGFloat(cards.cards) * pitch - cards.gap, accuracy: exact, name)
      // A pair is centred on its card and clear of what the mask trims.
      XCTAssertEqual(2 * cards.margin + pair, cards.card.width, accuracy: exact, name)
      XCTAssertGreaterThan(cards.margin, cards.trim, name)
      XCTAssertGreaterThan(cards.spacing, 0, name)

      // The last glyph's spacing and the trailing padding end the text.
      let textEnd = cards.width - cards.trailing - cards.spacing
      for index in 0..<cards.cards {
        let cardStart = CGFloat(index) * pitch
        let fromEnd = CGFloat(cards.cards - 1 - index)
        let pairEnd = textEnd - fromEnd * pitch
        let pairStart = pairEnd - pair
        XCTAssertEqual(pairStart, cardStart + cards.margin, accuracy: exact, "\(name), pair \(index)")
        XCTAssertGreaterThan(pairStart, cardStart + cards.trim, "\(name), pair \(index)")
        XCTAssertLessThan(pairEnd, cardStart + cards.card.width - cards.trim, "\(name), pair \(index)")

        // The colon before this pair (before the first card it follows the
        // hidden `1`): centred on the strip the mask hides, which is the
        // gap and the trim on both sides of it.
        let colonEnd = pairStart - cards.spacing
        let colonStart = colonEnd - cards.colon
        let hiddenStart = cardStart - cards.gap - cards.trim
        let hiddenEnd = cardStart + cards.trim
        XCTAssertEqual(
          (colonStart + colonEnd) / 2, (hiddenStart + hiddenEnd) / 2, accuracy: exact, "\(name), colon \(index)")
        // Its 0.275 em box is a hair wider than that strip. The overhang
        // is blank side bearing as long as it stays this small.
        XCTAssertLessThan(colonEnd - hiddenEnd, 0.3, "\(name), colon \(index)")
        XCTAssertLessThan(hiddenStart - colonStart, 0.3, "\(name), colon \(index)")
        XCTAssertEqual(cards.maskLeading(card: index), index == 0 && cards.tenPad ? cards.tens : cards.trim)
      }
    }
  }

  func testTheDrawnZeroStandsWhereAFirstDigitWould() {
    for cards in [layout(paused(5400)), layout(countdown(left: 5400))] {
      // `10:59:59`: six digits, two colons, a spacing after each.
      let text = 6 * cards.digit + 2 * cards.colon + 8 * cards.spacing
      let firstDigit = cards.width - cards.trailing - text
      // The zero is `digit` wide, `margin` from the left edge.
      XCTAssertEqual(firstDigit, cards.margin, accuracy: exact)
    }
  }

  func testTheMaskCutsBetweenTheTwoDigitsOfTheHoursCard() {
    let plain = layout(countdown(left: 5400))
    XCTAssertTrue(plain.tenPad)
    let firstEnd = plain.margin + plain.digit
    let secondStart = firstEnd + plain.spacing
    XCTAssertGreaterThan(plain.tens, firstEnd)
    XCTAssertLessThan(plain.tens, secondStart)
    XCTAssertEqual(plain.tens, (firstEnd + secondStart) / 2, accuracy: exact)
    XCTAssertEqual(plain.maskLeading(card: 0), plain.tens)
    XCTAssertEqual(plain.maskLeading(card: 1), plain.trim)
    XCTAssertEqual(plain.maskLeading(card: 2), plain.trim)

    // Dimmed, the text is moved by `dashShift` and the cut moves with it,
    // so it still lies between the two digits.
    let dimmed = layout(countdown(left: 5400), dimmed: true)
    XCTAssertEqual(dimmed.shift, -CardLayout.dashShift)
    XCTAssertEqual(dimmed.tens, plain.tens + dimmed.shift, accuracy: exact)
    XCTAssertGreaterThan(dimmed.tens, firstEnd + dimmed.shift)
    XCTAssertLessThan(dimmed.tens, secondStart + dimmed.shift)
    // The drawn zero is not part of that text: nothing about it moves.
    XCTAssertEqual(dimmed.margin, plain.margin)
    XCTAssertEqual(dimmed.digit, plain.digit)

    // Without the ten hours there is no first digit to hide.
    XCTAssertEqual(layout(paused(5400)).maskLeading(card: 0), layout(paused(5400)).trim)
    XCTAssertEqual(layout(countdown(left: 1800)).maskLeading(card: 0), 4)
  }
}

@available(iOS 16.2, *)
final class LiveActivityPluginTests: XCTestCase {
  private let countdownArguments: [String: Any] = [
    "id": "timer", "title": "Focus", "detail": "Round 1", "mode": "countdown",
    "startedAt": 1_800_000_000_000 as NSNumber, "endsAt": 1_800_000_090_500 as NSNumber,
    "actions": [["id": "pause", "label": "Pause"], ["id": "reset", "label": "Reset"]],
  ]

  private func without(_ key: String, mode: String? = nil) -> [String: Any] {
    var arguments = countdownArguments
    if let mode = mode { arguments["mode"] = mode }
    arguments[key] = nil
    return arguments
  }

  func testACountdownIsReadFromItsArguments() {
    XCTAssertEqual(
      LiveActivityPlugin.state(countdownArguments),
      State(
        title: "Focus", detail: "Round 1", mode: .countdown,
        startedAt: Date(timeIntervalSince1970: 1_800_000_000),
        endsAt: Date(timeIntervalSince1970: 1_800_000_090.5), pausedSeconds: nil,
        actions: [.init(id: "pause", label: "Pause"), .init(id: "reset", label: "Reset")]))
  }

  func testACountdownNeedsBothTimes() {
    XCTAssertNil(LiveActivityPlugin.state(without("startedAt")))
    XCTAssertNil(LiveActivityPlugin.state(without("endsAt")))
  }

  func testACountUpNeedsItsStartOnly() {
    let state = LiveActivityPlugin.state(without("endsAt", mode: "countUp"))
    XCTAssertEqual(state?.mode, .countUp)
    XCTAssertEqual(state?.startedAt, Date(timeIntervalSince1970: 1_800_000_000))
    XCTAssertNil(state?.endsAt)
    XCTAssertNil(LiveActivityPlugin.state(without("startedAt", mode: "countUp")))
  }

  func testAPausedTimeNeedsItsSeconds() {
    var arguments = without("startedAt", mode: "paused")
    arguments["endsAt"] = nil
    XCTAssertNil(LiveActivityPlugin.state(arguments))
    arguments["pausedSeconds"] = 435 as NSNumber
    let state = LiveActivityPlugin.state(arguments)
    XCTAssertEqual(state?.mode, .paused)
    XCTAssertEqual(state?.pausedSeconds, 435)
    XCTAssertNil(state?.startedAt)
  }

  func testTitleModeAndActionsAreRequiredAndDetailIsNot() {
    XCTAssertNil(LiveActivityPlugin.state(without("title")))
    XCTAssertNil(LiveActivityPlugin.state(without("mode")))
    XCTAssertNil(LiveActivityPlugin.state(without("x", mode: "stopped")))
    XCTAssertNil(LiveActivityPlugin.state(without("actions")))
    XCTAssertNil(LiveActivityPlugin.state([:]))
    let plain = LiveActivityPlugin.state(without("detail"))
    XCTAssertNotNil(plain)
    XCTAssertNil(plain?.detail)
  }

  func testAnActionWithoutIdOrLabelIsLeftOut() {
    var arguments = countdownArguments
    arguments["actions"] = [["id": "pause"], ["label": "Reset"], ["id": "lap", "label": "Lap"]]
    XCTAssertEqual(LiveActivityPlugin.state(arguments)?.actions, [.init(id: "lap", label: "Lap")])
  }

  func testAButtonURLComesBackAsItsPress() throws {
    XCTAssertEqual(RunningActivityAttributes.urlScheme, "quietflip-activity")
    let url = try XCTUnwrap(RunningActivityAttributes.url(id: "timer", action: "pause"))
    XCTAssertEqual(url.absoluteString, "quietflip-activity://timer/pause")
    XCTAssertEqual(LiveActivityPlugin.press(from: url), ["id": "timer", "action": "pause"])
    for (id, action) in [("stopwatch", "lap"), ("timer", "reset"), ("timer", "resume")] {
      let url = try XCTUnwrap(RunningActivityAttributes.url(id: id, action: action))
      XCTAssertEqual(LiveActivityPlugin.press(from: url), ["id": id, "action": action])
    }
  }

  func testOtherURLsAreNotPresses() throws {
    // Another scheme (a deep link, a sign-in callback) is left to Flutter.
    for other in ["https://timer/pause", "quietflip://timer/pause", "com.googleusercontent.apps.1:/oauth2redirect"] {
      XCTAssertNil(LiveActivityPlugin.press(from: try XCTUnwrap(URL(string: other))), other)
    }
    // The scheme with no button id, or with no activity id.
    XCTAssertNil(LiveActivityPlugin.press(from: try XCTUnwrap(URL(string: "quietflip-activity://timer"))))
    XCTAssertNil(LiveActivityPlugin.press(from: try XCTUnwrap(URL(string: "quietflip-activity://timer/"))))
    XCTAssertNil(LiveActivityPlugin.press(from: try XCTUnwrap(URL(string: "quietflip-activity:pause"))))
  }
}
