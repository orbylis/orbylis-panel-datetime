/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

/**
 * The weather as JSON, as org.orbylis.Weather1 gives it: temperatures in °C, wind in km/h, times in ISO 8601. The units
 * the person reads in go with it. Missing numbers and times are left out.
 */
namespace Weather.Wire {
    public delegate string Key (Alert alert);

    private void text (Json.Builder b, string name, string value) {
        b.set_member_name (name).add_string_value (value);
    }

    private void number (Json.Builder b, string name, double value) {
        if (!value.is_nan ()) {
            b.set_member_name (name).add_double_value (value);
        }
    }

    private void time (Json.Builder b, string name, DateTime? value) {
        if (value != null) {
            text (b, name, value.format_iso8601 ());
        }
    }

    private void conditions (
        Json.Builder b, double temperature, double feels_like, double humidity, double wind, string direction,
        string summary, string icon
    ) {
        number (b, "temperature", temperature);
        number (b, "feels_like", feels_like);
        number (b, "humidity", humidity);
        number (b, "wind", wind);
        text (b, "wind_direction", direction);
        text (b, "summary", summary);
        text (b, "icon", icon);
    }

    public string write (Feed source, Key key) {
        var b = new Json.Builder ();
        b.begin_object ();
        b.set_member_name ("enabled").add_boolean_value (source.enabled);
        b.set_member_name ("fahrenheit").add_boolean_value (source.units.fahrenheit);
        text (b, "speed", source.units.speed);
        number (b, "latitude", source.latitude);
        number (b, "longitude", source.longitude);
        b.set_member_name ("nws").add_boolean_value (source.in_nws_area);

        var report = source.report;
        if (report != null) {
            b.set_member_name ("report").begin_object ();
            text (b, "place", report.place);
            text (b, "attribution", report.attribution);
            time (b, "fetched", report.fetched);
            time (b, "sunrise", report.sunrise);
            time (b, "sunset", report.sunset);
            var now = report.current;
            b.set_member_name ("current").begin_object ();
            conditions (b, now.temperature, now.feels_like, now.humidity, now.wind, now.wind_direction, now.summary, now.icon);
            b.end_object ();
            b.set_member_name ("hours").begin_array ();
            foreach (var hour in report.hours) {
                b.begin_object ();
                time (b, "time", hour.time);
                conditions (b, hour.temperature, double.NAN, hour.humidity, hour.wind, hour.wind_direction, hour.summary, hour.icon);
                b.end_object ();
            }
            b.end_array ();
            b.set_member_name ("days").begin_array ();
            foreach (var day in report.days) {
                b.begin_object ();
                time (b, "date", day.date);
                number (b, "high", day.high);
                number (b, "low", day.low);
                text (b, "summary", day.summary);
                text (b, "icon", day.icon);
                b.end_object ();
            }
            b.end_array ();
            b.end_object ();
        }

        b.set_member_name ("alerts").begin_array ();
        foreach (var alert in source.alerts) {
            b.begin_object ();
            text (b, "key", key (alert));
            text (b, "id", alert.id);
            text (b, "event", alert.event);
            text (b, "severity", alert.severity);
            text (b, "urgency", alert.urgency);
            text (b, "status", alert.status);
            text (b, "headline", alert.headline);
            text (b, "description", alert.description);
            text (b, "instruction", alert.instruction);
            text (b, "area", alert.area);
            text (b, "sender", alert.sender);
            time (b, "ends", alert.ends);
            time (b, "expires", alert.expires);
            b.end_object ();
        }
        b.end_array ();
        b.end_object ();

        var generator = new Json.Generator () { root = b.get_root () };
        return generator.to_data (null);
    }

    private double read_number (Json.Object o, string name) {
        return o.has_member (name) ? o.get_double_member (name) : double.NAN;
    }

    private string read_text (Json.Object o, string name) {
        return o.get_string_member_with_default (name, "");
    }

    private DateTime? read_time (Json.Object o, string name) {
        return o.has_member (name) ? new DateTime.from_iso8601 (o.get_string_member (name), null) : null;
    }

    public Report read_report (Json.Object o) {
        var report = new Report () {
            place = read_text (o, "place"),
            attribution = read_text (o, "attribution"),
            sunrise = read_time (o, "sunrise"),
            sunset = read_time (o, "sunset")
        };
        report.fetched = read_time (o, "fetched") ?? new DateTime.now_utc ();

        var now = o.get_object_member ("current");
        report.current = new Conditions () {
            temperature = read_number (now, "temperature"),
            feels_like = read_number (now, "feels_like"),
            humidity = read_number (now, "humidity"),
            wind = read_number (now, "wind"),
            wind_direction = read_text (now, "wind_direction"),
            summary = read_text (now, "summary"),
            icon = read_text (now, "icon")
        };

        foreach (var node in o.get_array_member ("hours").get_elements ()) {
            var h = node.get_object ();
            report.hours.add (new Hour () {
                time = read_time (h, "time"),
                temperature = read_number (h, "temperature"),
                humidity = read_number (h, "humidity"),
                wind = read_number (h, "wind"),
                wind_direction = read_text (h, "wind_direction"),
                summary = read_text (h, "summary"),
                icon = read_text (h, "icon")
            });
        }

        foreach (var node in o.get_array_member ("days").get_elements ()) {
            var d = node.get_object ();
            report.days.add (new Day () {
                date = read_time (d, "date"),
                high = read_number (d, "high"),
                low = read_number (d, "low"),
                summary = read_text (d, "summary"),
                icon = read_text (d, "icon")
            });
        }

        return report;
    }

    public Alert read_alert (Json.Object o) {
        return new Alert () {
            id = read_text (o, "id"),
            event = read_text (o, "event"),
            severity = read_text (o, "severity"),
            urgency = read_text (o, "urgency"),
            status = read_text (o, "status"),
            headline = read_text (o, "headline"),
            description = read_text (o, "description"),
            instruction = read_text (o, "instruction"),
            area = read_text (o, "area"),
            sender = read_text (o, "sender"),
            ends = read_time (o, "ends"),
            expires = read_time (o, "expires")
        };
    }
}
