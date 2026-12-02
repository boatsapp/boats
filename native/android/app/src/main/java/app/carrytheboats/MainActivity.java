package app.carrytheboats;

import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.media.AudioAttributes;
import android.os.Build;
import android.os.Bundle;
import android.webkit.WebSettings;

import com.getcapacitor.BridgeActivity;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;

public class MainActivity extends BridgeActivity {

    @Override
    public void onCreate(Bundle savedInstanceState) {
        ensureFirebase();
        registerPlugin(BoatsWidgetPlugin.class);   // widgets + lock-screen rest timer (same JS API as iPhone)
        super.onCreate(savedInstanceState);
        createNotificationChannels();
        if (getBridge() != null && getBridge().getWebView() != null) {
            WebSettings s = getBridge().getWebView().getSettings();
            // Rest-over / set-done sounds can play when the timer ends, not only right after a tap.
            s.setMediaPlaybackRequiresUserGesture(false);
        }
    }

    /**
     * Normally Firebase starts from google-services.json (added in CI from a GitHub secret).
     * If a build was made without it, start Firebase with the public web settings instead so the
     * app opens instead of crashing. Native Google sign-in still needs the real file.
     */
    private void ensureFirebase() {
        try {
            if (FirebaseApp.getApps(this).isEmpty()) {
                FirebaseOptions opts = new FirebaseOptions.Builder()
                    .setApiKey("AIzaSyAa9OINItYcHNhEAe6D4QJnu_ot1hkecVU")
                    .setApplicationId("1:355163071345:web:afd4119d177258ad128cd0")
                    .setProjectId("boats-40d0f")
                    .setGcmSenderId("355163071345")
                    .setStorageBucket("boats-40d0f.firebasestorage.app")
                    .build();
                FirebaseApp.initializeApp(this, opts);
            }
        } catch (Exception ignored) {}
    }

    /** Notification categories people can switch on/off one by one in Android settings. */
    private void createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return;
        NotificationManager nm = getSystemService(NotificationManager.class);
        if (nm == null) return;

        NotificationChannel social = new NotificationChannel(
            "boats_social", "Likes, comments and messages", NotificationManager.IMPORTANCE_DEFAULT);
        social.setDescription("When your crew hypes, comments on or messages you.");
        nm.createNotificationChannel(social);

        NotificationChannel rest = new NotificationChannel(
            "boats_rest", "Rest timer", NotificationManager.IMPORTANCE_HIGH);
        rest.setDescription("Tells you when your rest is over.");
        rest.enableVibration(true);
        rest.setSound(null, new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).build());
        nm.createNotificationChannel(rest);

        NotificationChannel reminders = new NotificationChannel(
            "boats_reminders", "Workout reminders", NotificationManager.IMPORTANCE_DEFAULT);
        reminders.setDescription("Reminders to keep your streak going.");
        nm.createNotificationChannel(reminders);
    }
}
