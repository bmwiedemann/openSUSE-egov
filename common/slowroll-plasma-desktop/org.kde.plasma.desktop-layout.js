// Slowroll Classic: a desktop layout that is familiar to Windows users.
// One full-width taskbar at the bottom of the screen with start menu,
// task manager showing application names, system tray, clock with date
// and a "show desktop" button in the corner; icons on the desktop.

var panel = new Panel;
panel.location = "bottom";
panel.height = 2 * Math.floor(gridUnit * 2.25 / 2);
panel.hiding = "none";
if ("floating" in panel) {
    panel.floating = false;
}

var kickoff = panel.addWidget("org.kde.plasma.kickoff");
kickoff.currentConfigGroup = ["Shortcuts"];
kickoff.writeConfig("global", "Alt+F1");
kickoff.currentConfigGroup = ["General"];
// flagged Slowroll logo from distribution-logos-openSUSE-icons
kickoff.writeConfig("icon", "distributor-logo-Slowroll");

var tasks = panel.addWidget("org.kde.plasma.taskmanager");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", "preferred://filemanager,preferred://browser,applications:libreoffice-writer.desktop");
tasks.writeConfig("groupingStrategy", 0);

panel.addWidget("org.kde.plasma.marginsseparator");
panel.addWidget("org.kde.plasma.systemtray");

var clock = panel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);

panel.addWidget("org.kde.plasma.showdesktop");

var desktopsArray = desktopsForActivity(currentActivity());
for (var j = 0; j < desktopsArray.length; j++) {
    desktopsArray[j].wallpaperPlugin = "org.kde.image";
}
