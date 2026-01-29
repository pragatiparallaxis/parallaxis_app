package com.mattermost.helpers;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;

import androidx.core.app.RemoteInput;

/**
 * Minimal BroadcastReceiver to receive inline reply from notifications.
 * This is a light-weight stub to allow compilation and basic handling of replies.
 */
public class NotificationReplyBroadcastReceiver extends BroadcastReceiver {
    private static final String TAG = "NotifReplyReceiver";

    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent == null) {
            return;
        }

        Bundle remoteInput = RemoteInput.getResultsFromIntent(intent);
        if (remoteInput != null) {
            CharSequence reply = remoteInput.getCharSequence(CustomPushNotificationHelper.KEY_TEXT_REPLY);
            int notificationId = intent.getIntExtra(CustomPushNotificationHelper.NOTIFICATION_ID, -1);
            // TODO: implement actual reply handling (send to server) if required.
            Log.i(TAG, "Received reply for notificationId=" + notificationId + " reply=" + reply);
        }
    }
}
