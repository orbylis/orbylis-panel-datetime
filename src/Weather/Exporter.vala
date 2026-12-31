/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/* org.orbylis.Weather1: what the panel shows, and answers to questions about here or another place */
[DBus (name = "org.orbylis.Weather1")]
public class Weather.Exporter : Object {
    private WeatherService service;

    public signal void changed ();
    // A notification was clicked: whoever shows the weather opens that warning
    public signal void show_alert (string key);

    [DBus (visible = false)]
    public Exporter (WeatherService service, Notifier notifier) {
        this.service = service;
        service.changed.connect (() => changed ());
        notifier.show_requested.connect ((key) => show_alert (key));
    }

    public string get_state () throws DBusError, IOError {
        return Wire.write (service, service.key_for);
    }

    public void refresh (int64 forecast_age) throws DBusError, IOError {
        // No caller can have the services asked over and over
        service.refresh (int64.max (forecast_age, TimeSpan.MINUTE));
    }

    /**
     * The weather and warnings for a place ("City" or "City, Country"), or for here when it is empty: the town chosen
     * in Date & Time settings, otherwise where the computer is. Answers even when the panel does not show the weather.
     */
    public async string lookup (string place) throws DBusError, IOError {
        var answer = yield service.look_up (place.strip ());
        return Wire.write (answer, answer.key_for);
    }
}
