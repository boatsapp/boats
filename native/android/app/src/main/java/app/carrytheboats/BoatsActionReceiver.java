package app.carrytheboats;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Taps on widget buttons and lock-screen rest-timer actions land here. */
public class BoatsActionReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent == null ? null : intent.getAction();
        if (action == null) return;
        if (BoatsRestAlert.ACTION_REST_DONE.equals(action)) {
            final PendingResult pr = goAsync();
            BoatsRestAlert.fire(context, pr::finish);
            return;
        }
        if (BoatsState.ACTION_REFRESH.equals(action)) {
            BoatsState.refreshAll(context);
            return;
        }
        BoatsState.handleTap(context, action);
    }
}
