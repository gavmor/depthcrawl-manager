#!/bin/sh
# Design-language grep gate (docs/design-language.md):
# raw tab widgets exist only behind the typed facade in
# studio.components / ui.theme. Panes render descriptors.
set -eu
fail=0
# No TabItemButton / begin-tab-item / with-tab-item outside
# the facade rendering layer.
hits=$(grep -RInE 'tab_item_button|TabItemButton|begin-tab-item|begin_tab_item|with-tab-item|with-tab-bar' \
  src --include='*.jank' \
  | grep -v '^src/studio/components.jank:' \
  | grep -v '^src/ui/theme.jank:' || true)
if [ -n "$hits" ]; then
  echo "UI facade gate: raw tab widget outside components/theme:"
  echo "$hits"; fail=1
fi
# Panes must not call raw ui.* widgets at all; they render
# projected slices through components/facade descriptors.
hits=$(grep -nE '\bui\.[a-z_]+' src/studio/panes.jank \
  | grep -v 'ui\.theme' | grep -v 'ui\.text' \
  | grep -v 'ui\.separator' | grep -v 'ui\.progress' \
  | grep -vE 'ui\.(push|pop|begin_child|end_child|channels)' || true)
if [ -n "$hits" ]; then
  echo "UI facade gate: raw ui.* widget in panes:"
  echo "$hits"; fail=1
fi
# Raw descriptor literals outside facade: tagged maps are
# built only by smart constructors (defrecord unavailable).
hits=$(grep -RInE '\{:kind :(mode|action|toggle|selection|text-input|bounded-numeric|disclosure|display)\b|:kind :(mode|action|toggle|selection|text-input|bounded-numeric|disclosure|display)\b' \
  src/studio --include='*.jank' \
  | grep -v '^src/studio/facade.jank:' || true)
if [ -n "$hits" ]; then
  echo "UI facade gate: raw descriptor literal outside facade:"
  echo "$hits"; fail=1
fi
[ "$fail" -eq 0 ] && echo "UI facade gate: ok"
exit "$fail"
