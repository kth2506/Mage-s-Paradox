Mage's Paradox v8.4 — Hub & Interface
Godot 4.7 project, based on v8.3. Existing progression and save directory retained.
- Shop (right upper), secondary service (right lower); interactions use E.
- Decorative chest obstacles replaced by visible masonry pillars with same collision footprint. Real reward loot remains.
- HUD uses restrained dark panels, separate player/location/resources areas and reserved bottom spell bar.
- ESC opens pause menu with stats, settings, resume, abandon and quit confirmation.
- Settings also accessible from title. Display: windowed resolution, exclusive fullscreen, borderless fullscreen. Window size may be clamped to desktop usable area. Fullscreen uses monitor resolution.
- Options: particle density (impact motes/embers), fog, supplemental flash/shrine glow, master/music/SFX volume, floating numbers, hitstop, gimmick hints. Automatically stored in user://display_settings_v84.cfg.
- Not implemented: UI scaling, separate UI audio bus, full lighting/shadow quality or camera shake (existing renderer has no such independent system).
- No Godot runtime available for validation; static checks only.
