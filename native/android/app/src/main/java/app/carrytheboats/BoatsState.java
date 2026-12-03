package app.carrytheboats;

import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.Build;

import androidx.core.app.NotificationCompat;
import androidx.core.app.NotificationManagerCompat;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * The workout in progress, as last sent by the website (BoatsWidget.sync), plus taps made on widgets / the lock-screen
 * rest timer that the website hasn't applied yet (BoatsWidget.drainActions). Same JSON shape as the iPhone app:
 * { active, id, title, idx, restDefault, unit, exercises:[{name, cardio, sets:[{w, r, done}]}], rest:{until, total} }.
 */
public final class BoatsState {
    private BoatsState() {}

    static final String PREFS = "boats_widget";
    private static final String KEY_STATE = "state";
    private static final String KEY_ACTIONS = "actions";

    static final String ACTION_LOG = "app.carrytheboats.widget.LOG";
    static final String ACTION_PREV = "app.carrytheboats.widget.PREV";
    static final String ACTION_NEXT = "app.carrytheboats.widget.NEXT";
    static final String ACTION_REST_ADD = "app.carrytheboats.widget.REST_ADD";
    static final String ACTION_REST_SKIP = "app.carrytheboats.widget.REST_SKIP";
    static final String ACTION_REFRESH = "app.carrytheboats.widget.REFRESH";
    static final String ACTION_REPS_MINUS = "app.carrytheboats.widget.REPS_MINUS";
    static final String ACTION_REPS_PLUS = "app.carrytheboats.widget.REPS_PLUS";

    static final int REST_NOTIFICATION_ID = 7002;
    static final String REST_LIVE_CHANNEL = "boats_rest_live";

