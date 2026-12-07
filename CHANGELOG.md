# Changelog

## 0.44.4
- Card tooltips no longer say the same thing twice: a stat line with no number that only repeats the card's label (Glass Cannon, Death and Taxes, Lava Inspector, Fresh Meat) is left out. Numbers are always kept.
- Turning a card over with the mouse on it updates the tooltip straight away: the back's tooltip lists the back (for Glass Cannon, both halves with names in full) and says "Click to turn the card back."

## 0.44.3
- Long dropdowns (like Whose cards on the Cards tab) now open a small list: at most 12 rows, scroll with the mouse wheel, a slim scrollbar, and a filter box at the top (type to narrow, Enter picks the first match, Escape closes).
- The list opens on whichever side of its button has more room and is sized to fit there (fewer rows, then no filter box), so it never covers its own button at any UI scale; with no room at all the game's own menu opens instead.
- A click elsewhere closes it and still reaches what you clicked (another dropdown opens on the first click). The button again, Escape, or closing the window also close it.
- Whose cards: the character you're playing is first, then your other characters A-Z (gold, with a divider), then everyone else A-Z.
- Short dropdowns (12 options or fewer) keep the game's own menu. What each dropdown selects is unchanged.

## 0.44.2
- Guild runs: your cards now appear in the after-run popup once the tale is sealed. Until then the popup shows Vote Now / Vote Later and says the cards come at the seal; nothing is computed or previewed early.
- The cards shown are exactly the sealed ones (Shiny and its sparkle only on the original card), click to flip as before.
- Popup still open when the seal lands: the cards appear in it. Popup already closed: it opens again with just the cards and a Close button (closing it never marks a vote pending). In the vote window or in combat: a small "Your cards are ready" notice with View cards / Later, so voting is never interrupted.
- At most once per run; never for a run that had no after-run popup (re-entry resume) or a seal more than a day after the run.
- Pug and solo runs unchanged (cards shown immediately).

## 0.44.1
- Folded vote window; after-run popup with Vote Now / Vote Later.
