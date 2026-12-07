extends RefCounted
class_name AudioRegistry

## Markazlashtirilgan audio resurs katalogi (Registry).
## Musiqa, Ambience, SFX va UI tovushlarini kategoriyalarga ajratib boshqaradi.
## Faqat litsenziyasi tasdiqlangan (CC BY 4.0 DavidKBD) soundtrack resurslari ulandi;
## qolgan bo'sh holatlar uchun uzilgan res:// havolalari yaratilmaydi.

enum MusicState {
	NONE = 0,
	MAIN_MENU = 1,
	NEON_CITY = 2,
	SECRET_LABORATORY = 3,
	FINAL_BATTLE = 4,
	BOSS_PHASE_01 = 5,
	BOSS_PHASE_02 = 6,
	BOSS_PHASE_03 = 7,
	GAME_OVER = 8,
	LEVEL_COMPLETED = 9,
	GAME_COMPLETED = 10,
}

const MUSIC_TRACKS: Dictionary = {
	MusicState.MAIN_MENU: {
		"id": &"main_menu",
		"path": "res://assets/audio/music/menu/electric_pulse_short.ogg",
		"volume_db": -4.5,
		"loop": true,
	},
	MusicState.NEON_CITY: {
		"id": &"neon_city",
		"path": "res://assets/audio/music/levels/electric_pulse_full.ogg",
		"volume_db": -4.0,
		"loop": true,
	},
	MusicState.SECRET_LABORATORY: {
		"id": &"secret_laboratory",
		"path": "res://assets/audio/music/boss/eternity_desolation_loop.ogg",
		"volume_db": -4.5,
		"loop": true,
	},
	MusicState.FINAL_BATTLE: {
		"id": &"final_battle",
		"path": "res://assets/audio/music/boss/eternity_desolation_loop.ogg",
		"volume_db": -4.5,
		"loop": true,
	},
	MusicState.BOSS_PHASE_01: {
		"id": &"boss_phase_01",
		"path": "res://assets/audio/music/boss/eternity_desolation_loop.ogg",
		"volume_db": -4.5,
		"loop": true,
	},
	MusicState.BOSS_PHASE_02: {
		"id": &"boss_phase_02",
		"path": "res://assets/audio/music/boss/eternity_desolation_loop.ogg",
		"volume_db": -4.0,
		"loop": true,
	},
	MusicState.BOSS_PHASE_03: {
		"id": &"boss_phase_03",
		"path": "res://assets/audio/music/boss/eternity_desolation_loop.ogg",
		"volume_db": -3.5,
		"loop": true,
	},
	MusicState.GAME_OVER: {
		"id": &"game_over",
		"path": "",
		"volume_db": -1.0,
		"loop": false,
	},
	MusicState.LEVEL_COMPLETED: {
		"id": &"level_completed",
		"path": "",
		"volume_db": -1.0,
		"loop": false,
	},
	MusicState.GAME_COMPLETED: {
		"id": &"game_completed",
		"path": "",
		"volume_db": -1.0,
		"loop": false,
	},
}

const AMBIENCE_TRACKS: Dictionary = {
	&"menu_cyber_wind": {
		"path": "",
		"volume_db": -8.0,
		"loop": true,
	},
	&"neon_city_rain": {
		"path": "",
		"volume_db": -6.0,
		"loop": true,
	},
	&"secret_lab_hum": {
		"path": "",
		"volume_db": -7.0,
		"loop": true,
	},
	&"tower_core_resonance": {
		"path": "",
		"volume_db": -6.0,
		"loop": true,
	},
}

const SFX_ALIASES: Dictionary = {
	&"weapon_plasma_shot": &"plasma_fire",
	&"weapon_plasma_empty": &"plasma_empty",
	&"weapon_reload": &"plasma_reload",
	&"weapon_projectile_hit": &"plasma_impact",
	&"weapon_cyber_blade": &"blade_swing",
	&"enemy_shot": &"drone_attack",
	&"enemy_melee": &"patrol_attack",
	&"enemy_hurt": &"patrol_hurt",
	&"enemy_explosion": &"patrol_death",
	&"turret_lock": &"turret_alert",
	&"boss_ground_slam": &"boss_slam_impact",
	&"boss_cleave": &"boss_melee_hit",
	&"boss_phase_shift": &"boss_phase_02",
}

