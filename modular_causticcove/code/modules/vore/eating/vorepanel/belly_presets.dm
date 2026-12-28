/// Most presets a single ckey may have on disk
#define MAX_BELLY_PRESETS 110
/// Schema version stamped into presets.json on every write
#define VORE_PRESETS_VERSION "0.1"

/proc/get_vore_directory(ckey)
	return "data/player_saves/[copytext(ckey,1,2)]/[ckey]/vore/"

/// Belly data files are shared by presets and live here
/proc/get_vore_belly_directory(ckey)
	return "[get_vore_directory(ckey)]bellies/"

/// Every preset lives as one entry in this one file
/proc/get_vore_presets_path(ckey)
	return "[get_vore_directory(ckey)]presets.json"

/// The presets from presets.json, or an empty list when missing or unreadable. Untyped list of {name, icon, bellies, slots}
/proc/read_vore_presets(ckey)
	if(!ckey)
		return list()
	if(!fexists(get_vore_presets_path(ckey)))
		return list()
	var/data = json_decode(file2text(get_vore_presets_path(ckey)))
	if(!islist(data) || !islist(data["presets"]))
		return list()
	return data["presets"]

/// Wraps a presets list in the versioned presets.json envelope. Untyped
/proc/encode_vore_presets(list/presets)
	return json_encode(list(
		"presets" = presets,
		"version" = VORE_PRESETS_VERSION,
	))

/// Reduces a name to something safe to use as a file stem: a-zA-Z0-9_ only, everything else becomes _
/proc/sanitize_filename_stem(name)
	var/stem = ""
	stem = replacetext(regex(@"[^a-zA-Z0-9_]"), name, "_")
	stem = replacetext(regex(@"^_+|_+$"), stem, "")
	return length(stem) ? stem : "belly"

/// TRUE if filename is safe to join onto a save directory: a plain *.json name with no path separators
/proc/is_safe_belly_filename(filename)
	return istext(filename) && endswith(filename, ".json") && !findtext(filename, "/") && !findtext(filename, "\\")

/// Belly files in this ckey's bellies/ directory that the preset does not yet reference. Maps a display label to the filename
/proc/get_referenceable_belly_files(ckey, datum/belly_preset/preset)
	var/dir = get_vore_belly_directory(ckey)

	var/list/owned = list()
	for(var/filename in preset.bellies)
		owned[filename] = TRUE
	for(var/datum/belly_data/bd as anything in preset.preset_belly_data)
		if(length(bd.filename))
			owned[bd.filename] = TRUE

	var/list/available = list()
	for(var/filename in flist(dir))
		if(!is_safe_belly_filename(filename) || owned[filename])
			continue
		var/label = filename
		var/data = json_decode(file2text("[dir][filename]"))
		if(islist(data))
			var/display = data["display_name"] || html_decode(data["name"])
			if(length(display))
				label = display
		// Include the filename so same-named bellies stay distinguishable
		available["[label] ([filename])"] = filename
	return available

/// Deletes belly files no preset entry references anymore. Shared files belonging to other presets survive.
/proc/prune_orphan_belly_files(ckey)
	var/dir = get_vore_belly_directory(ckey)
	var/list/referenced = list()
	for(var/list/entry in read_vore_presets(ckey))
		if(!islist(entry))
			continue
		for(var/filename in entry["bellies"])
			if(is_safe_belly_filename(filename))
				referenced[filename] = TRUE
	for(var/filename in flist(dir))
		if(!(filename in referenced) && is_safe_belly_filename(filename))
			fdel("[dir][filename]")

/// The 1-based position of the preset in presets.json that targets this character slot, or null
/proc/find_vore_preset_slot(ckey, slot)
	if(!ckey || !slot)
		return null
	var/list/entries = read_vore_presets(ckey)
	for(var/i in 1 to length(entries))
		var/list/entry = entries[i]
		if(!islist(entry) || !(slot in entry["slots"]))
			continue
		return i
	return null

/// Loads the preset targeting the given character slot, or null if there isn't one
/proc/find_vore_preset_for_slot(ckey, slot)
	var/index = find_vore_preset_slot(ckey, slot)
	if(!index)
		return null
	var/datum/belly_preset/preset = new()
	preset.load_from_data(read_vore_presets(ckey)[index])
	preset.load_belly_data(ckey)
	return preset


