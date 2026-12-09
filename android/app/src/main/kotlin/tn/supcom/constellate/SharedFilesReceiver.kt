package tn.supcom.constellate

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID
import java.util.concurrent.Executors

/**
 * « Partager vers Constellate »: receives the files another app shares (Files,
 * Gallery, WhatsApp…) and hands copies of them to Dart.
 *
 * Shared files are untrusted, so each one is checked before Dart sees it:
 * - only `content://` links from another app (never `file://`, never our own files);
 * - the type is the one Android's ContentResolver reports, not the sender's
 *   label, and the first bytes must match it (a PDF starts with `%PDF-`);
 * - at most [MAX_FILES] files, [MAX_BYTES] each (checked before and while copying).
 * Accepted files are copied into `cache/shared/<batch>/` under our own names (the
 * sender's file name is never used). Dart deletes the copies once the import is
 * done; leftovers go at the next cold start.
 *
 * Channel `tn.supcom.constellate/share`:
 * - `pending` → true if a share is being copied or waits to be taken;
 * - `take` → `{paths, refused}` once the copy is done, or null (nothing shared);
 * - native → Dart `arrived`: a share came in while the app was running.
 */
class SharedFilesReceiver(private val context: Context) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "tn.supcom.constellate/share"
        const val MAX_FILES = 20
        const val MAX_BYTES = 50L * 1024 * 1024

        /** The only types we read, and the extension our copy gets. */
        private val EXTENSIONS = mapOf(
            "image/jpeg" to "jpg",
            "image/png" to "png",
            "image/webp" to "webp",
            "image/heic" to "heic",
            "image/heif" to "heif",
            "application/pdf" to "pdf",
        )

        // One thread for the whole app: copies run one after the other, off the UI thread.
        private val worker = Executors.newSingleThreadExecutor()
    }

    /** Why a file was left out; Dart turns these into a French sentence. */
    private class Refused(val reason: String) : Exception(reason)

    private class Batch(val folder: File, val paths: List<String>, val refused: Map<String, Int>) {
        fun toMap(): Map<String, Any> = mapOf("paths" to paths, "refused" to refused)
    }

    private val main = Handler(Looper.getMainLooper())
    private val resolver: ContentResolver = context.contentResolver
    private var channel: MethodChannel? = null
    private var copying = 0
    private var ready: Batch? = null
    private val waiting = mutableListOf<MethodChannel.Result>()

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    /** Copies left by an earlier run (cold start: no import is running). */
    fun forgetLeftovers() {
        worker.execute { File(context.cacheDir, "shared").deleteRecursively() }
    }

    /** Starts copying the files of a share [intent]; false if it is not a share. */
    fun receive(intent: Intent?): Boolean {
        val uris = sharedUris(intent) ?: return false
        copying++
        worker.execute {
            val batch = copyAll(uris)
            main.post { finished(batch) }
        }
        channel?.invokeMethod("arrived", null) // null before Dart runs: Dart asks `pending` at start
        return true
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pending" -> result.success(copying > 0 || ready != null)
            "take" -> if (copying > 0) waiting.add(result) else result.success(takeReady())
            else -> result.notImplemented()
        }
    }

    private fun finished(batch: Batch) {
        copying--
        // A newer share replaces one nobody took: its copies go.
        ready?.folder?.let { old -> worker.execute { old.deleteRecursively() } }
        ready = batch
        if (copying > 0 || waiting.isEmpty()) return
        val answers = waiting.toList()
        waiting.clear()
        answers.first().success(takeReady())
        answers.drop(1).forEach { it.success(null) }
    }

    private fun takeReady(): Map<String, Any>? {
        val batch = ready ?: return null
        ready = null
        return batch.toMap()
    }

    @Suppress("DEPRECATION")
    private fun sharedUris(intent: Intent?): List<Uri>? {
        if (intent == null) return null
        return when (intent.action) {
            Intent.ACTION_SEND -> {
                val uri = if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    intent.getParcelableExtra(Intent.EXTRA_STREAM)
                }
                listOfNotNull(uri)
            }
            Intent.ACTION_SEND_MULTIPLE -> {
                val uris = if (Build.VERSION.SDK_INT >= 33) {
                    intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
                } else {
                    intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM)
                }
                uris?.filterNotNull() ?: emptyList()
            }
            else -> null
        }
    }

    /** Runs on the worker thread. */
    private fun copyAll(uris: List<Uri>): Batch {
        val folder = File(context.cacheDir, "shared/" + UUID.randomUUID())
        folder.mkdirs()
        val paths = mutableListOf<String>()
        val refused = mutableMapOf<String, Int>()
        uris.forEachIndexed { index, uri ->
            if (index >= MAX_FILES) {
                refused["tooMany"] = (refused["tooMany"] ?: 0) + 1
                return@forEachIndexed
            }
            try {
                paths.add(copyOne(uri, folder, index + 1))
            } catch (e: Refused) {
                refused[e.reason] = (refused[e.reason] ?: 0) + 1
            } catch (e: Exception) { // SecurityException, IOException…
                refused["unreadable"] = (refused["unreadable"] ?: 0) + 1
            }
        }
        if (paths.isEmpty()) folder.deleteRecursively()
        return Batch(folder, paths, refused)
    }

    private fun copyOne(uri: Uri, folder: File, number: Int): String {
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) throw Refused("type")
        if (uri.authority?.startsWith(context.packageName) == true) throw Refused("type")
        // No type: the sender did not let us read it (no read grant), so nothing can be checked.
        val mime = resolver.getType(uri)?.lowercase() ?: throw Refused("unreadable")
        val extension = EXTENSIONS[mime] ?: throw Refused("type")
        val declared = declaredSize(uri)
        if (declared != null && declared > MAX_BYTES) throw Refused("tooBig")

        val target = File(folder, "shared_$number.$extension")
        try {
            val input = resolver.openInputStream(uri) ?: throw Refused("unreadable")
            var total = 0L
            input.use { stream ->
                FileOutputStream(target).use { out ->
                    val buffer = ByteArray(64 * 1024)
                    while (true) {
                        val read = stream.read(buffer)
                        if (read < 0) break
                        total += read
                        // The size column can be missing or wrong: the cap holds while copying.
                        if (total > MAX_BYTES) throw Refused("tooBig")
                        out.write(buffer, 0, read)
                    }
                }
            }
            if (total == 0L) throw Refused("unreadable")
            if (!startsLike(target, extension)) throw Refused("type")
            return target.path
        } catch (e: Exception) {
            target.delete()
            throw e
        }
    }

    private fun declaredSize(uri: Uri): Long? = try {
        resolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { cursor ->
            if (cursor.moveToFirst() && !cursor.isNull(0)) cursor.getLong(0) else null
        }
    } catch (e: Exception) {
        null
    }

    /** The first bytes match the type (a renamed file or a lying sender is refused). */
    private fun startsLike(file: File, extension: String): Boolean {
        val head = ByteArray(12)
        val count = file.inputStream().use { it.read(head) }
        if (count < 4) return false
        fun text(from: Int, to: Int) = String(head, from, to - from, Charsets.US_ASCII)
        return when (extension) {
            "pdf" -> count >= 5 && text(0, 5) == "%PDF-"
            "jpg" -> head[0] == 0xFF.toByte() && head[1] == 0xD8.toByte() && head[2] == 0xFF.toByte()
            "png" -> head[0] == 0x89.toByte() && text(1, 4) == "PNG"
            "webp" -> count >= 12 && text(0, 4) == "RIFF" && text(8, 12) == "WEBP"
            "heic", "heif" -> count >= 8 && text(4, 8) == "ftyp"
            else -> false
        }
    }
}
