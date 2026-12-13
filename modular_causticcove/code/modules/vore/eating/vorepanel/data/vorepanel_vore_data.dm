#define CONTROL_TAB 0
#define DESCRIPTIONS_TAB 1
#define OPTIONS_TAB 2
#define SOUNDS_TAB 3
#define VISUALS_TAB 4
#define INTERACTIONS_TAB 5
#define CONTENTS_TAB 6
#define LIQUID_OPTIONS_TAB 7

/datum/vore_look/proc/get_vorebellies(mob/owner, interaction_data = FALSE)
	var/list/our_bellies = list()
	for(var/obj/belly/B as anything in owner.vore_organs)
		var/list/belly_data = list()
		belly_data += list(
			"name" = B.belly_data.name,
			"display_name" = B.belly_data.display_name,
			"ref" = "\ref[B]",
			"active" = (B == owner.vore_selected),
			"selected" = (B == selected_belly),
			"digest_mode" = B.belly_data.digest_mode,
			"contents" = LAZYLEN(B.contents),
			"interactions" = interaction_data ? B.belly_data.get_ui_data(BELLYDATA_INTERACTIONS) : null
		)
		UNTYPED_LIST_ADD(our_bellies, belly_data)
	return our_bellies

/datum/vore_look/proc/get_inside_data(mob/owner)
	var/atom/hostloc = owner.loc
	// Allow VorePanel to show pred belly details even while indirectly inside
	if(isliving(owner))
		var/mob/living/H = owner
		hostloc = H.surrounding_belly()
	if(!isbelly(hostloc))
		return list()

	var/list/inside = list()
	var/obj/belly/inside_belly = hostloc
	var/mob/living/pred = inside_belly.owner

	var/inside_desc = "No description."
	if(owner.absorbed && inside_belly.belly_data.absorbed_desc)
		inside_desc = inside_belly.belly_data.absorbed_desc
	else if(inside_belly.belly_data.desc)
		inside_desc = inside_belly.belly_data.desc

	if(inside_desc != "No description.")
		inside_desc = inside_belly.belly_format_string(inside_desc, owner, use_first_only = TRUE)

	inside = list(
		"absorbed" = owner.absorbed,
		"belly_name" = inside_belly.belly_data.name,
		"belly_mode" = inside_belly.belly_data.digest_mode,
		"desc" = inside_desc,
		"pred" = pred,
		"ref" = "\ref[inside_belly]",
		"liq_lvl" = inside_belly.reagents.total_volume,
		"liq_reagent_type" = inside_belly.belly_data.reagentid,
		"liuq_name" = inside_belly.belly_data.reagent_name,
	)

	var/list/inside_contents = list()
	for(var/atom/movable/O in inside_belly)
		if(O == owner)
			continue
		var/our_type
		if(isliving(O))
			our_type = "Living"
		else if(isitem(O))
			our_type = "Item"

		var/list/info = list(
			"name" = "[O]",
			"absorbed" = FALSE,
			"stat" = 0,
			"ref" = "\ref[O]",
			"outside" = FALSE,
			"our_type" = our_type
		)
		if(show_pictures) //disables icon mode
			if(inside_belly.contents.len <= max_icon_content)
				icon_overflow = FALSE
				info["icon"] = "\ref[O]"
			else
				icon_overflow = TRUE
		if(isliving(O))
			var/mob/living/M = O
			info["stat"] = M.stat
			if(M.absorbed)
				info["absorbed"] = TRUE
		UNTYPED_LIST_ADD(inside_contents, info)
	inside["contents"] = inside_contents
	return inside

/datum/vore_look/proc/get_prey_abilities(mob/owner, obj/belly/inside_belly)
	if(!istype(inside_belly))
		return null

	var/list/abilities = list()
	if(inside_belly.belly_data.mode_flags & DM_FLAG_ABSORBEDVORE)
		UNTYPED_LIST_ADD(abilities, list("name" = "devour_as_absorbed", "available" = owner.absorbed))
	return abilities

/datum/vore_look/proc/get_intent_data(mob/owner, obj/belly/inside_belly)
	if(!isbelly(inside_belly))
		return null

	return list(
		"active" = inside_belly.belly_data.escapable == B_ESCAPABLE_INTENT,
		"current_intent" = owner.a_intent,
		"help" = !!inside_belly.belly_data.belchchance,
		"disarm" = (inside_belly.belly_data.transferchance && inside_belly.belly_data.transferlocation) || (inside_belly.belly_data.transferchance_secondary && inside_belly.belly_data.transferlocation_secondary),
		"grab" = (inside_belly.belly_data.absorbchance && inside_belly.belly_data.digest_mode != DM_ABSORB) || (inside_belly.belly_data.digestchance && inside_belly.belly_data.digest_mode != DM_DIGEST) || (inside_belly.belly_data.selectchance && inside_belly.belly_data.digest_mode != DM_SELECT),
		"harm" = !!inside_belly.belly_data.escapechance
	)

