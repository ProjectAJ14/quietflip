package live.iajaykumar.live_activity

import java.util.Locale

/**
 * What one `show` call draws, decided from its arguments and the time alone.
 * No Android type in this file: `ActivityPlanTest` runs it on the JVM.
 */
data class Plan(
    val id: String,
    /** A countdown that is already over: end the activity, draw nothing. */
    val ended: Boolean = false,
    val title: String = "",
    val detail: String? = null,
    val channelId: String = "",
    val channelName: String = "",
    /** `countdown`, `countUp` or `paused`. */
    val mode: String = "",
    /** The moment counted to or from, ms since the epoch; null when paused. */
    val anchor: Long? = null,
    /** Added to [anchor] for the Chronometer, which rounds a countdown down. */
    val baseOffset: Long = 0,
    val hoursCard: Boolean = false,
    /** The drawn `0` before a running one-digit hour. */
    val leadingZero: Boolean = false,
    /** The paused cards' text: hours, minutes, seconds, two digits each. */
    val paused: List<String> = emptyList(),
    /** Where the cards are not drawn (a watch, a notification summary). */
    val contentText: String? = null,
    /** The paused time for a screen reader, `1:29:47` or `29:47`; null when running. */
    val spokenTime: String? = null,
    /** At most two, as (id, label); ids without an icon are left out. */
    val buttons: List<Pair<String, String>> = emptyList(),
    /** How many of [buttons] the collapsed row has room for. */
    val collapsedButtons: Int = 0,
    /** A running countdown: ms until the system removes the notification. */
    val timeout: Long? = null,
    val notificationId: Int = OTHER,
    /** Ms until the printed time gains or loses its hours field or digit. */
    val redrawIn: Long? = null,
)

// Notification ids under the activity id as the tag. Before Android 15 a
// timeout outlives the notification it was set on: a paused countdown
// posted under the same id would be removed at the old end. So a running
// countdown has its own id.
const val OTHER = 0
const val COUNTDOWN = 1

/** Where the printed time changes shape: `59:59` | `1:00:00`, `9:59:59` | `10:00:00`. */
private val hourEdges = listOf(3_600_000L, 36_000_000L)

/**
 * The plan for `show` arguments [args] at [nowMs] (ms since the epoch), or
 * null when they make no sense. [buttonIds] are the ids that have an icon.
 */
fun plan(args: Map<*, *>, nowMs: Long, buttonIds: Set<String>): Plan? {
    val id = (args["id"] as? String)?.takeIf { it.isNotEmpty() } ?: return null
    val title = args["title"] as? String ?: return null
    val channelId = args["channelId"] as? String ?: return null
    val channelName = args["channelName"] as? String ?: return null
    val detail = args["detail"] as? String
    val mode = args["mode"] as? String
    fun time(key: String) = (args[key] as? Number)?.toLong()

    val anchor: Long?
    // The time on the cards, in ms. The app shows a countdown rounded up to
    // the second and everything else rounded down.
    val shown: Long
    when (mode) {
        "countdown" -> {
            anchor = time("endsAt") ?: return null
            // Nothing to count down to: a Chronometer would go on below zero.
            if (anchor <= nowMs) return Plan(id, ended = true)
            shown = anchor - nowMs + 999
        }
        "countUp" -> {
            anchor = time("startedAt") ?: return null
            shown = maxOf(nowMs - anchor, 0)
        }
        "paused" -> {
            anchor = null
            shown = maxOf(time("pausedSeconds") ?: return null, 0) * 1000
        }
        else -> return null
    }
    val down = mode == "countdown"
    val seconds = shown / 1000
    val hours = seconds / 3600
    val paused = listOf(hours, seconds / 60 % 60, seconds % 60).map { String.format(Locale.ROOT, "%02d", it) }
    val spoken = if (hours > 0) "$hours:${paused[1]}:${paused[2]}" else "${paused[1]}:${paused[2]}"
    val buttons = (args["actions"] as? List<*>).orEmpty().mapNotNull { action ->
        val map = action as? Map<*, *>
        val button = map?.get("id") as? String
        val label = map?.get("label") as? String
        if (button != null && label != null && button in buttonIds) button to label else null
    }.take(2)
    return Plan(
        id = id,
        title = title,
        detail = detail,
        channelId = channelId,
        channelName = channelName,
        mode = mode,
        anchor = anchor,
        // Chronometer prints a countdown rounded down (API 36:
        // round((base - now - 499) / 1000); older: cut off), one second
        // less than the app. 998 ms more makes both print the app's time.
        baseOffset = if (down) 998 else 0,
        hoursCard = hours > 0,
        leadingZero = anchor != null && hours in 1..9,
        paused = paused,
        contentText = if (anchor == null) spoken else detail,
        spokenTime = spoken.takeIf { anchor == null },
        buttons = buttons,
        // Three cards leave a narrow phone no room for the second button
        // beside the title.
        collapsedButtons = minOf(buttons.size, if (hours > 0) 1 else 2),
        timeout = if (down) anchor!! - nowMs else null,
        notificationId = if (down) COUNTDOWN else OTHER,
        // Down: when the shown time drops below the edge it is on or above.
        // Up: when it reaches the next one.
        redrawIn = when {
            anchor == null -> null
            down -> hourEdges.lastOrNull { it <= shown }?.let { shown - it + 1 }
            else -> hourEdges.firstOrNull { it > shown }?.let { it - shown }
        },
    )
}
