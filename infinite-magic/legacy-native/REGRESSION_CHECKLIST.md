# Extended regression checklist

User controls installation, game operation and all saves. No game was launched during release preparation.

The user reports the Lichii combination works and Hookshot/Longshot tests passed. This checklist records additional detailed coverage, not a claim that each individual scenario has been reported separately. No packaged gameplay implementation was changed during finalization.

Record platform/tool version, game version, save capacity, installed mod set and result for each test on disposable copies:

1. Boot and load with Infinite Magic alone, then unchanged Radiance and the complete working HUD/tunic/Farore loadout. Confirm no duplicate edition of Infinite Magic is enabled.
2. A save without acquired magic stays without a meter. Owned normal and doubled capacities stay unchanged. Test both Link ages where accessible.
3. Start full, partly depleted and empty-but-acquired. Check appropriate top-up without granting capacity. Check Lens of Truth continuous use, spin attacks, Din's Fire, Farore's Wind and Nayru's Love where legitimately owned. Spell execution and eligibility remain normal; do not grant items to claim coverage.
4. Hearts, rupees, equipment ownership and inventory stay unchanged. Confirm no repeated refill/skill sounds, notifications, input or gameplay events.
5. Pause/menu, cutscenes, map changes, death/reload, save/quit/reload and age changes must not crash or retain stale actors/state.
6. With unchanged Radiance installed, full magic has the expected idle skill highlight and HUD hiding remains normal. Disable Infinite Magic in a separate launch to test ordinary consumption and below-full Radiance fade. Neither feature should require the other.
7. Native: retain the successful rebuild/gameplay results and check hook counts again after changing port versions or the installed mod set. Earlier cached-source fixtures do not certify future versions.

Capture at least two distinct real in-game screenshots for the proposed listing. A short video demonstrating magic-consuming gameplay is useful evidence. Do not label unavailable tests as passed.
