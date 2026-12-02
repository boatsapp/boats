package app.carrytheboats;

import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Context;
import android.os.SystemClock;
import android.view.View;
import android.widget.RemoteViews;

import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Draws every BOATS widget in the Radar look. Kinds (owner's picks, same set as iPhone):
 *  SMALL   current set + Rest timer
 *  MEDIUM  current set, big "Log", ‹ › between exercises, Rest timer
 *  LARGE   reps − / +, "Log", ‹ ›, up next, Rest timer
 *  TIMER   compact Rest countdown
 * Rest timer on every widget: "Rest" + blue progress line + blue countdown ("Ready" between rests).
 */
final class BoatsWidgets {
    private BoatsWidgets() {}

    static final int SMALL = 0, MEDIUM = 1, LARGE = 2, TIMER = 3;

    static void updateAll(Context c) {
        update(c, BoatsSmallWidgetProvider.class, SMALL);
        update(c, BoatsWidgetProvider.class, MEDIUM);
        update(c, BoatsLargeWidgetProvider.class, LARGE);
        update(c, BoatsRestWidgetProvider.class, TIMER);
    }

    static boolean anyPlaced(Context c) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        for (Class<?> k : new Class<?>[]{BoatsSmallWidgetProvider.class, BoatsWidgetProvider.class, BoatsLargeWidgetProvider.class, BoatsRestWidgetProvider.class}) {
            int[] ids = m.getAppWidgetIds(new ComponentName(c, k));
            if (ids != null && ids.length > 0) return true;
        }
        return false;
    }

    static void update(Context c, Class<?> provider, int kind) {
        AppWidgetManager m = AppWidgetManager.getInstance(c);
        int[] ids = m.getAppWidgetIds(new ComponentName(c, provider));
        if (ids == null || ids.length == 0) return;
        RemoteViews v = build(c, kind);
        for (int id : ids) m.updateAppWidget(id, v);
    }

    static int layout(int kind) {
        switch (kind) {
            case SMALL: return R.layout.widget_small;
            case LARGE: return R.layout.widget_large;
            case TIMER: return R.layout.widget_rest;
            default: return R.layout.widget_workout;
        }
    }

    static RemoteViews build(Context c, int kind) {
        RemoteViews v = new RemoteViews(c.getPackageName(), layout(kind));
        JSONObject s = BoatsState.load(c);
        v.setOnClickPendingIntent(R.id.w_root, BoatsState.openIntent(c));
        boolean active = BoatsState.active(s);
        restRow(v, s, active);

        if (kind == TIMER) {
            v.setTextViewText(R.id.w_title, active ? s.optString("title", "Workout") : "");
            return v;
        }

        if (!active) {
            v.setTextViewText(R.id.w_title, "");
            v.setTextViewText(R.id.w_exercise, "No workout running");
            v.setTextViewText(R.id.w_set, "Tap to open BOATS and start one");
            if (kind != SMALL) v.setViewVisibility(R.id.w_controls, View.GONE);
            if (kind == LARGE) {
                v.setViewVisibility(R.id.w_reps_row, View.GONE);
                v.setTextViewText(R.id.w_upnext, "");
            }
            return v;
        }

        int n = BoatsState.exercises(s).length();
        int i = BoatsState.idx(s);
        JSONObject ex = BoatsState.current(s);
        int set = BoatsState.nextSet(ex);
        boolean cardio = ex.optBoolean("cardio", false);
        boolean canLog = set >= 0 && !cardio;

        v.setTextViewText(R.id.w_title, s.optString("title", "Workout") + " · " + (i + 1) + "/" + n);
        v.setTextViewText(R.id.w_exercise, ex.optString("name", "Exercise"));
        v.setTextViewText(R.id.w_set, BoatsState.setLine(s, ex, set));
        if (kind == SMALL) return v;

        v.setViewVisibility(R.id.w_controls, View.VISIBLE);
        v.setOnClickPendingIntent(R.id.w_prev, BoatsState.tapIntent(c, BoatsState.ACTION_PREV));
        v.setOnClickPendingIntent(R.id.w_next, BoatsState.tapIntent(c, BoatsState.ACTION_NEXT));
        v.setTextColor(R.id.w_prev, i > 0 ? 0xFFF4F3EF : 0x55F4F3EF);
        v.setTextColor(R.id.w_next, i < n - 1 ? 0xFFF4F3EF : 0x55F4F3EF);
        v.setTextViewText(R.id.w_log, canLog ? "Log" : (cardio ? "Open" : "Done"));
        v.setOnClickPendingIntent(R.id.w_log, canLog ? BoatsState.tapIntent(c, BoatsState.ACTION_LOG) : BoatsState.openIntent(c));

        if (kind == LARGE) {
            if (canLog) {
                v.setViewVisibility(R.id.w_reps_row, View.VISIBLE);
                int reps = BoatsState.reps(ex, set);
                v.setTextViewText(R.id.w_reps, reps + (reps == 1 ? " rep" : " reps"));
                v.setOnClickPendingIntent(R.id.w_reps_minus, BoatsState.tapIntent(c, BoatsState.ACTION_REPS_MINUS));
                v.setOnClickPendingIntent(R.id.w_reps_plus, BoatsState.tapIntent(c, BoatsState.ACTION_REPS_PLUS));
            } else {
                v.setViewVisibility(R.id.w_reps_row, View.GONE);
            }
            JSONObject nx = BoatsState.exercises(s).optJSONObject(i + 1);
            v.setTextViewText(R.id.w_upnext, nx == null ? "Last exercise" : "Up next: " + nx.optString("name", ""));
        }
        return v;
    }

    /** "Rest" + blue progress line + blue countdown; "Ready" between rests. */
    private static void restRow(RemoteViews v, JSONObject s, boolean active) {
        long until = active ? BoatsState.restUntil(s) : 0;
        if (until > 0) {
            JSONObject r = s.optJSONObject("rest");
            int total = Math.max(1, r == null ? 90 : r.optInt("total", 90));
            long leftMs = until - System.currentTimeMillis();
            int pctLeft = (int) Math.max(0, Math.min(100, leftMs * 100 / (total * 1000L)));
            v.setViewVisibility(R.id.w_rest, View.VISIBLE);
            v.setViewVisibility(R.id.w_ready, View.GONE);
            v.setChronometer(R.id.w_rest, SystemClock.elapsedRealtime() + leftMs, null, true);
            v.setChronometerCountDown(R.id.w_rest, true);
            v.setProgressBar(R.id.w_rest_bar, 100, pctLeft, false);
        } else {
            v.setChronometer(R.id.w_rest, SystemClock.elapsedRealtime(), null, false);
            v.setViewVisibility(R.id.w_rest, View.GONE);
            v.setViewVisibility(R.id.w_ready, View.VISIBLE);
            v.setTextViewText(R.id.w_ready, active ? "Ready" : "—");
            v.setProgressBar(R.id.w_rest_bar, 100, 0, false);
        }
    }
}
