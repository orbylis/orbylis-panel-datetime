
Name:           orbylis-panel-datetime
Version:        27.0
Release:        %autorelease -b 13
Summary:        Date and time indicator for the panel
License:        GPL-3.0-or-later
URL:            https://github.com/orbylis/orbylis-panel-datetime
# This spec lives in the source repository; the archive is "git archive" of the released commit
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  dbus-daemon
BuildRequires:  meson
BuildRequires:  gcc
BuildRequires:  vala
BuildRequires:  gettext
BuildRequires:  desktop-file-utils
BuildRequires:  libappstream-glib
BuildRequires:  sassc
BuildRequires:  git
BuildRequires:  pkgconfig(glib-2.0)
BuildRequires:  pkgconfig(gobject-2.0)
BuildRequires:  pkgconfig(granite-9)
BuildRequires:  pkgconfig(gtk4)
BuildRequires:  pkgconfig(libadwaita-1)
BuildRequires:  pkgconfig(libecal-2.0)
BuildRequires:  pkgconfig(libedataserver-1.2)
BuildRequires:  pkgconfig(libical-glib)
BuildRequires:  pkgconfig(orbylispanel)
BuildRequires:  pkgconfig(gee-0.8)
BuildRequires:  pkgconfig(gweather4)
BuildRequires:  pkgconfig(json-glib-1.0)
BuildRequires:  pkgconfig(libgeoclue-2.0)
BuildRequires:  pkgconfig(libsoup-3.0)

# The weather indicator: the weather service, and the panel that puts it beside the clock
Requires:       orbylis-weather%{?_isa} = %{version}-%{release}
Requires:       orbylis-panel >= 27.0-14

%description
The panel indicator that shows the clock, with a calendar and today's events.

It originated at elementary OS (https://github.com/elementary/panel-datetime)
and is now maintained by Orbylis Desktop.

%package -n orbylis-weather
Summary:        The weather service of Orbylis Desktop
# Where the computer is
Requires:       geoclue2

%description -n orbylis-weather
org.orbylis.Weather1, the one place the weather is fetched, so that the panel,
the assistant and anything else say the same. It also sends the notifications
about severe weather.

%prep
%autosetup

%build
%meson 
%meson_build

%check
%meson_test

%install
%meson_install
%find_lang org.orbylis.panel.datetime

%files -n orbylis-weather -f org.orbylis.panel.datetime.lang
%license COPYING
%{_libexecdir}/orbylis-weatherd
%{_datadir}/dbus-1/services/org.orbylis.Weather1.service
%{_datadir}/applications/org.orbylis.weather.desktop
%{_datadir}/glib-2.0/schemas/org.orbylis.panel.weather.gschema.xml

%files
%license COPYING
%{_bindir}/org.orbylis.weather.radar
%{_libdir}/orbylispanel/
%{_datadir}/applications/org.orbylis.weather.radar.desktop
%{_datadir}/glib-2.0/schemas/org.orbylis.panel.datetime.gschema.xml
%{_metainfodir}/org.orbylis.panel.datetime.metainfo.xml

%changelog
%autochangelog
