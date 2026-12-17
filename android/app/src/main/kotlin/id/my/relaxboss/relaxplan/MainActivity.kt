package id.my.relaxboss.relaxplan

import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Tampil di atas layar kunci hanya bila dibuka dari notifikasi saat HP
 * terkunci (pengingat layar penuh, mockup 29). Tidak diatur di manifest agar
 * aplikasi biasa tidak pernah tampil di atas layar kunci.
 */
class MainActivity : FlutterActivity() {
    private var lockedLaunch = false
    private var overLock = false
    private var shownOverLock = false

    private val keyguard: KeyguardManager
        get() = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager

    override fun onCreate(savedInstanceState: Bundle?) {
        checkLaunch(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        // Sebelum plugin meneruskan ketukan ke Dart.
        checkLaunch(intent)
        super.onNewIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        if (overLock) shownOverLock = true
    }

    override fun onStop() {
        super.onStop()
        // Layar dimatikan lagi: jangan tetap menempel di atas layar kunci.
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (shownOverLock && !power.isInteractive) setOverLock(false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "relaxplan/lock_screen")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeLockedLaunch" -> {
                        result.success(lockedLaunch)
                        lockedLaunch = false
                    }
                    "release" -> {
                        setOverLock(false)
                        result.success(true)
                    }
                    "unlock" -> unlock(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun checkLaunch(intent: Intent?) {
        if (intent?.action != "SELECT_NOTIFICATION") {
            lockedLaunch = false
            return
        }
        lockedLaunch = keyguard.isKeyguardLocked
        if (lockedLaunch) setOverLock(true)
    }

    private fun setOverLock(show: Boolean) {
        overLock = show
        if (!show) shownOverLock = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(show)
            setTurnScreenOn(show)
        } else {
            @Suppress("DEPRECATION")
            val flags = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            if (show) window.addFlags(flags) else window.clearFlags(flags)
        }
    }

    private fun unlock(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !keyguard.isKeyguardLocked) {
            result.success(true)
            return
        }
        keyguard.requestDismissKeyguard(
            this,
            object : KeyguardManager.KeyguardDismissCallback() {
                override fun onDismissSucceeded() = result.success(true)
                override fun onDismissCancelled() = result.success(false)
                override fun onDismissError() = result.success(false)
            },
        )
    }
}
