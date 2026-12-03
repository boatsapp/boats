package app.carrytheboats;

import android.app.AlarmManager;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.hardware.camera2.CameraCharacteristics;
import android.hardware.camera2.CameraManager;
import android.media.AudioAttributes;
import android.media.RingtoneManager;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.VibrationEffect;
import android.os.Vibrator;

import androidx.core.app.NotificationCompat;
import androidx.core.app.NotificationManagerCompat;

import org.json.JSONObject;

/**
 * "Rest over" alert that fires even when BOATS is closed or another app is open:
 * notification (+ sound if Sound is on), strong vibration (if Vibrate is on), and the flashlight blinks twice
 * (if "Flash when rest ends" is on). Scheduled natively from the rest end time the website syncs to the widgets.
 * No foreground service: an exact alarm wakes a receiver, which posts the alert.
 */
final class BoatsRestAlert {
    private BoatsRestAlert() {}

    static final String ACTION_REST_DONE = "app.carrytheboats.REST_DONE";
    static final int NOTIFICATION_ID = 7001;
    static final String CH_SOUND = "boats_rest";
    static final String CH_QUIET = "boats_rest_quiet";
    private static final String KEY_SOUND = "pref_sound", KEY_VIBRATE = "pref_vibrate", KEY_FLASH = "pref_flash";
    private static final String KEY_FIRED_FOR = "rest_fired_for";
    private static final long[] PATTERN = {0, 600, 200, 600, 200, 600};

    /** True while BOATS is on screen; the website then plays its own sound / vibration / screen flash. */
    static volatile boolean appVisible = false;

    private static SharedPreferences prefs(Context c) {
        return c.getApplicationContext().getSharedPreferences(BoatsState.PREFS, Context.MODE_PRIVATE);
    }

    static void setPrefs(Context c, boolean sound, boolean vibrate, boolean flash) {
        prefs(c).edit().putBoolean(KEY_SOUND, sound).putBoolean(KEY_VIBRATE, vibrate).putBoolean(KEY_FLASH, flash).apply();
    }