const SFX_ENTRIES: Dictionary = {
	# Player SFX (Kenney CC0 paketlaridan moslashtirilgan Mono 44.1 kHz WAV fayllar)
	&"player_footstep": {
		"paths": [
			"res://assets/audio/sfx/player/footsteps/player_footstep_01.wav",
			"res://assets/audio/sfx/player/footsteps/player_footstep_02.wav",
			"res://assets/audio/sfx/player/footsteps/player_footstep_03.wav",
			"res://assets/audio/sfx/player/footsteps/player_footstep_04.wav",
		],
		"bus": &"SFX",
		"volume_db": -13.5,
		"pitch_min": 0.94,
		"pitch_max": 1.07,
		"cooldown": 0.22,
		"priority": 2,
		"max_polyphony": 2,
	},
	&"player_jump": {
		"path": "res://assets/audio/sfx/player/movement/player_jump.wav",
		"bus": &"SFX",
		"volume_db": -9.5,
		"pitch_min": 0.96,
		"pitch_max": 1.05,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
	},
	&"player_double_jump": {
		"path": "res://assets/audio/sfx/player/movement/player_double_jump.wav",
		"bus": &"SFX",
		"volume_db": -9.5,
		"pitch_min": 0.98,
		"pitch_max": 1.06,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
	},
	&"player_land": {
		"paths": [
			"res://assets/audio/sfx/player/movement/player_land_01.wav",
			"res://assets/audio/sfx/player/movement/player_land_02.wav",
			"res://assets/audio/sfx/player/movement/player_land_03.wav",
		],
		"bus": &"SFX",
		"volume_db": -8.5,
		"pitch_min": 0.94,
		"pitch_max": 1.05,
		"cooldown": 0.14,
		"priority": 3,
		"max_polyphony": 2,
	},
	&"player_dash": {
		"path": "res://assets/audio/sfx/player/movement/player_dash.wav",
		"bus": &"SFX",
		"volume_db": -8.0,
		"pitch_min": 0.97,
		"pitch_max": 1.05,
		"cooldown": 0.15,
		"priority": 6,
		"max_polyphony": 2,
	},
	&"player_hurt": {
		"paths": [
			"res://assets/audio/sfx/player/combat/player_hurt_01.wav",
			"res://assets/audio/sfx/player/combat/player_hurt_02.wav",
		],
		"bus": &"SFX",
		"volume_db": -5.0,
		"pitch_min": 0.95,
		"pitch_max": 1.05,
		"cooldown": 0.25,
		"priority": 8,
		"max_polyphony": 1,
	},
	&"player_death": {
		"path": "res://assets/audio/sfx/player/combat/player_death.wav",
		"bus": &"SFX",
		"volume_db": -3.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.5,
		"priority": 10,
		"max_polyphony": 1,
	},

	# Weapons SFX — Plasma Pistol (Snake Authentic Gun Sounds asosida moslashtirilgan WAV fayllar)
	&"plasma_fire": {
		"paths": [
			"res://assets/audio/sfx/weapons/plasma_pistol/plasma_fire_01.wav",
			"res://assets/audio/sfx/weapons/plasma_pistol/plasma_fire_02.wav",
		],
		"bus": &"SFX",
		"volume_db": -3.5,
		"pitch_min": 0.95,
		"pitch_max": 1.06,
		"cooldown": 0.06,
		"priority": 7,
		"max_polyphony": 4,
	},
	&"plasma_empty": {
		"path": "res://assets/audio/sfx/weapons/plasma_pistol/plasma_empty.wav",
		"bus": &"SFX",
		"volume_db": -4.0,
		"pitch_min": 0.98,
		"pitch_max": 1.03,
		"cooldown": 0.22,
		"priority": 4,
		"max_polyphony": 1,
	},
	&"plasma_reload": {
		"path": "res://assets/audio/sfx/weapons/plasma_pistol/plasma_reload.wav",
		"bus": &"SFX",
		"volume_db": -3.0,
		"pitch_min": 0.98,
		"pitch_max": 1.02,
		"cooldown": 0.35,
		"priority": 6,
		"max_polyphony": 1,
	},
	&"plasma_reload_complete": {
		"path": "res://assets/audio/sfx/weapons/plasma_pistol/plasma_reload_complete.wav",
		"bus": &"SFX",
		"volume_db": -2.5,
		"pitch_min": 0.98,
		"pitch_max": 1.03,
		"cooldown": 0.25,
		"priority": 6,
		"max_polyphony": 1,
	},
	&"plasma_impact": {
		"path": "res://assets/audio/sfx/weapons/shared/plasma_impact.wav",
		"bus": &"SFX",
		"volume_db": -5.0,
		"pitch_min": 0.92,
		"pitch_max": 1.1,
		"cooldown": 0.05,
		"priority": 4,
		"max_polyphony": 4,
		"max_distance": 1350.0,
	},
	&"weapon_equip": {
		"path": "res://assets/audio/sfx/weapons/plasma_pistol/plasma_equip.wav",
		"bus": &"SFX",
		"volume_db": -4.0,
		"pitch_min": 0.98,
		"pitch_max": 1.02,
		"cooldown": 0.2,
		"priority": 5,
		"max_polyphony": 1,
	},

	# Weapons SFX — Cyber Blade (Kenney CC0 paketlaridan moslashtirilgan Mono 44.1 kHz WAV fayllar)
	&"blade_swing": {
		"paths": [
			"res://assets/audio/sfx/weapons/cyber_blade/blade_swing_01.wav",
			"res://assets/audio/sfx/weapons/cyber_blade/blade_swing_02.wav",
			"res://assets/audio/sfx/weapons/cyber_blade/blade_swing_03.wav",
		],
		"bus": &"SFX",
		"volume_db": -5.5,
		"pitch_min": 0.95,
		"pitch_max": 1.07,
		"cooldown": 0.12,
		"priority": 7,
		"max_polyphony": 2,
	},
	&"blade_hit": {
		"paths": [
			"res://assets/audio/sfx/weapons/cyber_blade/blade_hit_01.wav",
			"res://assets/audio/sfx/weapons/cyber_blade/blade_hit_02.wav",
		],
		"bus": &"SFX",
		"volume_db": -4.0,
		"pitch_min": 0.95,
		"pitch_max": 1.07,
		"cooldown": 0.08,
		"priority": 8,
		"max_polyphony": 2,
	},
	&"blade_equip": {
		"path": "res://assets/audio/sfx/weapons/cyber_blade/blade_equip.wav",
		"bus": &"SFX",
		"volume_db": -8.5,
		"pitch_min": 0.98,
		"pitch_max": 1.02,
		"cooldown": 0.2,
		"priority": 5,
		"max_polyphony": 1,
	},
	&"blade_energy": {
		"path": "res://assets/audio/sfx/weapons/cyber_blade/blade_energy.wav",
		"bus": &"SFX",
		"volume_db": -7.5,
		"pitch_min": 0.97,
		"pitch_max": 1.04,
		"cooldown": 0.2,
		"priority": 5,
		"max_polyphony": 1,
	},

	# Enemies SFX — Patrol Robot (Kenney CC0)
	&"patrol_footstep": {
		"paths": [
			"res://assets/audio/sfx/enemies/patrol/patrol_footstep_01.wav",
			"res://assets/audio/sfx/enemies/patrol/patrol_footstep_02.wav",
			"res://assets/audio/sfx/enemies/patrol/patrol_footstep_03.wav",
		],
		"bus": &"SFX",
		"volume_db": -14.5,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.24,
		"priority": 1,
		"max_polyphony": 2,
		"max_distance": 700.0,
	},
	&"patrol_alert": {
		"path": "res://assets/audio/sfx/enemies/patrol/patrol_alert.wav",
		"bus": &"SFX",
		"volume_db": -11.0,
		"pitch_min": 0.97,
		"pitch_max": 1.04,
		"cooldown": 1.2,
		"priority": 4,
		"max_polyphony": 1,
		"max_distance": 900.0,
	},
	&"patrol_attack": {
		"path": "res://assets/audio/sfx/enemies/patrol/patrol_attack.wav",
		"bus": &"SFX",
		"volume_db": -9.5,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.14,
		"priority": 5,
		"max_polyphony": 2,
		"max_distance": 950.0,
	},
	&"patrol_hurt": {
		"paths": [
			"res://assets/audio/sfx/enemies/patrol/patrol_hurt_01.wav",
			"res://assets/audio/sfx/enemies/patrol/patrol_hurt_02.wav",
		],
		"bus": &"SFX",
		"volume_db": -10.0,
		"pitch_min": 0.93,
		"pitch_max": 1.08,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
		"max_distance": 950.0,
	},
	&"patrol_death": {
		"path": "res://assets/audio/sfx/enemies/patrol/patrol_death.wav",
		"bus": &"SFX",
		"volume_db": -7.0,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.1,
		"priority": 7,
		"max_polyphony": 2,
		"max_distance": 1150.0,
	},

	# Enemies SFX — Elite Robot (Kenney CC0, og'ir zirhli robot)
	&"elite_footstep": {
		"paths": [
			"res://assets/audio/sfx/enemies/elite/elite_footstep_01.wav",
			"res://assets/audio/sfx/enemies/elite/elite_footstep_02.wav",
			"res://assets/audio/sfx/enemies/elite/elite_footstep_03.wav",
		],
		"bus": &"SFX",
		"volume_db": -11.5,
		"pitch_min": 0.93,
		"pitch_max": 1.05,
		"cooldown": 0.28,
		"priority": 2,
		"max_polyphony": 2,
		"max_distance": 850.0,
	},
	&"elite_alert": {
		"path": "res://assets/audio/sfx/enemies/elite/elite_alert.wav",
		"bus": &"SFX",
		"volume_db": -9.0,
		"pitch_min": 0.97,
		"pitch_max": 1.03,
		"cooldown": 1.2,
		"priority": 5,
		"max_polyphony": 1,
		"max_distance": 1050.0,
	},
	&"elite_attack": {
		"path": "res://assets/audio/sfx/enemies/elite/elite_attack.wav",
		"bus": &"SFX",
		"volume_db": -7.0,
		"pitch_min": 0.95,
		"pitch_max": 1.05,
		"cooldown": 0.18,
		"priority": 6,
		"max_polyphony": 2,
		"max_distance": 1100.0,
	},
	&"elite_hurt": {
		"paths": [
			"res://assets/audio/sfx/enemies/elite/elite_hurt_01.wav",
			"res://assets/audio/sfx/enemies/elite/elite_hurt_02.wav",
		],
		"bus": &"SFX",
		"volume_db": -9.5,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
		"max_distance": 1050.0,
	},
	&"elite_death": {
		"path": "res://assets/audio/sfx/enemies/elite/elite_death.wav",
		"bus": &"SFX",
		"volume_db": -6.0,
		"pitch_min": 0.94,
		"pitch_max": 1.04,
		"cooldown": 0.12,
		"priority": 8,
		"max_polyphony": 2,
		"max_distance": 1250.0,
	},

	# Enemies SFX — Flying Drone (Kenney CC0)
	&"drone_engine": {
		"path": "res://assets/audio/sfx/enemies/drone/drone_engine_loop.wav",
		"bus": &"SFX",
		"volume_db": -17.5,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.0,
		"priority": 2,
		"max_polyphony": 2,
		"max_distance": 750.0,
		"loop": true,
	},
	&"drone_alert": {
		"path": "res://assets/audio/sfx/enemies/drone/drone_alert.wav",
		"bus": &"SFX",
		"volume_db": -10.5,
		"pitch_min": 0.97,
		"pitch_max": 1.05,
		"cooldown": 1.2,
		"priority": 4,
		"max_polyphony": 2,
		"max_distance": 1000.0,
	},
	&"drone_attack": {
		"path": "res://assets/audio/sfx/enemies/drone/drone_attack.wav",
		"bus": &"SFX",
		"volume_db": -9.0,
		"pitch_min": 0.94,
		"pitch_max": 1.07,
		"cooldown": 0.1,
		"priority": 5,
		"max_polyphony": 3,
		"max_distance": 1150.0,
	},
	&"drone_hurt": {
		"path": "res://assets/audio/sfx/enemies/drone/drone_hurt.wav",
		"bus": &"SFX",
		"volume_db": -10.0,
		"pitch_min": 0.95,
		"pitch_max": 1.06,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
		"max_distance": 1000.0,
	},
	&"drone_death": {
		"path": "res://assets/audio/sfx/enemies/drone/drone_death.wav",
		"bus": &"SFX",
		"volume_db": -7.0,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.1,
		"priority": 7,
		"max_polyphony": 2,
		"max_distance": 1200.0,
	},

	# Enemies SFX — Security Turret (Kenney CC0)
	&"turret_alert": {
		"path": "res://assets/audio/sfx/enemies/turret/turret_alert.wav",
		"bus": &"SFX",
		"volume_db": -9.5,
		"pitch_min": 0.98,
		"pitch_max": 1.04,
		"cooldown": 1.2,
		"priority": 5,
		"max_polyphony": 2,
		"max_distance": 1150.0,
	},
	&"turret_rotate": {
		"path": "res://assets/audio/sfx/enemies/turret/turret_rotate.wav",
		"bus": &"SFX",
		"volume_db": -12.0,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.25,
		"priority": 2,
		"max_polyphony": 1,
		"max_distance": 850.0,
	},
	&"turret_fire": {
		"path": "res://assets/audio/sfx/enemies/turret/turret_fire.wav",
		"bus": &"SFX",
		"volume_db": -8.5,
		"pitch_min": 0.95,
		"pitch_max": 1.06,
		"cooldown": 0.12,
		"priority": 6,
		"max_polyphony": 3,
		"max_distance": 1250.0,
	},
	&"turret_hurt": {
		"path": "res://assets/audio/sfx/enemies/turret/turret_hurt.wav",
		"bus": &"SFX",
		"volume_db": -10.0,
		"pitch_min": 0.95,
		"pitch_max": 1.07,
		"cooldown": 0.08,
		"priority": 4,
		"max_polyphony": 2,
		"max_distance": 1050.0,
	},
	&"turret_death": {
		"path": "res://assets/audio/sfx/enemies/turret/turret_death.wav",
		"bus": &"SFX",
		"volume_db": -6.5,
		"pitch_min": 0.95,
		"pitch_max": 1.05,
		"cooldown": 0.12,
		"priority": 8,
		"max_polyphony": 2,
		"max_distance": 1250.0,
	},

	# Enemy Projectile Impact
	&"enemy_projectile_impact": {
		"path": "res://assets/audio/sfx/enemies/shared/enemy_projectile_impact.wav",
		"bus": &"SFX",
		"volume_db": -10.5,
		"pitch_min": 0.92,
		"pitch_max": 1.1,
		"cooldown": 0.06,
		"priority": 3,
		"max_polyphony": 3,
		"max_distance": 1000.0,
	},

	# Boss SFX — OMEGA-X (Kenney CC0)
	&"boss_footstep": {
		"paths": [
			"res://assets/audio/sfx/boss/omega_x/movement/boss_footstep_01.wav",
			"res://assets/audio/sfx/boss/omega_x/movement/boss_footstep_02.wav",
			"res://assets/audio/sfx/boss/omega_x/movement/boss_footstep_03.wav",
		],
		"bus": &"SFX",
		"volume_db": -9.0,
		"pitch_min": 0.94,
		"pitch_max": 1.04,
		"cooldown": 0.35,
		"priority": 3,
		"max_polyphony": 2,
		"max_distance": 1600.0,
	},
	&"boss_activate": {
		"path": "res://assets/audio/sfx/boss/omega_x/phases/boss_activate.wav",
		"bus": &"SFX",
		"volume_db": -4.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.5,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},
	&"boss_phase_01": {
		"path": "res://assets/audio/sfx/boss/omega_x/phases/boss_phase_01.wav",
		"bus": &"SFX",
		"volume_db": -6.0,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.4,
		"priority": 9,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},
	&"boss_phase_02": {
		"path": "res://assets/audio/sfx/boss/omega_x/phases/boss_phase_02.wav",
		"bus": &"SFX",
		"volume_db": -4.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.4,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},
	&"boss_phase_03": {
		"path": "res://assets/audio/sfx/boss/omega_x/phases/boss_phase_03.wav",
		"bus": &"SFX",
		"volume_db": -3.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.4,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},
	&"boss_plasma_charge": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_plasma_charge.wav",
		"bus": &"SFX",
		"volume_db": -8.0,
		"pitch_min": 0.97,
		"pitch_max": 1.03,
		"cooldown": 0.25,
		"priority": 8,
		"max_polyphony": 1,
		"max_distance": 1900.0,
	},
	&"boss_plasma_fire": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_plasma_fire.wav",
		"bus": &"SFX",
		"volume_db": -6.0,
		"pitch_min": 0.95,
		"pitch_max": 1.05,
		"cooldown": 0.08,
		"priority": 8,
		"max_polyphony": 2,
		"max_distance": 2000.0,
	},
	&"boss_plasma_impact": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_plasma_impact.wav",
		"bus": &"SFX",
		"volume_db": -8.5,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.08,
		"priority": 5,
		"max_polyphony": 3,
		"max_distance": 1600.0,
	},
	&"boss_melee_swing": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_melee_swing.wav",
		"bus": &"SFX",
		"volume_db": -6.5,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.2,
		"priority": 8,
		"max_polyphony": 1,
		"max_distance": 1700.0,
	},
	&"boss_melee_hit": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_melee_hit.wav",
		"bus": &"SFX",
		"volume_db": -5.5,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.2,
		"priority": 9,
		"max_polyphony": 1,
		"max_distance": 1700.0,
	},
	&"boss_slam_windup": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_slam_windup.wav",
		"bus": &"SFX",
		"volume_db": -8.5,
		"pitch_min": 0.97,
		"pitch_max": 1.03,
		"cooldown": 0.25,
		"priority": 8,
		"max_polyphony": 1,
		"max_distance": 1900.0,
	},
	&"boss_slam_impact": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_slam_impact.wav",
		"bus": &"SFX",
		"volume_db": -4.5,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.25,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_laser_charge": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_laser_charge.wav",
		"bus": &"SFX",
		"volume_db": -6.0,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.3,
		"priority": 9,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_laser_fire": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_laser_fire.wav",
		"bus": &"SFX",
		"volume_db": -5.0,
		"pitch_min": 0.98,
		"pitch_max": 1.02,
		"cooldown": 0.3,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_laser_loop": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_laser_loop.wav",
		"bus": &"SFX",
		"volume_db": -6.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.0,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2200.0,
		"loop": true,
	},
	&"boss_laser_end": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_laser_end.wav",
		"bus": &"SFX",
		"volume_db": -7.5,
		"pitch_min": 0.98,
		"pitch_max": 1.02,
		"cooldown": 0.25,
		"priority": 9,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_drone_summon": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_drone_summon.wav",
		"bus": &"SFX",
		"volume_db": -6.5,
		"pitch_min": 0.97,
		"pitch_max": 1.03,
		"cooldown": 0.35,
		"priority": 8,
		"max_polyphony": 1,
		"max_distance": 2000.0,
	},
	&"boss_overload_charge": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_overload_charge.wav",
		"bus": &"SFX",
		"volume_db": -6.0,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.4,
		"priority": 9,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_overload_attack": {
		"path": "res://assets/audio/sfx/boss/omega_x/attacks/boss_overload_attack.wav",
		"bus": &"SFX",
		"volume_db": -4.5,
		"pitch_min": 0.96,
		"pitch_max": 1.04,
		"cooldown": 0.35,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2200.0,
	},
	&"boss_hurt": {
		"path": "res://assets/audio/sfx/boss/omega_x/combat/boss_hurt.wav",
		"bus": &"SFX",
		"volume_db": -7.5,
		"pitch_min": 0.94,
		"pitch_max": 1.06,
		"cooldown": 0.18,
		"priority": 5,
		"max_polyphony": 2,
		"max_distance": 1800.0,
	},
	&"boss_death": {
		"path": "res://assets/audio/sfx/boss/omega_x/combat/boss_death.wav",
		"bus": &"SFX",
		"volume_db": -3.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.8,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},
	&"boss_explosion": {
		"path": "res://assets/audio/sfx/boss/omega_x/combat/boss_explosion.wav",
		"bus": &"SFX",
		"volume_db": -2.5,
		"pitch_min": 1.0,
		"pitch_max": 1.0,
		"cooldown": 0.8,
		"priority": 10,
		"max_polyphony": 1,
		"max_distance": 2400.0,
	},

	# Environment & Pickups SFX
	&"env_checkpoint": {"path": "", "bus": &"SFX", "volume_db": -2.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.3, "priority": 7, "max_polyphony": 1},
	&"env_door_unlock": {"path": "", "bus": &"SFX", "volume_db": -2.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.3, "priority": 7, "max_polyphony": 1},
	&"env_door_locked": {"path": "", "bus": &"SFX", "volume_db": -3.0, "pitch_min": 0.98, "pitch_max": 1.02, "cooldown": 0.35, "priority": 5, "max_polyphony": 1},
	&"env_laser_hazard": {"path": "", "bus": &"SFX", "volume_db": -7.0, "pitch_min": 0.95, "pitch_max": 1.05, "cooldown": 0.2, "priority": 3, "max_polyphony": 2},
	&"env_electric_shock": {"path": "", "bus": &"SFX", "volume_db": -5.0, "pitch_min": 0.92, "pitch_max": 1.08, "cooldown": 0.2, "priority": 4, "max_polyphony": 2},
	&"pickup_health": {"path": "", "bus": &"SFX", "volume_db": -2.5, "pitch_min": 0.98, "pitch_max": 1.04, "cooldown": 0.08, "priority": 6, "max_polyphony": 2},
	&"pickup_ammo": {"path": "", "bus": &"SFX", "volume_db": -3.0, "pitch_min": 0.96, "pitch_max": 1.06, "cooldown": 0.08, "priority": 6, "max_polyphony": 2},
	&"pickup_energy": {"path": "", "bus": &"SFX", "volume_db": -2.5, "pitch_min": 0.98, "pitch_max": 1.06, "cooldown": 0.08, "priority": 6, "max_polyphony": 2},
	&"pickup_keycard": {"path": "", "bus": &"SFX", "volume_db": -1.5, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.2, "priority": 8, "max_polyphony": 1},
}