// Belly files, shared between presets

/// Read this datum from bellies/belly_filename. TRUE on success.
/datum/belly_data/proc/load_from_file(dir, belly_filename)
	if(!is_safe_belly_filename(belly_filename))
		return FALSE
	var/fqpath = "[dir]/[belly_filename]"
	if(!fexists(fqpath))
		return FALSE
	var/data = json_decode(file2text(fqpath))
	if(!islist(data))
		return FALSE
	deserialize(data)
	filename = belly_filename
	return TRUE

/// Write this datum to dir/belly_filename, replacing it. TRUE on success.
/datum/belly_data/proc/write_to_disk(dir, belly_filename)
	if(!is_safe_belly_filename(belly_filename))
		return FALSE
	var/fqpath = "[dir]/[belly_filename]"
	// text2file appends, so clear out the old file first
	if(fexists(fqpath))
		fdel(fqpath)
	if(!text2file(json_encode(serialize()), fqpath))
		return FALSE
	filename = belly_filename
	return TRUE


// Presets

/// Not saved itself: name, icon, and which belly files and character slots it maps to
/datum/belly_preset
	var/name = "Default"
	var/icon = "list"
	/// Belly file names (in the ckey's bellies/ directory) this preset references. Files may be shared with other presets
	var/list/bellies = list()
	var/list/slots = list()
	/// The loaded preset's name at load time, used to find its presets.json entry for in-place saves even mid-rename. Null until first saved
	var/entry_id
	/// Working copies of the referenced belly files, loaded by load_belly_data()
	var/list/datum/belly_data/preset_belly_data = list()

/datum/belly_preset/Destroy(force=FALSE)
	QDEL_LIST(preset_belly_data)
	return ..()

/// Load the non-belly metadata. Belly files are loaded separately with load_belly_data()
/datum/belly_preset/proc/load_from_data(list/data)
	name = data["name"] || initial(name)
	icon = data["icon"] || initial(icon)
	slots = islist(data["slots"]) ? data["slots"] : list()

	LAZYCLEARLIST(bellies)
	if(!islist(data["bellies"]))
		return
	for(var/filename in data["bellies"])
		if(is_safe_belly_filename(filename))
			bellies += filename

/// Loads one belly file into preset_belly_data and records its identity for re-saving. Returns the datum, null on failure
/datum/belly_preset/proc/load_belly_file(ckey, belly_filename)
	if(!is_safe_belly_filename(belly_filename))
		return null
	var/datum/belly_data/bd = new()
	if(!bd.load_from_file(get_vore_belly_directory(ckey), belly_filename))
		qdel(bd)
		return null
	bd.filename = belly_filename
	preset_belly_data += bd
	return bd

/// Reads every belly file this preset references into preset_belly_data
/datum/belly_preset/proc/load_belly_data(ckey)
	QDEL_LIST(preset_belly_data)
	for(var/filename in bellies)
		load_belly_file(ckey, filename)

	// If we have no graph positions on any belly, lay us out automatically
	for(var/datum/belly_data/bd as anything in preset_belly_data)
		if(bd.graph_pos_x != 0 || bd.graph_pos_y != 0)
			return

	var/x = 0
	for(var/datum/belly_data/bd as anything in preset_belly_data)
		bd.graph_pos_x = x
		x += 30*14 // 30 rem at 14pt

