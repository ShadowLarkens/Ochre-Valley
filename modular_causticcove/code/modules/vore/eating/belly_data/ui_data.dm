
/datum/belly_data/proc/get_ui_data(data_types)
	var/alist/data = alist()

	if(data_types & BELLYDATA_CONTROLS)
		var/list/addons = list()
		for(var/flag_name in GLOB.belly_mode_flag_list)
			UNTYPED_LIST_ADD(addons, list("label" = flag_name, "selection" = mode_flags & GLOB.belly_mode_flag_list[flag_name]))
		data += alist(
			"name" = name,
			"display_name" = display_name,
			"mode" = digest_mode,
			"item_mode" = item_digest_mode,
			"addons" = addons,
		)

	if(data_types & BELLYDATA_DESCRIPTIONS)
		data += alist(
			"verb" = vore_verb,
			"release_verb" = release_verb,
			"message_mode" = message_mode,
			"show_fullness_messages" = show_fullness_messages,
			"emote_time" = emote_time,
			"emote_active" = emote_active,
			"entrance_logs" = entrance_logs,
			"item_digest_logs" = item_digest_logs,
		)

	if(data_types & BELLYDATA_OPTIONS)
		data += alist(
			"can_taste" = can_taste,
			"is_feedable" = is_feedable,
			"nutrition_percent" = nutrition_percent,
			"digest_brute" = digest_brute,
			"digest_burn" = digest_burn,
			"digest_oxy" = digest_oxy,
			"digest_tox" = digest_tox,
			"digest_clone" = digest_clone,
			"digest_max" = digest_max,
			"bellytemperature" = bellytemperature,
			"temperature_damage" = temperature_damage,
			"bulge_size" = bulge_size,
			"shrink_grow_size" = shrink_grow_size,
			"contaminates" = contaminates,
			"egg_type" = egg_type,
			"egg_name" = egg_name,
			"egg_size" = egg_size,
			"recycling" = recycling,
			"storing_nutrition" = storing_nutrition,
			"selective_preference" = selective_preference,
			"save_digest_mode" = save_digest_mode,
			"eating_privacy_local" = eating_privacy_local,
			"vorespawn_blacklist" = vorespawn_blacklist,
			"vorespawn_whitelist" = vorespawn_whitelist,
			"vorespawn_absorbed" = (global_flag_check(vorespawn_absorbed, VS_FLAG_ABSORB_YES) + global_flag_check(vorespawn_absorbed, VS_FLAG_ABSORB_PREY)),
			"private_struggle" = private_struggle,
			"absorbedrename_enabled" = absorbedrename_enabled,
			"absorbedrename_name" = absorbedrename_name,
			"contaminate_flavor" = contamination_flavor,
			"contaminate_color" = contamination_color,
		)

	if(data_types & BELLYDATA_SOUNDS)
		data += alist(
			"is_wet" = is_wet,
			"wet_loop" = wet_loop,
			"fancy" = fancy_vore,
			"sound" = vore_sound,
			"release_sound" = release_sound,
			"sound_volume" = sound_volume,
			"noise_freq" = noise_freq,
		)

	if(data_types & BELLYDATA_VISUALS)
		data += alist(
			"belly_fullscreen" = belly_fullscreen,
			"colorization_enabled" = colorization_enabled,
			"belly_fullscreen_color" = belly_fullscreen_color,
			"belly_fullscreen_color2" = belly_fullscreen_color2,
			"belly_fullscreen_color3" = belly_fullscreen_color3,
			"belly_fullscreen_color4" = belly_fullscreen_color4,
			"belly_fullscreen_alpha" = belly_fullscreen_alpha,
			"disable_hud" = disable_hud,
		)

	if(data_types & BELLYDATA_INTERACTIONS)
		data["graph_pos"] = list(graph_pos_x, graph_pos_y)

		var/alist/interactions = alist(
			"escapable" = escapable,
			"escapechance" = escapechance,
			"escapechance_absorbed" = escapechance_absorbed,
			"escapetime" = escapetime,
			"transferchance" = transferchance,
			"transferlocation" = transferlocation,
			"transferchance_secondary" = transferchance_secondary,
			"transferlocation_secondary" = transferlocation_secondary,
			"absorbchance" = absorbchance,
			"digestchance" = digestchance,
			"belchchance" = belchchance,
		)
		data["interactions"] = interactions

		// Autotransfer stuff
		var/alist/autotransfer = alist(
			"autotransfer_enabled" = autotransfer_enabled,
			"autotransferwait" = autotransferwait,
			"autotransfer_min_amount" = autotransfer_min_amount,
			"autotransfer_max_amount" = autotransfer_max_amount,
			"primary_transfer" = null,
			"secondary_transfer" = null,
		)

		// Calculate flags to readable names
		var/list/at_whitelist = list()
		var/list/at_secondary_whitelist = list()
		var/list/at_blacklist = list()
		var/list/at_secondary_blacklist = list()
		for(var/flag_name in GLOB.belly_autotransfer_flags_list)
			UNTYPED_LIST_ADD(at_whitelist, list("label" = flag_name, "selection" = autotransfer_whitelist & GLOB.belly_autotransfer_flags_list[flag_name]))
			UNTYPED_LIST_ADD(at_blacklist, list("label" = flag_name, "selection" = autotransfer_blacklist & GLOB.belly_autotransfer_flags_list[flag_name]))
			UNTYPED_LIST_ADD(at_secondary_whitelist, list("label" = flag_name, "selection" = autotransfer_secondary_whitelist & GLOB.belly_autotransfer_flags_list[flag_name]))
			UNTYPED_LIST_ADD(at_secondary_blacklist, list("label" = flag_name, "selection" = autotransfer_secondary_blacklist & GLOB.belly_autotransfer_flags_list[flag_name]))

		var/list/at_whitelist_items = list()
		var/list/at_blacklist_items = list()
		var/list/at_secondary_whitelist_items = list()
		var/list/at_secondary_blacklist_items = list()
		for(var/flag_name in GLOB.belly_autotransfer_flags_list_items)
			UNTYPED_LIST_ADD(at_whitelist_items, list("label" = flag_name, "selection" = autotransfer_whitelist_items & GLOB.belly_autotransfer_flags_list_items[flag_name]))
			UNTYPED_LIST_ADD(at_blacklist_items, list("label" = flag_name, "selection" = autotransfer_blacklist_items & GLOB.belly_autotransfer_flags_list_items[flag_name]))
			UNTYPED_LIST_ADD(at_secondary_whitelist_items, list("label" = flag_name, "selection" = autotransfer_secondary_whitelist_items & GLOB.belly_autotransfer_flags_list_items[flag_name]))
			UNTYPED_LIST_ADD(at_secondary_blacklist_items, list("label" = flag_name, "selection" = autotransfer_secondary_blacklist_items & GLOB.belly_autotransfer_flags_list_items[flag_name]))

		// Primary
		autotransfer["primary_transfer"] = alist(
			"autotransferchance" = autotransferchance,
			"autotransferlocation" = autotransferlocation,
			"autotransferextralocation" = autotransferextralocation,
			"autotransfer_whitelist" = at_whitelist,
			"autotransfer_blacklist" = at_blacklist,
			"autotransfer_whitelist_items" = at_whitelist_items,
			"autotransfer_blacklist_items" = at_blacklist_items
		)

		// Secondary
		autotransfer["secondary_transfer"] = alist(
			"autotransferchance" = autotransferchance_secondary,
			"autotransferlocation" = autotransferlocation_secondary,
			"autotransferextralocation" = autotransferextralocation_secondary,
			"autotransfer_whitelist" = at_secondary_whitelist,
			"autotransfer_blacklist" = at_secondary_blacklist,
			"autotransfer_whitelist_items" = at_secondary_whitelist_items,
			"autotransfer_blacklist_items" = at_secondary_blacklist_items
		)

		data["autotransfer"] = autotransfer

	return data
