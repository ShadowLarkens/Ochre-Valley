/datum/vore_look/import_panel/proc/open_import_panel(mob/user)
	ui_interact(user)

/datum/vore_look/import_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "VorePanelImport", "Vore Import Panel")
		ui.open()

// The import panel only needs the list of presets it can import into
/datum/vore_look/import_panel/ui_data(mob/user)
	return list("presets" = user.vorePanel?.get_available_presets())

/datum/vore_look/import_panel/ui_act(action, list/params, datum/tgui/ui)
	if(..())
		return TRUE

	switch(action)
		if("import_bellies")
			import_belly(ui.user, params["data"], params["name"], params["icon"], params["slots"], params["target"])

/datum/vore_look/import_panel/proc/import_belly(mob/host, list/input_data, preset_name, preset_icon, list/preset_slots, target_index)
	var/list/valid_names = list()
	var/list/valid_lists = list()
	var/list/lower_names = list()
	for(var/list/raw_list in input_data)
		if(length(valid_names) >= BELLIES_MAX)
			break
		if(!islist(raw_list))
			continue
		// Stored text is already html encoded, and importing encodes it again
		var/list/decoded = decode_import_value(raw_list)
		// DEPRECATED: entries from a savefile's belly_prefs carry a type header, exported ones don't
		raw_list = decoded["type"] == "/obj/belly" ? convert_legacy_belly(decoded) : decoded
		if(!istext(raw_list["name"]))
			continue
		if(length(raw_list["name"]) > BELLIES_NAME_MAX || length(raw_list["name"]) < BELLIES_NAME_MIN)
			continue
		if(lowertext(raw_list["name"]) in lower_names)
			continue
		lower_names += lowertext(raw_list["name"])
		valid_names += raw_list["name"]
		valid_lists += list(raw_list)

	if(length(valid_names) == 0)
		tgui_alert_async(host, "The supplied file does not contain any valid bellies.", "Error!")
		return FALSE

	// No target means a new preset
	var/datum/belly_preset/preset
	var/is_new = !length(target_index)
	var/list/free_slots = list()
	var/confirm_message
	// Names of the preset bellies the import would change
	var/list/overwritten = list()
	if(is_new)
		preset_name = istext(preset_name) ? sanitize(html_decode(preset_name), MAX_NAME_LEN) : null
		if(!length(preset_name))
			preset_name = "Imported"
		// Preset names are their identity, so an imported name may not collide with an existing one
		var/datum/vore_look/panel = host.vorePanel
		if(panel?.preset_name_taken(preset_name))
			tgui_alert_async(host, "A preset called \"[preset_name]\" already exists. Rename or remove it before importing a new preset with that name.", "Error!")
			return FALSE

		// Keep the slots it was exported with, unless one of our presets already has them
		if(islist(preset_slots))
			for(var/slot in preset_slots)
				if(!isnum(slot) || slot != round(slot) || slot < 1 || slot > host.client?.prefs?.max_save_slots)
					continue
				if(!find_vore_preset_for_slot(host.ckey, slot))
					free_slots |= slot
		var/slot_note = length(free_slots) ? " It will be used for character slot [jointext(free_slots, ", ")]." : ""
		confirm_message = "This will create a new preset called [preset_name] with [length(valid_names)] bell[length(valid_names) == 1 ? "y" : "ies"].[slot_note]"
	else
		preset = load_import_target(host, target_index)
		if(!preset)
			return FALSE
		for(var/incoming_name in valid_names)
			var/datum/belly_data/match = find_preset_belly(preset, incoming_name)
			if(match)
				overwritten += match.name
		var/added = length(valid_names) - length(overwritten)
		confirm_message = "This will add [added] bell[added == 1 ? "y" : "ies"] to the preset [preset.name]."

	if(length(overwritten))
		var/warning = "WARNING: This will overwrite [english_list(overwritten)] in the preset [preset.name]. This can't be undone."
		var/added = length(valid_names) - length(overwritten)
		if(added)
			warning += " It will also add [added] new bell[added == 1 ? "y" : "ies"]."
		if(tgui_alert(host, "[warning] Your current bellies will not change.", "Overwrite Preset Bellies?", list("Cancel", "Overwrite")) != "Overwrite")
			return FALSE
	else if(tgui_alert(host, "[confirm_message] Your current bellies will not change. Continue?","Import bellies?",list("Yes","Cancel")) != "Yes")
		return FALSE

	if(is_new)
		preset = new()
		preset.name = preset_name
		preset.slots = free_slots
		if(istext(preset_icon) && length(preset_icon) <= 32 && findtext(preset_icon, regex(@"^[a-z0-9-]+$")))
			preset.icon = preset_icon
	else
		// Read it again, it may have changed while the alert was open
		preset = load_import_target(host, target_index)
		if(!preset)
			return FALSE

	// Bellies that transfer targets may point at: the ones being imported and the ones already there
	var/list/location_names = valid_names.Copy()
	for(var/datum/belly_data/existing_belly as anything in preset.preset_belly_data)
		location_names |= html_decode(existing_belly.name)

	var/imported = 0
	for(var/list/belly_data in valid_lists)
		var/datum/belly_data/new_belly = find_preset_belly(preset, belly_data["name"])
		if(!new_belly)
			if(length(preset.preset_belly_data) >= BELLIES_MAX)
				continue
			new_belly = new()
			new_belly.name = html_encode(belly_data["name"])
			preset.preset_belly_data += new_belly
		imported++

		if(istext(belly_data["display_name"]))
			new_belly.display_name = html_encode(belly_data["display_name"])

		// Controls
		if(istext(belly_data["mode"]))
			var/new_mode = html_encode(belly_data["mode"])
			if(new_mode in GLOB.belly_digest_modes)
				new_belly.digest_mode = new_mode

		if(istext(belly_data["item_mode"]))
			var/new_item_mode = html_encode(belly_data["item_mode"])
			if(new_item_mode in GLOB.belly_item_digest_modes)
				new_belly.item_digest_mode = new_item_mode

		if(isnum(belly_data["message_mode"]))
			var/new_message_mode = belly_data["message_mode"]
			if(new_message_mode == 0)
				new_belly.message_mode = FALSE
			if(new_message_mode == 1)
				new_belly.message_mode = TRUE

		if(islist(belly_data["addons"]))
			new_belly.mode_flags = 0
			new_belly.slow_digestion = FALSE
			new_belly.speedy_mob_processing = FALSE
			for(var/addon in belly_data["addons"])
				new_belly.mode_flags += GLOB.belly_mode_flag_list[addon]
				switch(addon)
					if("Slow Body Digestion")
						new_belly.slow_digestion = TRUE
					if("TURBO MODE")
						new_belly.speedy_mob_processing = TRUE

		// Descriptions
		if(istext(belly_data["desc"]))
			var/new_desc = html_encode(belly_data["desc"])
			if(new_desc)
				new_desc = readd_quotes(new_desc)
			if(length(new_desc) > 0 && length(new_desc) <= BELLIES_DESC_MAX)
				new_belly.desc = new_desc

		if(istext(belly_data["absorbed_desc"]))
			var/new_absorbed_desc = html_encode(belly_data["absorbed_desc"])
			if(new_absorbed_desc)
				new_absorbed_desc = readd_quotes(new_absorbed_desc)
			if(length(new_absorbed_desc) > 0 && length(new_absorbed_desc) <= BELLIES_DESC_MAX)
				new_belly.absorbed_desc = new_absorbed_desc

		if(istext(belly_data["vore_verb"]))
			var/new_vore_verb = html_encode(belly_data["vore_verb"])
			if(new_vore_verb)
				new_vore_verb = readd_quotes(new_vore_verb)
			if(length(new_vore_verb) >= BELLIES_NAME_MIN && length(new_vore_verb) <= BELLIES_NAME_MAX)
				new_belly.vore_verb = new_vore_verb

		if(istext(belly_data["release_verb"]))
			var/new_release_verb = html_encode(belly_data["release_verb"])
			if(new_release_verb)
				new_release_verb = readd_quotes(new_release_verb)
			if(length(new_release_verb) >= BELLIES_NAME_MIN && length(new_release_verb) <= BELLIES_NAME_MAX)
				new_belly.release_verb = new_release_verb

		if(islist(belly_data["digest_messages_prey"]))
			var/new_digest_messages_prey = sanitize(jointext(belly_data["digest_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_messages_prey)
				new_belly.set_messages(new_digest_messages_prey,DIGEST_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_messages_owner"]))
			var/new_digest_messages_owner = sanitize(jointext(belly_data["digest_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_messages_owner)
				new_belly.set_messages(new_digest_messages_owner,DIGEST_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_messages_prey"]))
			var/new_absorb_messages_prey = sanitize(jointext(belly_data["absorb_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_messages_prey)
				new_belly.set_messages(new_absorb_messages_prey,ABSORB_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_messages_owner"]))
			var/new_absorb_messages_owner = sanitize(jointext(belly_data["absorb_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_messages_owner)
				new_belly.set_messages(new_absorb_messages_owner,ABSORB_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["unabsorb_messages_prey"]))
			var/new_unabsorb_messages_prey = sanitize(jointext(belly_data["unabsorb_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_unabsorb_messages_prey)
				new_belly.set_messages(new_unabsorb_messages_prey,UNABSORBS_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["unabsorb_messages_owner"]))
			var/new_unabsorb_messages_owner = sanitize(jointext(belly_data["unabsorb_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_unabsorb_messages_owner)
				new_belly.set_messages(new_unabsorb_messages_owner,UNABSORBS_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["struggle_messages_outside"]))
			var/new_struggle_messages_outside = sanitize(jointext(belly_data["struggle_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_struggle_messages_outside)
				new_belly.set_messages(new_struggle_messages_outside,STRUGGLE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["struggle_messages_inside"]))
			var/new_struggle_messages_inside = sanitize(jointext(belly_data["struggle_messages_inside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_struggle_messages_inside)
				new_belly.set_messages(new_struggle_messages_inside,STRUGGLE_INSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorbed_struggle_messages_outside"]))
			var/new_absorbed_struggle_messages_outside = sanitize(jointext(belly_data["absorbed_struggle_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorbed_struggle_messages_outside)
				new_belly.set_messages(new_absorbed_struggle_messages_outside,ABSORBED_STRUGGLE_OUSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorbed_struggle_messages_inside"]))
			var/new_absorbed_struggle_messages_inside = sanitize(jointext(belly_data["absorbed_struggle_messages_inside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorbed_struggle_messages_inside)
				new_belly.set_messages(new_absorbed_struggle_messages_inside,ABSORBED_STRUGGLE_INSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_messages_prey"]))
			var/new_escape_attempt_messages_prey = sanitize(jointext(belly_data["escape_attempt_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_messages_prey)
				new_belly.set_messages(new_escape_attempt_messages_prey,ESCAPE_ATTEMPT_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_messages_owner"]))
			var/new_escape_attempt_messages_owner = sanitize(jointext(belly_data["escape_attempt_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_messages_owner)
				new_belly.set_messages(new_escape_attempt_messages_owner,ESCAPE_ATTEMPT_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_prey"]))
			var/new_escape_messages_prey = sanitize(jointext(belly_data["escape_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_prey)
				new_belly.set_messages(new_escape_messages_prey,ESCAPE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_owner"]))
			var/new_escape_messages_owner = sanitize(jointext(belly_data["escape_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_owner)
				new_belly.set_messages(new_escape_messages_owner,ESCAPE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_messages_outside"]))
			var/new_escape_messages_outside = sanitize(jointext(belly_data["escape_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_messages_outside)
				new_belly.set_messages(new_escape_messages_outside,ESCAPE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_prey"]))
			var/new_escape_item_messages_prey = sanitize(jointext(belly_data["escape_item_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_prey)
				new_belly.set_messages(new_escape_item_messages_prey,ESCAPE_ITEM_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_owner"]))
			var/new_escape_item_messages_owner = sanitize(jointext(belly_data["escape_item_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_owner)
				new_belly.set_messages(new_escape_item_messages_owner,ESCAPE_ITEM_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_item_messages_outside"]))
			var/new_escape_item_messages_outside = sanitize(jointext(belly_data["escape_item_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_item_messages_outside)
				new_belly.set_messages(new_escape_item_messages_outside,ESCAPE_ITEM_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_messages_prey"]))
			var/new_escape_fail_messages_prey = sanitize(jointext(belly_data["escape_fail_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_messages_prey)
				new_belly.set_messages(new_escape_fail_messages_prey,ESCAPE_FAIL_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_messages_owner"]))
			var/new_escape_fail_messages_owner = sanitize(jointext(belly_data["escape_fail_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_messages_owner)
				new_belly.set_messages(new_escape_fail_messages_owner,ESCAPE_FAIL_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_absorbed_messages_prey"]))
			var/new_escape_attempt_absorbed_messages_prey = sanitize(jointext(belly_data["escape_attempt_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_absorbed_messages_prey)
				new_belly.set_messages(new_escape_attempt_absorbed_messages_prey,ABSORBED_ESCAPE_ATTEMPT_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_attempt_absorbed_messages_owner"]))
			var/new_escape_attempt_absorbed_messages_owner = sanitize(jointext(belly_data["escape_attempt_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_attempt_absorbed_messages_owner)
				new_belly.set_messages(new_escape_attempt_absorbed_messages_owner,ABSORBED_ESCAPE_ATTEMPT_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_prey"]))
			var/new_escape_absorbed_messages_prey = sanitize(jointext(belly_data["escape_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_prey)
				new_belly.set_messages(new_escape_absorbed_messages_prey,ABSORBED_ESCAPE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_owner"]))
			var/new_escape_absorbed_messages_owner = sanitize(jointext(belly_data["escape_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_owner)
				new_belly.set_messages(new_escape_absorbed_messages_owner,ABSORBED_ESCAPE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_absorbed_messages_outside"]))
			var/new_escape_absorbed_messages_outside = sanitize(jointext(belly_data["escape_absorbed_messages_outside"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_absorbed_messages_outside)
				new_belly.set_messages(new_escape_absorbed_messages_outside,ABSORBED_ESCAPE_OUTSIDE, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_absorbed_messages_prey"]))
			var/new_escape_fail_absorbed_messages_prey = sanitize(jointext(belly_data["escape_fail_absorbed_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_absorbed_messages_prey)
				new_belly.set_messages(new_escape_fail_absorbed_messages_prey,ABSORBED_ESCAPE_FAIL_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["escape_fail_absorbed_messages_owner"]))
			var/new_escape_fail_absorbed_messages_owner = sanitize(jointext(belly_data["escape_fail_absorbed_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_escape_fail_absorbed_messages_owner)
				new_belly.set_messages(new_escape_fail_absorbed_messages_owner,ABSORBED_ESCAPE_FAIL_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_transfer_messages_prey"]))
			var/new_primary_transfer_messages_prey = sanitize(jointext(belly_data["primary_transfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_transfer_messages_prey)
				new_belly.set_messages(new_primary_transfer_messages_prey,PRIMARY_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_transfer_messages_owner"]))
			var/new_primary_transfer_messages_owner = sanitize(jointext(belly_data["primary_transfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_transfer_messages_owner)
				new_belly.set_messages(new_primary_transfer_messages_owner,PRIMARY_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_transfer_messages_prey"]))
			var/new_secondary_transfer_messages_prey = sanitize(jointext(belly_data["secondary_transfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_transfer_messages_prey)
				new_belly.set_messages(new_secondary_transfer_messages_prey,SECONDARY_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_transfer_messages_owner"]))
			var/new_secondary_transfer_messages_owner = sanitize(jointext(belly_data["secondary_transfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_transfer_messages_owner)
				new_belly.set_messages(new_secondary_transfer_messages_owner,SECONDARY_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_autotransfer_messages_prey"]))
			var/new_primary_autotransfer_messages_prey = sanitize(jointext(belly_data["primary_autotransfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_autotransfer_messages_prey)
				new_belly.set_messages(new_primary_autotransfer_messages_prey,PRIMARY_AUTO_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["primary_autotransfer_messages_owner"]))
			var/new_primary_autotransfer_messages_owner = sanitize(jointext(belly_data["primary_autotransfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_primary_autotransfer_messages_owner)
				new_belly.set_messages(new_primary_autotransfer_messages_owner,PRIMARY_AUTO_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_autotransfer_messages_prey"]))
			var/new_secondary_autotransfer_messages_prey = sanitize(jointext(belly_data["secondary_autotransfer_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_autotransfer_messages_prey)
				new_belly.set_messages(new_secondary_autotransfer_messages_prey,SECONDARY_AUTO_TRANSFER_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["secondary_autotransfer_messages_owner"]))
			var/new_secondary_autotransfer_messages_owner = sanitize(jointext(belly_data["secondary_autotransfer_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_secondary_autotransfer_messages_owner)
				new_belly.set_messages(new_secondary_autotransfer_messages_owner,SECONDARY_AUTO_TRANSFER_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_chance_messages_prey"]))
			var/new_digest_chance_messages_prey = sanitize(jointext(belly_data["digest_chance_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_chance_messages_prey)
				new_belly.set_messages(new_digest_chance_messages_prey,DIGEST_CHANCE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["digest_chance_messages_owner"]))
			var/new_digest_chance_messages_owner = sanitize(jointext(belly_data["digest_chance_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_digest_chance_messages_owner)
				new_belly.set_messages(new_digest_chance_messages_owner,DIGEST_CHANCE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_chance_messages_prey"]))
			var/new_absorb_chance_messages_prey = sanitize(jointext(belly_data["absorb_chance_messages_prey"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_chance_messages_prey)
				new_belly.set_messages(new_absorb_chance_messages_prey,ABSORB_CHANCE_PREY, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["absorb_chance_messages_owner"]))
			var/new_absorb_chance_messages_owner = sanitize(jointext(belly_data["absorb_chance_messages_owner"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_absorb_chance_messages_owner)
				new_belly.set_messages(new_absorb_chance_messages_owner,ABSORB_CHANCE_OWNER, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["examine_messages"]))
			var/new_examine_messages = sanitize(jointext(belly_data["examine_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_examine_messages)
				new_belly.set_messages(new_examine_messages,EXAMINES, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["examine_messages_absorbed"]))
			var/new_examine_messages_absorbed = sanitize(jointext(belly_data["examine_messages_absorbed"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_examine_messages_absorbed)
				new_belly.set_messages(new_examine_messages_absorbed,EXAMINES_ABSORBED, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["emotes_digest"]))
			var/new_emotes_digest = sanitize(jointext(belly_data["emotes_digest"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_digest)
				new_belly.set_messages(new_emotes_digest,BELLY_MODE_DIGEST, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["trash_eater_in"]))
			var/new_trash_eater_in = sanitize(jointext(belly_data["trash_eater_in"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_trash_eater_in)
				new_belly.set_messages(new_trash_eater_in ,BELLY_TRASH_EATER_IN, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["trash_eater_out"]))
			var/new_trash_eater_out = sanitize(jointext(belly_data["trash_eater_out"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_trash_eater_out)
				new_belly.set_messages(new_trash_eater_out,BELLY_TRASH_EATER_OUT, limit = BELLIES_EXAMINE_MAX)

		if(islist(belly_data["emotes_hold"]))
			var/new_emotes_hold = sanitize(jointext(belly_data["emotes_hold"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_hold)
				new_belly.set_messages(new_emotes_hold,BELLY_MODE_HOLD, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_holdabsorbed"]))
			var/new_emotes_holdabsorbed = sanitize(jointext(belly_data["emotes_holdabsorbed"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_holdabsorbed)
				new_belly.set_messages(new_emotes_holdabsorbed,BELLY_MODE_HOLD_ABSORB, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_absorb"]))
			var/new_emotes_absorb = sanitize(jointext(belly_data["emotes_absorb"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_absorb)
				new_belly.set_messages(new_emotes_absorb,BELLY_MODE_ABSORB, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_heal"]))
			var/new_emotes_heal = sanitize(jointext(belly_data["emotes_heal"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_heal)
				new_belly.set_messages(new_emotes_heal,BELLY_MODE_HEAL, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_drain"]))
			var/new_emotes_drain = sanitize(jointext(belly_data["emotes_drain"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_drain)
				new_belly.set_messages(new_emotes_drain,BELLY_MODE_DRAIN, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_steal"]))
			var/new_emotes_steal = sanitize(jointext(belly_data["emotes_steal"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_steal)
				new_belly.set_messages(new_emotes_steal,BELLY_MODE_STEAL, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_egg"]))
			var/new_emotes_egg = sanitize(jointext(belly_data["emotes_egg"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_egg)
				new_belly.set_messages(new_emotes_egg,BELLY_MODE_EGG, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_shrink"]))
			var/new_emotes_shrink = sanitize(jointext(belly_data["emotes_shrink"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_shrink)
				new_belly.set_messages(new_emotes_shrink,BELLY_MODE_SHRINK, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_grow"]))
			var/new_emotes_grow = sanitize(jointext(belly_data["emotes_grow"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_grow)
				new_belly.set_messages(new_emotes_grow,BELLY_MODE_GROW, limit = BELLIES_IDLE_MAX)

		if(islist(belly_data["emotes_unabsorb"]))
			var/new_emotes_unabsorb = sanitize(jointext(belly_data["emotes_unabsorb"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_emotes_unabsorb)
				new_belly.set_messages(new_emotes_unabsorb,BELLY_MODE_UNABSORB, limit = BELLIES_IDLE_MAX)

		if(isnum(belly_data["displayed_message_flags"]))
			new_belly.displayed_message_flags = belly_data["displayed_message_flags"]

		// Options
		if(isnum(belly_data["can_taste"]))
			var/new_can_taste = belly_data["can_taste"]
			if(new_can_taste == 0)
				new_belly.can_taste = FALSE
			if(new_can_taste == 1)
				new_belly.can_taste = TRUE

		if(isnum(belly_data["is_feedable"]))
			var/new_is_feedable = belly_data["is_feedable"]
			if(new_is_feedable == 0)
				new_belly.is_feedable = FALSE
			if(new_is_feedable == 1)
				new_belly.is_feedable = TRUE

		if(isnum(belly_data["contaminates"]))
			var/new_contaminates = belly_data["contaminates"]
			if(new_contaminates == 0)
				new_belly.contaminates = FALSE
			if(new_contaminates == 1)
				new_belly.contaminates = TRUE

		if(istext(belly_data["contamination_flavor"]))
			var/new_contamination_flavor = sanitize(belly_data["contamination_flavor"],MAX_MESSAGE_LEN,0,0,0)
			if(new_contamination_flavor)
				if(new_contamination_flavor in GLOB.contamination_flavors)
					new_belly.contamination_flavor = new_contamination_flavor

		if(istext(belly_data["contamination_color"]))
			var/new_contamination_color = sanitize(belly_data["contamination_color"],MAX_MESSAGE_LEN,0,0,0)
			if(new_contamination_color)
				if(new_contamination_color in GLOB.contamination_colors)
					new_belly.contamination_color = new_contamination_color

		if(isnum(belly_data["nutrition_percent"]))
			var/new_nutrition_percent = belly_data["nutrition_percent"]
			new_belly.nutrition_percent = CLAMP(new_nutrition_percent,0.01,100)

		if(isnum(belly_data["bulge_size"]))
			var/new_bulge_size = belly_data["bulge_size"]
			if(new_bulge_size == 0)
				new_belly.bulge_size = 0
			else
				new_belly.bulge_size = CLAMP(new_bulge_size,0.25,2)

		if(isnum(belly_data["display_absorbed_examine"]))
			var/new_display_absorbed_examine = belly_data["display_absorbed_examine"]
			if(new_display_absorbed_examine == 0)
				new_belly.display_absorbed_examine = FALSE
			if(new_display_absorbed_examine == 1)
				new_belly.display_absorbed_examine = TRUE

		if(isnum(belly_data["save_digest_mode"]))
			var/new_save_digest_mode = belly_data["save_digest_mode"]
			if(new_save_digest_mode == 0)
				new_belly.save_digest_mode = FALSE
			if(new_save_digest_mode == 1)
				new_belly.save_digest_mode = TRUE

		if(isnum(belly_data["emote_active"]))
			var/new_emote_active = belly_data["emote_active"]
			if(new_emote_active == 0)
				new_belly.emote_active = FALSE
			if(new_emote_active == 1)
				new_belly.emote_active = TRUE

		if(isnum(belly_data["emote_time"]))
			var/new_emote_time = belly_data["emote_time"]
			new_belly.emote_time = CLAMP(new_emote_time, 60, 600)

		// Zeroed first so the values already there don't eat into the damage budget below
		new_belly.digest_brute = 0
		new_belly.digest_burn = 0
		new_belly.digest_oxy = 0
		new_belly.digest_tox = 0
		new_belly.digest_clone = 0

		if(isnum(belly_data["digest_brute"]))
			var/new_digest_brute = belly_data["digest_brute"]
			new_belly.digest_brute = CLAMP(new_digest_brute, 0, new_belly.get_unused_import_damage())

		if(isnum(belly_data["digest_burn"]))
			var/new_digest_burn = belly_data["digest_burn"]
			new_belly.digest_burn = CLAMP(new_digest_burn, 0, new_belly.get_unused_import_damage())

		if(isnum(belly_data["digest_oxy"]))
			var/new_digest_oxy = belly_data["digest_oxy"]
			new_belly.digest_oxy = CLAMP(new_digest_oxy, 0, new_belly.get_unused_import_damage())

		if(isnum(belly_data["digest_tox"]))
			var/new_digest_tox = belly_data["digest_tox"]
			new_belly.digest_tox = CLAMP(new_digest_tox, 0, new_belly.get_unused_import_damage())

		if(isnum(belly_data["digest_clone"]))
			var/new_digest_clone = belly_data["digest_clone"]
			new_belly.digest_clone = CLAMP(new_digest_clone, 0, new_belly.get_unused_import_damage())

		if(isnum(belly_data["bellytemperature"]))
			var/new_bellytemperature = belly_data["bellytemperature"]
			new_belly.bellytemperature = CLAMP(new_bellytemperature, T0C, 473.15)

		if(isnum(belly_data["shrink_grow_size"]))
			var/new_shrink_grow_size = belly_data["shrink_grow_size"]
			new_belly.shrink_grow_size = CLAMP(new_shrink_grow_size, 0.25, 2)

		if(isnum(belly_data["vorespawn_blacklist"]))
			var/new_vorespawn_blacklist = belly_data["vorespawn_blacklist"]
			if(new_vorespawn_blacklist == 0)
				new_belly.vorespawn_blacklist = FALSE
			if(new_vorespawn_blacklist == 1)
				new_belly.vorespawn_blacklist = TRUE

		if(islist(belly_data["vorespawn_whitelist"]))
			var/new_vorespawn_whitelist = splittext(sanitize(lowertext(jointext(belly_data["vorespawn_whitelist"],"\n")),MAX_MESSAGE_LEN,0,0,0),"\n")
			new_belly.vorespawn_whitelist = new_vorespawn_whitelist

		if(isnum(belly_data["vorespawn_absorbed"]))
			var/new_vorespawn_absorbed = 0
			var/updated_vorespawn_absorbed = belly_data["vorespawn_absorbed"]
			if(updated_vorespawn_absorbed & VS_FLAG_ABSORB_YES)
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_YES
			if(updated_vorespawn_absorbed & VS_FLAG_ABSORB_PREY)
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_YES
				new_vorespawn_absorbed |= VS_FLAG_ABSORB_PREY
			new_belly.vorespawn_absorbed = new_vorespawn_absorbed

		if(istext(belly_data["egg_type"]))
			var/new_egg_type = sanitize(belly_data["egg_type"],MAX_MESSAGE_LEN,0,0,0)
			if(new_egg_type)
				if(new_egg_type in GLOB.global_vore_egg_types)
					new_belly.egg_type = new_egg_type

		if(istext(belly_data["egg_name"]))
			var/new_egg_name = html_encode(belly_data["egg_name"])
			if(new_egg_name)
				new_egg_name = readd_quotes(new_egg_name)
			if(length(new_egg_name) >= BELLIES_NAME_MIN && length(new_egg_name) <= BELLIES_NAME_MAX)
				new_belly.egg_name = new_egg_name

		if(isnum(belly_data["egg_size"]))
			var/new_egg_size = belly_data["egg_size"]
			if(new_egg_size == 0)
				new_belly.egg_size = 0
			else
				new_belly.egg_size = CLAMP(new_egg_size,0.25,2)

		if(isnum(belly_data["recycling"]))
			var/new_recycling = belly_data["recycling"]
			if(new_recycling == 0)
				new_belly.recycling = FALSE
			if(new_recycling == 1)
				new_belly.recycling = TRUE

		if(isnum(belly_data["temperature_damage"]))
			var/new_temp_damage = belly_data["temperature_damage"]
			if(new_temp_damage == 0)
				new_belly.temperature_damage = FALSE
			if(new_temp_damage == 1)
				new_belly.temperature_damage = TRUE

		if(isnum(belly_data["storing_nutrition"]))
			var/new_storing_nutrition = belly_data["storing_nutrition"]
			if(new_storing_nutrition == 0)
				new_belly.storing_nutrition = FALSE
			if(new_storing_nutrition == 1)
				new_belly.storing_nutrition = TRUE

		if(isnum(belly_data["entrance_logs"]))
			var/new_entrance_logs = belly_data["entrance_logs"]
			if(new_entrance_logs == 0)
				new_belly.entrance_logs = FALSE
			if(new_entrance_logs == 1)
				new_belly.entrance_logs = TRUE

		if(isnum(belly_data["item_digest_logs"]))
			var/new_item_digest_logs = belly_data["item_digest_logs"]
			if(new_item_digest_logs == 0)
				new_belly.item_digest_logs = FALSE
			if(new_item_digest_logs == 1)
				new_belly.item_digest_logs = TRUE

		//OV edit
		if(isnum(belly_data["hidden_by_armor"]))
			var/new_hidden_by_armor = belly_data["hidden_by_armor"]
			if(new_hidden_by_armor == 0)
				new_belly.hidden_by_armor = FALSE
			if(new_hidden_by_armor == 1)
				new_belly.hidden_by_armor = TRUE
		//OV edit end

		if(istext(belly_data["selective_preference"]))
			var/new_selective_preference = belly_data["selective_preference"]
			if(new_selective_preference == "Digest")
				new_belly.selective_preference = DM_DIGEST
			if(new_selective_preference == "Absorb")
				new_belly.selective_preference = DM_ABSORB

		if(isnum(belly_data["private_struggle"]))
			var/new_private_struggle = belly_data["private_struggle"]
			if(new_private_struggle == 0)
				new_belly.private_struggle = FALSE
			if(new_private_struggle == 1)
				new_belly.private_struggle = TRUE

		if(isnum(belly_data["absorbedrename_enabled"]))
			var/new_absorbedrename_enabled = belly_data["absorbedrename_enabled"]
			if(new_absorbedrename_enabled == 0)
				new_belly.absorbedrename_enabled = FALSE
			if(new_absorbedrename_enabled == 1)
				new_belly.absorbedrename_enabled = TRUE

		if(istext(belly_data["absorbedrename_name"]))
			var/new_absorbedrename_name = sanitize(belly_data["absorbedrename_name"],MAX_MESSAGE_LEN,0,0,0)
			if(new_absorbedrename_name)
				new_belly.absorbedrename_name = new_absorbedrename_name

		if(istext(belly_data["eating_privacy_local"]))
			var/new_eating_privacy_local = html_encode(belly_data["eating_privacy_local"])
			if(new_eating_privacy_local && (new_eating_privacy_local in list("default","subtle","loud")))
				new_belly.eating_privacy_local = new_eating_privacy_local

		// Sounds
		if(isnum(belly_data["is_wet"]))
			var/new_is_wet = belly_data["is_wet"]
			if(new_is_wet == 0)
				new_belly.is_wet = FALSE
			if(new_is_wet == 1)
				new_belly.is_wet = TRUE

		if(isnum(belly_data["wet_loop"]))
			var/new_wet_loop = belly_data["wet_loop"]
			if(new_wet_loop == 0)
				new_belly.wet_loop = FALSE
			if(new_wet_loop == 1)
				new_belly.wet_loop = TRUE

		if(isnum(belly_data["fancy_vore"]))
			var/new_fancy_vore = belly_data["fancy_vore"]
			if(new_fancy_vore == 0)
				new_belly.fancy_vore = FALSE
			if(new_fancy_vore == 1)
				new_belly.fancy_vore = TRUE

		if(new_belly.fancy_vore)
			if(!(new_belly.vore_sound in GLOB.fancy_vore_sounds))
				new_belly.vore_sound = "Gulp"
			if(!(new_belly.release_sound in GLOB.fancy_vore_sounds))
				new_belly.release_sound = "Splatter"
		else
			if(!(new_belly.vore_sound in GLOB.classic_vore_sounds))
				new_belly.vore_sound = "Gulp"
			if(!(new_belly.release_sound in GLOB.classic_vore_sounds))
				new_belly.release_sound = "Splatter"

		if(istext(belly_data["vore_sound"]))
			var/new_vore_sound = sanitize(belly_data["vore_sound"],MAX_MESSAGE_LEN,0,0,0)
			if(new_vore_sound)
				if (new_belly.fancy_vore && (new_vore_sound in GLOB.fancy_vore_sounds))
					new_belly.vore_sound = new_vore_sound
				if (!new_belly.fancy_vore && (new_vore_sound in GLOB.classic_vore_sounds))
					new_belly.vore_sound = new_vore_sound

		if(istext(belly_data["release_sound"]))
			var/new_release_sound = sanitize(belly_data["release_sound"],MAX_MESSAGE_LEN,0,0,0)
			if(new_release_sound)
				if (new_belly.fancy_vore && (new_release_sound in GLOB.fancy_release_sounds))
					new_belly.release_sound = new_release_sound
				if (!new_belly.fancy_vore && (new_release_sound in GLOB.classic_release_sounds))
					new_belly.release_sound = new_release_sound

		if(isnum(belly_data["sound_volume"]))
			var/new_sound_volume = belly_data["sound_volume"]
			new_belly.sound_volume = sanitize_integer(new_sound_volume, 0, 100, initial(new_belly.sound_volume))

		if(isnum(belly_data["noise_freq"]))
			var/new_noise_freq = belly_data["noise_freq"]
			new_belly.noise_freq = sanitize_integer(new_noise_freq, MIN_VOICE_FREQ, MAX_VOICE_FREQ, initial(new_belly.noise_freq))

		// Visuals
		if(istext(belly_data["belly_fullscreen_color"]))
			var/new_belly_fullscreen_color = sanitize_hexcolor(belly_data["belly_fullscreen_color"], 6, TRUE, default = new_belly.belly_fullscreen_color)
			new_belly.belly_fullscreen_color = new_belly_fullscreen_color

		if(istext(belly_data["belly_fullscreen_color2"]))
			var/new_belly_fullscreen_color2 = sanitize_hexcolor(belly_data["belly_fullscreen_color2"], 6, TRUE, default = new_belly.belly_fullscreen_color2)
			new_belly.belly_fullscreen_color2 = new_belly_fullscreen_color2
		else if(istext(belly_data["belly_fullscreen_color_secondary"])) // Inter server support between virgo and chomp!
			var/new_belly_fullscreen_color2 = sanitize_hexcolor(belly_data["belly_fullscreen_color_secondary"], 6, TRUE, default = new_belly.belly_fullscreen_color2)
			new_belly.belly_fullscreen_color2 = new_belly_fullscreen_color2

		if(istext(belly_data["belly_fullscreen_color3"]))
			var/new_belly_fullscreen_color3 = sanitize_hexcolor(belly_data["belly_fullscreen_color3"], 6, TRUE, default = new_belly.belly_fullscreen_color3)
			new_belly.belly_fullscreen_color3 = new_belly_fullscreen_color3
		else if(istext(belly_data["belly_fullscreen_color_trinary"])) // Inter server support between virgo and chomp!
			var/new_belly_fullscreen_color3 = sanitize_hexcolor(belly_data["belly_fullscreen_color_trinary"], 6, TRUE, default = new_belly.belly_fullscreen_color3)
			new_belly.belly_fullscreen_color3 = new_belly_fullscreen_color3

		if(istext(belly_data["belly_fullscreen_color4"]))
			var/new_belly_fullscreen_color4 = sanitize_hexcolor(belly_data["belly_fullscreen_color4"], 6, TRUE, default = new_belly.belly_fullscreen_color4)
			new_belly.belly_fullscreen_color4 = new_belly_fullscreen_color4

		if(isnum(belly_data["belly_fullscreen_alpha"]))
			var/new_belly_fullscreen_alpha = sanitize_integer(belly_data["belly_fullscreen_alpha"],0,255,initial(new_belly.belly_fullscreen_alpha))
			new_belly.belly_fullscreen_alpha = new_belly_fullscreen_alpha

		if(isnum(belly_data["colorization_enabled"]))
			var/new_colorization_enabled = belly_data["colorization_enabled"]
			if(new_colorization_enabled == 0)
				new_belly.colorization_enabled = FALSE
			if(new_colorization_enabled == 1)
				new_belly.colorization_enabled = TRUE

		if(isnum(belly_data["disable_hud"]))
			var/new_disable_hud = belly_data["disable_hud"]
			if(new_disable_hud == 0)
				new_belly.disable_hud = FALSE
			if(new_disable_hud == 1)
				new_belly.disable_hud = TRUE

		var/possible_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore_list.dmi')
		if(!new_belly.colorization_enabled)
			possible_fullscreens = cached_icon_states('modular_causticcove/icons/mob/vore_fullscreens/screen_full_vore.dmi')
		if(!(new_belly.belly_fullscreen in possible_fullscreens))
			new_belly.belly_fullscreen = ""

		if(istext(belly_data["belly_fullscreen"]))
			var/new_belly_fullscreen = sanitize(belly_data["belly_fullscreen"],MAX_MESSAGE_LEN,0,0,0)
			if(new_belly_fullscreen)
				if(new_belly_fullscreen in possible_fullscreens)
					new_belly.belly_fullscreen = new_belly_fullscreen

		// Interactions
		if(isnum(belly_data["escapable"]))
			var/new_escapable = belly_data["escapable"]
			if(new_escapable == 0)
				new_belly.escapable = B_ESCAPABLE_NONE
			if(new_escapable == 1)
				new_belly.escapable = B_ESCAPABLE_DEFAULT
			if(new_escapable == 2)
				new_belly.escapable = B_ESCAPABLE_INTENT

		if(isnum(belly_data["escapechance"]))
			var/new_escapechance = belly_data["escapechance"]
			new_belly.escapechance = sanitize_integer(new_escapechance, 0, 100, initial(new_belly.escapechance))

		if(isnum(belly_data["escapechance_absorbed"]))
			var/new_escapechance_absorbed = belly_data["escapechance_absorbed"]
			new_belly.escapechance_absorbed = sanitize_integer(new_escapechance_absorbed, 0, 100, initial(new_belly.escapechance_absorbed))


		if(isnum(belly_data["escapetime"]))
			var/new_escapetime = belly_data["escapetime"]
			new_belly.escapetime = sanitize_integer(new_escapetime*10, 10, 600, initial(new_belly.escapetime))

		if(isnum(belly_data["transferchance"]))
			var/new_transferchance = belly_data["transferchance"]
			new_belly.transferchance = sanitize_integer(new_transferchance, 0, 100, initial(new_belly.transferchance))

		if(istext(belly_data["transferlocation"]))
			var/new_transferlocation = sanitize(belly_data["transferlocation"],MAX_MESSAGE_LEN,0,0,0)
			if((new_transferlocation in location_names) && new_transferlocation != belly_data["name"])
				new_belly.transferlocation = html_encode(new_transferlocation)

		if(isnum(belly_data["transferchance_secondary"]))
			var/new_transferchance_secondary = belly_data["transferchance_secondary"]
			new_belly.transferchance_secondary = sanitize_integer(new_transferchance_secondary, 0, 100, initial(new_belly.transferchance_secondary))

		if(istext(belly_data["transferlocation_secondary"]))
			var/new_transferlocation_secondary = sanitize(belly_data["transferlocation_secondary"],MAX_MESSAGE_LEN,0,0,0)
			if((new_transferlocation_secondary in location_names) && new_transferlocation_secondary != belly_data["name"])
				new_belly.transferlocation_secondary = html_encode(new_transferlocation_secondary)

		if(islist(belly_data["autotransfer_whitelist"]))
			new_belly.autotransfer_whitelist = 0
			for(var/at_flag in belly_data["autotransfer_whitelist"])
				new_belly.autotransfer_whitelist += GLOB.belly_autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_blacklist"]))
			new_belly.autotransfer_blacklist = 0
			for(var/at_flag in belly_data["autotransfer_blacklist"])
				new_belly.autotransfer_blacklist += GLOB.belly_autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_secondary_whitelist"]))
			new_belly.autotransfer_secondary_whitelist = 0
			for(var/at_flag in belly_data["autotransfer_secondary_whitelist"])
				new_belly.autotransfer_secondary_whitelist += GLOB.belly_autotransfer_flags_list[at_flag]

		if(islist(belly_data["autotransfer_secondary_blacklist"]))
			new_belly.autotransfer_secondary_blacklist = 0
			for(var/at_flag in belly_data["autotransfer_secondary_blacklist"])
				new_belly.autotransfer_secondary_blacklist += GLOB.belly_autotransfer_flags_list[at_flag]

		if(isnum(belly_data["absorbchance"]))
			var/new_absorbchance = belly_data["absorbchance"]
			new_belly.absorbchance = sanitize_integer(new_absorbchance, 0, 100, initial(new_belly.absorbchance))

		if(isnum(belly_data["digestchance"]))
			var/new_digestchance = belly_data["digestchance"]
			new_belly.digestchance = sanitize_integer(new_digestchance, 0, 100, initial(new_belly.digestchance))

		if(isnum(belly_data["autotransfer_enabled"]))
			var/new_autotransfer_enabled = belly_data["autotransfer_enabled"]
			if(new_autotransfer_enabled == 0)
				new_belly.autotransfer_enabled = FALSE
			if(new_autotransfer_enabled == 1)
				new_belly.autotransfer_enabled = TRUE

		if(isnum(belly_data["autotransferwait"]))
			var/new_autotransferwait = belly_data["autotransferwait"]
			new_belly.autotransferwait = sanitize_integer(new_autotransferwait*10, 10, 18000, initial(new_belly.autotransferwait))

		if(isnum(belly_data["autotransferchance"]))
			var/new_autotransferchance = belly_data["autotransferchance"]
			new_belly.autotransferchance = sanitize_integer(new_autotransferchance, 0, 100, initial(new_belly.autotransferchance))

		if(istext(belly_data["autotransferlocation"]))
			var/new_autotransferlocation = sanitize(belly_data["autotransferlocation"],MAX_MESSAGE_LEN,0,0,0)
			if((new_autotransferlocation in location_names) && new_autotransferlocation != belly_data["name"])
				new_belly.autotransferlocation = html_encode(new_autotransferlocation)

		if(islist(belly_data["autotransferextralocation"]))
			var/new_autotransferextralocation = belly_data["autotransferextralocation"]
			if(new_autotransferextralocation)
				new_belly.autotransferextralocation = list()
				for(var/extra_belly in new_autotransferextralocation)
					if(extra_belly in location_names)
						new_belly.autotransferextralocation += html_encode(extra_belly)

		if(isnum(belly_data["autotransferchance_secondary"]))
			var/new_autotransferchance_secondary = belly_data["autotransferchance_secondary"]
			new_belly.autotransferchance_secondary = sanitize_integer(new_autotransferchance_secondary, 0, 100, initial(new_belly.autotransferchance_secondary))

		if(istext(belly_data["autotransferlocation_secondary"]))
			var/new_autotransferlocation_secondary = sanitize(belly_data["autotransferlocation_secondary"],MAX_MESSAGE_LEN,0,0,0)
			if((new_autotransferlocation_secondary in location_names) && new_autotransferlocation_secondary != belly_data["name"])
				new_belly.autotransferlocation_secondary = html_encode(new_autotransferlocation_secondary)

		if(islist(belly_data["autotransferextralocation_secondary"]))
			var/new_autotransferextralocation_secondary = belly_data["autotransferextralocation_secondary"]
			if(new_autotransferextralocation_secondary)
				new_belly.autotransferextralocation_secondary = list()
				for(var/extra_belly in new_autotransferextralocation_secondary)
					if(extra_belly in location_names)
						new_belly.autotransferextralocation_secondary += html_encode(extra_belly)


		if(isnum(belly_data["autotransfer_min_amount"]))
			var/new_autotransfer_min_amount = belly_data["autotransfer_min_amount"]
			new_belly.autotransfer_min_amount = sanitize_integer(new_autotransfer_min_amount, 0, 100, initial(new_belly.autotransfer_min_amount))

		if(isnum(belly_data["autotransfer_max_amount"]))
			var/new_autotransfer_max_amount = belly_data["autotransfer_max_amount"]
			new_belly.autotransfer_max_amount = sanitize_integer(new_autotransfer_max_amount, 0, 100, initial(new_belly.autotransfer_max_amount))

		if(isnum(belly_data["belchchance"]))
			var/new_belchchance = belly_data["belchchance"]
			new_belly.belchchance = sanitize_integer(new_belchchance, 0, 100, initial(new_belly.belchchance))

		// Liquid Options
		if(isnum(belly_data["show_liquids"]))
			var/new_show_liquids = belly_data["show_liquids"]
			if(new_show_liquids == 0)
				new_belly.show_liquids = FALSE
			if(new_show_liquids == 1)
				new_belly.show_liquids = TRUE

		if(isnum(belly_data["reagent_gen_cost_limit"]))
			var/new_reagent_gen_cost_limit = belly_data["reagent_gen_cost_limit"]
			new_belly.reagent_gen_cost_limit = sanitize_integer(new_reagent_gen_cost_limit, 0, 100, initial(new_belly.reagent_gen_cost_limit))

		if(isnum(belly_data["reagentbellymode"]))
			var/new_reagentbellymode = belly_data["reagentbellymode"]
			if(new_reagentbellymode == 0)
				new_belly.reagentbellymode = FALSE
			if(new_reagentbellymode == 1)
				new_belly.reagentbellymode = TRUE

		if(istext(belly_data["reagent_chosen"]))
			var/new_reagent_chosen = sanitize(belly_data["reagent_chosen"],MAX_MESSAGE_LEN,0,0,0)
			if(new_reagent_chosen)
				if(new_reagent_chosen in GLOB.belly_reagent_choices)
					new_belly.reagentid = new_reagent_chosen
					new_belly.ReagentSwitch()

		if(istext(belly_data["reagent_name"]))
			var/new_reagent_name = html_encode(belly_data["reagent_name"])
			if(new_reagent_name)
				new_reagent_name = readd_quotes(new_reagent_name)
			if(length(new_reagent_name) >= BELLIES_NAME_MIN && length(new_reagent_name) <= BELLIES_NAME_MAX)
				new_belly.reagent_name = new_reagent_name

		if(istext(belly_data["reagent_transfer_verb"]))
			var/new_reagent_transfer_verb = html_encode(belly_data["reagent_transfer_verb"])
			if(new_reagent_transfer_verb)
				new_reagent_transfer_verb = readd_quotes(new_reagent_transfer_verb)
			if(length(new_reagent_transfer_verb) >= BELLIES_NAME_MIN && length(new_reagent_transfer_verb) <= BELLIES_NAME_MAX)
				new_belly.reagent_transfer_verb = new_reagent_transfer_verb

		if(istext(belly_data["gen_time_display"]))
			var/new_gen_time_display = sanitize(belly_data["gen_time_display"],MAX_MESSAGE_LEN,0,0,0)
			if(new_gen_time_display)
				if(new_gen_time_display in list("10 minutes","30 minutes","1 hour","3 hours","6 hours","12 hours","24 hours"))
					new_belly.gen_time_display = new_gen_time_display
					switch(new_gen_time_display)
						if("10 minutes")
							new_belly.gen_time = 0
						if("30 minutes")
							new_belly.gen_time = 2
						if("1 hour")
							new_belly.gen_time = 5
						if("3 hours")
							new_belly.gen_time = 17
						if("6 hours")
							new_belly.gen_time = 35
						if("12 hours")
							new_belly.gen_time = 71
						if("24 hours")
							new_belly.gen_time = 143

		if(isnum(belly_data["custom_max_volume"]))
			var/new_custom_max_volume = belly_data["custom_max_volume"]
			new_belly.custom_max_volume = CLAMP(new_custom_max_volume, 10, 300)

		if(isnum(belly_data["vorefootsteps_sounds"]))
			var/new_vorefootsteps_sounds = belly_data["vorefootsteps_sounds"]
			if(new_vorefootsteps_sounds == 0)
				new_belly.vorefootsteps_sounds = FALSE
			if(new_vorefootsteps_sounds == 1)
				new_belly.vorefootsteps_sounds = TRUE

		if(islist(belly_data["reagent_mode_flag_list"]))
			new_belly.reagent_mode_flags = 0
			for(var/reagent_flag in belly_data["reagent_mode_flag_list"])
				new_belly.reagent_mode_flags += GLOB.belly_reagent_mode_flag_list[reagent_flag]

		if(istext(belly_data["custom_reagentcolor"]))
			var/custom_reagentcolor = sanitize_hexcolor(belly_data["custom_reagentcolor"], 6, TRUE, default = new_belly.custom_reagentcolor)
			new_belly.custom_reagentcolor = custom_reagentcolor

		if(istext(belly_data["mush_color"]))
			var/mush_color = sanitize_hexcolor(belly_data["mush_color"], 6, TRUE, default = new_belly.mush_color)
			new_belly.mush_color = mush_color

		if(isnum(belly_data["mush_alpha"]))
			var/new_mush_alpha = sanitize_integer(belly_data["mush_alpha"],0,255,initial(new_belly.mush_alpha))
			new_belly.mush_alpha = new_mush_alpha

		if(isnum(belly_data["max_mush"]))
			var/max_mush = belly_data["max_mush"]
			new_belly.max_mush = CLAMP(max_mush, 0, 6000)

		if(isnum(belly_data["min_mush"]))
			var/min_mush = belly_data["min_mush"]
			new_belly.min_mush = CLAMP(min_mush, 0, 100)

		if(isnum(belly_data["item_mush_val"]))
			var/item_mush_val = belly_data["item_mush_val"]
			new_belly.item_mush_val = CLAMP(item_mush_val, 0, 1000)

		if(isnum(belly_data["liquid_overlay"]))
			var/new_liquid_overlay = belly_data["liquid_overlay"]
			if(new_liquid_overlay == 0)
				new_belly.liquid_overlay = FALSE
			if(new_liquid_overlay == 1)
				new_belly.liquid_overlay = TRUE

		if(isnum(belly_data["max_liquid_level"]))
			var/max_liquid_level = belly_data["max_liquid_level"]
			new_belly.max_liquid_level = CLAMP(max_liquid_level, 0, 100)

		if(isnum(belly_data["reagent_touches"]))
			var/new_reagent_touches = belly_data["reagent_touches"]
			if(new_reagent_touches == 0)
				new_belly.reagent_touches = FALSE
			if(new_reagent_touches == 1)
				new_belly.reagent_touches = TRUE

		if(isnum(belly_data["mush_overlay"]))
			var/new_mush_overlay = belly_data["mush_overlay"]
			if(new_mush_overlay == 0)
				new_belly.mush_overlay = FALSE
			if(new_mush_overlay == 1)
				new_belly.mush_overlay = TRUE

		// Liquid Messages
		if(isnum(belly_data["show_fullness_messages"]))
			var/new_show_fullness_messages = belly_data["show_fullness_messages"]
			if(new_show_fullness_messages == 0)
				new_belly.show_fullness_messages = FALSE
			if(new_show_fullness_messages == 1)
				new_belly.show_fullness_messages = TRUE

		if(isnum(belly_data["liquid_fullness1_messages"]))
			var/new_liquid_fullness1_messages = belly_data["liquid_fullness1_messages"]
			if(new_liquid_fullness1_messages == 0)
				new_belly.liquid_fullness1_messages = FALSE
			if(new_liquid_fullness1_messages == 1)
				new_belly.liquid_fullness1_messages = TRUE

		if(isnum(belly_data["liquid_fullness2_messages"]))
			var/new_liquid_fullness2_messages = belly_data["liquid_fullness2_messages"]
			if(new_liquid_fullness2_messages == 0)
				new_belly.liquid_fullness2_messages = FALSE
			if(new_liquid_fullness2_messages == 1)
				new_belly.liquid_fullness2_messages = TRUE

		if(isnum(belly_data["liquid_fullness3_messages"]))
			var/new_liquid_fullness3_messages = belly_data["liquid_fullness3_messages"]
			if(new_liquid_fullness3_messages == 0)
				new_belly.liquid_fullness3_messages = FALSE
			if(new_liquid_fullness3_messages == 1)
				new_belly.liquid_fullness3_messages = TRUE

		if(isnum(belly_data["liquid_fullness4_messages"]))
			var/new_liquid_fullness4_messages = belly_data["liquid_fullness4_messages"]
			if(new_liquid_fullness4_messages == 0)
				new_belly.liquid_fullness4_messages = FALSE
			if(new_liquid_fullness4_messages == 1)
				new_belly.liquid_fullness4_messages = TRUE

		if(isnum(belly_data["liquid_fullness5_messages"]))
			var/new_liquid_fullness5_messages = belly_data["liquid_fullness5_messages"]
			if(new_liquid_fullness5_messages == 0)
				new_belly.liquid_fullness5_messages = FALSE
			if(new_liquid_fullness5_messages == 1)
				new_belly.liquid_fullness5_messages = TRUE

		if(islist(belly_data["fullness1_messages"]))
			var/new_fullness1_messages = sanitize(jointext(belly_data["fullness1_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness1_messages)
				new_belly.set_messages(new_fullness1_messages,BELLY_LIQUID_MESSAGE1, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness2_messages"]))
			var/new_fullness2_messages = sanitize(jointext(belly_data["fullness2_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness2_messages)
				new_belly.set_messages(new_fullness2_messages,BELLY_LIQUID_MESSAGE2, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness3_messages"]))
			var/new_fullness3_messages = sanitize(jointext(belly_data["fullness3_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness3_messages)
				new_belly.set_messages(new_fullness3_messages,BELLY_LIQUID_MESSAGE3, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness4_messages"]))
			var/new_fullness4_messages = sanitize(jointext(belly_data["fullness4_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness4_messages)
				new_belly.set_messages(new_fullness4_messages,BELLY_LIQUID_MESSAGE4, limit = BELLIES_MESSAGE_MAX)

		if(islist(belly_data["fullness5_messages"]))
			var/new_fullness5_messages = sanitize(jointext(belly_data["fullness5_messages"],"\n\n"),BELLIES_MESSAGE_COMBINED,0,0,0)
			if(new_fullness5_messages)
				new_belly.set_messages(new_fullness5_messages,BELLY_LIQUID_MESSAGE5, limit = BELLIES_MESSAGE_MAX)

		// Limits match set_attr
		if(belly_data["drainmode"] in GLOB.belly_drainmodes)
			new_belly.drainmode = belly_data["drainmode"]
		if(isnum(belly_data["belly_mob_mult"]))
			new_belly.belly_mob_mult = CLAMP(belly_data["belly_mob_mult"], 0, 5)
		if(isnum(belly_data["belly_item_mult"]))
			new_belly.belly_item_mult = CLAMP(belly_data["belly_item_mult"], 0, 10)
		if(isnum(belly_data["belly_overall_mult"]))
			new_belly.belly_overall_mult = CLAMP(belly_data["belly_overall_mult"], 0, 5)
		for(var/filter_var in list("autotransfer_whitelist_items", "autotransfer_blacklist_items", "autotransfer_secondary_whitelist_items", "autotransfer_secondary_blacklist_items"))
			if(!islist(belly_data[filter_var]))
				continue
			var/filter_flags = 0
			for(var/flag_name in belly_data[filter_var])
				filter_flags |= GLOB.belly_autotransfer_flags_list_items[flag_name]
			new_belly.vars[filter_var] = filter_flags
		if(isnum(belly_data["metabolism_overlay"]))
			new_belly.metabolism_overlay = !!belly_data["metabolism_overlay"]
		if(isnum(belly_data["metabolism_mush_ratio"]))
			new_belly.metabolism_mush_ratio = CLAMP(belly_data["metabolism_mush_ratio"], 0, 500)
		if(isnum(belly_data["max_ingested"]))
			new_belly.max_ingested = CLAMP(belly_data["max_ingested"], 0, 6000)
		if(istext(belly_data["custom_ingested_color"]))
			new_belly.custom_ingested_color = sanitize_hexcolor(belly_data["custom_ingested_color"], 6, TRUE, default = new_belly.custom_ingested_color)
		if(isnum(belly_data["custom_ingested_alpha"]))
			new_belly.custom_ingested_alpha = CLAMP(belly_data["custom_ingested_alpha"], 0, 255)
		if(isnum(belly_data["custom_reagentalpha"]))
			new_belly.custom_reagentalpha = CLAMP(belly_data["custom_reagentalpha"], 0, 255)

	if(!save_imported_preset(host, preset))
		return FALSE
	if(imported < length(valid_lists))
		to_chat(host, span_warning("[length(valid_lists) - imported] bellies were left out, a preset can hold at most [BELLIES_MAX]."))
	to_chat(host, span_notice("Imported [imported] bell[imported == 1 ? "y" : "ies"] into the preset [preset.name]."))
	return TRUE

/// A fresh copy of the preset at this 1-based index, or null (with an alert) if it can't be read right now
/datum/vore_look/import_panel/proc/load_import_target(mob/user, index)
	var/datum/vore_look/panel = user.vorePanel
	var/list/entry = panel?.preset_entry_at(index)
	if(!entry)
		tgui_alert_async(user, "That preset no longer exists.", "Error!")
		return null
	var/datum/belly_preset/preset = new()
	preset.load_from_data(entry)
	preset.load_belly_data(user.ckey)
	preset.entry_id = preset.name
	return preset

/// The belly in preset with this (not yet encoded) name, ignoring case
/datum/vore_look/import_panel/proc/find_preset_belly(datum/belly_preset/preset, belly_name)
	var/wanted = lowertext(html_encode(belly_name))
	for(var/datum/belly_data/existing_belly as anything in preset.preset_belly_data)
		if(lowertext(existing_belly.name) == wanted)
			return existing_belly
	return null

/datum/belly_data/proc/get_unused_import_damage()
	return max(digest_max - (digest_brute + digest_burn + digest_oxy + digest_tox + digest_clone), 0)

/// DEPRECATED: turns a belly_prefs entry into the export format, so it goes through the same validation as any import
/datum/vore_look/import_panel/proc/convert_legacy_belly(list/legacy)
	var/list/converted = legacy.Copy()
	var/datum/belly_data/defaults = new()

	// Savefiles leave out anything that was still at its default
	if(!converted["name"])
		converted["name"] = defaults.name
	for(var/damage_var in list("digest_brute", "digest_burn", "digest_oxy", "digest_tox", "digest_clone"))
		if(isnull(converted[damage_var]))
			converted[damage_var] = defaults.vars[damage_var]

	converted["mode"] = converted["digest_mode"]
	converted["item_mode"] = converted["item_digest_mode"]
	converted["reagent_chosen"] = converted["reagentid"]

	// Stored in deciseconds, exported in seconds
	if(isnum(converted["escapetime"]))
		converted["escapetime"] /= 10
	if(isnum(converted["autotransferwait"]))
		converted["autotransferwait"] /= 10

	// Bitfields are exported as lists of flag names
	if(isnum(converted["mode_flags"]))
		converted["addons"] = legacy_flag_names(converted["mode_flags"], GLOB.belly_mode_flag_list)
	if(isnum(converted["reagent_mode_flags"]))
		converted["reagent_mode_flag_list"] = legacy_flag_names(converted["reagent_mode_flags"], GLOB.belly_reagent_mode_flag_list)
	for(var/filter_var in list("autotransfer_whitelist", "autotransfer_blacklist", "autotransfer_secondary_whitelist", "autotransfer_secondary_blacklist"))
		if(isnum(converted[filter_var]))
			converted[filter_var] = legacy_flag_names(converted[filter_var], GLOB.belly_autotransfer_flags_list)
	for(var/filter_var in list("autotransfer_whitelist_items", "autotransfer_blacklist_items", "autotransfer_secondary_whitelist_items", "autotransfer_secondary_blacklist_items"))
		if(isnum(converted[filter_var]))
			converted[filter_var] = legacy_flag_names(converted[filter_var], GLOB.belly_autotransfer_flags_list_items)

	var/list/emotes = converted["emote_lists"]
	if(islist(emotes))
		var/static/list/emote_keys = list(
			"emotes_digest" = DM_DIGEST,
			"emotes_hold" = DM_HOLD,
			"emotes_holdabsorbed" = DM_HOLD_ABSORBED,
			"emotes_absorb" = DM_ABSORB,
			"emotes_heal" = DM_HEAL,
			"emotes_drain" = DM_DRAIN,
			"emotes_steal" = DM_SIZE_STEAL,
			"emotes_egg" = DM_EGG,
			"emotes_shrink" = DM_SHRINK,
			"emotes_grow" = DM_GROW,
			"emotes_unabsorb" = DM_UNABSORB,
		)
		for(var/export_key in emote_keys)
			converted[export_key] = emotes[emote_keys[export_key]]

	return converted

/datum/vore_look/import_panel/proc/legacy_flag_names(bitfield, list/flags)
	var/list/names = list()
	for(var/flag_name in flags)
		if(bitfield & flags[flag_name])
			names += flag_name
	return names

/// Copy of an imported value with every string in it html decoded
/datum/vore_look/import_panel/proc/decode_import_value(value, depth = 0)
	if(istext(value))
		return html_decode(value)
	// Nothing legitimate nests deeper than a list of emote lists
	if(!islist(value) || depth > 3)
		return value
	var/list/source = value
	var/list/decoded = list()
	for(var/key in source)
		if(istext(key) && !isnull(source[key]))
			decoded[key] = decode_import_value(source[key], depth + 1)
		else
			decoded += list(decode_import_value(key, depth + 1))
	return decoded
