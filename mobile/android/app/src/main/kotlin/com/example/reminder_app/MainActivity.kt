package com.example.reminder_app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "reminder_app/battery"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestIgnoreBatteryOptimizations" -> {
                        requestBatteryOptimization()
                        result.success(null)
                    }
                    "getContentUriForPath" -> {
                        val path = call.argument<String>("path")
                        if (path == null) {
                            result.success(null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = queryMediaStoreForPath(path)
                            result.success(uri?.toString())
                        } catch (e: Exception) {
                            result.success(null)
                        }
                    }
                    "getSoundMediaUri" -> {
                        val name = call.argument<String>("name")
                        if (name == null) {
                            result.error("NO_NAME", "name required", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val uri = getOrInsertSound(name)
                            result.success(uri?.toString())
                        } catch (e: Exception) {
                            result.error("ERR", e.message, null)
                        }
                    }
                    "scheduleSound" -> {
                        val notifId = call.argument<Int>("notifId") ?: run {
                            result.error("NO_ID", "notifId required", null)
                            return@setMethodCallHandler
                        }
                        val soundId = call.argument<String>("soundId") ?: run {
                            result.error("NO_SOUND", "soundId required", null)
                            return@setMethodCallHandler
                        }
                        val soundPath = call.argument<String>("soundPath")
                        val triggerMs = call.argument<Long>("triggerAtMillis") ?: run {
                            result.error("NO_TIME", "triggerAtMillis required", null)
                            return@setMethodCallHandler
                        }
                        scheduleSoundAlarm(notifId, soundId, soundPath, triggerMs)
                        result.success(null)
                    }
                    "cancelSound" -> {
                        val notifId = call.argument<Int>("notifId") ?: run {
                            result.error("NO_ID", "notifId required", null)
                            return@setMethodCallHandler
                        }
                        cancelSoundAlarm(notifId)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION")
    private fun queryMediaStoreForPath(filePath: String): Uri? {
        val projection = arrayOf(MediaStore.Audio.Media._ID)
        val selection = "${MediaStore.Audio.Media.DATA} = ?"
        val selectionArgs = arrayOf(filePath)

        val collections = listOf(
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q)
                MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            else MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            MediaStore.Audio.Media.INTERNAL_CONTENT_URI,
        )

        for (collection in collections) {
            contentResolver.query(collection, projection, selection, selectionArgs, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst()) {
                        val id = cursor.getLong(0)
                        return ContentUris.withAppendedId(collection, id)
                    }
                }
        }
        return null
    }

    private fun getOrInsertSound(soundName: String): Uri? {
        val displayName = "remapp_$soundName.mp3"

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        } else {
            @Suppress("DEPRECATION")
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }

        // Oldin bor-yo'qligini tekshir
        contentResolver.query(
            collection,
            arrayOf(MediaStore.Audio.Media._ID),
            "${MediaStore.Audio.Media.DISPLAY_NAME} = ?",
            arrayOf(displayName),
            null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                val id = cursor.getLong(0)
                return ContentUris.withAppendedId(collection, id)
            }
        }

        // Raw resource ID
        val resId = resources.getIdentifier(soundName, "raw", packageName)
        if (resId == 0) return null

        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME, displayName)
            put(MediaStore.Audio.Media.MIME_TYPE, "audio/mpeg")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.Audio.Media.IS_PENDING, 1)
            }
        }

        val newUri = contentResolver.insert(collection, values) ?: return null

        return try {
            resources.openRawResource(resId).use { input ->
                contentResolver.openOutputStream(newUri)?.use { output ->
                    input.copyTo(output)
                }
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val update = ContentValues().apply {
                    put(MediaStore.Audio.Media.IS_PENDING, 0)
                }
                contentResolver.update(newUri, update, null, null)
            }
            newUri
        } catch (e: Exception) {
            contentResolver.delete(newUri, null, null)
            null
        }
    }

    private fun scheduleSoundAlarm(
        notifId: Int,
        soundId: String,
        soundPath: String?,
        triggerAtMillis: Long
    ) {
        val intent = Intent(this, SoundAlarmReceiver::class.java).apply {
            putExtra("soundId", soundId)
            putExtra("soundPath", soundPath)
        }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pi = PendingIntent.getBroadcast(this, notifId, intent, flags)
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
        } else {
            am.setExact(AlarmManager.RTC_WAKEUP, triggerAtMillis, pi)
        }
    }

    private fun cancelSoundAlarm(notifId: Int) {
        val intent = Intent(this, SoundAlarmReceiver::class.java)
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pi = PendingIntent.getBroadcast(this, notifId, intent, flags)
        val am = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(pi)
        SoundPlayerHolder.stop()
    }

    private fun requestBatteryOptimization() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val pm = getSystemService(POWER_SERVICE) as PowerManager
            if (!pm.isIgnoringBatteryOptimizations(packageName)) {
                startActivity(
                    Intent(android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS)
                        .apply { data = Uri.parse("package:$packageName") }
                )
            }
        }
    }
}
