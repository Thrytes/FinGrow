package com.fingrow.fingrow.notifications

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import java.util.concurrent.CopyOnWriteArrayList

class FinGrowNotificationListener : NotificationListenerService() {

    companion object {

        val listeners = CopyOnWriteArrayList<(Map<String, Any?>) -> Unit>()


        val ALLOWLISTED_PACKAGES = setOf(
            "com.google.android.apps.nbu.paisa.user",
            "com.phonepe.app",
            "net.one97.paytm",
            "com.dreamplug.androidapp",
            "com.snapwork.hdfc",
            "com.csam.icici.bank.imobile",
            "com.sbi.lotusintouch",
            "com.axis.mobile",
            "com.msf.kopl",
            "com.google.android.apps.messaging",
            "com.samsung.android.messaging"
        )
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        super.onNotificationPosted(sbn)
        if (sbn == null) return

        val pkg = sbn.packageName ?: return
        if (!ALLOWLISTED_PACKAGES.contains(pkg)) return

        val extras = sbn.notification?.extras ?: return
        val title = extras.getString(Notification.EXTRA_TITLE) ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
        val bigText = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString() ?: text

        if (title.isBlank() && bigText.isBlank()) return

        val payload = mapOf(
            "packageName" to pkg,
            "title" to title,
            "body" to bigText,
            "postTime" to sbn.postTime
        )

        for (listener in listeners) {
            try {
                listener(payload)
            } catch (_: Exception) {
            }
        }
    }
}
