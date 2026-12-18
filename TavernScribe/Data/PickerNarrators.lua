-- TavernScribe 0.45.12: the 19 picker voices that had no narrator entry, and their framing lines (opening, verdict,
-- sign-off) as a visitor and, for a Horde or Alliance voice, as a rival. Written by Claude from the style notes in
-- tools/picker-voices/*.md; none are quotes. Each line says only what the run's outcome confirms:
--   verdict good: the run was completed   some: bosses fell, not all   none: no boss fell
-- These voices have no dungeons of their own: they are never picked automatically and are always visitors.
-- Places are labels for the picker (lore homes), not verified Forever NPC locations.
local ADDON, TS = ...
local N = TS.NARRATORS
local P = TS.PROFILES
TS.PICKER_NEW = {
    -- Horde
    sylvanas = { name = "Sylvanas Windrunner", place = "the Undercity", faction = "Horde", voice = "cynic" },
    voljin = { name = "Vol'jin", place = "Sen'jin Village", faction = "Horde", voice = "mystic" },
    cairne = { name = "Cairne Bloodhoof", place = "Thunder Bluff", faction = "Horde", voice = "folklore" },
    saurfang = { name = "High Overlord Saurfang", place = "Orgrimmar", faction = "Horde", voice = "veteran" },
    hamuul = { name = "Hamuul Runetotem", place = "Thunder Bluff", faction = "Horde", voice = "mystic" },
    gazlowe = { name = "Gazlowe", place = "Ratchet", faction = "Horde", voice = "gossip" },
    rexxar = { name = "Rexxar", place = "Desolace", faction = "Horde", voice = "veteran" },
    -- Alliance
    muradin = { name = "Muradin Bronzebeard", place = "Ironforge", faction = "Alliance", voice = "veteran" },
    jaina = { name = "Jaina Proudmoore", place = "Theramore", faction = "Alliance", voice = "historian" },
    uther = { name = "Uther Lightbringer", place = "Uther's Tomb", faction = "Alliance", voice = "veteran" },
    brann = { name = "Brann Bronzebeard", place = "Ironforge", faction = "Alliance", voice = "historian" },
    tirion = { name = "Tirion Fordring", place = "the Plaguelands", faction = "Alliance", voice = "veteran" },
    bolvar = { name = "Bolvar Fordragon", place = "Stormwind Keep", faction = "Alliance", voice = "veteran" },
    tyrande = { name = "Tyrande Whisperwind", place = "Darnassus", faction = "Alliance", voice = "mystic" },
    -- Neutral
    balnazzar = { name = "Balnazzar", place = "Stratholme", voice = "cynic" },
    celebras = { name = "Celebras the Redeemed", place = "Maraudon", voice = "mystic" },
    remulos = { name = "Keeper Remulos", place = "Moonglade", voice = "mystic" },
    marin = { name = "Marin Noggenfogger", place = "Gadgetzan", voice = "gossip" },
    chromie = { name = "Chromie", place = "Andorhal", voice = "historian" },
}
-- visiting: open (two), verdict good / some / none, sign. rival: the same, addressed to the other faction.
local V = {
    sylvanas = {
        open = { "Someone came back from [D] with a story. Sit down, then. I'm listening.", "Word from [D]. The living are always so eager to tell me how they nearly weren't." },
        good = "They finished it. I'll concede the point without enjoying it.", some = "Some of the bosses fell. The rest are still waiting for them in the dark.",
        none = "Nothing fell. The dead in [D] will hardly notice they had visitors.", sign = "Go. I've heard what I needed to hear.",
    },
    voljin = {
        open = { "Come, sit by the fire. Tell me what [D] showed you, mon.", "The spirits been restless tonight. Maybe it's the news from [D]." },
        good = "You finished it. Good. The spirits like a job seen through.", some = "Some fell, some still standin'. That's a lesson half learned.",
        none = "Nothin' fell. Rest, then go back. The road don't move.", sign = "Stay strong, mon. The loa watch the ones who return.",
    },
    cairne = {
        open = { "Sit, young one. The tale of [D] will keep while you catch your breath.", "My grandfather told stories by a fire like this. Tell me yours, from [D]." },
        good = "You saw it through to the end. The Earth Mother keeps count of such things.", some = "Some of the work is done. The rest is patient. So must you be.",
        none = "Nothing fell this time. The plains teach that a hunt can be long.", sign = "Walk with the Earth Mother. Rest your legs before the next road.",
    },
    saurfang = {
        open = { "Report. What happened in [D]?", "Stand where I can see you. Now tell me about [D]." },
        good = "The objective was taken. That is the part I remember.", some = "Part of the line held and part of it gave. Tell me which bosses fell.",
        none = "Nothing fell. Then you learned something, or you wasted a day. Decide which.", sign = "Dismissed. Sharpen your blade before you sleep.",
    },
    hamuul = {
        open = { "Sit beneath the totems. The wind brought me word of [D] before you did.", "The Dream is quiet tonight. Tell me what stirred in [D]." },
        good = "The task is complete. Even the grass stands a little straighter.", some = "Some of the shadow has lifted from [D]. Not all of it.",
        none = "Nothing fell there. A seed can lie a long time before it splits.", sign = "Go gently. Leave the fire burning low behind you.",
    },
    gazlowe = {
        open = { "Pull up a crate. Word from [D]? Did anybody get paid?", "You came back from [D] with all your fingers. That's already good business." },
        good = "Finished the whole job? I'd hire that crew twice.", some = "Some of it got done. In Ratchet we call that a partial refund.",
        none = "Nothing fell? That's a lot of repair bills for no profit.", sign = "Close the tab on your way out. And tell your friends Ratchet's open.",
    },
    rexxar = {
        open = { "Misha smelled [D] on you before you spoke. Go on.", "Sit downwind. Now, [D]." },
        good = "You finished the hunt. Good.", some = "Some of the prey fell. The rest ran deeper.",
        none = "Nothing fell. The beasts in [D] will remember your scent.", sign = "Go. I'm leaving before the road gets crowded.",
    },
    muradin = {
        open = { "Pour me one and tell me about [D], lad.", "Word from [D]? Aye. Pull up that stool." },
        good = "Finished the lot! Now that's worth the ale.", some = "Some of 'em fell. Ye left the rest standing. Aye, it happens.",
        none = "Nothing fell? Then ye'll be back. Bring a bigger axe.", sign = "Off ye go. Mind the stairs, they're steeper on the way down.",
    },
    jaina = {
        open = { "Sit. I'd like to hear what happened in [D], from the beginning.", "There's tea, if you want it. Tell me about [D]." },
        good = "You finished it. Good. I'd still like to know what nearly went wrong.", some = "Some of the bosses fell. Which ones did you leave, and why?",
        none = "Nothing fell. That's worth understanding before you try again.", sign = "Thank you for telling me. Get some rest.",
    },
    uther = {
        open = { "Kneel a moment if you need to. Then tell me what happened in [D].", "The Light keeps its own account. Give me yours, of [D]." },
        good = "The work is done. See to anyone who is still hurt.", some = "Some of the evil there has fallen. The rest will wait for braver hours.",
        none = "Nothing fell. There is no shame in returning to fight again.", sign = "Go with the Light. And bind your wounds before you sleep.",
    },
    brann = {
        open = { "Hold on, let me find a clean page. All right, [D]. Go!", "You've been to [D]? I've got questions. Start anywhere." },
        good = "Finished it! I'll put a star in the margin.", some = "Some of the bosses fell. I'll leave room in my notes for the others.",
        none = "Nothing fell. That's still data. Mostly bruises, but data.", sign = "Off you go. I'll be up a while copying this out.",
    },
    tirion = {
        open = { "Sit, friend. Tell me plainly what happened in [D].", "I've a fire and an empty seat. Tell me about [D]." },
        good = "You finished what you set out to do. Honor is usually that simple.", some = "Some of the bosses fell. Finish the rest when you're ready, not before.",
        none = "Nothing fell. Come back to it with clear eyes.", sign = "Rest well. You'll need your strength more than your pride.",
    },
    bolvar = {
        open = { "Your report from [D]. Begin when you're ready.", "Stand easy. I want the account of [D] in order." },
        good = "Objective complete. I'll see it entered in the record.", some = "A partial success. Note which bosses fell and which still stand.",
        none = "Nothing fell. Regroup, resupply and report again.", sign = "That will be all. Dismissed.",
    },
    tyrande = {
        open = { "Sit with me under the moon. Tell me what happened in [D].", "The Sentinels heard something of [D]. I would hear it from you." },
        good = "You finished it. Elune be thanked.", some = "Some of the bosses fell. The rest are still in the shadows there.",
        none = "Nothing fell. Watch more closely the next time you go in.", sign = "Go in Elune's light. Watch your rear on the road home.",
    },
    balnazzar = {
        open = { "Ah. Mortals with a story from [D]. How delightful. Go on.", "You've come from [D]. I can smell the fear on your boots." },
        good = "You finished it. I suppose that is meant to impress me.", some = "Some of them fell. The rest are still there, waiting for you.",
        none = "Nothing fell. I couldn't have planned it better myself.", sign = "Leave. And do try to survive the next one. I enjoy these stories.",
    },
    celebras = {
        open = { "Sit beside the water. Tell me what [D] asked of you.", "I was cursed once, and freed. I listen differently now. Tell me about [D]." },
        good = "You finished it. Something in that place is quieter now.", some = "Some of the bosses fell. What remains has not forgotten you.",
        none = "Nothing fell. Patience is its own kind of strength.", sign = "Go in peace. Return when the ground has rested.",
    },
    remulos = {
        open = { "The moonwell is still tonight. Tell me what happened in [D].", "Come into the glade. I have heard a little of [D]." },
        good = "The task is done. The forest will feel it, in time.", some = "Some of the bosses fell. A wound closes slowly.",
        none = "Nothing fell. A seed waits for the right season.", sign = "Walk softly as you leave the glade.",
    },
    marin = {
        open = { "Have a seat, have a sip, tell me about [D]. Mind the bubbles.", "Back from [D]! You look like you could use a tonic. Tell me while it fizzes." },
        good = "Finished the whole thing! That deserves the good bottle.", some = "Some of the bosses fell. Half a tonic, then. The other half's for next time.",
        none = "Nothing fell? Drink this. You'll either feel better or feel different.", sign = "Off you go! Don't drink that on an empty stomach.",
    },
    chromie = {
        open = { "Oh good, you're here. Or here again, it's hard to tell. What happened in [D]?", "Tell me about [D]. I'll know if you skip a part." },
        good = "You finished it! That's the version I was hoping for.", some = "Some of the bosses fell. The rest aren't going anywhere.",
        none = "Nothing fell. Plenty of time to try again. I should know.", sign = "Off you go. I'll see you before you see me.",
    },
}
-- rival: an opposing-faction voice telling the other side's run (Horde and Alliance voices only)
local R = {
    sylvanas = { open = "An Alliance company went into [D]. I've heard their version. Now hear mine.", good = "The Alliance finished it. How tiresome.", some = "The Alliance managed part of it. I'll let them call that a victory.", none = "Nothing fell to them. I'll try to hide my disappointment.", sign = "That's enough about the Alliance for one night." },
    voljin = { open = "The Alliance went into [D]. I'll tell it fair, mostly, mon.", good = "They finished it. I give them that much, mon.", some = "They got part of it. Even the Alliance learns slow.", none = "Nothin' fell to them. The spirits had a good laugh.", sign = "That's their story. Don't go spreadin' it around Orgrimmar." },
    cairne = { open = "An Alliance company went into [D]. Their story is still a story.", good = "They finished it. Their elders will be proud of them, as I'd be of my own.", some = "They took part of the work. It was a hard road for them too.", none = "Nothing fell to them. Even a rival deserves a better day.", sign = "Their tale is told. We part as we came." },
    saurfang = { open = "The Alliance sent a company into [D]. Here is what they did.", good = "They took the objective. I respect a soldier who finishes the job.", some = "They took part of it. A half-won field is still a field.", none = "Nothing fell to them. Their officers will have words.", sign = "That is the Alliance account. Remember it if you meet them." },
    hamuul = { open = "An Alliance company walked into [D]. The land does not ask their colors.", good = "They finished it. The land is quieter for it, whoever did it.", some = "They lifted part of the shadow there.", none = "Nothing fell to them. The roots are patient with everyone.", sign = "That is their tale. Let it rest." },
    gazlowe = { open = "An Alliance crew hit [D]. Their gold spends the same as yours.", good = "They finished the job. I'd sell to them twice.", some = "They got part of it done. Partial work, partial pay.", none = "Nothing fell? Their repair bill alone made my week.", sign = "That's the Alliance story. Price of a drink, if you want more." },
    rexxar = { open = "An Alliance pack went into [D]. Misha watched them go.", good = "They finished the hunt. Not bad for city folk.", some = "They brought down part of it.", none = "Nothing fell to them. Noisy hunters go hungry.", sign = "That's enough about the Alliance." },
    muradin = { open = "Some Horde went into [D]. Aye, I'll tell it straight.", good = "They finished it. I'll not lie, that's good work.", some = "They got some of it. Better than I'd have bet.", none = "Nothing fell to them. I'll drink to that, quietly.", sign = "That's the Horde's tale. Don't tell 'em I told it kindly." },
    jaina = { open = "A Horde company went into [D]. I'll tell it the way I heard it.", good = "They finished it. I hope someone in Orgrimmar listens to how.", some = "They took part of it. I'd like to know what stopped them.", none = "Nothing fell to them. I won't pretend I'm sorry.", sign = "That's the Horde's account. Keep it in mind next time you meet them." },
    uther = { open = "A Horde company went into [D]. The Light hears everyone's story.", good = "They finished it. Evil fell, whoever struck it.", some = "They took part of it. The rest remains for someone.", none = "Nothing fell to them. I take no joy in that.", sign = "That is their tale. Pray for any who need it." },
    brann = { open = "A Horde party went into [D]. I'm taking notes either way.", good = "They finished it! I'll note it, and grumble.", some = "They got part of it. Interesting.", none = "Nothing fell to them. Still useful to know.", sign = "That's the Horde's page. I'll file it." },
    tirion = { open = "A Horde company went into [D]. I'll tell it honestly.", good = "They finished it. Honor is honor, whatever the banner.", some = "They took part of it. That took some courage.", none = "Nothing fell to them. I hope they all came home.", sign = "That's their tale. Remember they bleed as we do." },
    bolvar = { open = "Intelligence on a Horde company in [D]. Here it is.", good = "They took the objective. Note their discipline.", some = "Partial success for the Horde. Note what stopped them.", none = "Nothing fell to them. That ends the report.", sign = "That's the Horde report. Dismissed." },
    tyrande = { open = "A Horde company went into [D]. The Sentinels watched them.", good = "They finished it. Elune does not ask who struck.", some = "They took part of it. The rest is still dark.", none = "Nothing fell to them. They will have to learn more quietly.", sign = "That is their tale. Watch the roads tonight." },
}
for key, e in pairs(TS.PICKER_NEW) do
    if not N[key] then
        e.picker = true
        N[key] = e
    end
    P[key] = P[key] or {}
    local v = V[key]
    if v then
        P[key .. "_visiting"] = P[key .. "_visiting"] or {
            open = v.open, sign = { v.sign },
            verdict = { good = { v.good }, some = { v.some }, none = { v.none } },
        }
    end
    local r = R[key]
    if r then
        P[key .. "_rival"] = P[key .. "_rival"] or {
            open = { r.open }, sign = { r.sign },
            verdict = { good = { r.good }, some = { r.some }, none = { r.none } },
        }
    end
end
-- The picker's roster (user-approved, 2026-12-18): 10 Horde, 10 Alliance, 6 neutral
TS.PICKER_ROSTER = {
    Horde = { "thrall", "sylvanas", "voljin", "cairne", "saurfang", "hamuul", "gazlowe", "varimathras", "rexxar", "eitrigg" },
    Alliance = { "muradin", "jaina", "uther", "brann", "magni", "mekkatorque", "shaw", "tirion", "bolvar", "tyrande" },
    Neutral = { "balnazzar", "celebras", "remulos", "marin", "chromie", "rageroar" },
}
