/// Data about the belly we're in, if we are in one.
/datum/vore_panel/proc/handle_data_request_vore(list/request_parts)
	//# PREFIX vore

	// We require a subprefix for vore operations too
	if(LAZYLEN(request_parts) < 2)
		return null

	var/part = popleft(request_parts)
	switch(part)
		if(REQUEST_VORE_BELLIES)
			return handle_data_request_vore_bellies()
		if(REQUEST_SELECTED_BELLY)
			return handle_data_request_selected_belly(request_parts)
		if(REQUEST_VORE_PREF)
			return handle_data_request_vore_prefs()

	return null

/datum/vore_panel/proc/handle_data_request_selected_belly(list/request_parts)
	//# PREFIX vore.selected_belly

	// We require a subprefix for specific data
	if(LAZYLEN(request_parts) < 2)
		return null

	if(!selected_belly || QDELETED(selected_belly))
		return null

	var/part = popleft(request_parts)
	switch(part)
		if(REQUEST_SELECTED_BELLY_BASICS)
			return handle_data_request_selected_belly_basics()
		if(REQUEST_SELECTED_BELLY_DESCS)
			return handle_data_request_selected_belly_descs()
		if(REQUEST_SELECTED_BELLY_MODES)
			return handle_data_request_selected_belly_modes()
		if(REQUEST_SELECTED_BELLY_OPTIONS)
			return handle_data_request_selected_belly_options()

	return null

/**********************************\
* Selected Belly                   *
\**********************************/
/datum/vore_panel/proc/handle_data_request_selected_belly_basics()
	//# PREFIX vore.selected_belly.basics
	//# SCHEMA selected_belly_basics z.object({ "name": z.string(), "display_name": z.string() })

	return alist(
		"selected_belly_basics" = alist(
			"name" = selected_belly.name,
			"display_name" = selected_belly.display_name,
		)
	)


/datum/vore_panel/proc/handle_data_request_selected_belly_descs()
	//# PREFIX vore.selected_belly.descs
	//# SCHEMA selected_belly_descriptions z.object({ "vore_verb": z.string(), "release_verb": z.string(), "message_mode": z.string(), "show_fullness_messages": z.coerce.boolean(), "emote_time": z.number(), "emote_active": z.coerce.boolean(), "entrance_logs": z.coerce.boolean(), "item_digest_logs": z.coerce.boolean() })
	return alist(
		"selected_belly_descriptions" = alist(
			"vore_verb" = selected_belly.vore_verb,
			"release_verb" = selected_belly.release_verb,
			"message_mode" = selected_belly.message_mode,
			"show_fullness_messages" = selected_belly.show_fullness_messages,
			"emote_time" = selected_belly.emote_time,
			"emote_active" = selected_belly.emote_active,
			"entrance_logs" = selected_belly.entrance_logs,
			"item_digest_logs" = selected_belly.item_digest_logs,
		)
	)

/datum/vore_panel/proc/handle_data_request_selected_belly_modes()
	//# PREFIX vore.selected_belly.modes
	//# SCHEMA selected_belly_modes z.object({ "addons": z.object({ "label": z.string(), "selection": z.coerce.boolean() }), "digest_mode": z.string(), "digest_modes": z.array(z.string()), "item_digest_mode": z.string(), "item_digest_modes": z.array(z.string()) })

	var/list/addons = list()
	for(var/flag_name in selected_belly.mode_flag_list)
		UNTYPED_LIST_ADD(addons, list("label" = flag_name, "selection" = selected_belly.mode_flags & selected_belly.mode_flag_list[flag_name]))

	return alist(
		"selected_belly_modes" = alist(
			"addons" = addons,
			"digest_mode" = selected_belly.digest_mode,
			"digest_modes" = selected_belly.digest_modes,
			"item_digest_mode" = selected_belly.item_digest_mode,
			"item_digest_modes" = selected_belly.item_digest_modes,
		)
	)

