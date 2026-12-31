/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

// orbylis-weatherd: the one place the weather is fetched, started on the first call to org.orbylis.Weather1
public static int main (string[] args) {
    Intl.setlocale ();
    Intl.bindtextdomain (GETTEXT_PACKAGE, LOCALEDIR);
    Intl.bind_textdomain_codeset (GETTEXT_PACKAGE, "UTF-8");

    var loop = new MainLoop ();
    Weather.Exporter? exporter = null;
    Bus.own_name (
        BusType.SESSION, Weather.Names.BUS, BusNameOwnerFlags.NONE,
        (connection) => {
            var notifier = new Weather.Notifier ();
            var service = new Weather.WeatherService (notifier);
            exporter = new Weather.Exporter (service, notifier);
            try {
                connection.register_object (Weather.Names.PATH, exporter);
            } catch (IOError e) {
                error ("%s", e.message);
            }
        },
        () => {},
        () => loop.quit ()
    );
    loop.run ();
    return 0;
}
