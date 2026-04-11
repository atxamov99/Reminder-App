package com.example.reminder_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build

class SoundAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val soundId = intent.getStringExtra("soundId") ?: return
        val soundPath = intent.getStringExtra("soundPath")

        if (soundId == "vibration_only") return

        try {
            val player = MediaPlayer()

            val audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            player.setAudioAttributes(audioAttributes)

            when {
                // App asset sounds (raw resources)
                soundId in listOf(
                    "classic_alarm", "ocean_waves", "forest_birds",
                    "rain_drops", "gentle_bell"
                ) -> {
                    val resId = context.resources.getIdentifier(
                        soundId, "raw", context.packageName
                    )
                    if (resId == 0) { player.release(); return }
                    val afd = context.resources.openRawResourceFd(resId)
                    player.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                    afd.close()
                }

                // Custom file (content:// or file path)
                soundId.startsWith("custom_") && soundPath != null -> {
                    val uri = if (soundPath.startsWith("content://") || soundPath.startsWith("file://")) {
                        Uri.parse(soundPath)
                    } else {
                        Uri.parse("file://$soundPath")
                    }
                    player.setDataSource(context, uri)
                }

                // System sounds (content://settings/system/...)
                else -> {
                    // soundPath holds the systemUri for system sounds
                    val uri = Uri.parse(soundPath ?: "content://settings/system/alarm_alert")
                    player.setDataSource(context, uri)
                }
            }

            player.prepare()
            player.isLooping = false
            player.setOnCompletionListener { it.release() }
            player.start()

            // Store globally so it can be stopped (best-effort)
            SoundPlayerHolder.setPlayer(player)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}

object SoundPlayerHolder {
    private var player: MediaPlayer? = null

    fun setPlayer(p: MediaPlayer) {
        player?.release()
        player = p
    }

    fun stop() {
        try { player?.stop() } catch (_: Exception) {}
        player?.release()
        player = null
    }
}
