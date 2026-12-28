//
// Belly Export Panel
//

/datum/vore_look/export_panel/proc/open_export_panel(mob/user)
	ui_interact(user)

/datum/vore_look/export_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "VorePanelExport", "Vore Export Panel")
		ui.open()
		ui.set_autoupdate(FALSE)

/datum/vore_look/export_panel/ui_data(mob/user)
	var/list/data = list()
	var/mob/living/host = user

	data["db_version"] = "0.4"
	data["db_repo"] = "ochrevalley"
	data["mob_name"] = host.real_name

	// Only presets are exported. Live bellies are never written anywhere unless saved into a preset first
	var/list/presets = list()
	var/list/entries = read_vore_presets(user.ckey)
	for(var/key in entries)
		var/list/entry = entries[key]
		if(!istype(entry))
			continue
		var/list/bellies = list()
		for(var/belly_file in entry["bellies"])
			if(!istext(belly_file))
				continue
			var/datum/belly_data/bd = new()
			if(bd.load_from_file(get_vore_belly_directory(user.ckey), belly_file))
				UNTYPED_LIST_ADD(bellies, export_belly(bd))
			qdel(bd)
		UNTYPED_LIST_ADD(presets, list(
			"name" = entry["name"],
			"icon" = entry["icon"],
			"slots" = entry["slots"],
			"bellies" = bellies,
		))
	data["presets"] = presets

	return data