/// Writes every belly file this preset holds, then merges our entry into the presets.json array. TRUE on success.
/// `user` receives a warning when a new preset's name was taken between creation and save.
/datum/belly_preset/proc/save_to_disk(ckey, mob/user)
	var/belly_dir = get_vore_belly_directory(ckey)
	var/list/entries = read_vore_presets(ckey)

	// The entry this datum owns in presets.json, identified by the name it was loaded with
	// (entry_id), so a rename replaces the same entry in place under the new name.
	// A brand-new preset (no entry_id yet) is only safe to append when its name is unused.
	var/list/old_entry
	if(length(entry_id))
		for(var/list/entry in entries)
			if(islist(entry) && entry["name"] == entry_id)
				old_entry = entry
				break
	else
		// First save of a new preset: refuse to collide with an existing name
		for(var/list/entry in entries)
			if(islist(entry) && entry["name"] == name)
				if(user)
					to_chat(user, span_warning("A preset named \"[name]\" already exists. Rename this one before saving."))
				return FALSE

	// Filenames claimed by other presets.json entries, so new files never land on top of them.
	// Files this datum already loaded are NOT reserved: that's how references are shared.
	var/list/reserved = list()
	for(var/list/entry in entries)
		if(!islist(entry) || entry == old_entry)
			continue
		for(var/belly_file in entry["bellies"])
			if(istext(belly_file))
				reserved[belly_file] = TRUE

	// Keep the filenames this datum already has so re-saving doesn't churn files around,
	// writing back to files shared with other presets. A file gone from disk gets a fresh one.
	var/list/filenames = list()
	for(var/datum/belly_data/bd as anything in preset_belly_data)
		if(length(bd.filename) && fexists("[belly_dir][bd.filename]"))
			UNTYPED_LIST_ADD(filenames, bd.filename)
			continue
		var/stem = sanitize_filename_stem(html_decode(bd.name))
		var/belly_file = "[stem].json"
		var/suffix = 0
		while(belly_file in reserved)
			suffix++
			belly_file = "[stem]_[suffix].json"
		bd.write_to_disk(belly_dir, belly_file)
		UNTYPED_LIST_ADD(filenames, belly_file)
		reserved[belly_file] = TRUE

	// Files this belly previously used but no longer maps to become prunable
	bellies = filenames

	// Replace our old entry in place, or append a new one
	if(old_entry)
		entries[entries.Find(old_entry)] = to_entry_data()
	else
		UNTYPED_LIST_ADD(entries, to_entry_data())
	// Our entry now lives under the current name, even if it was just renamed
	entry_id = name

	write_vore_presets(ckey, entries)
	prune_orphan_belly_files(ckey)
	return TRUE

/// Replaces presets.json with the given presets array. TRUE on success.
/proc/write_vore_presets(ckey, list/presets)
	var/presets_path = get_vore_presets_path(ckey)
	// text2file appends, so clear out the old file first
	if(fexists(presets_path))
		fdel(presets_path)
	return text2file(encode_vore_presets(presets), presets_path)

/// This preset exactly as it appears in presets.json, in the order the keys are written
/datum/belly_preset/proc/to_entry_data()
	return list(
		"name" = name,
		"icon" = icon,
		"bellies" = bellies.Copy(),
		"slots" = slots.Copy(),
	)

/// Apply the preset to the current character (this is an overwriting operation)
/datum/belly_preset/proc/apply_to_mob(mob/living/pred)
	pred.release_vore_contents(silent = TRUE)
	QDEL_LIST(pred.vore_organs)

	for(var/datum/belly_data/preset_belly as anything in preset_belly_data)
		var/obj/belly/B = new /obj/belly(pred)
		B.deserialize(preset_belly.serialize())

	pred.ensure_vore_selected()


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
	var/list/presets = list()
	var/list/entries = read_vore_presets(host.ckey)
	for(var/list/entry in entries)
		if(!islist(entry))
			continue
		UNTYPED_LIST_ADD(presets, list(
			"name" = entry["name"],
			"icon" = entry["icon"],
		))

	return presets

/// The entry at this 1-based index in presets.json, or null if there isn't one. Always check this before touching a client-supplied index.
/datum/vore_look/proc/preset_entry_at(index)
	var/list/entries = read_vore_presets(host.ckey)
	return LAZYACCESS(entries, index)

/datum/vore_look/proc/load_preset(index)
	var/list/entry = preset_entry_at(index)
	if(!host.ckey || !entry)
		return FALSE

	close_preset()
	active_preset = new()
	active_preset.load_from_data(entry)
	active_preset.load_belly_data(host.ckey)
	active_preset.entry_id = active_preset.name
	return TRUE

/datum/vore_look/proc/save_preset()
	if(!active_preset || !host.ckey)
		return FALSE
	if(!active_preset.save_to_disk(host.ckey, host))
		return FALSE
	invalidate_preset_cache()
	active_preset_unsaved = FALSE
	return TRUE

/// Tab data for the selected belly within the active preset, same shape as get_selected_data()
/datum/vore_look/proc/get_selected_preset_data()
	if(!active_preset || !(selected_preset_belly in active_preset.preset_belly_data))
		return null
	return get_belly_tab_data(selected_preset_belly)

