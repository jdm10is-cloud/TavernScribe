# Changelog

## 0.44.2
- Guild runs: your cards now appear in the after-run popup once the tale is sealed. Until then the popup shows Vote Now / Vote Later and says the cards come at the seal; nothing is computed or previewed early.
- The cards shown are exactly the sealed ones (Shiny and its sparkle only on the original card), click to flip as before.
- Popup still open when the seal lands: the cards appear in it. Popup already closed: it opens again with just the cards and a Close button (closing it never marks a vote pending). In the vote window or in combat: a small "Your cards are ready" notice with View cards / Later, so voting is never interrupted.
- At most once per run; never for a run that had no after-run popup (re-entry resume) or a seal more than a day after the run.
- Pug and solo runs unchanged (cards shown immediately).

## 0.44.1
- Folded vote window; after-run popup with Vote Now / Vote Later.