    static void ensureChannels(Context c) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        NotificationManager nm = c.getSystemService(NotificationManager.class);
        if (nm == null) return;
        AudioAttributes aa = new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION_EVENT)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build();
        if (nm.getNotificationChannel(CH_SOUND) == null) {
            NotificationChannel a = new NotificationChannel(CH_SOUND, "Rest timer", NotificationManager.IMPORTANCE_HIGH);
            a.setDescription("Tells you when your rest is over, with a sound.");
            a.setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION), aa);
            a.enableVibration(false);   // BOATS vibrates itself, following the Vibrate setting
            a.setLockscreenVisibility(android.app.Notification.VISIBILITY_PUBLIC);
            nm.createNotificationChannel(a);
        }
        if (nm.getNotificationChannel(CH_QUIET) == null) {
            NotificationChannel q = new NotificationChannel(CH_QUIET, "Rest timer (no sound)", NotificationManager.IMPORTANCE_HIGH);
            q.setDescription("Tells you when your rest is over, without a sound.");
            q.setSound(null, null);
            q.enableVibration(false);
            q.setLockscreenVisibility(android.app.Notification.VISIBILITY_PUBLIC);
            nm.createNotificationChannel(q);
        }
    }

    private static PendingIntent pi(Context c) {
        Intent i = new Intent(c, BoatsActionReceiver.class).setAction(ACTION_REST_DONE);
        return PendingIntent.getBroadcast(c, 7201, i, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    /** Keep the alarm in step with the current rest (called after every sync / widget tap). */
    static void schedule(Context c) {
        AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        if (am == null) return;
        PendingIntent p = pi(c);
        JSONObject s = BoatsState.load(c);
        long until = BoatsState.active(s) ? BoatsState.restUntil(s) : 0;
        if (until == 0) { am.cancel(p); return; }
        try {
            if (Build.VERSION.SDK_INT < 31 || am.canScheduleExactAlarms()) am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, until, p);
            else am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, until, p);
        } catch (SecurityException e) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, until, p);
        }
    }

    /** The alarm went off. Alert only if this rest is still the current one and BOATS isn't on screen. */
    static void fire(Context c, Runnable done) {
        JSONObject s = BoatsState.load(c);
        JSONObject r = s.optJSONObject("rest");
        long until = r == null ? 0 : r.optLong("until", 0);
        long now = System.currentTimeMillis();
        String key = s.optString("id", "") + ":" + until;
        boolean stale = until == 0 || until > now + 1500 || now - until > 120000 || key.equals(prefs(c).getString(KEY_FIRED_FOR, ""));
        if (stale || appVisible || !BoatsState.active(s)) { done.run(); return; }
        prefs(c).edit().putString(KEY_FIRED_FOR, key).apply();

        boolean sound = prefs(c).getBoolean(KEY_SOUND, true);
        boolean vibrate = prefs(c).getBoolean(KEY_VIBRATE, true);
        boolean flash = prefs(c).getBoolean(KEY_FLASH, false);

        ensureChannels(c);
        JSONObject ex = BoatsState.restExercise(s);
        int set = BoatsState.nextSet(ex);
        String body = set < 0 ? "Time for your next exercise." : ex.optString("name", "Next set") + " · " + BoatsState.setLine(s, ex, set);
        NotificationCompat.Builder b = new NotificationCompat.Builder(c, sound ? CH_SOUND : CH_QUIET)
            .setSmallIcon(R.drawable.ic_stat_boats)
            .setColor(0xFF3FD39A)
            .setContentTitle("Rest over")
            .setContentText(body)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setTimeoutAfter(10 * 60 * 1000L)
            .setContentIntent(BoatsState.openIntent(c));
        try { NotificationManagerCompat.from(c).notify(NOTIFICATION_ID, b.build()); } catch (SecurityException ignored) {}

        if (vibrate) {
            Vibrator v = (Vibrator) c.getSystemService(Context.VIBRATOR_SERVICE);
            if (v != null && v.hasVibrator()) {
                if (Build.VERSION.SDK_INT >= 26) v.vibrate(VibrationEffect.createWaveform(PATTERN, -1));
                else v.vibrate(PATTERN, -1);
            }
        }
        if (flash) blinkTorch(c, done); else done.run();
    }

    /** Flashlight on-off twice (no camera permission needed for the torch). */
    private static void blinkTorch(Context c, Runnable done) { blinkTorch(c, 2, done); }

    /** True when this phone has a flashlight. */
    static boolean hasTorch(Context c) { return torchId(c) != null; }

    private static String torchId(Context c) {
        CameraManager cm = (CameraManager) c.getSystemService(Context.CAMERA_SERVICE);
        try {
            if (cm != null) for (String cid : cm.getCameraIdList()) {
                Boolean has = cm.getCameraCharacteristics(cid).get(CameraCharacteristics.FLASH_INFO_AVAILABLE);
                if (has != null && has) return cid;
            }
        } catch (Exception ignored) {}
        return null;
    }

    /** Flashlight on-off `times` times (in-app rest end uses 3, outside-the-app alert uses 2). */
    static void blinkTorch(Context c, int times, Runnable done) {
        CameraManager cm = (CameraManager) c.getSystemService(Context.CAMERA_SERVICE);
        String id = torchId(c);
        if (cm == null || id == null) { done.run(); return; }
        final String cid = id;
        Handler h = new Handler(Looper.getMainLooper());
        int n = Math.max(1, Math.min(6, times));
        for (int k = 0; k < n * 2; k++) {
            final boolean on = k % 2 == 0;
            h.postDelayed(() -> { try { cm.setTorchMode(cid, on); } catch (Exception ignored) {} }, k * 180L);
        }
        h.postDelayed(done, n * 360L + 20);
    }

}