/// UI data for the currently loaded preset, or null if none is loaded
/datum/vore_look/proc/get_active_preset_data()
	if(!active_preset)
		return null

	var/list/preset_bellies = list()
	for(var/datum/belly_data/bd as anything in active_preset.preset_belly_data)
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
		"slots" = slots,
		"bellies" = preset_bellies,
		"unsaved" = active_preset_unsaved,
	)

/// Appends a new preset built by an import to presets.json and lets the main vore panel know about it. TRUE on success.
/datum/vore_look/proc/save_imported_preset(mob/user, datum/belly_preset/preset)
	if(!user.ckey)
		return FALSE
	if(length(read_vore_presets(user.ckey)) >= MAX_BELLY_PRESETS)
		tgui_alert_async(user, "You can have at most [MAX_BELLY_PRESETS] presets.", "Error!")
		return FALSE
	if(!preset.save_to_disk(user.ckey))
		tgui_alert_async(user, "The preset could not be saved.", "Error!")
		return FALSE
	var/datum/vore_look/panel = user.vorePanel
	if(panel)
		panel.invalidate_preset_cache()
	SStgui.update_uis(panel)
	return TRUE

/// TRUE if some preset on disk other than `except` already uses this name. Preset names are their identity, so they must be unique
/datum/vore_look/proc/preset_name_taken(new_name, datum/belly_preset/except)
	for(var/list/entry in read_vore_presets(host.ckey))
		if(!islist(entry))
			continue
		if(entry["name"] != new_name)
			continue
		// The name of the entry our own except-preset was loaded from is not a conflict
		if(except && except.entry_id == new_name)
			continue
		return TRUE
	return FALSE

/// TRUE if the active preset already has a belly with this name, ignoring case
/datum/vore_look/proc/preset_has_belly_named(belly_name)
	for(var/datum/belly_data/bd as anything in active_preset.preset_belly_data)
		if(lowertext(bd.name) == lowertext(belly_name))
			return bd
	return null

/// Looks up a belly in the active preset by the "ref" sent in get_active_preset_data()
/datum/vore_look/proc/locate_preset_belly(ref)
	if(!active_preset)
		return null
	var/datum/belly_data/bd = locate(ref)
	if(!(bd in active_preset.preset_belly_data))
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

