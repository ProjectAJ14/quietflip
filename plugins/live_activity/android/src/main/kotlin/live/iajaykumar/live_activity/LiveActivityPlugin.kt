package live.iajaykumar.live_activity

import android.content.Context
import android.content.Intent
import android.os.Bundle
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * The Android side of a running activity: an ongoing notification per id,
 * drawn as flip cards (res/layout/live_activity_*.xml), whose time the
 * system moves by itself (a Chronometer). This class is the channel and the
 * presses: the buttons open the app and are reported to Dart, as on iOS.
 * What is drawn is decided in ActivityPlan.kt and posted by
 * [ActivityNotification].
 */
class LiveActivityPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.NewIntentListener,
    ActivityPluginBinding.OnSaveInstanceStateListener {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private var activity: ActivityPluginBinding? = null

    /** Whether Dart has asked for presses; until then the latest is kept. */
    private var listening = false
    private var pending: Map<String, String>? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "live.iajaykumar.live_activity")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" ->
                result.success(NotificationManagerCompat.from(context).areNotificationsEnabled())
            "listen" -> {
                listening = true
                result.success(pending)
                pending = null
            }
            "show" -> try {
                if (ActivityNotification.show(context, call.arguments as? Map<*, *> ?: emptyMap<Any, Any>())) {
                    result.success(null)
                } else {
                    result.error("bad_args", "show: ${call.arguments}", null)
                }
            } catch (error: RuntimeException) {
                result.error("show_failed", error.toString(), null)
            }
            "end" -> {
                val id = call.arguments as? String
                    ?: return result.error("bad_args", "end: ${call.arguments}", null)
                ActivityNotification.end(context, id)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // MARK: - Presses

    /** Whether [intent] was a button's; other intents stay with Flutter and the other plugins. */
    override fun onNewIntent(intent: Intent): Boolean {
        if (intent.action != ActivityNotification.PRESS) return false
        val press = mapOf(
            "id" to intent.getStringExtra(ActivityNotification.EXTRA_ID).orEmpty(),
            "action" to intent.getStringExtra(ActivityNotification.EXTRA_BUTTON).orEmpty(),
        )
        if (listening) channel.invokeMethod("press", press) else pending = press
        return true
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addOnNewIntentListener(this)
        binding.addOnSaveStateListener(this)
    }

    /**
     * The press that started the app. The activity keeps that intent for as
     * long as its task lives, so it is read on a fresh create only: FlutterActivity
     * calls this once per `onCreate`, after `onAttachedToActivity`, with null
     * when the activity has no saved state. A rotation, and a task the system
     * rebuilds after it killed the process (the user returns by the launcher
     * icon), come with the state saved below, and a task rebuilt from the
     * recent apps after it was finished comes with the history flag.
     */
    override fun onRestoreInstanceState(bundle: Bundle?) {
        val intent = activity?.activity?.intent ?: return
        if (bundle == null && intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY == 0) onNewIntent(intent)
    }

    override fun onSaveInstanceState(bundle: Bundle) = bundle.putBoolean(SEEN, true)

    override fun onDetachedFromActivity() {
        activity?.removeOnNewIntentListener(this)
        activity?.removeOnSaveStateListener(this)
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    private companion object {
        /** Saved with the activity, so its state is never empty after the first create. */
        const val SEEN = "live.iajaykumar.live_activity.seen"
    }
}
