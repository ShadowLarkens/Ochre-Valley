/// Most presets a single ckey may have on disk
#define MAX_BELLY_PRESETS 110

/// Stored in data/player_saves/c/ckey/vore/presets/filename.json
/datum/belly_preset
	var/name = "Default"
	var/icon = "list"
	var/filename = "default.json"

	// Data
	var/list/datum/belly_data/bellies = list()
	var/list/slots = list()

/// Load everything
/datum/belly_preset/proc/load_from_data(list/data)
	name = data["name"] || initial(name)
	icon = data["icon"] || initial(icon)
	slots = islist(data["slots"]) ? data["slots"] : list()

	LAZYCLEARLIST(bellies)
	for(var/belly_data in data["bellies"])
		var/datum/belly_data/bd = new()
		bd.deserialize(belly_data)
		bellies += bd

	// If we have no graph positions on any belly, lay us out automatically
	for(var/datum/belly_data/bd as anything in bellies)
		if(bd.graph_pos_x != 0 || bd.graph_pos_y != 0)
			return

	var/x = 0
	for(var/datum/belly_data/bd as anything in bellies)
		bd.graph_pos_x = x
		x += 30*14 // 30 rem at 14pt

/// Load from a file
/datum/belly_preset/proc/load_from_file(dir, filename)
	src.filename = filename
	var/text = file2text("[dir]/[filename]")
	var/data = json_decode(text)
	load_from_data(data)

/datum/belly_preset/proc/save(list/data)
	data["name"] = name
	data["icon"] = icon
	data["slots"] = slots

	var/list/serialized_bellies = list()
	for(var/datum/belly_data/belly_data in bellies)
		UNTYPED_LIST_ADD(serialized_bellies, belly_data.serialize())
	data["bellies"] = serialized_bellies

/// Write to filename in the given ckey's preset directory, replacing it. TRUE on success.
/datum/belly_preset/proc/write_to_disk(ckey)
	var/list/data = list()
	save(data)
	var/fqpath = "[get_vore_preset_directory(ckey)]/[filename]"
	// text2file appends, so clear out the old file first
	if(fexists(fqpath))
		fdel(fqpath)
	. = text2file(json_encode(data), fqpath)

/// Apply the preset to the current character (this is an overwriting operation)
/datum/belly_preset/proc/apply_to_mob(mob/living/pred)
	pred.release_vore_contents(silent = TRUE)
	QDEL_LIST(pred.vore_organs)

	for(var/datum/belly_data/preset_belly as anything in bellies)
		var/obj/belly/B = new /obj/belly(pred)
		B.deserialize(preset_belly.serialize())

	pred.ensure_vore_selected()

/proc/get_vore_preset_directory(ckey)
	return "data/player_saves/[copytext(ckey,1,2)]/[ckey]/vore/presets/"

/// Picks an unused filename (without touching disk) for a new preset
/proc/make_vore_preset_filename(ckey)
	var/dir = get_vore_preset_directory(ckey)
	var/i = 0
	while(fexists("[dir]/preset_[i].json"))
		i++
	return "preset_[i].json"

/// Loads the preset targeting the given character slot, or null if there isn't one
/proc/find_vore_preset_for_slot(ckey, slot)
	if(!ckey || !slot)
		return null
	var/dir = get_vore_preset_directory(ckey)
	for(var/filename in flist(dir))
		if(!endswith(filename, ".json"))
			continue
		var/datum/belly_preset/preset = new()
		preset.load_from_file(dir, filename)
		if(slot in preset.slots)
			return preset
	return null


// Vorepanel handling for this

/datum/vore_look
	var/datum/belly_preset/active_preset
	/// The belly_data within active_preset currently being viewed/edited
	var/datum/belly_data/selected_preset_belly
	/// Cached result of get_available_presets(), null when it needs rebuilding
	var/list/cached_presets
	/// Whether active_preset has edits that haven't been written to disk with save_preset()
	var/active_preset_unsaved = FALSE

/// Drop the cached preset list; call whenever a preset file is created, saved, renamed or deleted
/datum/vore_look/proc/invalidate_preset_cache()
	cached_presets = null

