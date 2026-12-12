package live.iajaykumar.live_activity

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class ActivityPlanTest {
    private val now = 1_000_000_000_000L
    private val hour = 3_600_000L
    private val ids = setOf("pause", "resume", "reset", "lap")

    private fun args(mode: String, vararg more: Pair<String, Any?>) = mapOf(
        "id" to "timer",
        "title" to "Focus",
        "detail" to "Lap 2",
        "mode" to mode,
        "channelId" to "activity",
        "channelName" to "Timers",
    ) + more

    /** A countdown with [left] ms to go. */
    private fun down(left: Long, vararg more: Pair<String, Any?>) =
        plan(args("countdown", "endsAt" to now + left, *more), now, ids)!!

    /** A count up that has run for [run] ms. */
    private fun up(run: Long) = plan(args("countUp", "startedAt" to now - run), now, ids)!!

    private fun paused(seconds: Long) = plan(args("paused", "pausedSeconds" to seconds), now, ids)!!

    private fun buttons(vararg actions: Any?) = down(60_000, "actions" to actions.toList())

    private fun button(id: Any?, label: Any? = "Label") = mapOf("id" to id, "label" to label)

    // MARK: - Modes

    @Test
    fun countdown() {
        val plan = down(90_000)
        assertFalse(plan.ended)
        assertEquals("timer", plan.id)
        assertEquals("Focus", plan.title)
        assertEquals("Lap 2", plan.detail)
        assertEquals("activity", plan.channelId)
        assertEquals("Timers", plan.channelName)
        assertEquals("countdown", plan.mode)
        assertEquals(now + 90_000, plan.anchor)
        assertEquals(998L, plan.baseOffset)
        assertEquals(90_000L, plan.timeout)
        assertEquals(COUNTDOWN, plan.notificationId)
        assertEquals("Lap 2", plan.contentText)
        assertNull(plan.spokenTime)
        assertFalse(plan.hoursCard)
        assertFalse(plan.leadingZero)
        assertNull(plan.redrawIn)
    }

    @Test
    fun countUp() {
        val plan = up(90_000)
        assertFalse(plan.ended)
        assertEquals("countUp", plan.mode)
        assertEquals(now - 90_000, plan.anchor)
        assertEquals(0L, plan.baseOffset)
        assertNull(plan.timeout)
        assertEquals(OTHER, plan.notificationId)
        assertEquals("Lap 2", plan.contentText)
        assertNull(plan.spokenTime)
        assertEquals(hour - 90_000, plan.redrawIn)
    }

    @Test
    fun countUpFromTheFutureShowsZero() {
        val plan = up(-5_000)
        assertFalse(plan.hoursCard)
        assertEquals(listOf("00", "00", "00"), plan.paused)
        assertEquals(hour, plan.redrawIn)
    }

    @Test
    fun paused() {
        val plan = paused(89)
        assertFalse(plan.ended)
        assertEquals("paused", plan.mode)
        assertNull(plan.anchor)
        assertEquals(0L, plan.baseOffset)
        assertNull(plan.timeout)
        assertEquals(OTHER, plan.notificationId)
        assertNull(plan.redrawIn)
        assertEquals(listOf("00", "01", "29"), plan.paused)
        assertEquals("01:29", plan.spokenTime)
        assertEquals("01:29", plan.contentText)
        assertFalse(plan.hoursCard)
        assertFalse(plan.leadingZero)
    }

    @Test
    fun pausedInEachRange() {
        assertEquals("59:59", paused(3_599).spokenTime)
        assertFalse(paused(3_599).hoursCard)

        val one = paused(5_387)
        assertEquals(listOf("01", "29", "47"), one.paused)
        assertEquals("1:29:47", one.spokenTime)
        assertEquals("1:29:47", one.contentText)
        assertTrue(one.hoursCard)
        // The paused text carries its own zero.
        assertFalse(one.leadingZero)

        val ten = paused(36_000)
        assertEquals(listOf("10", "00", "00"), ten.paused)
        assertEquals("10:00:00", ten.spokenTime)
        assertTrue(ten.hoursCard)

        assertEquals(listOf("00", "00", "00"), paused(-3).paused)
    }

    @Test
    fun detailIsOptional() {
        val plan = plan(args("countUp", "startedAt" to now, "detail" to null), now, ids)!!
        assertNull(plan.detail)
        assertNull(plan.contentText)
    }

    // MARK: - Arguments that make no sense

    @Test
    fun missingOrInvalidFields() {
        val good = args("countdown", "endsAt" to now + 1000)
        for (key in listOf("id", "title", "channelId", "channelName", "mode", "endsAt")) {
            assertNull(key, plan(good - key, now, ids))
            assertNull(key, plan(good + (key to listOf(1)), now, ids))
        }
        assertNull(plan(good + ("id" to ""), now, ids))
        assertNull(plan(good + ("mode" to "sideways"), now, ids))
        assertNull(plan(args("countUp"), now, ids))
        assertNull(plan(args("countUp", "startedAt" to "soon"), now, ids))
        assertNull(plan(args("paused"), now, ids))
        assertNull(plan(args("paused", "pausedSeconds" to "ten"), now, ids))
        assertNull(plan(emptyMap<Any, Any>(), now, ids))
    }

    @Test
    fun numbersOfAnyWidth() {
        // The channel sends an Int when the value fits, JSON a Double at times.
        assertEquals(listOf("00", "01", "05"), plan(args("paused", "pausedSeconds" to 65), now, ids)!!.paused)
        assertEquals(now + 5, plan(args("countdown", "endsAt" to (now + 5).toDouble()), now, ids)!!.anchor)
    }

    // MARK: - A countdown: over, and rounded up like the app

    @Test
    fun countdownAlreadyOverEnds() {
        for (left in listOf(0L, -1L, -60_000L)) {
            val plan = plan(args("countdown", "endsAt" to now + left), now, ids)!!
            assertTrue(plan.ended)
            assertEquals("timer", plan.id)
        }
        assertFalse(down(1).ended)
    }

    @Test
    fun countdownRoundsUpToTheSecond() {
        // 1 ms left still shows 00:01; a whole second shows itself.
        assertEquals(listOf("00", "00", "01"), down(1).paused)
        assertEquals(listOf("00", "00", "01"), down(1_000).paused)
        assertEquals(listOf("00", "00", "02"), down(1_001).paused)
        assertEquals(listOf("00", "01", "30"), down(89_001).paused)
        // The true end, not the rounded one.
        assertEquals(1L, down(1).timeout)
        // A count up rounds down.
        assertEquals(listOf("00", "00", "01"), up(1_999).paused)
    }

    // MARK: - The hours card, its zero and the next redraw

    @Test
    fun countdownAroundOneHour() {
        // 59:59 on the cards: 59:58.001 to 59:59.000 left.
        val below = down(hour - 1_000)
        assertFalse(below.hoursCard)
        assertFalse(below.leadingZero)
        assertNull(below.redrawIn)

        // 1:00:00 on the cards from 59:59.001 left; one more ms and it is 59:59.
        val at = down(hour - 999)
        assertTrue(at.hoursCard)
        assertTrue(at.leadingZero)
        assertEquals(1L, at.redrawIn)

        val exact = down(hour)
        assertTrue(exact.hoursCard)
        assertEquals(1_000L, exact.redrawIn)

        val above = down(hour + 1)
        assertEquals(listOf("01", "00", "01"), above.paused)
        assertTrue(above.hoursCard)
        assertTrue(above.leadingZero)
        assertEquals(1_001L, above.redrawIn)
    }

    @Test
    fun countdownAroundTenHours() {
        val below = down(10 * hour - 1_000)
        assertEquals(listOf("09", "59", "59"), below.paused)
        assertTrue(below.hoursCard)
        assertTrue(below.leadingZero)
        // Next: the hours card goes, at 59:59.
        assertEquals(9 * hour, below.redrawIn)

        val at = down(10 * hour - 999)
        assertEquals(listOf("10", "00", "00"), at.paused)
        assertTrue(at.hoursCard)
        assertFalse(at.leadingZero)
        assertEquals(1L, at.redrawIn)

        val above = down(10 * hour + 1)
        assertFalse(above.leadingZero)
        assertEquals(1_001L, above.redrawIn)
    }

    @Test
    fun countUpAroundOneHour() {
        val below = up(hour - 1)
        assertEquals(listOf("00", "59", "59"), below.paused)
        assertFalse(below.hoursCard)
        assertFalse(below.leadingZero)
        assertEquals(1L, below.redrawIn)

        val at = up(hour)
        assertEquals(listOf("01", "00", "00"), at.paused)
        assertTrue(at.hoursCard)
        assertTrue(at.leadingZero)
        assertEquals(9 * hour, at.redrawIn)

        val above = up(hour + 1)
        assertTrue(above.hoursCard)
        assertEquals(9 * hour - 1, above.redrawIn)
    }

    @Test
    fun countUpAroundTenHours() {
        val below = up(10 * hour - 1)
        assertTrue(below.hoursCard)
        assertTrue(below.leadingZero)
        assertEquals(1L, below.redrawIn)

        val at = up(10 * hour)
        assertTrue(at.hoursCard)
        assertFalse(at.leadingZero)
        assertNull(at.redrawIn)

        assertNull(up(10 * hour + 1).redrawIn)
    }

    // MARK: - Buttons

    @Test
    fun noButtons() {
        assertEquals(emptyList<Pair<String, String>>(), down(60_000).buttons)
        assertEquals(0, down(60_000).collapsedButtons)
        assertEquals(emptyList<Pair<String, String>>(), down(60_000, "actions" to "pause").buttons)
    }

    @Test
    fun oneTwoAndThreeButtons() {
        assertEquals(listOf("pause" to "Pause"), buttons(button("pause", "Pause")).buttons)
        assertEquals(1, buttons(button("pause")).collapsedButtons)

        val two = buttons(button("resume", "Go"), button("reset", "Clear"))
        assertEquals(listOf("resume" to "Go", "reset" to "Clear"), two.buttons)
        assertEquals(2, two.collapsedButtons)

        val three = buttons(button("pause"), button("lap"), button("reset"))
        assertEquals(listOf("pause", "lap"), three.buttons.map { it.first })
    }

    @Test
    fun unknownAndMalformedButtonsAreLeftOut() {
        val plan = buttons(button("share"), "pause", button(7), button("lap", null), button("reset"), null)
        assertEquals(listOf("reset" to "Label"), plan.buttons)
        // The one after an unknown id moves up.
        assertEquals(listOf("pause", "lap"), buttons(button("share"), button("pause"), button("lap")).buttons.map { it.first })
    }

    @Test
    fun collapsedRowDropsTheSecondButtonBesideThreeCards() {
        val actions = "actions" to listOf(button("pause"), button("reset"))
        val long = down(2 * hour, actions)
        assertEquals(2, long.buttons.size)
        assertEquals(1, long.collapsedButtons)
        assertEquals(2, down(hour - 1_000, actions).collapsedButtons)
        assertEquals(0, down(2 * hour).collapsedButtons)
    }
}