/datum/vore_look/proc/get_host_mobtype(mob/owner)
	var/list/host_mobtype = list(/*"is_cyborg" = FALSE, */"is_vore_simple_animal" = FALSE)
	/*if(isrobot(owner))
		host_mobtype["is_cyborg"] = TRUE */
	//if(istype(owner, /mob/living/simple_animal/vore))	//So far, this does nothing. But, creating this for future belly work
	//	host_mobtype["is_vore_simple_animal"] = TRUE
	return host_mobtype

/// Tab data for the belly the host has selected in the panel
/datum/vore_look/proc/get_selected_data()
	if(QDELETED(selected_belly) || selected_belly.owner != host)
		return null
	return get_belly_tab_data(selected_belly.belly_data, selected_belly)

/// Builds the "selected" UI data for the active vore sub tab.
/// live_belly is optional: without it (e.g. a preset belly) the contents and current reagents are empty.
/datum/vore_look/proc/get_belly_tab_data(datum/belly_data/belly_data, obj/belly/live_belly = null)
	var/digest_mode = belly_data.digest_mode

	var/list/selected_list = list(
						"belly_name" = belly_data.name,
						"display_name" = belly_data.display_name
						)
	switch(active_vore_tab)
		if(CONTROL_TAB)
			var/alist/belly_mode_data = belly_data.get_ui_data(BELLYDATA_CONTROLS)
			belly_mode_data += alist(
				"name_length" = BELLIES_NAME_MAX,
				"name_min" = BELLIES_NAME_MIN,
				"mode_options" = GLOB.belly_digest_modes,
				"item_mode_options" = GLOB.belly_item_digest_modes,
			)
			selected_list["belly_mode_data"] = belly_mode_data

		if(DESCRIPTIONS_TAB)
			// Compile our displayed options
			var/list/displayed_options = list(
				VPANEL_DESCRIPTION_TAB,
				VPANEL_EXAMINE_TAB,
				VPANEL_TRASH_EATER_TAB
			)
			if(belly_data.message_mode || belly_data.escapable)
				displayed_options += VPANEL_STRUGGLE_TAB
				displayed_options += VPANEL_ESCAPE_TAB
				displayed_options += VPANEL_ESCAPE_ABSORBED_TAB
			if(belly_data.message_mode || (belly_data.escapable && (belly_data.transferlocation || belly_data.transferlocation_secondary)) || belly_data.autotransfer_enabled && (belly_data.autotransferlocation || belly_data.autotransferlocation_secondary))
				displayed_options += VPANEL_TRANSFER_TAB
			if(belly_data.message_mode || belly_data.escapable && (belly_data.digestchance || belly_data.absorbchance))
				displayed_options += VPANEL_INTERACTION_TAB
			if(belly_data.message_mode || digest_mode == DM_DIGEST || digest_mode == DM_SELECT || digest_mode == DM_ABSORB || digest_mode == DM_UNABSORB)
				displayed_options += VPANEL_BELLYMODE_TAB
			if(belly_data.message_mode || belly_data.emote_active)
				displayed_options += VPANEL_IDLE_TAB
			if(belly_data.message_mode || belly_data.show_fullness_messages)
				displayed_options += VPANEL_LIQUIDS_TAB

			var/alist/belly_description_data = belly_data.get_ui_data(BELLYDATA_DESCRIPTIONS) + alist(
				"displayed_message_types" = compile_message_data(belly_data),
				"displayed_options" = displayed_options,
				"message_option" = message_option,
				"message_subtab" = message_subtab,
				"selected_message" = selected_message,
				"name_min" = BELLIES_NAME_MIN,
				"name_length" = BELLIES_NAME_MAX,
			)
			selected_list["belly_description_data"] = belly_description_data

		if(OPTIONS_TAB)
			var/total_digest_damage = belly_data.digest_brute + belly_data.digest_burn + belly_data.digest_oxy + belly_data.digest_tox + belly_data.digest_clone
			var/alist/belly_option_data = belly_data.get_ui_data(BELLYDATA_OPTIONS) + alist(
				"digest_free" = max(belly_data.digest_max - total_digest_damage, 0),
				"egg_types" = GLOB.global_vore_egg_types,
				"egg_name_length" = BELLIES_NAME_MAX,
				"absorbedrename_name_max" = BELLIES_NAME_MAX,
				"absorbedrename_name_min" = BELLIES_NAME_MIN,
				"drainmode" = belly_data.drainmode,
				"drainmode_options" = GLOB.belly_drainmodes,
				"contaminate_options" = GLOB.contamination_flavors,
				"contaminate_colors" = GLOB.contamination_colors
			)

			if(!belly_data.contaminates)
				belly_option_data -= list(
					"contaminate_flavor",
					"contaminate_options",
					"contaminate_color",
					"contaminate_colors",
				)

			selected_list["belly_option_data"] = belly_option_data

		if(SOUNDS_TAB)
			var/alist/belly_sound_data = belly_data.get_ui_data(BELLYDATA_SOUNDS) + alist(
				"min_voice_freq" = MIN_VOICE_FREQ,
				"max_voice_freq" = MAX_VOICE_FREQ,
				"vore_sound_list" = (belly_data.fancy_vore ? GLOB.fancy_vore_sounds : GLOB.classic_vore_sounds),
				"release_sound_list" = (belly_data.fancy_vore ? GLOB.fancy_release_sounds : GLOB.classic_release_sounds)
			)
			selected_list["belly_sound_data"] = belly_sound_data

		if(VISUALS_TAB)
			var/list/belly_fullscreens
			if(belly_data.colorization_enabled)
				belly_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore_list.dmi') //Makes any icons inside of here selectable.
			else
				belly_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore.dmi') //Non colorable

			var/alist/belly_visual_data = belly_data.get_ui_data(BELLYDATA_VISUALS) + alist(
				"possible_fullscreens" = belly_fullscreens,
			)
			selected_list["belly_visual_data"] = belly_visual_data

		if(INTERACTIONS_TAB)
			var/list/belly_interaction_data = list(
				"escapable" = belly_data.escapable,
				"interacts" = compile_interact_data(belly_data),
				"autotransfer_enabled" = belly_data.autotransfer_enabled,
				"autotransfer" = compile_autotransfer_data(belly_data)
			)
			selected_list["belly_interaction_data"] = belly_interaction_data

		if(LIQUID_OPTIONS_TAB)
			var/liq_gen_resources = 0
			/*if(isrobot(owner))
				var/mob/living/silicon/robot/robot_owner = owner
				if(robot_owner.cell)
					liq_gen_resources = robot_owner.cell.percent()*/
			if(isliving(host))
				var/mob/living/living_host = host
				liq_gen_resources = living_host.nutrition_percent()
			// liquid belly options
			var/list/belly_liquid_data = list(
				"show_liq" = belly_data.show_liquids,
				"liq_gen_resources" = liq_gen_resources,
				"liq_interacts" = compile_liquid_interact_data(belly_data, live_belly)
			)
			selected_list["belly_liquid_data"] = belly_liquid_data

	var/list/selected_contents
	var/total_content_count = 0
	for(var/O in live_belly)

		// Please don't pass the options as a list... let TGUI handle that
		var/our_type
		if(ishuman(O))
			our_type = "Human"

		else if(isobserver(O))
			our_type = "Obeserver"

		else if(isliving(O))
			var/mob/living/datarget = O
			if(datarget.client)
				our_type = "LivingC"
			else
				our_type = "Living"

		total_content_count++
		if(active_vore_tab == CONTENTS_TAB)
			var/list/info = list(
				"name" = "[O]",
				"absorbed" = FALSE,
				"stat" = 0,
				"ref" = "\ref[O]",
				"outside" = TRUE,
				"our_type" = our_type
			)
			if(show_pictures) //disables icon mode
				if(live_belly.contents.len <= max_icon_content)
					icon_overflow = FALSE
					info["icon"] = "\ref[O]"
				else
					icon_overflow = TRUE

			if(isliving(O))
				var/mob/living/M = O
				info["stat"] = M.stat
				if(M.absorbed)
					info["absorbed"] = TRUE
			LAZYADD(selected_contents, list(info))

	selected_list["content_length"] = total_content_count
	if(active_vore_tab == CONTENTS_TAB)
		selected_list["contents"] = selected_contents

	return selected_list

#undef CONTROL_TAB
#undef DESCRIPTIONS_TAB
#undef OPTIONS_TAB
#undef SOUNDS_TAB
#undef VISUALS_TAB
#undef INTERACTIONS_TAB
#undef CONTENTS_TAB
#undef LIQUID_OPTIONS_TAB
