/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/* One answer to one question, about here or a named place */
public class Weather.Snapshot : Feed {
    public Snapshot (Units units, double latitude, double longitude, bool in_nws_area, Report? report = null,
                     Gee.ArrayList<Alert>? alerts = null) {
        this.enabled = true;
        this.units = units;
        this.latitude = latitude;
        this.longitude = longitude;
        this.in_nws_area = in_nws_area;
        this.report = report;
        if (alerts != null) {
            this.alerts = alerts;
        }
    }

    public void fill (Report report, Gee.ArrayList<Alert>? alerts) {
        this.report = report;
        if (alerts != null) {
            this.alerts = alerts;
        }
    }

    public override string key_for (Alert alert) {
        return alert.id;
    }
}

/* Named places: only one libgweather knows can be asked about */
namespace Weather {
    /** The city of this name, "City" or "City, Country or region" */
    public GWeather.Location? find_place (GWeather.Location world, string text) {
        var parts = text.split (",");
        var name = parts[0].strip ().casefold ();
        if (name == "") {
            return null;
        }

        string[] within = {};
        for (int i = 1; i < parts.length; i++) {
            within += parts[i].strip ().casefold ();
        }

        return search_places (world, name, within);
    }

    private bool is_within (GWeather.Location location, string[] within) {
        foreach (unowned var wanted in within) {
            var found = false;
            for (var up = location.get_parent (); up != null && !found; up = up.get_parent ()) {
                found = up.get_name ().casefold () == wanted
                    || (up.get_english_name () ?? "").casefold () == wanted
                    || (up.get_country () ?? "").casefold () == wanted;
            }

            if (!found) {
                return false;
            }
        }

        return true;
    }

    private GWeather.Location? search_places (GWeather.Location at, string name, string[] within) {
        if (at.get_level () == GWeather.LocationLevel.CITY) {
            var matches = at.get_name ().casefold () == name || (at.get_english_name () ?? "").casefold () == name;
            return matches && is_within (at, within) ? at : null;
        }

        GWeather.Location? child = null;
        while ((child = at.next_child (child)) != null) {
            var found = search_places (child, name, within);
            if (found != null) {
                return found;
            }
        }

        return null;
    }
}
