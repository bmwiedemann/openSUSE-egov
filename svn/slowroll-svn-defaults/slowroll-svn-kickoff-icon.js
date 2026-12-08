// Slowroll-SVN: show the Slowroll logo with the Slovenian flag on the
// application launcher.  Plasma runs this update script once per user.
// Icons the user picked are kept; only the default start-here icons are
// replaced.
const launchers = ["org.kde.plasma.kickoff", "org.kde.plasma.kicker",
                   "org.kde.plasma.kickerdash"];
for (const panel of panels()) {
    for (const type of launchers) {
        for (const widget of panel.widgets(type)) {
            widget.currentConfigGroup = ["General"];
            const icon = widget.readConfig("icon", "");
            if (icon === "" || icon.startsWith("start-here")) {
                widget.writeConfig("icon", "distributor-logo-Slowroll");
            }
        }
    }
}