const UI_ENTRIES: Dictionary = {
	&"ui_focus": {"path": "", "bus": &"UI", "volume_db": -8.0, "pitch_min": 0.98, "pitch_max": 1.03, "cooldown": 0.05, "priority": 2, "max_polyphony": 2},
	&"ui_click": {"path": "", "bus": &"UI", "volume_db": -4.0, "pitch_min": 0.97, "pitch_max": 1.03, "cooldown": 0.05, "priority": 5, "max_polyphony": 2},
	&"ui_confirm": {"path": "", "bus": &"UI", "volume_db": -3.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.08, "priority": 6, "max_polyphony": 1},
	&"ui_back": {"path": "", "bus": &"UI", "volume_db": -4.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.08, "priority": 6, "max_polyphony": 1},
	&"ui_pause": {"path": "", "bus": &"UI", "volume_db": -3.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.15, "priority": 8, "max_polyphony": 1},
	&"ui_resume": {"path": "", "bus": &"UI", "volume_db": -3.0, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.15, "priority": 8, "max_polyphony": 1},
	&"ui_error": {"path": "", "bus": &"UI", "volume_db": -3.5, "pitch_min": 1.0, "pitch_max": 1.0, "cooldown": 0.12, "priority": 7, "max_polyphony": 1},
}