/// Returns the list of presets on disk, cached after the first read
/datum/vore_look/proc/get_available_presets()
	if(!host.ckey)
		return null

	if(!isnull(cached_presets))
		return cached_presets

	cached_presets = build_available_presets()
	return cached_presets

/datum/vore_look/proc/build_available_presets()
	var/dir = get_vore_preset_directory(host.ckey)
	var/list/presets_raw = flist(dir)

	var/list/presets = list()
	for(var/filename in presets_raw)
		if(endswith(filename, ".json"))
			var/json = json_decode(file2text("[dir]/[filename]"))
			UNTYPED_LIST_ADD(presets, list(
				"name" = json["name"],
				"icon" = json["icon"],
				"filename" = filename,
			))

	return presets

/// TRUE if filename is a preset file that exists for our ckey. Always check this before touching a client-supplied filename.
/datum/vore_look/proc/is_valid_preset_filename(filename)
	for(var/list/entry in get_available_presets())
		if(entry["filename"] == filename)
			return TRUE
	return FALSE

/datum/vore_look/proc/load_preset(filename)
	if(!host.ckey || !is_valid_preset_filename(filename))
		return FALSE

	var/dir = get_vore_preset_directory(host.ckey)
	var/fqpath = "[dir]/[filename]"
	if(!fexists(fqpath))
		return FALSE

	close_preset()
	active_preset = new()
	active_preset.load_from_file(dir, filename)
	return TRUE

/datum/vore_look/proc/save_preset()
	if(!active_preset || !host.ckey)
		return FALSE
	if(!active_preset.write_to_disk(host.ckey))
		return FALSE
	invalidate_preset_cache()
	active_preset_unsaved = FALSE
	return TRUE

/// Tab data for the selected belly within the active preset, same shape as get_selected_data()
/datum/vore_look/proc/get_selected_preset_data()
	if(!active_preset || !(selected_preset_belly in active_preset.bellies))
		return null
	return get_belly_tab_data(selected_preset_belly)

/// UI data for the currently loaded preset, or null if none is loaded
/datum/vore_look/proc/get_active_preset_data()
	if(!active_preset)
		return null

	var/list/preset_bellies = list()
	for(var/datum/belly_data/bd as anything in active_preset.bellies)
		UNTYPED_LIST_ADD(preset_bellies, list(
			"name" = bd.name,
			"display_name" = bd.display_name,
			"ref" = "\ref[bd]",
			"selected" = (bd == selected_preset_belly),
			"interactions" = bd.get_ui_data(BELLYDATA_INTERACTIONS),
		))

	var/list/all_slots = host.client.prefs.get_all_character_slots()

	var/list/slots = list()
	for(var/slot in active_preset.slots)
		var/list/slot_data = all_slots[slot]
		UNTYPED_LIST_ADD(slots, list(
			"name" = slot_data["real_name"],
			"id" = slot
		))

	return list(
		"name" = active_preset.name,
		"icon" = active_preset.icon,
		"filename" = active_preset.filename,
		"slots" = slots,
		"bellies" = preset_bellies,
		"unsaved" = active_preset_unsaved,
	)

/// Writes a preset changed by an import to disk and lets the main vore panel know about it
/datum/vore_look/proc/save_imported_preset(mob/user, datum/belly_preset/preset, is_new)
	if(!user.ckey)
		return FALSE
	if(is_new)
		if(length(flist(get_vore_preset_directory(user.ckey))) >= MAX_BELLY_PRESETS)
			tgui_alert_async(user, "You can have at most [MAX_BELLY_PRESETS] presets.", "Error!")
			return FALSE
		preset.filename = make_vore_preset_filename(user.ckey)
	if(!preset.write_to_disk(user.ckey))
		tgui_alert_async(user, "The preset could not be saved.", "Error!")
		return FALSE
	var/datum/vore_look/panel = user.vorePanel
	if(panel)
		panel.invalidate_preset_cache()
		// Reload it if it's open, load_import_target() made sure it has no unsaved changes
		if(panel.active_preset?.filename == preset.filename && !panel.active_preset_unsaved)
			panel.load_preset(preset.filename)
		SStgui.update_uis(panel)
	return TRUE