    private static SharedPreferences prefs(Context c) {
        return c.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    static synchronized JSONObject load(Context c) {
        try {
            return new JSONObject(prefs(c).getString(KEY_STATE, "{}"));
        } catch (JSONException e) {
            return new JSONObject();
        }
    }

    static synchronized void save(Context c, JSONObject s) {
        prefs(c).edit().putString(KEY_STATE, s.toString()).apply();
    }

    static synchronized void enqueue(Context c, JSONObject action) {
        JSONArray list;
        try {
            list = new JSONArray(prefs(c).getString(KEY_ACTIONS, "[]"));
        } catch (JSONException e) {
            list = new JSONArray();
        }
        list.put(action);
        prefs(c).edit().putString(KEY_ACTIONS, list.toString()).apply();
    }

    static synchronized JSONArray drain(Context c) {
        JSONArray list;
        try {
            list = new JSONArray(prefs(c).getString(KEY_ACTIONS, "[]"));
        } catch (JSONException e) {
            list = new JSONArray();
        }
        prefs(c).edit().putString(KEY_ACTIONS, "[]").apply();
        return list;
    }

    // ---------- reading the snapshot ----------

    static boolean active(JSONObject s) {
        return s.optBoolean("active", false) && exercises(s).length() > 0;
    }

    static JSONArray exercises(JSONObject s) {
        JSONArray a = s.optJSONArray("exercises");
        return a == null ? new JSONArray() : a;
    }

    static int idx(JSONObject s) {
        int n = exercises(s).length();
        return Math.max(0, Math.min(s.optInt("idx", 0), Math.max(0, n - 1)));
    }

    static JSONObject current(JSONObject s) {
        JSONObject e = exercises(s).optJSONObject(idx(s));
        return e == null ? new JSONObject() : e;
    }

    /** The exercise to name in rest alerts: the one whose set started the rest (restIdx) if it still has sets left. */
    static JSONObject restExercise(JSONObject s) {
        if (s.has("restIdx")) {
            JSONObject e = exercises(s).optJSONObject(s.optInt("restIdx", -1));
            if (e != null && nextSet(e) >= 0) return e;
        }
        return current(s);
    }

    /** Index of the first set not done yet in the current exercise, or -1. */
    static int nextSet(JSONObject ex) {
        JSONArray sets = ex.optJSONArray("sets");
        if (sets == null) return -1;
        for (int i = 0; i < sets.length(); i++) {
            JSONObject st = sets.optJSONObject(i);
            if (st != null && !st.optBoolean("done", false)) return i;
        }
        return -1;
    }

    /** Reps shown on the large widget for this set (the planned reps, or what was dialled in on the widget). */
    static int reps(JSONObject ex, int set) {
        JSONArray sets = ex.optJSONArray("sets");
        JSONObject st = sets == null ? null : sets.optJSONObject(set);
        if (st == null) return 0;
        try {
            return Math.max(0, Integer.parseInt(st.optString("r", "0").replaceAll("[^0-9]", "").isEmpty() ? "0" : st.optString("r", "0").replaceAll("[^0-9]", "")));
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    /** Rest end time in ms, or 0 when no rest is running. */
    static long restUntil(JSONObject s) {
        JSONObject r = s.optJSONObject("rest");
        if (r == null) return 0;
        long until = r.optLong("until", 0);
        return until > System.currentTimeMillis() ? until : 0;
    }

    static String setLine(JSONObject s, JSONObject ex, int set) {
        JSONArray sets = ex.optJSONArray("sets");
        int total = sets == null ? 0 : sets.length();
        if (ex.optBoolean("cardio", false)) return "Cardio";
        if (set < 0) return total > 0 ? "All " + total + " sets done" : "No sets yet";
        JSONObject st = sets.optJSONObject(set);
        String w = st == null ? "" : st.optString("w", "");
        String r = st == null ? "" : st.optString("r", "");
        String unit = s.optString("unit", "lb");
        boolean hasW = !w.isEmpty() && !"0".equals(w);
        StringBuilder b = new StringBuilder("Set ").append(set + 1).append(" of ").append(total);
        if (hasW) {
            b.append(" · ").append(w).append(' ').append(unit);
            if (!r.isEmpty()) b.append(" × ").append(r);
        } else if (!r.isEmpty()) {
            b.append(" · ").append(r).append(" reps");
        }
        return b.toString();
    }

    // ---------- taps on widgets / notification ----------

    /** Apply a tap right away on the phone (so the widget updates instantly) and queue it for the website. */
    static void handleTap(Context c, String action) {
        JSONObject s = load(c);
        if (!active(s) && !ACTION_REFRESH.equals(action)) {
            refreshAll(c);
            return;
        }
        long now = System.currentTimeMillis();
        String wid = s.optString("id", "");
        try {
            switch (action) {
                case ACTION_LOG: {
                    int ex = idx(s);
                    JSONObject cur = current(s);
                    int set = nextSet(cur);
                    if (set < 0 || cur.optBoolean("cardio", false)) break;
                    JSONObject st = cur.getJSONArray("sets").getJSONObject(set);
                    st.put("done", true);
                    int rest = s.optInt("restDefault", 90);
                    s.put("rest", new JSONObject().put("until", now + rest * 1000L).put("total", rest));
                    JSONObject a = new JSONObject().put("t", "log").put("wid", wid).put("ex", ex).put("set", set).put("at", now);
                    if (st.optBoolean("rEdited", false)) a.put("r", reps(cur, set));
                    enqueue(c, a);
                    break;
                }
                case ACTION_REPS_MINUS:
                case ACTION_REPS_PLUS: {
                    int ex = idx(s);
                    JSONObject cur = current(s);
                    int set = nextSet(cur);
                    if (set < 0 || cur.optBoolean("cardio", false)) break;
                    int r = Math.max(0, Math.min(999, reps(cur, set) + (ACTION_REPS_PLUS.equals(action) ? 1 : -1)));
                    JSONObject st = cur.getJSONArray("sets").getJSONObject(set);
                    st.put("r", String.valueOf(r)).put("rEdited", true);
                    enqueue(c, new JSONObject().put("t", "reps").put("wid", wid).put("ex", ex).put("set", set).put("r", r).put("at", now));
                    break;
                }
                case ACTION_PREV:
                case ACTION_NEXT: {
                    int n = exercises(s).length();
                    int to = Math.max(0, Math.min(n - 1, idx(s) + (ACTION_NEXT.equals(action) ? 1 : -1)));
                    if (to == idx(s)) break;
                    s.put("idx", to);
                    enqueue(c, new JSONObject().put("t", "go").put("wid", wid).put("ex", to).put("at", now));
                    break;
                }
                case ACTION_REST_ADD: {
                    JSONObject r = s.optJSONObject("rest");
                    if (r == null || restUntil(s) == 0) break;
                    r.put("until", r.optLong("until") + 15000L).put("total", r.optInt("total", 90) + 15);
                    enqueue(c, new JSONObject().put("t", "rest-add").put("wid", wid).put("at", now));
                    break;
                }
                case ACTION_REST_SKIP: {
                    s.put("rest", JSONObject.NULL);
                    enqueue(c, new JSONObject().put("t", "rest-skip").put("wid", wid).put("at", now));
                    break;
                }
                default:
                    break;
            }
        } catch (JSONException ignored) {}
        save(c, s);
        refreshAll(c);
        BoatsWidgetPlugin.notifyWidgetAction();
    }

    // ---------- redraw everything ----------

    static void refreshAll(Context c) {
        BoatsWidgets.updateAll(c);
        updateRestNotification(c);
        scheduleRestEnd(c);
        BoatsRestAlert.schedule(c);
    }

    static PendingIntent tapIntent(Context c, String action) {
        Intent i = new Intent(c, BoatsActionReceiver.class).setAction(action);
        return PendingIntent.getBroadcast(c, action.hashCode(), i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    /** Opens BOATS on the workout screen (boats://session, handled by the website bridge). */
    static PendingIntent openIntent(Context c) {
        Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse("boats://session"), c, MainActivity.class)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP);
        return PendingIntent.getActivity(c, 7100, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    /** While resting, redraw every 5 s (moves the progress line) and right when rest ends (countdown stops at 0). */
    private static void scheduleRestEnd(Context c) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        PendingIntent pi = tapIntent(c, ACTION_REFRESH);
        am.cancel(pi);
        long until = restUntil(load(c));
        if (until == 0) return;
        long at = BoatsWidgets.anyPlaced(c) ? Math.min(until + 300, System.currentTimeMillis() + 5000) : until + 300;
        try {
            if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC, at, pi);
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC, at, pi);
            }
        } catch (SecurityException e) {
            am.setAndAllowWhileIdle(AlarmManager.RTC, at, pi);
        }
    }

    // ---------- lock-screen live rest timer (ongoing notification) ----------

    static void ensureLiveChannel(Context c) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm == null || nm.getNotificationChannel(REST_LIVE_CHANNEL) != null) return;
        NotificationChannel ch = new NotificationChannel(REST_LIVE_CHANNEL, "Rest timer on lock screen", NotificationManager.IMPORTANCE_LOW);
        ch.setDescription("A silent countdown on your lock screen while you rest.");
        ch.setShowBadge(false);
        ch.setLockscreenVisibility(android.app.Notification.VISIBILITY_PUBLIC);
        nm.createNotificationChannel(ch);
    }

    static void updateRestNotification(Context c) {
        NotificationManagerCompat nm = NotificationManagerCompat.from(c);
        JSONObject s = load(c);
        long until = restUntil(s);
        if (!active(s) || until == 0 || !nm.areNotificationsEnabled()) {
            nm.cancel(REST_NOTIFICATION_ID);
            return;
        }
        ensureLiveChannel(c);
        JSONObject ex = restExercise(s);
        int set = nextSet(ex);
        String next = set < 0 ? ex.optString("name", "Workout") : "Next: " + ex.optString("name", "") + " · " + setLine(s, ex, set);
        int total = Math.max(1, s.optJSONObject("rest") == null ? 90 : s.optJSONObject("rest").optInt("total", 90));
        int left = (int) Math.max(0, (until - System.currentTimeMillis()) / 1000L);
        NotificationCompat.Builder b = new NotificationCompat.Builder(c, REST_LIVE_CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_boats)
            .setLargeIcon(android.graphics.BitmapFactory.decodeResource(c.getResources(), R.mipmap.ic_launcher))
            .setColor(0xFF3FD39A)
            .setColorized(false)
            .setContentTitle("Rest")
            .setContentText(next)
            .setWhen(until)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
            .setProgress(total, Math.max(0, total - left), false)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_STOPWATCH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setTimeoutAfter(Math.max(1000L, until - System.currentTimeMillis()))
            .setContentIntent(openIntent(c))
            .addAction(0, "+15s", tapIntent(c, ACTION_REST_ADD))
            .addAction(0, "Skip rest", tapIntent(c, ACTION_REST_SKIP));
        try {
            nm.notify(REST_NOTIFICATION_ID, b.build());
        } catch (SecurityException ignored) {}
    }
}
