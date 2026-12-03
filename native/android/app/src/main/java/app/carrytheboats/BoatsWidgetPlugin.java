package app.carrytheboats;

import com.getcapacitor.JSArray;
import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Same JS interface as the iPhone BoatsWidget plugin, so one website bridge drives both:
 *   BoatsWidget.sync({ json })      -> the workout in progress (widgets + lock-screen rest timer redraw)
 *   BoatsWidget.drainActions()      -> { actions: [...] } taps made on widgets / notification since last call
 *   'widgetAction' event            -> fired when a tap is queued while BOATS is running
 */
@CapacitorPlugin(name = "BoatsWidget")
public class BoatsWidgetPlugin extends Plugin {

    private static BoatsWidgetPlugin instance;

    @Override
    public void load() {
        instance = this;
    }

    @Override
    protected void handleOnDestroy() {
        if (instance == this) instance = null;
        super.handleOnDestroy();
    }

    static void notifyWidgetAction() {
        BoatsWidgetPlugin p = instance;
        if (p != null) p.notifyListeners("widgetAction", new JSObject());
    }

    @PluginMethod
    public void sync(PluginCall call) {
        String json = call.getString("json", "{}");
        try {
            JSONObject s = new JSONObject(json);
            BoatsState.save(getContext(), s);
            BoatsState.refreshAll(getContext());
            call.resolve();
        } catch (JSONException e) {
            call.reject("Bad workout JSON");
        }
    }

    /** Sound / Vibrate / "Flash when rest ends" from BOATS settings, used by the rest-over alert outside the app. */
    @PluginMethod
    public void setPrefs(PluginCall call) {
        BoatsRestAlert.setPrefs(getContext(), call.getBoolean("sound", true), call.getBoolean("vibrate", true), call.getBoolean("flash", false));
        call.resolve();
    }

    @PluginMethod
    public void drainActions(PluginCall call) {
        JSONArray list = BoatsState.drain(getContext());
        JSObject ret = new JSObject();
        try {
            ret.put("actions", new JSArray(list.toString()));
        } catch (JSONException e) {
            ret.put("actions", new JSArray());
        }
        call.resolve(ret);
    }

    /** Flashlight for "Flashlight when rest ends" (owner, Dec 3). No Android permission is needed for the torch. */
    @PluginMethod
    public void torchAvailable(PluginCall call) {
        JSObject ret = new JSObject();
        ret.put("ok", BoatsRestAlert.hasTorch(getContext()));
        call.resolve(ret);
    }

    @PluginMethod
    public void torchBlink(PluginCall call) {
        int times = call.getInt("times", 3);
        BoatsRestAlert.blinkTorch(getContext(), times, () -> {
            JSObject ret = new JSObject();
            ret.put("ok", true);
            call.resolve(ret);
        });
    }
}
