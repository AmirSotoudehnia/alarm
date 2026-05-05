package amirsotoudehnia.remindi

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.MediaPlayer
import java.io.File

class NotificationSoundReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {

        val path = intent.getStringExtra("audioPath") ?: return

        val file = File(path)
        if (!file.exists()) return

        val player = MediaPlayer()
        player.setDataSource(file.absolutePath)
        player.prepare()
        player.start()
    }
}
