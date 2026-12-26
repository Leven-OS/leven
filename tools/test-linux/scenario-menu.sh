launch dolphin; sleep 3
screenshot s-area
input click 34 1048; sleep 1
over "clicking the menu button opens it" menu true
screenshot s-menu
input writeOut malo; sleep 0.6
screenshot s-searching
input key_cap enter; sleep 2.5
over "typing searches right away and Enter launches the app" here -x kolourpaint
over "the menu closes after launching" menu false
screenshot s-launched
input click 34 1048; sleep 0.8
input key_cap esc; sleep 0.5
over "Escape closes the menu" menu false
input click 34 1048; sleep 0.8
input click 1500 120; sleep 0.6
over "clicking beside the menu closes it" menu false
input click 34 1048; sleep 0.6; input click 34 1048; sleep 0.6
over "a second click on the button closes the menu" menu false
input click 34 1048; sleep 0.8; input toRight 66 460; sleep 0.5
screenshot s-menu
input key_cap esc; sleep 0.4
over "Escape first closes only the context menu" menu true
input key_cap esc; sleep 0.5
input key_cap meta; sleep 0.8
over "the Super key opens the menu" menu true
input key_cap meta; sleep 0.6
over "a second press of Super closes the menu" menu false
