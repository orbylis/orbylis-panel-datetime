/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/**
 * The weather as it is shown. The service works it out ({@link Weather.WeatherService}); the panel reads it over D-Bus
 * ({@link Weather.Client}), so that it and every other app say the same.
 */
public abstract class Weather.Feed : Object {
    public Report? report { get; protected set; default = null; }
    public Gee.ArrayList<Alert> alerts { get; protected set; default = new Gee.ArrayList<Alert> (); }
    public bool enabled { get; protected set; default = false; }
    public Units units { get; protected set; default = new Units (); }

    // Where the radar looks and whether NWS covers it
    public double latitude { get; protected set; default = 0; }
    public double longitude { get; protected set; default = 0; }
    public bool in_nws_area { get; protected set; default = false; }

    public signal void changed ();

    /**
     * Fetches whatever is due.
     *
     * @param forecast_age how old the last forecast attempt may be
     */
    public virtual void refresh (int64 forecast_age = 30 * TimeSpan.MINUTE) {
    }

    public abstract string key_for (Alert alert);

    public bool has_current () {
        return report != null && new DateTime.now_utc ().difference (report.fetched) < 3 * TimeSpan.HOUR;
    }
}