/// TRUE if the active preset already has a belly with this name, ignoring case
/datum/vore_look/proc/preset_has_belly_named(belly_name)
	for(var/datum/belly_data/bd as anything in active_preset.bellies)
		if(lowertext(bd.name) == lowertext(belly_name))
			return bd
	return null

/// Looks up a belly in the active preset by the "ref" sent in get_active_preset_data()
/datum/vore_look/proc/locate_preset_belly(ref)
	if(!active_preset)
		return null
	var/datum/belly_data/bd = locate(ref)
	if(!(bd in active_preset.bellies))
		return null
	return bd

/// If the active preset has unsaved edits, ask before throwing them away. TRUE if it's fine to continue.
/datum/vore_look/proc/confirm_discard_preset(mob/user)
	if(!active_preset || !active_preset_unsaved)
		return TRUE
	return tgui_alert(user, "[active_preset.name] has unsaved changes. Discard them?", "Unsaved Preset", list("Cancel", "Discard")) == "Discard"

/// Clears the loaded preset without saving
/datum/vore_look/proc/close_preset()
	QDEL_NULL(active_preset)
	selected_preset_belly = null
	active_preset_unsaved = FALSE

/// Handles every ui_act action starting with "preset_". See README.md for the list.
/datum/vore_look/proc/preset_act(action, list/params, mob/user)
	if(!host.ckey)
		return FALSE

	switch(action)
		if("preset_load")
			if(!confirm_discard_preset(user))
				return FALSE
			return load_preset(params["filename"])

		if("preset_close")
			if(!confirm_discard_preset(user))
				return FALSE
			close_preset()
			return TRUE

		if("preset_new")
			if(length(get_available_presets()) >= MAX_BELLY_PRESETS)
				tgui_alert_async(user, "You can have at most [MAX_BELLY_PRESETS] presets.", "Error!")
				return FALSE
			// Not encoded by the input, sanitize() does that
			var/new_name = sanitize(tgui_input_text(user, "Name the new preset.", "New Preset", max_length = MAX_NAME_LEN, encode = FALSE), MAX_NAME_LEN)
			if(!length(new_name))
				return FALSE
			var/contents = tgui_alert(user, "What should [new_name] start with?", "New Preset", list("Current Bellies", "Nothing", "Cancel"))
			if(!contents || contents == "Cancel")
				return FALSE
			if(!confirm_discard_preset(user))
				return FALSE

			close_preset()
			active_preset = new()
			active_preset.name = new_name
			active_preset.filename = make_vore_preset_filename(host.ckey)
			if(contents == "Current Bellies")
				for(var/obj/belly/B as anything in host.vore_organs)
					active_preset.bellies += B.belly_data.clone()
			// Written immediately so it shows up in the list and owns its filename
			save_preset()
			return TRUE

		if("preset_save")
			return save_preset()

		if("preset_delete")
			var/filename = params["filename"]
			if(!is_valid_preset_filename(filename))
				return FALSE
			if(tgui_alert(user, "Delete this preset? This can't be undone.", "Delete Preset", list("Cancel", "Delete")) != "Delete")
				return FALSE
			if(active_preset?.filename == filename)
				close_preset()
			var/deleted = fdel("[get_vore_preset_directory(host.ckey)]/[filename]")
			log_game("VORE SAVE: [host.ckey]: [deleted ? "deleted" : "FAILED to delete"] preset [filename].")
			invalidate_preset_cache()
			return TRUE

	// Everything below edits the loaded preset
	if(!active_preset)
		to_chat(user, span_warning("You do not have a preset active."))
		return FALSE

	switch(action)
		if("preset_rename")
			var/new_name = sanitize(params["name"], MAX_NAME_LEN)
			if(!length(new_name))
				return FALSE
			active_preset.name = new_name
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_set_icon")
			var/new_icon = params["icon"]
			if(!istext(new_icon) || length(new_icon) > 32 || !findtext(new_icon, regex(@"^[a-z0-9-]+$")))
				return FALSE
			active_preset.icon = new_icon
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_apply")
			if(!isliving(host))
				to_chat(user, span_danger("This is unavailable when the host is not a living mob."))
				return
			if(tgui_alert(user, "WARNING: This will overwrite all mob bellies with this preset and release all prey!!!", "Overwrite Mob Bellies?", list("Cancel", "Overwrite")) != "Overwrite")
				return FALSE
			active_preset.apply_to_mob(host)
			return TRUE

		if("preset_add_slot")
			var/list/all_slots = host.client.prefs.get_all_character_slots()
			all_slots -= active_preset.slots

			var/list/names = list()
			for(var/list/slot in all_slots)
				if(!slot["real_name"])
					continue
				names["[slot["real_name"]] ([slot["species"]]) (Slot #[slot["index"]])"] = slot["index"]

			var/item = tgui_input_list(user, "What slot do you want [active_preset.name] to apply to?", "Preset Slot Selection", names)
			if(!item)
				return TRUE

			active_preset.slots += names[item]
			to_chat(user, "Added slot #[names[item]] to \"[active_preset.name]\".")
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_del_slot")
			var/slot = text2num(params["slot"])
			if(slot in active_preset.slots)
				active_preset.slots -= slot
				to_chat(user, "Removed slot #[slot] from \"[active_preset.name]\".")
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_pick_belly")
			var/datum/belly_data/bd = locate_preset_belly(params["ref"])
			if(!bd)
				return FALSE
			selected_preset_belly = bd
			return TRUE

		if("preset_add_belly")
			if(length(active_preset.bellies) >= BELLIES_MAX)
				return FALSE
			var/new_name = html_encode(params["name"])
			if(length(new_name) > BELLIES_NAME_MAX || length(new_name) < BELLIES_NAME_MIN)
				tgui_alert_async(user, "Entered belly name length invalid (must be longer than [BELLIES_NAME_MIN], no more than than [BELLIES_NAME_MAX]).", "Error!")
				return FALSE
			if(preset_has_belly_named(new_name))
				tgui_alert_async(user, "No duplicate belly names, please.", "Error!")
				return FALSE
			var/datum/belly_data/bd = new()
			bd.name = new_name
			active_preset.bellies += bd
			selected_preset_belly = bd
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_overwrite_from_current")
			if(!length(host.vore_organs))
				return FALSE
			var/datum/belly_preset/target = active_preset
			// Nothing to lose in an empty preset
			if(length(active_preset.bellies))
				var/list/old_names = list()
				for(var/datum/belly_data/old_belly as anything in active_preset.bellies)
					old_names += old_belly.name
				if(tgui_alert(user, "WARNING: This will overwrite [english_list(old_names)] in [active_preset.name] with your current bellies.", "Overwrite Preset Bellies?", list("Cancel", "Overwrite")) != "Overwrite")
					return FALSE
			// The preset may have been closed or swapped while the alert was open
			if(active_preset != target)
				return FALSE
			var/list/new_bellies = list()
			for(var/obj/belly/B as anything in host.vore_organs)
				new_bellies += B.belly_data.clone()
			active_preset.bellies = new_bellies
			selected_preset_belly = null
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_copy_live_belly")
			if(length(active_preset.bellies) >= BELLIES_MAX)
				return FALSE
			var/obj/belly/B = selected_belly
			if(!istype(B) || !(B in host.vore_organs))
				return FALSE
			var/datum/belly_data/already_made = preset_has_belly_named(B.belly_data.name)
			if(already_made)
				if(tgui_alert(user, "This will overwrite [B.belly_data.name] with current values, are you sure?", "OVERWRITE", list("No", "Yes")) != "Yes")
					return FALSE
				active_preset.bellies -= already_made
			var/datum/belly_data/bd = B.belly_data.clone()
			active_preset.bellies += bd
			selected_preset_belly = bd
			active_preset_unsaved = TRUE
			return TRUE

	return FALSE

#undef MAX_BELLY_PRESETS
