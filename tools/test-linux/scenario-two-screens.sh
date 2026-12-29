# Two screens: panel on each, popups, off and on, confirmation; run with SCREEN_COUNT=2
panelu() { detect 'workspace.stackingOrder.filter(w=>w.dock).map(w=>w.frameGeometry).map(g=>Math.round(g.x)+","+Math.round(g.y)).sort().join(" ")'; }
menuOn() { detect 'workspace.stackingOrder.filter(w=>!w.dock&&!w.desktopWindow&&w.frameGeometry.width>300&&w.frameGeometry.height>300).map(w=>w.frameGeometry.x<1920?"Virtual-0":"Virtual-1").join(" ")'; }
turnedOff() { detect 'workspace.screens.length'; }
over "there is one panel on each screen" equals "$(panelu)" "0,1020 1920,1020"
input click 1950 1050; sleep 1.2; screenshot do-menu2
over "the menu opens on the second screen" equals "$(menuOn)" Virtual-1
input click 1950 1050; sleep 0.8
input click 28 1050; sleep 1.2; over "and on the first one again on the first" equals "$(menuOn)" Virtual-0
input click 28 1050; sleep 0.8
openSettings; n click 90 322; sleep 0.5; screenshot do-twoDigits
n click 861 322; n click 1116 608; sleep 1.5; screenshot do-question
over "the second screen turned off" equals "$(turnedOff)" 1
over "one panel is left" equals "$(panelu)" "0,1020"
sleep 16
over "without an answer it comes back by itself" equals "$(turnedOff)" 2
sleep 1; over "and its panel with it" equals "$(panelu)" "0,1020 1920,1020"; screenshot do-back
