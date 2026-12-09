package tn.supcom.constellate

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    // « Partager vers Constellate » (see SharedFilesReceiver).
    private val sharedFiles by lazy { SharedFilesReceiver(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        sharedFiles.attach(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        sharedFiles.detach()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Recreated after the process was killed: its intent was already handled.
        if (savedInstanceState != null) return
        sharedFiles.forgetLeftovers() // a cold start: no import is running, old copies go
        if (!fromRecents(intent)) sharedFiles.receive(intent)
    }

    // A widget or reminder tap can reach a task whose process was killed: Android then recreates
    // this activity with its old intent and hands the tap to onNewIntent, before the Dart side
    // listens. Keeping the tap as the current intent lets main() see it (launchedFromWidget,
    // launchedFromReminder) and open the review instead of the Galaxie.
    // The activity is singleTop: a share while the app is open arrives here too.
    override fun onNewIntent(intent: Intent) {
        setIntent(intent)
        super.onNewIntent(intent)
        if (!fromRecents(intent)) sharedFiles.receive(intent)
    }

    // Reopened from the recent apps: Android replays the old share intent; it was imported already.
    private fun fromRecents(intent: Intent?): Boolean =
        intent != null && (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0
}
