package tn.supcom.constellate

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // A widget or reminder tap can reach a task whose process was killed: Android then recreates
    // this activity with its old intent and hands the tap to onNewIntent, before the Dart side
    // listens. Keeping the tap as the current intent lets main() see it (launchedFromWidget,
    // launchedFromReminder) and open the review instead of the Galaxie.
    override fun onNewIntent(intent: Intent) {
        setIntent(intent)
        super.onNewIntent(intent)
    }
}