/datum/vore_panel/proc/handle_data_request_selected_belly_options()
	//# PREFIX vore.selected_belly.options
	//# SCHEMA selected_belly_bools z.record(z.string(), z.unknown())

	return alist(
		"selected_belly_bools" = alist(
			"can_taste" = selected_belly.can_taste,
			"is_feedable" = selected_belly.is_feedable,
			"nutrition_percent" = selected_belly.nutrition_percent,
			"digest_brute" = selected_belly.digest_brute,
			"digest_burn" = selected_belly.digest_burn,
			"digest_oxy" = selected_belly.digest_oxy,
			"digest_tox" = selected_belly.digest_tox,
			"digest_clone" = selected_belly.digest_clone,
			"digest_max" = selected_belly.digest_max,
			"digest_free" = selected_belly.get_unused_digestion_damage(),
			"bellytemperature" = selected_belly.bellytemperature,
			"temperature_damage" = selected_belly.temperature_damage,
			"bulge_size" = selected_belly.bulge_size,
			"shrink_grow_size" = selected_belly.shrink_grow_size,
			"contaminates" = selected_belly.contaminates,
			"egg_type" = selected_belly.egg_type,
			"egg_name" = selected_belly.egg_name,
			"egg_size" = selected_belly.egg_size,
			"recycling" = selected_belly.recycling,
			"storing_nutrition" = selected_belly.storing_nutrition,
			"selective_preference" = selected_belly.selective_preference,
			"save_digest_mode" = selected_belly.save_digest_mode,
			"eating_privacy_local" = selected_belly.eating_privacy_local,
			"vorespawn_blacklist" = selected_belly.vorespawn_blacklist,
			"vorespawn_whitelist" = selected_belly.vorespawn_whitelist,
			"vorespawn_absorbed" = selected_belly.vorespawn_absorbed,
			"vorespawn_absorbed" = (global_flag_check(selected_belly.vorespawn_absorbed, VS_FLAG_ABSORB_YES) + global_flag_check(selected_belly.vorespawn_absorbed, VS_FLAG_ABSORB_PREY)),
			"private_struggle" = selected_belly.private_struggle,
			"absorbedrename_enabled" = selected_belly.absorbedrename_enabled,
			"absorbedrename_name" = selected_belly.absorbedrename_name,
			"drainmode" = selected_belly.drainmode,
			"drainmodes" = selected_belly.drainmodes,
			"contaminates" = selected_belly.contaminates,
			"contamination_flavor" = selected_belly.contamination_flavor,
			"contamination_color" = selected_belly.contamination_color,
		)
	)



/**********************************\
* All Bellies                     *
\**********************************/
/datum/vore_panel/proc/handle_data_request_vore_bellies()
	//# PREFIX vore.all_bellies
	//# SCHEMA all_bellies z.array(z.object({ "name": z.string(), "ref": ref }))

	var/list/data = list()

	for(var/obj/belly/B in host.vore_organs)
		UNTYPED_LIST_ADD(data, list(
			"name" = B.name,
			"ref" = REF(B),
		))

	return alist("all_bellies" = data)

/**********************************\
* Preferences                      *
\**********************************/
// Vars that are passed through to the UI as-is with the same var and key names
GLOBAL_LIST_INIT(vore_prefs_for_ui_as_is, list(
	"digestable", "digestable", "devourable", "resizable", "feeding", "absorbable",
	"digest_leave_remains", "allowmobvore", "allowtemp", "permit_healbelly",
	"show_vore_fx", "can_be_drop_prey", "can_be_drop_pred",
	"can_be_afk_prey", "can_be_afk_pred", "latejoin_vore", "latejoin_prey",
	"allow_spontaneous_tf", "noisy", "autotransferable", "noisy_full",
	"allow_mind_transfer", "drop_vore", "slip_vore", "stumble_vore",
	"throw_vore", "phase_vore", "food_vore",
	"spont_belly_rear", "spont_belly_left", "spont_belly_front", "spont_belly_right",
	"consume_liquid_belly", "digest_pain", "eating_privacy_global",
	"vore_death_privacy", "allow_mimicry", "max_voreoverlay_alpha",
	"no_latejoin_vore_warning", "no_latejoin_prey_warning",
	"no_latejoin_vore_warning_time", "no_latejoin_prey_warning_time",
	"no_latejoin_vore_warning_persists","no_latejoin_prey_warning_persists",
	"step_mechanics_pref", "pickup_pref", "strip_pref", "contaminate_pref",
	"receive_reagents", "give_reagents", "apply_reagents",
	"size_strip_preference", "selective_preference"
))

/datum/vore_panel/proc/handle_data_request_vore_prefs()
	//# PREFIX vore.prefs
	//# SCHEMA prefs z.record(z.string(), z.union([z.string(), z.number(), z.null()]))

	var/alist/data = alist()

	for(var/var_name in GLOB.vore_prefs_for_ui_as_is)
		data[var_name] = host.vars[var_name]

	return alist("prefs" = data)
