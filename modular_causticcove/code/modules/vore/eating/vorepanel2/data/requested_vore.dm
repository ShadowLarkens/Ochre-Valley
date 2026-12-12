/// Data about the belly we're in, if we are in one.
/datum/vore_panel/proc/handle_data_request_vore(mob/user, list/request_parts)
	//# PREFIX vore

	// We require a subprefix for vore operations too
	if(LAZYLEN(request_parts) < 2)
		return null

	var/part = popleft(request_parts)
	switch(part)
		if(REQUEST_VORE_BELLIES)
			return handle_data_request_vore_bellies(user)
		if(REQUEST_VORE_PREF)
			return handle_data_request_vore_prefs(user)

	return null

/datum/vore_panel/proc/handle_data_request_vore_bellies(mob/user)
	//# PREFIX vore.all_bellies
	//# SCHEMA all_bellies z.array(z.object({ "name": z.string(), "ref": ref }))

	var/list/data = list()

	for(var/obj/belly/B in host.vore_organs)
		UNTYPED_LIST_ADD(data, list(
			"name" = B.name,
			"ref" = REF(B),
		))

	return alist("all_bellies" = data)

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

/datum/vore_panel/proc/handle_data_request_vore_prefs(mob/user)
	//# PREFIX vore.prefs
	//# SCHEMA prefs z.record(z.string(), z.union([z.string(), z.number(), z.null()]))

	var/alist/data = alist()

	for(var/var_name in GLOB.vore_prefs_for_ui_as_is)
		data[var_name] = host.vars[var_name]

	return alist("prefs" = data)
