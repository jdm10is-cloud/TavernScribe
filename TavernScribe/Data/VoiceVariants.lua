-- TavernScribe: narrators' own variants for shared lines (0.45.10).
-- Each entry: { narrator, path to the shared list, { lines } }. The narrator key is the one in TS.NARRATORS
-- ("magni", "shaw", "kinweelay"...); add ":rival" ("magni:rival") for lines told only when that narrator speaks of
-- the other faction's run. In that voice the tale takes these three times in four, the shared lines otherwise.
-- Lines use the shared list's own tokens ([P], [D], [ABILITY], [N], [HE]...), and the same "!c " (comic) and
-- "!req:" prefixes. A path that isn't a list of lines is skipped and named in TS.bankStats.skipped.
--
-- Paths for the lines readers flagged as repeating (2026-12-17):
--   TS.DUNGEONS.Ragefire Chasm.setting                 Ragefire's setting line
--   TS.DUNGEONS.Ragefire Chasm.acts.1.intro            "The first caverns belonged to troglodytes..."
--   TS.DUNGEONS.Ragefire Chasm.acts.2.intro            "Deeper in, the cultists of the Searing Blade..."
--   TS.THREADS.blade.middle                            "[P] went on answering [D] with [ABILITY]."
--   TS.CARD_LINES.cleansweep / .bringdown / .upright   role-card lines
--   (any other list of lines reachable from TS works the same way)
-- Composed tales (TS.COMPOSE.common...) already take a narrator's own lines at TS.COMPOSE.<narrator>.<same path>
-- (for example TS.COMPOSE.common.rep.mixed, deeds.ding, rel.clean); add those through TS.BANK_ADDITIONS.
local ADDON, TS = ...

TS.VOICE_VARIANTS = TS.VOICE_VARIANTS or {
    -- { "magni:rival", "TS.DUNGEONS.Ragefire Chasm.acts.1.intro", { "..." } },
}
