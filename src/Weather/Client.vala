/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

[DBus (name = "org.orbylis.Weather1")]
private interface Weather.Remote : Object {
    public abstract async string get_state () throws DBusError, IOError;
    public abstract async void refresh (int64 forecast_age) throws DBusError, IOError;
    public signal void changed ();
    public signal void show_alert (string key);
}

/* The weather as orbylis-weatherd has it */
public class Weather.Client : Weather.Feed {
    public signal void show_requested (string key);

    private Remote? remote = null;
    private Gee.HashMap<Alert, string> keys = new Gee.HashMap<Alert, string> ();
    private bool gone = false;

    construct {
        connect_to_service.begin ();
    }

    private async void connect_to_service () {
        try {
            remote = yield Bus.get_proxy<Remote> (BusType.SESSION, Names.BUS, Names.PATH);
        } catch (IOError e) {
            warning ("The weather service is not available: %s", e.message);
            return;
        }

        remote.changed.connect (() => load.begin ());
        remote.show_alert.connect ((key) => show_requested (key));
        ((DBusProxy) remote).notify["g-name-owner"].connect (() => {
            if (((DBusProxy) remote).g_name_owner == null) {
                // Started again by being asked, though not at once: it may be failing
                if (!gone) {
                    gone = true;
                    Timeout.add_seconds (10, () => {
                        gone = false;
                        load.begin ();
                        return Source.REMOVE;
                    });
                }
            } else {
                load.begin ();
            }
        });
        yield load ();
    }

    private async void load () {
        try {
            apply (yield remote.get_state ());
        } catch (Error e) {
            warning ("Could not read the weather: %s", e.message);
        }
    }

    private void apply (string json) throws Error {
        var o = Json.from_string (json).get_object ();
        var next = new Units ();
        next.fahrenheit = o.get_boolean_member ("fahrenheit");
        next.speed = o.get_string_member ("speed");
        units = next;
        enabled = o.get_boolean_member ("enabled");
        latitude = o.get_double_member_with_default ("latitude", 0);
        longitude = o.get_double_member_with_default ("longitude", 0);
        in_nws_area = o.get_boolean_member ("nws");
        report = o.has_member ("report") ? Wire.read_report (o.get_object_member ("report")) : null;

        var list = new Gee.ArrayList<Alert> ();
        keys.clear ();
        foreach (var node in o.get_array_member ("alerts").get_elements ()) {
            var item = node.get_object ();
            var alert = Wire.read_alert (item);
            keys[alert] = item.get_string_member ("key");
            list.add (alert);
        }
        alerts = list;
        changed ();
    }

    public override void refresh (int64 forecast_age = 30 * TimeSpan.MINUTE) {
        if (remote != null) {
            remote.refresh.begin (forecast_age);
        }
    }

    public override string key_for (Alert alert) {
        return keys[alert] ?? alert.id;
    }
}
