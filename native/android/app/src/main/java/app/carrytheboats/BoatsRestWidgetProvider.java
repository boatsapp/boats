package app.carrytheboats;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.os.SystemClock;
import android.view.View;
import android.widget.RemoteViews;

import org.json.JSONObject;

/** Small "BOATS rest timer" widget: big countdown while resting, +15s / skip; otherwise the current set. */
public class BoatsRestWidgetProvider extends AppWidgetProvider {

    @Override
    public void onUpdate(Context context, AppWidgetManager mgr, int[] ids) {
        for (int id : ids) mgr.updateAppWidget(id, build(context));
    }

    static void updateAll(Context c) {
        AppWidgetManager mgr = AppWidgetManager.getInstance(c);
        int[] ids = mgr.getAppWidgetIds(new ComponentName(c, BoatsRestWidgetProvider.class));
        if (ids == null || ids.length == 0) return;
        RemoteViews v = build(c);
        for (int id : ids) mgr.updateAppWidget(id, v);
    }

    static RemoteViews build(Context c) {
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_rest);
        JSONObject s = BoatsState.load(c);
        v.setOnClickPendingIntent(R.id.r_root, BoatsState.openIntent(c));
        long until = BoatsState.active(s) ? BoatsState.restUntil(s) : 0;
        if (until > 0) {
            long base = SystemClock.elapsedRealtime() + (until - System.currentTimeMillis());
            v.setTextViewText(R.id.r_label, "Rest");
            v.setViewVisibility(R.id.r_timer, View.VISIBLE);
            v.setViewVisibility(R.id.r_idle, View.GONE);
            v.setChronometer(R.id.r_timer, base, null, true);
            v.setChronometerCountDown(R.id.r_timer, true);
            v.setViewVisibility(R.id.r_buttons, View.VISIBLE);
            v.setOnClickPendingIntent(R.id.r_add, BoatsState.tapIntent(c, BoatsState.ACTION_REST_ADD));
            v.setOnClickPendingIntent(R.id.r_skip, BoatsState.tapIntent(c, BoatsState.ACTION_REST_SKIP));
        } else {
            v.setViewVisibility(R.id.r_timer, View.GONE);
            v.setChronometer(R.id.r_timer, SystemClock.elapsedRealtime(), null, false);
            v.setViewVisibility(R.id.r_buttons, View.GONE);
            v.setViewVisibility(R.id.r_idle, View.VISIBLE);
            if (BoatsState.active(s)) {
                JSONObject ex = BoatsState.current(s);
                v.setTextViewText(R.id.r_label, ex.optString("name", "Workout"));
                v.setTextViewText(R.id.r_idle, BoatsState.setLine(s, ex, BoatsState.nextSet(ex)));
            } else {
                v.setTextViewText(R.id.r_label, "BOATS");
                v.setTextViewText(R.id.r_idle, "Rest timer shows here during a workout");
            }
        }
        return v;
    }
}
