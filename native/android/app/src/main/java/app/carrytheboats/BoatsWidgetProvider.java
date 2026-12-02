package app.carrytheboats;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.os.SystemClock;
import android.view.View;
import android.widget.RemoteViews;

import org.json.JSONObject;

/** "BOATS workout" widget: current exercise and set, tap to log it, previous / next exercise, rest countdown. */
public class BoatsWidgetProvider extends AppWidgetProvider {

    @Override
    public void onUpdate(Context context, AppWidgetManager mgr, int[] ids) {
        for (int id : ids) mgr.updateAppWidget(id, build(context));
    }

    static void updateAll(Context c) {
        AppWidgetManager mgr = AppWidgetManager.getInstance(c);
        int[] ids = mgr.getAppWidgetIds(new ComponentName(c, BoatsWidgetProvider.class));
        if (ids == null || ids.length == 0) return;
        RemoteViews v = build(c);
        for (int id : ids) mgr.updateAppWidget(id, v);
    }

    static RemoteViews build(Context c) {
        RemoteViews v = new RemoteViews(c.getPackageName(), R.layout.widget_workout);
        JSONObject s = BoatsState.load(c);
        v.setOnClickPendingIntent(R.id.w_root, BoatsState.openIntent(c));

        if (!BoatsState.active(s)) {
            v.setTextViewText(R.id.w_title, "BOATS");
            v.setTextViewText(R.id.w_exercise, "No workout running");
            v.setTextViewText(R.id.w_set, "Tap to open BOATS and start one");
            v.setViewVisibility(R.id.w_controls, View.GONE);
            v.setViewVisibility(R.id.w_rest_row, View.GONE);
            return v;
        }

        int n = BoatsState.exercises(s).length();
        int i = BoatsState.idx(s);
        JSONObject ex = BoatsState.current(s);
        int set = BoatsState.nextSet(ex);
        boolean cardio = ex.optBoolean("cardio", false);

        v.setTextViewText(R.id.w_title, s.optString("title", "Workout") + " · " + (i + 1) + "/" + n);
        v.setTextViewText(R.id.w_exercise, ex.optString("name", "Exercise"));
        v.setTextViewText(R.id.w_set, BoatsState.setLine(s, ex, set));
        v.setViewVisibility(R.id.w_controls, View.VISIBLE);

        v.setOnClickPendingIntent(R.id.w_prev, BoatsState.tapIntent(c, BoatsState.ACTION_PREV));
        v.setOnClickPendingIntent(R.id.w_next, BoatsState.tapIntent(c, BoatsState.ACTION_NEXT));
        v.setTextColor(R.id.w_prev, i > 0 ? 0xFFFFFFFF : 0x55FFFFFF);
        v.setTextColor(R.id.w_next, i < n - 1 ? 0xFFFFFFFF : 0x55FFFFFF);

        boolean canLog = set >= 0 && !cardio;
        v.setTextViewText(R.id.w_log, canLog ? "✓  Log set " + (set + 1) : (cardio ? "Open" : "Done"));
        v.setOnClickPendingIntent(R.id.w_log, canLog ? BoatsState.tapIntent(c, BoatsState.ACTION_LOG) : BoatsState.openIntent(c));

        long until = BoatsState.restUntil(s);
        if (until > 0) {
            long base = SystemClock.elapsedRealtime() + (until - System.currentTimeMillis());
            v.setViewVisibility(R.id.w_rest_row, View.VISIBLE);
            v.setChronometer(R.id.w_rest, base, null, true);
            v.setChronometerCountDown(R.id.w_rest, true);
            v.setOnClickPendingIntent(R.id.w_rest_skip, BoatsState.tapIntent(c, BoatsState.ACTION_REST_SKIP));
        } else {
            v.setViewVisibility(R.id.w_rest_row, View.GONE);
            v.setChronometer(R.id.w_rest, SystemClock.elapsedRealtime(), null, false);
        }
        return v;
    }
}
