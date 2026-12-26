#!/bin/bash
# Test stand-in for the install dialog; the answer file holds the reply, wait or crash
cat >"$TEST_WINDOW/window.json"; echo $$ >"$TEST_WINDOW/window.pid"; echo x >>"$TEST_WINDOW/window.count"
o=$(cat "$TEST_WINDOW/answer"); [ "$o" = wait ] && exec sleep 60; [ "$o" = crash ] && exit 3
echo "$o"