var _stream_cache: Dictionary = {}
var _last_variation_idx: Dictionary = {}
var _variant_paths_cache: Dictionary = {}
var _missing_paths: Dictionary = {}
var _cache_hits: int = 0
var _cache_misses: int = 0


func canonical_sfx_id(sound_id: StringName) -> StringName:
	return SFX_ALIASES.get(sound_id, sound_id)


func get_music_entry(state_or_id: Variant) -> Dictionary:
	if state_or_id is int:
		return MUSIC_TRACKS.get(int(state_or_id), {})
	var target_id: StringName = StringName(str(state_or_id))
	for state_key in MUSIC_TRACKS.keys():
		var entry: Dictionary = MUSIC_TRACKS[state_key]
		if entry.get("id", &"") == target_id:
			return entry
	return {}


func find_music_state_by_id(track_id: StringName) -> MusicState:
	for state_key in MUSIC_TRACKS.keys():
		var entry: Dictionary = MUSIC_TRACKS[state_key]
		if entry.get("id", &"") == track_id:
			return state_key as MusicState
	return MusicState.NONE


func get_ambience_entry(ambience_id: StringName) -> Dictionary:
	return AMBIENCE_TRACKS.get(ambience_id, {})


func get_sfx_entry(sound_id: StringName) -> Dictionary:
	var canonical_id: StringName = canonical_sfx_id(sound_id)
	return SFX_ENTRIES.get(canonical_id, {})


