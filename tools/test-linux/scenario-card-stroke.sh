# KWin used to hang on a GPU when dragging showed the edge outline
leven-files "$HOME" >/dev/null 2>&1 & sleep 3
"$Q" org.kde.KWin /KWin supportInformation | grep "renderer string"
for goal in "0 500" "1919 500" "0 500" "960 0"; do
  read -r x y s v < <(window); input handDrag $((x+s/2+60)) $((y+20)) $goal & sleep 1.5; screenshot "kt-${goal// /-}"; wait $!; sleep 0.9; g=$(window); echo "$goal → $g"
  over "after holding at the edge KWin responds" [ -n "$g" ]
done