/// Handles every ui_act action starting with "preset_".
/datum/vore_look/proc/preset_act(action, list/params, mob/user)
	if(!host.ckey)
		return FALSE

	switch(action)
		if("preset_load")
			if(!confirm_discard_preset(user))
				return FALSE
			return load_preset(params["index"])

		if("preset_close")
			if(!confirm_discard_preset(user))
				return FALSE
			close_preset()
			return TRUE

		if("preset_new")
			if(length(get_available_presets()) >= MAX_BELLY_PRESETS)
				tgui_alert_async(user, "You can have at most [MAX_BELLY_PRESETS] presets.", "Error!")
				return FALSE
			// Not encoded by the input, sanitize() does that. Names are the preset identity, so they must be unique
			var/new_name = sanitize(tgui_input_text(user, "Name the new preset.", "New Preset", max_length = MAX_NAME_LEN, encode = FALSE), MAX_NAME_LEN)
			if(!length(new_name))
				return FALSE
			if(preset_name_taken(new_name))
				tgui_alert_async(user, "A preset called \"[new_name]\" already exists.", "Error!")
				return FALSE
			var/contents = tgui_alert(user, "What should [new_name] start with?", "New Preset", list("Current Bellies", "Nothing", "Cancel"))
			if(!contents || contents == "Cancel")
				return FALSE
			if(!confirm_discard_preset(user))
				return FALSE

			close_preset()
			active_preset = new()
			active_preset.name = new_name
			if(contents == "Current Bellies")
				for(var/obj/belly/B as anything in host.vore_organs)
					active_preset.preset_belly_data += B.belly_data.clone()
			// Written immediately so it shows up in the list on disk like every other preset
			save_preset()
			return TRUE

		if("preset_save")
			return save_preset()

		if("preset_delete")
			var/index = text2num(params["index"])
			var/list/entry = preset_entry_at(index)
			if(!entry)
				return FALSE
			if(tgui_alert(user, "Delete this preset? This can't be undone.", "Delete Preset", list("Cancel", "Delete")) != "Delete")
				return FALSE
			if(active_preset?.entry_id == entry["name"])
				close_preset()
			var/list/entries = read_vore_presets(host.ckey)
			entries.Cut(index, index + 1)
			var/deleted = write_vore_presets(host.ckey, entries)
			prune_orphan_belly_files(host.ckey)
			log_game("VORE SAVE: [host.ckey]: [deleted ? "deleted" : "FAILED to delete"] preset [entry["name"]].")
			invalidate_preset_cache()
			return TRUE

	// Everything below edits the loaded preset
	if(!active_preset)
		to_chat(user, span_warning("You do not have a preset active."))
		return FALSE

	// Only the active preset can be deleted, identified by the name of its entry
	if(action == "preset_delete_active")
		var/index
		var/list/entries = read_vore_presets(host.ckey)
		for(var/i = 1; i <= length(entries); i++)
			var/list/entry = entries[i]
			if(islist(entry) && entry["name"] == active_preset.name)
				index = i
				break
		if(!index)
			to_chat(user, span_warning("This preset no longer exists on disk."))
			return FALSE
		return preset_act("preset_delete", list("index" = "[index]"), user)

	switch(action)
		if("preset_rename")
			var/new_name = sanitize(params["name"], MAX_NAME_LEN)
			if(!length(new_name))
				return FALSE
			// Renaming onto another preset's name would clobber it on the next save
			if(new_name != active_preset.name && preset_name_taken(new_name))
				to_chat(user, span_warning("A preset called \"[new_name]\" already exists."))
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
			if(length(active_preset.preset_belly_data) >= BELLIES_MAX)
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
			active_preset.preset_belly_data += bd
			selected_preset_belly = bd
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_add_belly_reference")
			if(length(active_preset.preset_belly_data) >= BELLIES_MAX)
				tgui_alert_async(user, "This preset already holds the maximum of [BELLIES_MAX] bellies.", "Error!")
				return FALSE
			var/list/available = get_referenceable_belly_files(host.ckey, active_preset)
			if(!length(available))
				to_chat(user, span_warning("There are no other belly files to reference."))
				return FALSE
			var/item = tgui_input_list(user, "Which belly should [active_preset.name] reference?", "Reference Belly", available)
			if(!item)
				return TRUE
			// The loaded datum keeps the file's name, so saving writes back to it instead of creating a new file
			var/datum/belly_data/bd = active_preset.load_belly_file(host.ckey, item)
			if(!bd)
				to_chat(user, span_warning("The belly file [item] could not be loaded."))
				return FALSE
			selected_preset_belly = bd
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_overwrite_from_current")
			if(!length(host.vore_organs))
				return FALSE
			var/datum/belly_preset/target = active_preset
			// Nothing to lose in an empty preset
			if(length(active_preset.preset_belly_data))
				var/list/old_names = list()
				for(var/datum/belly_data/old_belly as anything in active_preset.preset_belly_data)
					old_names += old_belly.name
				if(tgui_alert(user, "WARNING: This will overwrite [english_list(old_names)] in [active_preset.name] with your current bellies.", "Overwrite Preset Bellies?", list("Cancel", "Overwrite")) != "Overwrite")
					return FALSE
			// The preset may have been closed or swapped while the alert was open
			if(active_preset != target)
				return FALSE
			var/list/new_bellies = list()
			for(var/obj/belly/B as anything in host.vore_organs)
				new_bellies += B.belly_data.clone()
			active_preset.preset_belly_data = new_bellies
			selected_preset_belly = null
			active_preset_unsaved = TRUE
			return TRUE

		if("preset_copy_live_belly")
			if(length(active_preset.preset_belly_data) >= BELLIES_MAX)
				return FALSE
			var/obj/belly/B = selected_belly
			if(!istype(B) || !(B in host.vore_organs))
				return FALSE
			var/datum/belly_data/already_made = preset_has_belly_named(B.belly_data.name)
			if(already_made)
				if(tgui_alert(user, "This will overwrite [B.belly_data.name] with current values, are you sure?", "OVERWRITE", list("No", "Yes")) != "Yes")
					return FALSE
				active_preset.preset_belly_data -= already_made
			var/datum/belly_data/bd = B.belly_data.clone()
			active_preset.preset_belly_data += bd
			selected_preset_belly = bd
			active_preset_unsaved = TRUE
			return TRUE

	return FALSE

#undef MAX_BELLY_PRESETS
#undef VORE_PRESETS_VERSION
