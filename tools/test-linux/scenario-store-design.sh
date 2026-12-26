# Store: light theme, narrow window, Windows list, full image; needs network
export LEVEN_TRIAL_LIST=~/.local/share/flatpak/appstream/flathub/x86_64/active LEVEN_TRIAL_ORIGIN_SOURCE=/missing
dbus-update-activation-environment LEVEN_TRIAL_LIST LEVEN_TRIAL_ORIGIN_SOURCE XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR LANG LANGUAGE PATH
apply dark false
leven-store >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 6; read -r X Y W V < <(window)
s() { input "$1" $((X+$2)) $((Y+$3)); sleep 0.8; }
screenshot ov-home
s click 1235 376; sleep 1; screenshot ov-windows
leven-store com.viber.Viber; sleep 3; screenshot ov-viber
s click 500 560; sleep 2; screenshot ov-picture; input key_cap esc; sleep 0.5
detect 'workspace.activeWindow.frameGeometry=Object.assign({},workspace.activeWindow.frameGeometry,{width:800,height:640})'; sleep 1; screenshot ov-isNarrow
input key_cap esc; sleep 1; input key_cap esc; sleep 1; screenshot ov-isNarrow-home
closeHere -x leven-store; sleep 0.5; 
leven-settings app/"Programy z Windows" >>"$HOME/record/$NAME-settings.log" 2>&1 & sleep 3.5; read -r NX NY _ < <(window)
n click 700 128; input writeOut photoshop; sleep 0.8; n click 1098 235; sleep 5; screenshot ov-z-settings
over "Get in Settings opens our Store" bash -c "[[ '$(detect 'String(workspace.activeWindow.resourceClass)')' == *store* ]]"
over "no errors in log" bash -c "! grep -qE 'TypeError|ReferenceError|Unable to assign|Binding loop|is not a type' $HOME/record/$NAME-settings.log"
