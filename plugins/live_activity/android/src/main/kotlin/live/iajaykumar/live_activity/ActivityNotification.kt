package live.iajaykumar.live_activity

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import androidx.core.app.NotificationChannelCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import org.json.JSONArray
import org.json.JSONObject

/**
 * Posts, redraws and removes the notifications. It needs a [Context] only,
 * no plugin instance and no Flutter engine, so [RedrawReceiver] can draw one
 * again in a process the system started just for an alarm.
 */
internal object ActivityNotification {
    const val PRESS = "live.iajaykumar.live_activity.PRESS"
    const val EXTRA_ID = "live.iajaykumar.live_activity.id"
    const val EXTRA_BUTTON = "live.iajaykumar.live_activity.button"

    /** Each card's running time and its paused text: hours, minutes, seconds. */
    private val parts = listOf(
        R.id.live_activity_time_hours to R.id.live_activity_paused_hours,
        R.id.live_activity_time_minutes to R.id.live_activity_paused_minutes,
        R.id.live_activity_time_seconds to R.id.live_activity_paused_seconds,
    )

    private val icons = mapOf(
        "pause" to R.drawable.live_activity_ic_pause,
        "resume" to R.drawable.live_activity_ic_resume,
        "reset" to R.drawable.live_activity_ic_reset,
        "lap" to R.drawable.live_activity_ic_lap,
    )

    private val handler = Handler(Looper.getMainLooper())
    private val redraws = mutableMapOf<String, Runnable>()

    /** Posts or replaces the notification of `args["id"]`; false when [args] make no sense. */
    fun show(context: Context, args: Map<*, *>): Boolean {
        val now = System.currentTimeMillis()
        val plan = plan(args, now, icons.keys) ?: return false
        if (plan.ended) {
            end(context, plan.id)
            return true
        }
        val id = plan.id
        val anchor = plan.anchor
        val down = plan.notificationId == COUNTDOWN

        fun views(layout: Int) = RemoteViews(context.packageName, layout).apply {
            val expanded = layout == R.layout.live_activity_expanded
            setTextViewText(R.id.live_activity_title, plan.title)
            if (expanded) setTextViewText(R.id.live_activity_detail, plan.detail.orEmpty())
            setViewVisibility(R.id.live_activity_card_hours, if (plan.hoursCard) View.VISIBLE else View.GONE)
            setViewVisibility(R.id.live_activity_zero, if (plan.leadingZero) View.VISIBLE else View.GONE)
            // Running, the seconds Chronometer speaks the whole time; paused,
            // the cards say it once (null clears an earlier description).
            setContentDescription(R.id.live_activity_cards, plan.spokenTime)
            // A stopped Chronometer prints a new time whenever the system
            // draws the views again, so a paused time is plain text.
            val base = if (anchor == null) 0L else SystemClock.elapsedRealtime() + anchor - now + plan.baseOffset
            parts.forEachIndexed { index, (time, still) ->
                setViewVisibility(time, if (anchor == null) View.GONE else View.VISIBLE)
                setViewVisibility(still, if (anchor == null) View.VISIBLE else View.GONE)
                if (anchor == null) {
                    setTextViewText(still, plan.paused[index])
                } else {
                    setChronometer(time, base, null, true)
                    setChronometerCountDown(time, down)
                }
            }
            val buttons = if (expanded) plan.buttons else plan.buttons.take(plan.collapsedButtons)
            listOf(R.id.live_activity_button1, R.id.live_activity_button2).forEachIndexed { index, view ->
                val (button, label) = buttons.getOrNull(index)
                    ?: return@forEachIndexed setViewVisibility(view, View.GONE)
                setViewVisibility(view, View.VISIBLE)
                setImageViewResource(view, icons.getValue(button))
                setContentDescription(view, label)
                setOnClickPendingIntent(view, open(context, id, button))
            }
        }

        val notifications = NotificationManagerCompat.from(context)
        notifications.createNotificationChannel(
            NotificationChannelCompat.Builder(plan.channelId, NotificationManagerCompat.IMPORTANCE_LOW)
                .setName(plan.channelName)
                .setShowBadge(false)
                .build(),
        )
        val builder = NotificationCompat.Builder(context, plan.channelId)
            .setSmallIcon(R.drawable.live_activity_ic_stat)
            .setContentTitle(plan.title)
            .setContentText(plan.contentText)
            .setContentIntent(open(context, null, null))
            .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setShowWhen(false)
        // The system removes a countdown at its end, also with the app closed.
        plan.timeout?.let(builder::setTimeoutAfter)
        builder.setCustomContentView(views(R.layout.live_activity_collapsed))
            .setCustomBigContentView(views(R.layout.live_activity_expanded))
        notifications.cancel(id, if (down) OTHER else COUNTDOWN)
        notifications.notify(id, plan.notificationId, builder.build())

        // The cards are chosen now, but the running text gains or loses its
        // hours field (and its second hours digit) by itself: draw again
        // then, from the arguments kept here, also in a new process.
        cancelRedraw(context, id)
        store(context).edit().putString(id, JSONObject(args).toString()).apply()
        plan.redrawIn?.let { redrawIn(context, id, it) }
        return true
    }

