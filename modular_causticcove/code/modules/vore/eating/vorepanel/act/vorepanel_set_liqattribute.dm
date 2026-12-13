// liquid belly procs
/datum/vore_look/proc/liq_set_attr(mob/user, params)
	// Same targeting as set_attr: the selected preset belly on the presets tab (live_belly null), otherwise the selected live belly
	var/datum/belly_data/belly_data = get_edit_belly_data()
	if(!belly_data)
		tgui_alert_async(user, "No belly selected to modify.")
		return FALSE
	var/obj/belly/live_belly = get_edit_live_belly()

	var/attr = params["attribute"]
	switch(attr)
		if("b_show_liq")
			if(!belly_data.show_liquids)
				belly_data.show_liquids = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] now has liquid options."))
			else
				belly_data.show_liquids = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] no longer has liquid options."))
			. = TRUE
		if("b_liq_reagent_gen_cost_limit")
			var/new_limit = text2num(params["val"])
			if(!isnum(new_limit))
				return FALSE
			belly_data.reagent_gen_cost_limit = CLAMP(new_limit, 0, 100)
			. = TRUE
		if("b_liq_reagent_gen")
			if(!belly_data.reagentbellymode) //liquid container adjustments and interactions.
				belly_data.reagentbellymode = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] now has interactions which can produce liquids."))
			else //Doesnt produce liquids
				belly_data.reagentbellymode = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] wont produce liquids, liquids already in your [lowertext(belly_data.name)] must be emptied out or removed with purge."))
			. = TRUE
		if("b_liq_reagent_type")
			var/new_reagent = params["val"]
			if(!(new_reagent in GLOB.belly_reagent_choices))
				return FALSE

			belly_data.ReagentSwitch(new_reagent) // Sets reagentid and the generation settings for it
			. = TRUE
		if("b_liq_reagent_name")
			var/new_name = params["val"]

			if(length(new_name) > BELLIES_NAME_MAX || length(new_name) < BELLIES_NAME_MIN)
				tgui_alert(user, "Entered name length invalid (must be longer than [BELLIES_NAME_MIN], no longer than [BELLIES_NAME_MAX]).","Error")
				return FALSE

			belly_data.reagent_name = new_name
			. = TRUE
		if("b_liq_reagent_transfer_verb")
			var/new_verb = params["val"]

			if(length(new_verb) > BELLIES_NAME_MAX || length(new_verb) < BELLIES_NAME_MIN)
				tgui_alert(user, "Entered verb length invalid (must be longer than [BELLIES_NAME_MIN], no longer than [BELLIES_NAME_MAX]).","Error")
				return FALSE

			belly_data.reagent_transfer_verb = new_verb
			. = TRUE
		if("b_liq_reagent_nutri_rate")
			belly_data.gen_time_display = params["val"]
			switch(belly_data.gen_time_display)
				if("10 minutes")
					belly_data.gen_time = 0
				if("30 minutes")
					belly_data.gen_time = 2
				if("1 hour")
					belly_data.gen_time = 5
				if("3 hours")
					belly_data.gen_time = 17
				if("6 hours")
					belly_data.gen_time = 35
				if("12 hours")
					belly_data.gen_time = 71
				if("24 hours")
					belly_data.gen_time = 143
			. = TRUE
		if("b_liq_reagent_capacity")
			var/new_custom_vol = text2num(params["val"])
			if(!isnum(new_custom_vol))
				return FALSE
			belly_data.custom_max_volume = CLAMP(new_custom_vol, 10, 300)
			. = TRUE
		if("b_liq_sloshing")
			if(!belly_data.vorefootsteps_sounds)
				belly_data.vorefootsteps_sounds = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] can now make sounds when you walk around depending on how full you are."))
			else
				belly_data.vorefootsteps_sounds = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] wont make any liquid sounds no matter how full it is."))
			. = TRUE
		if("b_liq_reagent_addons")
			var/reagent_toggle_addon = params["val"]
			if(!reagent_toggle_addon)
				return FALSE
			belly_data.reagent_mode_flags ^= GLOB.belly_reagent_mode_flag_list[reagent_toggle_addon]
			. = TRUE
		if("b_liquid_overlay")
			if(!belly_data.liquid_overlay)
				belly_data.liquid_overlay = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] now has liquid overlay enabled."))
			else
				belly_data.liquid_overlay = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] no longer has liquid overlay enabled."))
			. = TRUE
		if("b_max_liquid_level")
			var/new_max_liquid_level = params["val"]
			if(!isnum(new_max_liquid_level))
				return FALSE
			belly_data.max_liquid_level = CLAMP(new_max_liquid_level, 0, 100)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_custom_reagentcolor")
			var/newcolor = input(user, "Choose custom color for liquid overlay. Cancel for normal reagent color", belly_data.custom_reagentcolor) as color|null
			if(newcolor)
				belly_data.custom_reagentcolor = newcolor
			else
				belly_data.custom_reagentcolor = null
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_custom_reagentalpha")
			var/newalpha = text2num(params["val"])
			if(!isnum(newalpha))
				return FALSE
			if(newalpha)
				belly_data.custom_reagentalpha = CLAMP(newalpha, 0, 255)
			else
				belly_data.custom_reagentalpha = null
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_reagent_touches")
			if(!belly_data.reagent_touches)
				belly_data.reagent_touches = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] will now apply reagents to creatures when digesting."))
			else
				belly_data.reagent_touches = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] will no longer apply reagents to creatures when digesting."))
			. = TRUE
		if("b_mush_overlay")
			if(!belly_data.mush_overlay)
				belly_data.mush_overlay = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] now has fullness overlay enabled."))
			else
				belly_data.mush_overlay = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] no longer has fullness overlay enabled."))
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_mush_color")
			var/newcolor = input(host , "Choose custom color for mush overlay.", belly_data.mush_color) as color|null
			if(newcolor)
				belly_data.mush_color = newcolor
				live_belly?.update_internal_overlay()
			. = TRUE
		if("b_mush_alpha")
			var/newalpha = text2num(params["val"])
			if(!isnum(newalpha))
				return FALSE
			belly_data.mush_alpha = CLAMP(newalpha, 0, 255)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_max_mush")
			var/new_max_mush = text2num(params["val"])
			if(!isnum(new_max_mush))
				return FALSE
			belly_data.max_mush = CLAMP(new_max_mush, 0, 6000)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_min_mush")
			var/new_min_mush = text2num(params["val"])
			if(!isnum(new_min_mush))
				return FALSE
			belly_data.min_mush = CLAMP(new_min_mush, 0, 100)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_item_mush_val")
			var/new_item_mush_val = text2num(params["val"])
			if(!isnum(new_item_mush_val))
				return FALSE
			belly_data.item_mush_val = CLAMP(new_item_mush_val, 0, 1000)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_metabolism_overlay")
			if(!belly_data.metabolism_overlay)
				belly_data.metabolism_overlay = 1
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] now has ingested metabolism overlay enabled."))
			else
				belly_data.metabolism_overlay = 0
				to_chat(user,span_warning("Your [lowertext(belly_data.name)] no longer has ingested metabolism overlay enabled."))
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_metabolism_mush_ratio")
			var/new_metabolism_mush_ratio = text2num(params["val"])
			if(!isnum(new_metabolism_mush_ratio))
				return FALSE
			belly_data.metabolism_mush_ratio = CLAMP(new_metabolism_mush_ratio, 0, 500)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_max_ingested")
			var/new_max_ingested = text2num(params["val"])
			if(!isnum(new_max_ingested))
				return FALSE
			belly_data.max_ingested = CLAMP(new_max_ingested, 0, 6000)
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_custom_ingested_color")
			var/newcolor =  input(host , "Choose custom color for ingested metabolism overlay. Cancel for reagent-based dynamic blend.", belly_data.custom_ingested_color) as color|null
			if(newcolor)
				belly_data.custom_ingested_color = newcolor
			else
				belly_data.custom_ingested_color = null
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_custom_ingested_alpha")
			var/newalpha = text2num(params["val"])
			if(!isnum(newalpha))
				return FALSE
			belly_data.custom_ingested_alpha = newalpha
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_liq_purge")
			if(!live_belly)
				return FALSE
			live_belly.reagents?.clear_reagents()
			. = TRUE
	if(.)
		mark_edited()
