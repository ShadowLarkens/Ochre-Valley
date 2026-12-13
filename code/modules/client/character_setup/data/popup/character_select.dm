/// OV Edit Start: use a helper for this
/datum/preferences/proc/ui_data_popup_character_select(mob/user)
	return list(
		"slot" = default_slot,
		"favorited_slots" = favorited_slots,
		"slots" = get_all_character_slots(),
	)

/datum/preferences/proc/get_all_character_slots()
	var/list/all_slots = list()
	if(path)
		var/savefile/S = new /savefile(path)
		if(S)
			for(var/i in 1 to max_save_slots)
				var/name
				var/suffix
				var/species_name
				S.cd = "/character[i]"
				S["real_name"] >> name
				S["topjob"] >> suffix
				S["species"] >> species_name
				UNTYPED_LIST_ADD(all_slots, list(
					"index" = i,
					"real_name" = name,
					"topjob" = suffix,
					"species" = species_name,
				))
	return all_slots

/// OV Edit End