/datum/vore_look/export_panel/proc/export_belly(datum/belly_data/bd)
	var/list/belly_data = list()

	// General Information
	belly_data["name"] = bd.name
	belly_data["desc"] = bd.desc
	belly_data["display_name"] = bd.display_name
	belly_data["absorbed_desc"] = bd.absorbed_desc
	belly_data["vore_verb"] = bd.vore_verb
	belly_data["release_verb"] = bd.release_verb

	// Controls
	belly_data["drainmode"] = bd.drainmode
	belly_data["belly_mob_mult"] = bd.belly_mob_mult
	belly_data["belly_item_mult"] = bd.belly_item_mult
	belly_data["belly_overall_mult"] = bd.belly_overall_mult
	belly_data["mode"] = bd.digest_mode
	var/list/addons = list()
	for(var/flag_name in GLOB.belly_mode_flag_list)
		if(bd.mode_flags & GLOB.belly_mode_flag_list[flag_name])
			addons.Add(flag_name)
	belly_data["addons"] = addons
	belly_data["item_mode"] = bd.item_digest_mode
	belly_data["message_mode"] = bd.message_mode

	// Messages
	belly_data["struggle_messages_outside"] = list()
	for(var/msg in bd.struggle_messages_outside)
		belly_data["struggle_messages_outside"] += msg

	belly_data["struggle_messages_inside"] = list()
	for(var/msg in bd.struggle_messages_inside)
		belly_data["struggle_messages_inside"] += msg

	belly_data["absorbed_struggle_messages_outside"] = list()
	for(var/msg in bd.absorbed_struggle_messages_outside)
		belly_data["absorbed_struggle_messages_outside"] += msg

	belly_data["absorbed_struggle_messages_inside"] = list()
	for(var/msg in bd.absorbed_struggle_messages_inside)
		belly_data["absorbed_struggle_messages_inside"] += msg

	belly_data["escape_attempt_messages_owner"] = list()
	for(var/msg in bd.escape_attempt_messages_owner)
		belly_data["escape_attempt_messages_owner"] += msg

	belly_data["escape_attempt_messages_prey"] = list()
	for(var/msg in bd.escape_attempt_messages_prey)
		belly_data["escape_attempt_messages_prey"] += msg

	belly_data["escape_messages_owner"] = list()
	for(var/msg in bd.escape_messages_owner)
		belly_data["escape_messages_owner"] += msg

	belly_data["escape_messages_prey"] = list()
	for(var/msg in bd.escape_messages_prey)
		belly_data["escape_messages_prey"] += msg

	belly_data["escape_messages_outside"] = list()
	for(var/msg in bd.escape_messages_outside)
		belly_data["escape_messages_outside"] += msg

	belly_data["escape_item_messages_owner"] = list()
	for(var/msg in bd.escape_item_messages_owner)
		belly_data["escape_item_messages_owner"] += msg

	belly_data["escape_item_messages_prey"] = list()
	for(var/msg in bd.escape_item_messages_prey)
		belly_data["escape_item_messages_prey"] += msg

	belly_data["escape_item_messages_outside"] = list()
	for(var/msg in bd.escape_item_messages_outside)
		belly_data["escape_item_messages_outside"] += msg

	belly_data["escape_fail_messages_owner"] = list()
	for(var/msg in bd.escape_fail_messages_owner)
		belly_data["escape_fail_messages_owner"] += msg

	belly_data["escape_fail_messages_prey"] = list()
	for(var/msg in bd.escape_fail_messages_prey)
		belly_data["escape_fail_messages_prey"] += msg

	belly_data["escape_attempt_absorbed_messages_owner"] = list()
	for(var/msg in bd.escape_attempt_absorbed_messages_owner)
		belly_data["escape_attempt_absorbed_messages_owner"] += msg

	belly_data["escape_attempt_absorbed_messages_prey"] = list()
	for(var/msg in bd.escape_attempt_absorbed_messages_prey)
		belly_data["escape_attempt_absorbed_messages_prey"] += msg

	belly_data["escape_absorbed_messages_owner"] = list()
	for(var/msg in bd.escape_absorbed_messages_owner)
		belly_data["escape_absorbed_messages_owner"] += msg

	belly_data["escape_absorbed_messages_prey"] = list()
	for(var/msg in bd.escape_absorbed_messages_prey)
		belly_data["escape_absorbed_messages_prey"] += msg

	belly_data["escape_absorbed_messages_outside"] = list()
	for(var/msg in bd.escape_absorbed_messages_outside)
		belly_data["escape_absorbed_messages_outside"] += msg

	belly_data["escape_fail_absorbed_messages_owner"] = list()
	for(var/msg in bd.escape_fail_absorbed_messages_owner)
		belly_data["escape_fail_absorbed_messages_owner"] += msg

	belly_data["escape_fail_absorbed_messages_prey"] = list()
	for(var/msg in bd.escape_fail_absorbed_messages_prey)
		belly_data["escape_fail_absorbed_messages_prey"] += msg

	belly_data["primary_transfer_messages_owner"] = list()
	for(var/msg in bd.primary_transfer_messages_owner)
		belly_data["primary_transfer_messages_owner"] += msg

	belly_data["primary_transfer_messages_prey"] = list()
	for(var/msg in bd.primary_transfer_messages_prey)
		belly_data["primary_transfer_messages_prey"] += msg

	belly_data["secondary_transfer_messages_owner"] = list()
	for(var/msg in bd.secondary_transfer_messages_owner)
		belly_data["secondary_transfer_messages_owner"] += msg

	belly_data["secondary_transfer_messages_prey"] = list()
	for(var/msg in bd.secondary_transfer_messages_prey)
		belly_data["secondary_transfer_messages_prey"] += msg

	belly_data["primary_autotransfer_messages_owner"] = list()
	for(var/msg in bd.primary_autotransfer_messages_owner)
		belly_data["primary_autotransfer_messages_owner"] += msg

	belly_data["primary_autotransfer_messages_prey"] = list()
	for(var/msg in bd.primary_autotransfer_messages_prey)
		belly_data["primary_autotransfer_messages_prey"] += msg

	belly_data["secondary_autotransfer_messages_owner"] = list()
	for(var/msg in bd.secondary_autotransfer_messages_owner)
		belly_data["secondary_autotransfer_messages_owner"] += msg

	belly_data["secondary_autotransfer_messages_prey"] = list()
	for(var/msg in bd.secondary_autotransfer_messages_prey)
		belly_data["secondary_autotransfer_messages_prey"] += msg

	belly_data["digest_chance_messages_owner"] = list()
	for(var/msg in bd.digest_chance_messages_owner)
		belly_data["digest_chance_messages_owner"] += msg

	belly_data["digest_chance_messages_prey"] = list()
	for(var/msg in bd.digest_chance_messages_prey)
		belly_data["digest_chance_messages_prey"] += msg

	belly_data["absorb_chance_messages_owner"] = list()
	for(var/msg in bd.absorb_chance_messages_owner)
		belly_data["absorb_chance_messages_owner"] += msg

	belly_data["absorb_chance_messages_prey"] = list()
	for(var/msg in bd.absorb_chance_messages_prey)
		belly_data["absorb_chance_messages_prey"] += msg

	belly_data["digest_messages_owner"] = list()
	for(var/msg in bd.digest_messages_owner)
		belly_data["digest_messages_owner"] += msg

	belly_data["digest_messages_prey"] = list()
	for(var/msg in bd.digest_messages_prey)
		belly_data["digest_messages_prey"] += msg

	belly_data["absorb_messages_owner"] = list()
	for(var/msg in bd.absorb_messages_owner)
		belly_data["absorb_messages_owner"] += msg

	belly_data["absorb_messages_prey"] = list()
	for(var/msg in bd.absorb_messages_prey)
		belly_data["absorb_messages_prey"] += msg

	belly_data["unabsorb_messages_owner"] = list()
	for(var/msg in bd.unabsorb_messages_owner)
		belly_data["unabsorb_messages_owner"] += msg

	belly_data["unabsorb_messages_prey"] = list()
	for(var/msg in bd.unabsorb_messages_prey)
		belly_data["unabsorb_messages_prey"] += msg

	belly_data["examine_messages"] = list()
	for(var/msg in bd.examine_messages)
		belly_data["examine_messages"] += msg

	belly_data["examine_messages_absorbed"] = list()
	for(var/msg in bd.examine_messages_absorbed)
		belly_data["examine_messages_absorbed"] += msg

	belly_data["trash_eater_in"] = list()
	for(var/msg in bd.trash_eater_in)
		belly_data["trash_eater_in"] += msg

	belly_data["trash_eater_out"] = list()
	for(var/msg in bd.trash_eater_out)
		belly_data["trash_eater_out"] += msg

	// I will use this first before the code above gets fixed
	belly_data["emotes_digest"] = list()
	for(var/msg in bd.emote_lists[DM_DIGEST])
		belly_data["emotes_digest"] += msg

	belly_data["emotes_hold"] = list()
	for(var/msg in bd.emote_lists[DM_HOLD])
		belly_data["emotes_hold"] += msg

	belly_data["emotes_holdabsorbed"] = list()
	for(var/msg in bd.emote_lists[DM_HOLD_ABSORBED])
		belly_data["emotes_holdabsorbed"] += msg

	belly_data["emotes_absorb"] = list()
	for(var/msg in bd.emote_lists[DM_ABSORB])
		belly_data["emotes_absorb"] += msg

	belly_data["emotes_heal"] = list()
	for(var/msg in bd.emote_lists[DM_HEAL])
		belly_data["emotes_heal"] += msg

	belly_data["emotes_drain"] = list()
	for(var/msg in bd.emote_lists[DM_DRAIN])
		belly_data["emotes_drain"] += msg

	belly_data["emotes_steal"] = list()
	for(var/msg in bd.emote_lists[DM_SIZE_STEAL])
		belly_data["emotes_steal"] += msg

	belly_data["emotes_egg"] = list()
	for(var/msg in bd.emote_lists[DM_EGG])
		belly_data["emotes_egg"] += msg

	belly_data["emotes_shrink"] = list()
	for(var/msg in bd.emote_lists[DM_SHRINK])
		belly_data["emotes_shrink"] += msg

	belly_data["emotes_grow"] = list()
	for(var/msg in bd.emote_lists[DM_GROW])
		belly_data["emotes_grow"] += msg

	belly_data["emotes_unabsorb"] = list()
	for(var/msg in bd.emote_lists[DM_UNABSORB])
		belly_data["emotes_unabsorb"] += msg

	belly_data["displayed_message_flags"] = bd.displayed_message_flags

	// Options
	belly_data["digest_brute"] = bd.digest_brute
	belly_data["digest_burn"] = bd.digest_burn
	belly_data["digest_oxy"] = bd.digest_oxy
	belly_data["digest_tox"] = bd.digest_tox
	belly_data["digest_clone"] = bd.digest_clone

	belly_data["bellytemperature"] = bd.bellytemperature
	belly_data["temperature_damage"] = bd.temperature_damage

	belly_data["can_taste"] = bd.can_taste
	belly_data["is_feedable"] = bd.is_feedable
	belly_data["contaminates"] = bd.contaminates
	belly_data["contamination_flavor"] = bd.contamination_flavor
	belly_data["contamination_color"] = bd.contamination_color
	belly_data["nutrition_percent"] = bd.nutrition_percent
	belly_data["bulge_size"] = bd.bulge_size
	belly_data["display_absorbed_examine"] = bd.display_absorbed_examine
	belly_data["save_digest_mode"] = bd.save_digest_mode
	belly_data["emote_active"] = bd.emote_active
	belly_data["emote_time"] = bd.emote_time
	belly_data["shrink_grow_size"] = bd.shrink_grow_size
	belly_data["vorespawn_blacklist"] = bd.vorespawn_blacklist
	belly_data["vorespawn_whitelist"] = bd.vorespawn_whitelist
	belly_data["vorespawn_absorbed"] = bd.vorespawn_absorbed
	belly_data["egg_type"] = bd.egg_type
	belly_data["egg_name"] = bd.egg_name
	belly_data["egg_size"] = bd.egg_size
	belly_data["selective_preference"] = bd.selective_preference
	belly_data["recycling"] = bd.recycling
	belly_data["storing_nutrition"] = bd.storing_nutrition
	belly_data["entrance_logs"] = bd.entrance_logs
	belly_data["item_digest_logs"] = bd.item_digest_logs
	belly_data["hidden_by_armor"] = bd.hidden_by_armor //OV ADD
	belly_data["eating_privacy_local"] = bd.eating_privacy_local
	belly_data["private_struggle"] = bd.private_struggle
	belly_data["absorbedrename_enabled"] = bd.absorbedrename_enabled
	belly_data["absorbedrename_name"] = bd.absorbedrename_name

	// Sounds
	belly_data["is_wet"] = bd.is_wet
	belly_data["wet_loop"] = bd.wet_loop
	belly_data["fancy_vore"] = bd.fancy_vore
	belly_data["vore_sound"] = bd.vore_sound
	belly_data["release_sound"] = bd.release_sound
	belly_data["sound_volume"] = bd.sound_volume
	belly_data["noise_freq"] = bd.noise_freq

	// Visuals (Belly Fullscreens Preview and Coloring)
	belly_data["belly_fullscreen_color"] = bd.belly_fullscreen_color
	belly_data["belly_fullscreen_color2"] = bd.belly_fullscreen_color2
	belly_data["belly_fullscreen_color3"] = bd.belly_fullscreen_color3
	belly_data["belly_fullscreen_color4"] = bd.belly_fullscreen_color4
	belly_data["belly_fullscreen_alpha"] = bd.belly_fullscreen_alpha
	belly_data["colorization_enabled"] = bd.colorization_enabled

	// Visuals (Vore FX)
	belly_data["disable_hud"] = bd.disable_hud
	belly_data["belly_fullscreen"] = bd.belly_fullscreen

	// Interactions
	belly_data["escapable"] = bd.escapable

	belly_data["escapechance"] = bd.escapechance
	belly_data["escapechance_absorbed"] = bd.escapechance_absorbed
	belly_data["escapetime"] = bd.escapetime/10

	belly_data["belchchance"] = bd.belchchance

	belly_data["transferchance"] = bd.transferchance
	belly_data["transferlocation"] = bd.transferlocation

	belly_data["transferchance_secondary"] = bd.transferchance_secondary
	belly_data["transferlocation_secondary"] = bd.transferlocation_secondary

	belly_data["absorbchance"] = bd.absorbchance
	belly_data["digestchance"] = bd.digestchance

	// Interactions (Auto-Transfer)
	belly_data["autotransferchance"] = bd.autotransferchance
	belly_data["autotransferwait"] = bd.autotransferwait/10
	belly_data["autotransferlocation"] = bd.autotransferlocation
	belly_data["autotransferextralocation"] = bd.autotransferextralocation
	belly_data["autotransfer_enabled"] = bd.autotransfer_enabled
	belly_data["autotransferchance_secondary"] = bd.autotransferchance_secondary
	belly_data["autotransferlocation_secondary"] = bd.autotransferlocation_secondary
	belly_data["autotransferextralocation_secondary"] = bd.autotransferextralocation_secondary
	belly_data["autotransfer_min_amount"] = bd.autotransfer_min_amount
	belly_data["autotransfer_max_amount"] = bd.autotransfer_max_amount
	var/list/at_whitelist = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list)
		if(bd.autotransfer_whitelist & GLOB.belly_autotransfer_flags_list[flag_name])
			at_whitelist.Add(flag_name)
	belly_data["autotransfer_whitelist"] = at_whitelist
	var/list/at_blacklist = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list)
		if(bd.autotransfer_blacklist & GLOB.belly_autotransfer_flags_list[flag_name])
			at_blacklist.Add(flag_name)
	belly_data["autotransfer_blacklist"] = at_blacklist
	var/list/at_whitelist_items = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list_items)
		if(bd.autotransfer_whitelist_items & GLOB.belly_autotransfer_flags_list_items[flag_name])
			at_whitelist_items.Add(flag_name)
	belly_data["autotransfer_whitelist_items"] = at_whitelist_items
	var/list/at_blacklist_items = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list_items)
		if(bd.autotransfer_blacklist_items & GLOB.belly_autotransfer_flags_list_items[flag_name])
			at_blacklist_items.Add(flag_name)
	belly_data["autotransfer_blacklist_items"] = at_blacklist_items
	var/list/at_secondary_whitelist = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list)
		if(bd.autotransfer_secondary_whitelist & GLOB.belly_autotransfer_flags_list[flag_name])
			at_secondary_whitelist.Add(flag_name)
	belly_data["autotransfer_secondary_whitelist"] = at_secondary_whitelist
	var/list/at_secondary_blacklist = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list)
		if(bd.autotransfer_secondary_blacklist & GLOB.belly_autotransfer_flags_list[flag_name])
			at_secondary_blacklist.Add(flag_name)
	belly_data["autotransfer_secondary_blacklist"] = at_secondary_blacklist
	var/list/at_secondary_whitelist_items = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list_items)
		if(bd.autotransfer_secondary_whitelist_items & GLOB.belly_autotransfer_flags_list_items[flag_name])
			at_secondary_whitelist_items.Add(flag_name)
	belly_data["autotransfer_secondary_whitelist_items"] = at_secondary_whitelist_items
	var/list/at_secondary_blacklist_items = list()
	for(var/flag_name in GLOB.belly_autotransfer_flags_list_items)
		if(bd.autotransfer_secondary_blacklist_items & GLOB.belly_autotransfer_flags_list_items[flag_name])
			at_secondary_blacklist_items.Add(flag_name)
	belly_data["autotransfer_secondary_blacklist_items"] = at_secondary_blacklist_items

	// Liquid Options
	belly_data["show_liquids"] = bd.show_liquids
	belly_data["reagentbellymode"] = bd.reagentbellymode
	belly_data["reagent_gen_cost_limit"] = bd.reagent_gen_cost_limit
	belly_data["reagent_chosen"] = bd.reagentid
	belly_data["reagent_name"] = bd.reagent_name
	belly_data["reagent_transfer_verb"] = bd.reagent_transfer_verb
	belly_data["gen_time_display"] = bd.gen_time_display
	belly_data["custom_max_volume"] = bd.custom_max_volume
	belly_data["vorefootsteps_sounds"] = bd.vorefootsteps_sounds
	belly_data["liquid_overlay"] = bd.liquid_overlay
	belly_data["max_liquid_level"] = bd.max_liquid_level
	belly_data["reagent_touches"] = bd.reagent_touches
	belly_data["mush_overlay"] = bd.mush_overlay
	belly_data["mush_color"] = bd.mush_color
	belly_data["mush_alpha"] = bd.mush_alpha
	belly_data["max_mush"] = bd.max_mush
	belly_data["min_mush"] = bd.min_mush
	belly_data["item_mush_val"] = bd.item_mush_val
	belly_data["custom_reagentcolor"] = bd.custom_reagentcolor
	belly_data["custom_reagentalpha"] = bd.custom_reagentalpha
	belly_data["metabolism_overlay"] = bd.metabolism_overlay
	belly_data["metabolism_mush_ratio"] = bd.metabolism_mush_ratio
	belly_data["max_ingested"] = bd.max_ingested
	belly_data["custom_ingested_color"] = bd.custom_ingested_color
	belly_data["custom_ingested_alpha"] = bd.custom_ingested_alpha

	var/list/reagent_flags = list()
	for(var/flag_name in GLOB.belly_reagent_mode_flag_list)
		if(bd.reagent_mode_flags & GLOB.belly_reagent_mode_flag_list[flag_name])
			reagent_flags.Add(flag_name)
	belly_data["reagent_mode_flag_list"] = reagent_flags

	// Liquid Messages
	belly_data["show_fullness_messages"] = bd.show_fullness_messages
	belly_data["liquid_fullness1_messages"] = bd.liquid_fullness1_messages
	belly_data["liquid_fullness2_messages"] = bd.liquid_fullness2_messages
	belly_data["liquid_fullness3_messages"] = bd.liquid_fullness3_messages
	belly_data["liquid_fullness4_messages"] = bd.liquid_fullness4_messages
	belly_data["liquid_fullness5_messages"] = bd.liquid_fullness5_messages

	belly_data["fullness1_messages"] = list()
	for(var/msg in bd.fullness1_messages)
		belly_data["fullness1_messages"] += msg

	belly_data["fullness2_messages"] = list()
	for(var/msg in bd.fullness2_messages)
		belly_data["fullness2_messages"] += msg

	belly_data["fullness3_messages"] = list()
	for(var/msg in bd.fullness3_messages)
		belly_data["fullness3_messages"] += msg

	belly_data["fullness4_messages"] = list()
	for(var/msg in bd.fullness4_messages)
		belly_data["fullness4_messages"] += msg

	belly_data["fullness5_messages"] = list()
	for(var/msg in bd.fullness5_messages)
		belly_data["fullness5_messages"] += msg

	return belly_data