    fun end(context: Context, id: String) {
        cancelRedraw(context, id)
        store(context).edit().remove(id).apply()
        // Also one left over from an earlier launch of the app.
        NotificationManagerCompat.from(context).apply {
            cancel(id, COUNTDOWN)
            cancel(id, OTHER)
        }
    }

    /** Shows [id] again from its kept arguments; nothing when it has ended. */
    fun redraw(context: Context, id: String) {
        val json = store(context).getString(id, null) ?: return
        show(context, plain(JSONObject(json)) as Map<*, *>)
    }

    /**
     * Shows [id] again after [delay] ms, twice over. The handler is on time
     * but only runs while this process is alive and the device awake. The
     * alarm reaches [RedrawReceiver] also when the app is cached or dead,
     * but is inexact (no permission needed): the system may deliver it
     * minutes late, mostly in Doze, and until then the cards do not match
     * the text. Whichever comes first shows the activity again, which
     * cancels the other.
     */
    private fun redrawIn(context: Context, id: String, delay: Long) {
        val redraw = Runnable { redraw(context, id) }
        redraws[id] = redraw
        handler.postDelayed(redraw, delay)
        context.getSystemService(AlarmManager::class.java).setAndAllowWhileIdle(
            AlarmManager.ELAPSED_REALTIME_WAKEUP,
            SystemClock.elapsedRealtime() + delay,
            alarm(context, id),
        )
    }

    private fun cancelRedraw(context: Context, id: String) {
        redraws.remove(id)?.let(handler::removeCallbacks)
        context.getSystemService(AlarmManager::class.java).cancel(alarm(context, id))
    }

    private fun alarm(context: Context, id: String) = PendingIntent.getBroadcast(
        context,
        id.hashCode(),
        Intent(context, RedrawReceiver::class.java).putExtra(EXTRA_ID, id),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    /** Each showing id's last `show` arguments, as JSON. */
    private fun store(context: Context) = context.getSharedPreferences("live_activity", Context.MODE_PRIVATE)

    /** [value] with JSON objects and arrays as maps and lists, as the channel delivers them. */
    private fun plain(value: Any?): Any? = when (value) {
        is JSONObject -> value.keys().asSequence().associateWith { plain(value.get(it)) }
        is JSONArray -> List(value.length()) { plain(value.get(it)) }
        else -> value
    }

    /**
     * Opens the app; with a [button], as a press of it. A press has its own
     * action so the activity gets it in `onNewIntent` (an intent equal to
     * the launcher's would only bring the task forward), and no data URI,
     * which Flutter would hand to the router as a deep link.
     */
    private fun open(context: Context, id: String?, button: String?): PendingIntent {
        val launch = checkNotNull(context.packageManager.getLaunchIntentForPackage(context.packageName)) {
            "no launcher activity"
        }
        val intent = if (button == null) {
            launch
        } else {
            Intent(PRESS).setComponent(launch.component)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA_ID, id)
                .putExtra(EXTRA_BUTTON, button)
        }
        return PendingIntent.getActivity(
            context,
            "$id/$button".hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }
}

/** The alarm set for the moment an activity's cards change; declared in the plugin's manifest. */
class RedrawReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra(ActivityNotification.EXTRA_ID) ?: return
        try {
            ActivityNotification.redraw(context.applicationContext, id)
        } catch (error: RuntimeException) {
            // Nobody to report to: the app may not be running.
            Log.w("live_activity", "redraw of $id failed", error)
        }
    }
}