func get_ui_entry(sound_id: StringName) -> Dictionary:
	return UI_ENTRIES.get(sound_id, {})


func _collect_valid_paths(entry: Dictionary) -> Array[String]:
	var valid: Array[String] = []
	var paths_var: Variant = entry.get("paths", null)
	if paths_var is Array:
		for raw in paths_var:
			var p: String = str(raw)
			if not p.is_empty() and not _missing_paths.has(p):
				if _stream_cache.has(p) or ResourceLoader.exists(p):
					valid.append(p)
				else:
					_missing_paths[p] = true
	var single_path: String = str(entry.get("path", ""))
	if not single_path.is_empty() and not (single_path in valid) and not _missing_paths.has(single_path):
		if _stream_cache.has(single_path) or ResourceLoader.exists(single_path):
			valid.append(single_path)
		else:
			_missing_paths[single_path] = true
	return valid


func _get_cached_candidates(entry: Dictionary, cache_key: StringName) -> Array[String]:
	if cache_key != &"" and _variant_paths_cache.has(cache_key):
		return _variant_paths_cache[cache_key] as Array[String]
	var valid: Array[String] = _collect_valid_paths(entry)
	if cache_key != &"":
		_variant_paths_cache[cache_key] = valid
	return valid


func has_audio_file(entry: Dictionary, cache_key: StringName = &"") -> bool:
	if not entry.has("paths"):
		var sp: String = str(entry.get("path", ""))
		if sp.is_empty() or _missing_paths.has(sp):
			return false
		if _stream_cache.has(sp):
			return true
		if ResourceLoader.exists(sp):
			return true
		_missing_paths[sp] = true
		return false
	return not _get_cached_candidates(entry, cache_key).is_empty()


