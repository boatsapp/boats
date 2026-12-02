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
}