func resolve_stream(
	entry: Dictionary,
	variation_rng: RandomNumberGenerator = null,
	cache_key: StringName = &""
) -> AudioStream:
	var path: String = ""
	if not entry.has("paths"):
		path = str(entry.get("path", ""))
		if path.is_empty() or _missing_paths.has(path):
			return null
	else:
		var candidates: Array[String] = _get_cached_candidates(entry, cache_key)
		if candidates.is_empty():
			return null
		var chosen_idx: int = 0
		if candidates.size() > 1:
			var prev_idx: int = int(_last_variation_idx.get(cache_key, -1))
			chosen_idx = variation_rng.randi_range(0, candidates.size() - 1) if variation_rng != null else randi_range(0, candidates.size() - 1)
			if chosen_idx == prev_idx:
				chosen_idx = (chosen_idx + 1) % candidates.size()
			if cache_key != &"":
				_last_variation_idx[cache_key] = chosen_idx
		path = candidates[chosen_idx]

	if _stream_cache.has(path):
		var cached: Variant = _stream_cache[path]
		if cached is AudioStream:
			_cache_hits += 1
			return cached as AudioStream
	if not ResourceLoader.exists(path):
		_missing_paths[path] = true
		_cache_misses += 1
		return null
	_cache_misses += 1
	var loaded: Resource = ResourceLoader.load(path)
	if loaded is AudioStream:
		_stream_cache[path] = loaded
		return loaded as AudioStream
	_missing_paths[path] = true
	return null


func _is_common_audio_path(path: String) -> bool:
	return path.begins_with("res://assets/audio/sfx/player/") or path.begins_with("res://assets/audio/sfx/weapons/")


func release_stream_cache(keep_paths: Array[String] = [], preserve_common: bool = false) -> void:
	for key in _stream_cache.keys():
		var path_str: String = str(key)
		if path_str in keep_paths:
			continue
		if preserve_common and _is_common_audio_path(path_str):
			continue
		_stream_cache.erase(key)


func get_cache_stats() -> Dictionary:
	return {
		"entries": _stream_cache.size(),
		"hits": _cache_hits,
		"misses": _cache_misses,
		"variant_cached": _variant_paths_cache.size(),
	}
