GLOBAL_LIST_INIT(vore_belly_message_types, list(
	DIGEST_PREY, DIGEST_OWNER, ABSORB_PREY, ABSORB_OWNER, UNABSORBS_PREY, UNABSORBS_OWNER,
	STRUGGLE_OUTSIDE, STRUGGLE_INSIDE, ABSORBED_STRUGGLE_OUSIDE, ABSORBED_STRUGGLE_INSIDE,
	ESCAPE_ATTEMPT_PREY, ESCAPE_ATTEMPT_OWNER, ESCAPE_PREY, ESCAPE_OWNER, ESCAPE_OUTSIDE,
	ESCAPE_ITEM_PREY, ESCAPE_ITEM_OWNER, ESCAPE_ITEM_OUTSIDE, ESCAPE_FAIL_PREY, ESCAPE_FAIL_OWNER,
	ABSORBED_ESCAPE_ATTEMPT_PREY, ABSORBED_ESCAPE_ATTEMPT_OWNER, ABSORBED_ESCAPE_PREY,
	ABSORBED_ESCAPE_OWNER, ABSORBED_ESCAPE_OUTSIDE, ABSORBED_ESCAPE_FAIL_PREY, ABSORBED_ESCAPE_FAIL_OWNER,
	PRIMARY_TRANSFER_PREY, PRIMARY_TRANSFER_OWNER, SECONDARY_TRANSFER_PREY, SECONDARY_TRANSFER_OWNER,
	PRIMARY_AUTO_TRANSFER_PREY, PRIMARY_AUTO_TRANSFER_OWNER, SECONDARY_AUTO_TRANSFER_PREY, SECONDARY_AUTO_TRANSFER_OWNER,
	DIGEST_CHANCE_PREY, DIGEST_CHANCE_OWNER, ABSORB_CHANCE_PREY, ABSORB_CHANCE_OWNER,
	BELLY_TRASH_EATER_IN, BELLY_TRASH_EATER_OUT,
	BELLY_LIQUID_MESSAGE1, BELLY_LIQUID_MESSAGE2, BELLY_LIQUID_MESSAGE3, BELLY_LIQUID_MESSAGE4, BELLY_LIQUID_MESSAGE5
))

GLOBAL_LIST_INIT(vore_idle_message_types, list(
	BELLY_MODE_DIGEST, BELLY_MODE_HOLD, BELLY_MODE_HOLD_ABSORB, BELLY_MODE_ABSORB,
	BELLY_MODE_HEAL, BELLY_MODE_DRAIN, BELLY_MODE_STEAL, BELLY_MODE_EGG,
	BELLY_MODE_SHRINK, BELLY_MODE_GROW, BELLY_MODE_UNABSORB,
))

GLOBAL_LIST_INIT(vore_attr_booleans, list(
	"b_message_mode" = "message_mode",
	"b_wetness" = "is_wet",
	"b_wetloop" = "wet_loop",
	"b_recycling" = "recycling",
	"b_storing_nutrition" = "storing_nutrition",
	"b_contaminates" = "contaminates",
	"b_tastes" = "can_taste",
	"b_feedable" = "is_feedable",
	"b_entrance_logs" = "entrance_logs",
	"b_item_digest_logs" = "item_digest_logs",
	"b_hidden_by_armor" = "hidden_by_armor",
	"b_display_absorbed_examine" = "display_absorbed_examine",
	"b_temperature_damage" = "temperature_damage",
	"b_emoteactive" = "emote_active",
	"b_autotransfer_enabled" = "autotransfer_enabled",
	"b_disable_hud" = "disable_hud",
	"b_save_digest_mode" = "save_digest_mode",
	"b_private_struggle" = "private_struggle",
	"b_absorbedrename_enabled" = "absorbedrename_enabled",
	"b_vorespawn_blacklist" = "vorespawn_blacklist",
	"b_liq_msg_toggle1" = "liquid_fullness1_messages",
	"b_liq_msg_toggle2" = "liquid_fullness2_messages",
	"b_liq_msg_toggle3" = "liquid_fullness3_messages",
	"b_liq_msg_toggle4" = "liquid_fullness4_messages",
	"b_liq_msg_toggle5" = "liquid_fullness5_messages",
))

GLOBAL_LIST_INIT(vore_attr_damage_types, list(
	"b_burn_dmg" = "digest_burn",
	"b_brute_dmg" = "digest_brute",
	"b_oxy_dmg" = "digest_oxy",
	"b_tox_dmg" = "digest_tox",
	"b_clone_dmg" = "digest_clone",
))

/datum/vore_look/proc/set_attr(mob/user, params, datum/belly_data/belly_data, obj/belly/live_belly)
	if(!belly_data)
		tgui_alert_async(user, "No belly selected to modify.")
		return FALSE

	var/attr = params["attribute"]

	// Basic booleans that just flip a var
	if(attr in GLOB.vore_attr_booleans)
		var/var_name = GLOB.vore_attr_booleans[attr]

		belly_data.vars[var_name] = !belly_data.vars[var_name]

		mark_edited()
		return TRUE

	// Damage settings
	if(attr in GLOB.vore_attr_damage_types)
		var/var_name = GLOB.vore_attr_damage_types[attr]

		var/new_damage = text2num(params["val"])
		if(!isnum(new_damage))
			return FALSE

		var/total_damage = belly_data.digest_brute + belly_data.digest_burn + belly_data.digest_oxy + belly_data.digest_tox + belly_data.digest_clone
		var/unused_damage = max(belly_data.digest_max - total_damage, 0)
		belly_data.vars[var_name] = CLAMP(new_damage, 0, unused_damage + belly_data.vars[var_name])
		live_belly?.items_preserved?.Cut() // not entirely sure this matters

		mark_edited()
		return TRUE

	switch(attr)
		// ------------------------------------------- Names
		if("b_name")
			var/new_name = html_encode(params["val"])

			var/failure_msg
			if(length(new_name) > BELLIES_NAME_MAX || length(new_name) < BELLIES_NAME_MIN)
				failure_msg = "Entered belly name length invalid (must be longer than [BELLIES_NAME_MIN], no more than than [BELLIES_NAME_MAX])."
			// else if(whatever) //Next test here.
			else if(live_belly)
				for(var/obj/belly/B as anything in host.vore_organs)
					if(lowertext(new_name) == lowertext(B.belly_data.name))
						failure_msg = "No duplicate belly names, please."
						break
			else
				for(var/datum/belly_data/preset_belly as anything in active_preset.preset_belly_data)
					if(lowertext(new_name) == lowertext(preset_belly.name))
						failure_msg = "No duplicate belly names, please."
						break

			if(failure_msg) //Something went wrong.
				tgui_alert_async(user,failure_msg,"Error!")
				return FALSE

			if(live_belly)
				live_belly.set_belly_name(new_name)
			else
				belly_data.name = new_name
			. = TRUE
		if("b_display_name")
			var/new_name = html_encode(params["val"])
			if(length(new_name) > BELLIES_NAME_MAX)
				return FALSE
			belly_data.display_name = new_name
			. = TRUE
		// ------------------------------------------- Booleans with side effects
		if("b_display_outside_struggle")
			belly_data.displayed_message_flags ^= MS_FLAG_STRUGGLE_OUTSIDE
			. = TRUE
		if("b_display_absorbed_outside_struggle")
			belly_data.displayed_message_flags ^= MS_FLAG_STRUGGLE_ABSORBED_OUTSIDE
			. = TRUE
		if("b_fancy_sound")
			belly_data.fancy_vore = !belly_data.fancy_vore
			belly_data.vore_sound = "Gulp"
			belly_data.release_sound = "Splatter"
			// defaults as to avoid potential bugs
			. = TRUE
		if("b_colorization_enabled") //ALLOWS COLORIZATION.
			belly_data.colorization_enabled = !belly_data.colorization_enabled
			belly_data.belly_fullscreen = "dark" //This prevents you from selecting a belly that is not meant to be colored and then turning colorization on.
			. = TRUE
		// ------------------------------------------- Other
		if("b_mode")
			var/new_mode = params["val"]
			if(!(new_mode in GLOB.belly_digest_modes))
				return FALSE

			belly_data.digest_mode = new_mode
			live_belly?.updateVRPanels()
			. = TRUE
		if("b_addons")
			var/toggle_addon = params["val"]
			if(!(toggle_addon in GLOB.belly_mode_flag_list))
				return FALSE
			belly_data.mode_flags ^= GLOB.belly_mode_flag_list[toggle_addon]
			live_belly?.items_preserved?.Cut() //Re-evaltuate all items in belly on
			belly_data.slow_digestion = FALSE
			if(belly_data.mode_flags & DM_FLAG_SLOWBODY)
				belly_data.slow_digestion = TRUE
			if(toggle_addon == "TURBO MODE")
				belly_data.speedy_mob_processing = !!(belly_data.mode_flags & DM_FLAG_TURBOMODE)
				if(live_belly)
					STOP_PROCESSING(SSbellies, live_belly)
					STOP_PROCESSING(SSobj, live_belly)
					if(belly_data.speedy_mob_processing)
						START_PROCESSING(SSobj, live_belly)
						to_chat(user, span_warning("TURBO MODE activated! Belly processing speed tripled! This also affects timed settings, such as autotransfer and liquid generation."))
					else
						START_PROCESSING(SSbellies, live_belly)
						to_chat(user, span_warning("TURBO MODE deactivated. Belly processing returned to normal speed."))
			. = TRUE
		if("b_item_mode")
			var/new_mode = params["val"]
			if(!(new_mode in GLOB.belly_item_digest_modes))
				return FALSE

			belly_data.item_digest_mode = new_mode
			live_belly?.items_preserved?.Cut() //Re-evaltuate all items in belly on belly-mode change
			. = TRUE
		if("b_contamination_flavor")
			var/new_flavor = params["val"]
			if(!(new_flavor in GLOB.contamination_flavors))
				return FALSE
			belly_data.contamination_flavor = new_flavor
			. = TRUE
		if("b_contamination_color")
			var/new_color = params["val"]
			if(!(new_color in GLOB.contamination_colors))
				return FALSE
			belly_data.contamination_color = new_color
			live_belly?.items_preserved?.Cut() //To re-contaminate for new color
			. = TRUE
		if("b_egg_type")
			var/new_egg_type = params["val"]
			if(!(new_egg_type in GLOB.global_vore_egg_types))
				return FALSE
			belly_data.egg_type = new_egg_type
			. = TRUE
		if("b_egg_name")
			var/new_egg_name = sanitize(params["val"], BELLIES_NAME_MAX, FALSE, TRUE, FALSE)
			if(!new_egg_name)
				belly_data.egg_name = null
			else
				belly_data.egg_name = new_egg_name
			. = TRUE
		if("b_egg_size")
			var/new_egg_size = text2num(params["val"])
			if(!isnum(new_egg_size))
				return FALSE
			if(new_egg_size == 0) //Disable.
				belly_data.egg_size = 0
				to_chat(user,span_notice("Eggs will automatically calculate size depending on contents."))
			else
				new_egg_size = CLAMP(new_egg_size, 25, 200)
				belly_data.egg_size = (new_egg_size/100)
			. = TRUE
		if("b_create_egg")
			if(!live_belly)
				return FALSE
			if(!TIMER_COOLDOWN_FINISHED(src, "egg_cooldown"))
				to_chat(user, span_danger("Please wait 5 seconds before creating more eggs."))
				return
			TIMER_COOLDOWN_START(src, "egg_cooldown", 5 SECONDS)

			var/obj/item/vore_egg/egg_in_progress = live_belly.create_egg()
			to_chat(host, span_notice("You feel [egg_in_progress] form in [live_belly]."))
			if(host != user)
				to_chat(user, span_notice("[egg_in_progress] created in [live_belly]."))

			// no unsaved changes
			return TRUE
		if(BELLY_DESCRIPTION_MESSAGE)
			var/new_desc = html_encode(params["val"])

			if(new_desc)
				new_desc = readd_quotes(new_desc)
				if(length(new_desc) > BELLIES_DESC_MAX)
					tgui_alert_async(user, "Entered belly desc too long. [BELLIES_DESC_MAX] character limit.","Error")
					return FALSE
				if(live_belly)
					live_belly.set_belly_desc(new_desc)
				else
					belly_data.desc = new_desc
				. = TRUE
		if(BELLY_DESCRIPTION_MESSAGE_ABSROED)
			var/new_desc = html_encode(params["val"])

			if(new_desc)
				new_desc = readd_quotes(new_desc)
				if(length(new_desc) > BELLIES_DESC_MAX)
					tgui_alert_async(user, "Entered belly desc too long. [BELLIES_DESC_MAX] character limit.","Error")
					return FALSE
				belly_data.absorbed_desc = new_desc
				. = TRUE
		if("b_msgs")
			var/msgtype = params["msgtype"]
			var/value = params["val"]

			if(msgtype == "reset")
				var/confirm = tgui_alert(user,"This will delete any custom messages. Are you sure?","Confirmation",list("Cancel","DELETE"))
				if(confirm != "DELETE")
					return FALSE
				reset_belly_messages(belly_data)
			else if(msgtype in GLOB.vore_belly_message_types)
				belly_data.set_messages(value, msgtype, limit = BELLIES_MESSAGE_MAX)
			else if(msgtype in GLOB.vore_idle_message_types)
				belly_data.set_messages(value, msgtype, limit = BELLIES_IDLE_MAX)
			else
				switch(msgtype)
					if(EXAMINES, EXAMINES_ABSORBED)
						belly_data.set_messages(params["val"], msgtype, limit = BELLIES_EXAMINE_MAX)
					if(GENERAL_EXAMINE_NUTRI, GENERAL_EXAMINE_WEIGHT)
						sanitize_fixed_list(params["val"], msgtype, limit = BELLIES_EXAMINE_MAX)
						// These are general prefs rather than part of the belly
						unsaved_changes = TRUE
						return TRUE

			. = TRUE

		if("b_verb")
			var/new_verb = html_encode(params["val"])

			if(length(new_verb) > BELLIES_NAME_MAX || length(new_verb) < BELLIES_NAME_MIN)
				tgui_alert_async(user, "Entered verb length invalid (must be longer than [BELLIES_NAME_MIN], no longer than [BELLIES_NAME_MAX]).","Error")
				return FALSE

			belly_data.vore_verb = new_verb
			. = TRUE
		if("b_release_verb")
			var/new_release_verb = html_encode(params["val"])

			if(length(new_release_verb) > BELLIES_NAME_MAX || length(new_release_verb) < BELLIES_NAME_MIN)
				tgui_alert_async(user, "Entered verb length invalid (must be longer than [BELLIES_NAME_MIN], no longer than [BELLIES_NAME_MAX]).","Error")
				return FALSE

			belly_data.release_verb = new_release_verb
			. = TRUE
		if("b_eating_privacy")
			var/privacy_choice = params["val"]
			if(!(privacy_choice in list("default", "subtle", "loud")))
				return FALSE
			belly_data.eating_privacy_local = privacy_choice
			. = TRUE
		if("b_belly_mob_mult")
			var/new_prey_mult = tgui_input_number(user, "Choose the multiplier for mobs contributing to belly size, ranging from 0 to 5. Set to 0 to disable mobs contributing to belly size",
			"Set Prey Multiplier", belly_data.belly_mob_mult, max_value = 5, min_value = 0)
			if(new_prey_mult == null)
				return FALSE
			belly_data.belly_mob_mult = CLAMP(new_prey_mult, 0, 5) //Max at 5 because in no world will a borg have more than 5 bellies
			host.update_icon()
			. = TRUE
		if("b_belly_item_mult")
			var/new_item_mult = tgui_input_number(user, "Choose the multiplier for items contributing to belly size, \
			ranging from 0 to 10. (Item size affects how much they contribute as well) Set to 0 to disable size checks", "Set Item Multiplier", belly_data.belly_item_mult, max_value = 10, min_value = 0)
			if(new_item_mult == null)
				return FALSE
			else
				belly_data.belly_item_mult = CLAMP(new_item_mult, 0, 10) //Max at 10 because items contribute less than mobs, in general
			host.update_icon()
			. = TRUE
		if("b_belly_overall_mult")
			var/new_overall_mult = tgui_input_number(user, "Choose the overall multiplier to be applied to belly contents after specific multipliers, ranging from 0 to 5. Set to 0 to disable showing belly sprites at all.",
			"Set minimum prey amount", belly_data.belly_overall_mult, max_value = 5, min_value = 0)
			if(new_overall_mult == null)
				return FALSE
			else
				belly_data.belly_overall_mult = CLAMP(new_overall_mult, 0, 5) // Max at 5 because... no reason to go higher at that point
			host.update_icon()
			. = TRUE
		if("b_release")
			var/choice = params["val"]
			if(belly_data.fancy_vore)
				if(!(choice in GLOB.fancy_release_sounds))
					return FALSE
			else if (!(choice in GLOB.classic_release_sounds))
				return FALSE
			belly_data.release_sound = choice
			. = TRUE
		if("b_releasesoundtest")
			var/sound/releasetest
			if(belly_data.fancy_vore)
				releasetest = GLOB.fancy_release_sounds[belly_data.release_sound]
			else
				releasetest = GLOB.classic_release_sounds[belly_data.release_sound]

			if(releasetest)
				releasetest = sound(releasetest)
				releasetest.volume = belly_data.sound_volume
				releasetest.frequency = belly_data.noise_freq
				SEND_SOUND(user, releasetest)
			. = TRUE
		if("b_sound")
			var/choice = params["val"]
			if(belly_data.fancy_vore)
				if(!(choice in GLOB.fancy_vore_sounds))
					return FALSE
			else if (!(choice in GLOB.classic_vore_sounds))
				return FALSE
			belly_data.vore_sound = choice
			. = TRUE
		if("b_soundtest")
			var/sound/voretest
			if(belly_data.fancy_vore)
				voretest = GLOB.fancy_vore_sounds[belly_data.vore_sound]
			else
				voretest = GLOB.classic_vore_sounds[belly_data.vore_sound]
			if(voretest)
				voretest = sound(voretest)
				voretest.volume = belly_data.sound_volume
				voretest.frequency = belly_data.noise_freq
				SEND_SOUND(user, voretest)
			. = TRUE
		if("b_sound_volume")
			var/sound_volume_input = text2num(params["val"])
			if(!isnum(sound_volume_input))
				return FALSE
			belly_data.sound_volume = sanitize_integer(sound_volume_input, 0, 100, initial(belly_data.sound_volume))
			. = TRUE
		if("b_noise_freq")
			var/choice = text2num(params["val"])
			if(!isnum(choice))
				return FALSE
			if(choice == 0)
				choice = rand(MIN_VOICE_FREQ, MAX_VOICE_FREQ)
			belly_data.noise_freq = CLAMP(choice, MIN_VOICE_FREQ, MAX_VOICE_FREQ)
			. = TRUE
		if("b_bulge_size")
			var/new_bulge = text2num(params["val"])
			if(!isnum(new_bulge))
				return FALSE
			if(new_bulge == 0) //Disable.
				belly_data.bulge_size = 0
				to_chat(user,span_notice("Your stomach will not be seen on examine."))
			else if(new_bulge)
				new_bulge = CLAMP(new_bulge, 25, 200)
				belly_data.bulge_size = (new_bulge/100)
			. = TRUE
		if("b_grow_shrink")
			var/new_grow = text2num(params["val"])
			if (!isnum(new_grow))
				return
			belly_data.shrink_grow_size = CLAMP(new_grow, 25, 200) * 0.01
			. = TRUE
		if("b_nutritionpercent")
			var/new_nutrition = text2num(params["val"])
			if(!isnum(new_nutrition))
				return FALSE
			belly_data.nutrition_percent = CLAMP(new_nutrition, 0.01, 100)
			. = TRUE
		if("b_bellytemperature")
			var/new_temp = text2num(params["val"])
			if(!isnum(new_temp))
				return FALSE
			new_temp = new_temp + T0C
			belly_data.bellytemperature = CLAMP(new_temp, T0C, 473.15)
			. = TRUE
		if("b_drainmode")
			var/new_drainmode = params["val"]
			if(!(new_drainmode in GLOB.belly_drainmodes))
				return FALSE
			belly_data.drainmode = new_drainmode
			live_belly?.updateVRPanels()
			. = TRUE
		if("b_selective_mode_pref_toggle")
			var/new_mode = params["val"]
			switch(new_mode)
				if(DM_DIGEST)
					belly_data.selective_preference = DM_DIGEST
				if(DM_ABSORB)
					belly_data.selective_preference = DM_ABSORB
			. = TRUE
		if("b_emotetime")
			var/new_time = text2num(params["val"])
			if(!isnum(new_time))
				return FALSE
			belly_data.emote_time = CLAMP(new_time, 60, 600)
			. = TRUE
		if("b_escapable")
			var/new_mode = text2num(params["val"])
			switch(new_mode)
				if(B_ESCAPABLE_NONE) //Never escapable.
					belly_data.escapable = B_ESCAPABLE_NONE
					to_chat(user,span_warning("Prey will not be able to have special interactions with your [lowertext(belly_data.name)]."))
				if(B_ESCAPABLE_DEFAULT) //Possibly escapable and special interactions.
					belly_data.escapable = B_ESCAPABLE_DEFAULT
					to_chat(user,span_warning("Prey now have special interactions with your [lowertext(belly_data.name)] depending on your settings."))
				if(B_ESCAPABLE_INTENT) //Possibly escapable and special intent based interactions.
					belly_data.escapable = B_ESCAPABLE_INTENT
					to_chat(user,span_warning("Prey now have special interactions with your [lowertext(belly_data.name)] depending on your settings and their intent."))
			. = TRUE
		if("b_escapechance")
			var/escape_chance_input = text2num(params["val"])
			if(!isnum(escape_chance_input))
				return FALSE
			belly_data.escapechance = sanitize_integer(escape_chance_input, 0, 100, initial(belly_data.escapechance))
			. = TRUE
		if("b_belchchance")
			var/belch_chance_input = text2num(params["val"])
			if(!isnum(belch_chance_input))
				return FALSE
			belly_data.belchchance = sanitize_integer(belch_chance_input, 0, 100, initial(belly_data.belchchance))
			. = TRUE
		if("b_escapechance_absorbed")
			var/escape_absorbed_chance_input = text2num(params["val"])
			if(!isnum(escape_absorbed_chance_input))
				return FALSE
			belly_data.escapechance_absorbed = sanitize_integer(escape_absorbed_chance_input, 0, 100, initial(belly_data.escapechance_absorbed))
			. = TRUE
		if("b_escapetime")
			var/escape_time_input = text2num(params["val"])
			if(!isnum(escape_time_input))
				return FALSE
			belly_data.escapetime = sanitize_integer(escape_time_input*10, 10, 600, initial(belly_data.escapetime))
			. = TRUE
		if("b_transferchance")
			var/transfer_chance_input = text2num(params["val"])
			if(!isnum(transfer_chance_input))
				return FALSE
			belly_data.transferchance = sanitize_integer(transfer_chance_input, 0, 100, initial(belly_data.transferchance))
			. = TRUE
		if("b_transferlocation")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)

			if(!istype(choice))
				belly_data.transferlocation = null
			else
				belly_data.transferlocation = choice.name
			. = TRUE
		if("b_transferchance_secondary")
			var/transfer_secondary_chance_input = text2num(params["val"])
			if(!isnum(transfer_secondary_chance_input))
				return FALSE
			belly_data.transferchance_secondary = sanitize_integer(transfer_secondary_chance_input, 0, 100, initial(belly_data.transferchance_secondary))
			. = TRUE
		if("b_transferlocation_secondary")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)

			if(!istype(choice))
				belly_data.transferlocation_secondary = null
			else
				belly_data.transferlocation_secondary = choice.name
			. = TRUE
		if("b_absorbchance")
			var/absorb_chance_input = text2num(params["val"])
			if(!isnum(absorb_chance_input))
				return FALSE
			belly_data.absorbchance = sanitize_integer(absorb_chance_input, 0, 100, initial(belly_data.absorbchance))
			. = TRUE
		if("b_digestchance")
			var/digest_chance_input = text2num(params["val"])
			if(!isnum(digest_chance_input))
				return FALSE
			belly_data.digestchance = sanitize_integer(digest_chance_input, 0, 100, initial(belly_data.digestchance))
			. = TRUE
		if("b_autotransferchance_primary")
			var/autotransferchance_input = params["val"]
			if(!isnum(autotransferchance_input))
				return FALSE
			belly_data.autotransferchance = sanitize_integer(autotransferchance_input, 0, 100, initial(belly_data.autotransferchance))
			. = TRUE
		if("b_autotransferwait")
			var/autotransferwait_input = params["val"]
			if(!isnum(autotransferwait_input))
				return FALSE
			belly_data.autotransferwait = sanitize_integer(autotransferwait_input*10, 10, 18000, initial(belly_data.autotransferwait))
			. = TRUE
		if("b_autotransferlocation_primary")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)

			if(!istype(choice))
				belly_data.autotransferlocation = null
			else
				belly_data.autotransferlocation = choice.name
			. = TRUE
		if("b_autotransferextralocation_primary")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)
			if(!istype(choice))
				return FALSE
			else if(choice.name in belly_data.autotransferextralocation)
				belly_data.autotransferextralocation -= choice.name
			else
				belly_data.autotransferextralocation += choice.name
			. = TRUE
		if("b_autotransferchance_secondary")
			var/autotransferchance_secondary_input = params["val"]
			if(!isnum(autotransferchance_secondary_input))
				return FALSE
			belly_data.autotransferchance_secondary = sanitize_integer(autotransferchance_secondary_input, 0, 100, initial(belly_data.autotransferchance_secondary))
			. = TRUE
		if("b_autotransferlocation_secondary")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)

			if(!choice)
				belly_data.autotransferlocation_secondary = null
			else
				belly_data.autotransferlocation_secondary = choice.name
			. = TRUE
		if("b_autotransferextralocation_secondary")
			var/list/ret = resolve_belly_or_data_ref(params["val"], user)
			var/datum/belly_data/choice = LAZYACCESS(ret, 1)
			if(!istype(choice)) //They cancelled, no changes
				return FALSE
			else if(choice.name in belly_data.autotransferextralocation_secondary)
				belly_data.autotransferextralocation_secondary -= choice.name
			else
				belly_data.autotransferextralocation_secondary += choice.name
			. = TRUE
		if("b_autotransfer_whitelist_primary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list[toggle_addon]))
				return FALSE
			belly_data.autotransfer_whitelist ^= GLOB.belly_autotransfer_flags_list[toggle_addon]
			. = TRUE
		if("b_autotransfer_blacklist_primary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list[toggle_addon]))
				return FALSE
			belly_data.autotransfer_blacklist ^= GLOB.belly_autotransfer_flags_list[toggle_addon]
			. = TRUE
		if("b_autotransfer_whitelist_secondary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list[toggle_addon]))
				return FALSE
			belly_data.autotransfer_secondary_whitelist ^= GLOB.belly_autotransfer_flags_list[toggle_addon]
			. = TRUE
		if("b_autotransfer_blacklist_secondary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list[toggle_addon]))
				return FALSE
			belly_data.autotransfer_secondary_blacklist ^= GLOB.belly_autotransfer_flags_list[toggle_addon]
			. = TRUE
			. = TRUE
		if("b_autotransfer_whitelist_items_primary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list_items[toggle_addon]))
				return FALSE
			belly_data.autotransfer_whitelist_items ^= GLOB.belly_autotransfer_flags_list_items[toggle_addon]
			. = TRUE
		if("b_autotransfer_blacklist_items_primary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list_items[toggle_addon]))
				return FALSE
			belly_data.autotransfer_blacklist_items ^= GLOB.belly_autotransfer_flags_list_items[toggle_addon]
			. = TRUE
		if("b_autotransfer_whitelist_items_secondary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list_items[toggle_addon]))
				return FALSE
			belly_data.autotransfer_secondary_whitelist_items ^= GLOB.belly_autotransfer_flags_list_items[toggle_addon]
			. = TRUE
		if("b_autotransfer_blacklist_items_secondary")
			var/toggle_addon = params["val"]
			if(!(GLOB.belly_autotransfer_flags_list_items[toggle_addon]))
				return FALSE
			belly_data.autotransfer_secondary_blacklist_items ^= GLOB.belly_autotransfer_flags_list_items[toggle_addon]
			. = TRUE
		if("b_autotransfer_min_amount")
			var/autotransfer_min_amount_input = params["val"]
			if(!isnum(autotransfer_min_amount_input))
				return FALSE
			belly_data.autotransfer_min_amount = sanitize_integer(autotransfer_min_amount_input, 0, 100, initial(belly_data.autotransfer_min_amount))
			. = TRUE
		if("b_autotransfer_max_amount")
			var/autotransfer_max_amount_input = params["val"]
			if(!isnum(autotransfer_max_amount_input))
				return FALSE
			belly_data.autotransfer_max_amount = sanitize_integer(autotransfer_max_amount_input, 0, 100, initial(belly_data.autotransfer_max_amount))
			. = TRUE
		if("b_graph_pos")
			var/graph_pos_x = params["x"]
			var/graph_pos_y = params["y"]
			if(!isnum(graph_pos_x) || !isnum(graph_pos_y))
				return FALSE
			belly_data.graph_pos_x = sanitize_integer(graph_pos_x, -10000, 10000, initial(belly_data.graph_pos_x))
			belly_data.graph_pos_y = sanitize_integer(graph_pos_y, -10000, 10000, initial(belly_data.graph_pos_y))
			. = TRUE
		if("b_fullscreen")
			belly_data.belly_fullscreen = params["val"]
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_preview_belly")
			live_belly?.vore_preview(host) //Gives them the stomach overlay. It fades away after ~2 seconds as human/life.dm removes the overlay if not in a gut.
			. = TRUE
		if("b_clear_preview")
			live_belly?.clear_preview(host) //Clears the stomach overlay. This is a failsafe but shouldn't occur.
			. = TRUE
		if("b_fullscreen_color")
			var/newcolor = input(host, "Choose a color.", belly_data.belly_fullscreen_color) as color|null
			if(newcolor)
				belly_data.belly_fullscreen_color = newcolor
				live_belly?.update_internal_overlay()
			. = TRUE
		if("b_fullscreen_color2")
			var/newcolor2 = input(host, "Choose a color.", belly_data.belly_fullscreen_color2) as color|null
			if(newcolor2)
				belly_data.belly_fullscreen_color2 = newcolor2
				live_belly?.update_internal_overlay()
			. = TRUE
		if("b_fullscreen_color3")
			var/newcolor3 = input(host, "Choose a color.", belly_data.belly_fullscreen_color3) as color|null
			if(newcolor3)
				belly_data.belly_fullscreen_color3 = newcolor3
				live_belly?.update_internal_overlay()
			. = TRUE
		if("b_fullscreen_color4")
			var/newcolor4 = input(host , "Choose a color.", belly_data.belly_fullscreen_color4) as color|null
			if(newcolor4)
				belly_data.belly_fullscreen_color4 = newcolor4
				live_belly?.update_internal_overlay()
			. = TRUE
		if("b_fullscreen_alpha")
			var/newalpha = text2num(params["val"])
			if(!isnum(newalpha))
				return FALSE
			belly_data.belly_fullscreen_alpha = newalpha
			live_belly?.update_internal_overlay()
			. = TRUE
		if("b_del")
			var/alert = tgui_alert(user, "Are you sure you want to [live_belly ? "delete" : "remove"] your [lowertext(belly_data.name)]?", "Confirmation", list("Cancel","Delete"))
			if(alert != "Delete")
				return FALSE

			if(!live_belly)
				active_preset.preset_belly_data -= belly_data
				if(selected_preset_belly == belly_data)
					selected_preset_belly = null
				active_preset_unsaved = TRUE
				return TRUE

			var/failure_msg = ""

			var/dest_for //Check to see if it's the destination of another vore organ.
			for(var/obj/belly/B as anything in host.vore_organs)
				if(B.belly_data.transferlocation == live_belly.belly_data.name)
					dest_for = B.belly_data.name
					failure_msg += "This is the destiantion for at least '[dest_for]' belly transfers. Remove it as the destination from any bellies before deleting it. "
					break
				if(B.belly_data.transferlocation_secondary == live_belly.belly_data.name)
					dest_for = B.belly_data.name
					failure_msg += "This is the destiantion for at least '[dest_for]' secondary belly transfers. Remove it as the destination from any bellies before deleting it. "
					break

			if(live_belly.contents.len)
				failure_msg += "You cannot delete bellies with contents! " //These end with spaces, to be nice looking. Make sure you do the same.
			if(belly_data.immutable)
				failure_msg += "This belly is marked as undeletable. "
			if(host.vore_organs.len == 1)
				failure_msg += "You must have at least one belly. "

			if(failure_msg)
				tgui_alert_async(user,failure_msg,"Error!")
				return FALSE

			var/was_active = (host.vore_selected == live_belly)
			qdel(live_belly)
			if(was_active)
				host.vore_selected = host.vore_organs[1]
			selected_belly = null
			. = TRUE
		if("b_absorbedrename_name")
			var/new_absorbedrename_name = sanitize(params["val"], MAX_MESSAGE_LEN, FALSE, TRUE, FALSE)
			if(new_absorbedrename_name)
				belly_data.absorbedrename_name = new_absorbedrename_name
			. = TRUE
		if("b_vorespawn_whitelist")
			var/new_vorespawn_whitelist = sanitize(params["val"], MAX_MESSAGE_LEN, FALSE, TRUE, FALSE)
			if(new_vorespawn_whitelist)
				belly_data.vorespawn_whitelist = splittext(lowertext(new_vorespawn_whitelist),"\n")
			else
				belly_data.vorespawn_whitelist = list()
			. = TRUE
		if("b_vorespawn_absorbed")
			var/current_number = params["val"]
			switch(current_number)
				if("Yes")
					belly_data.vorespawn_absorbed |= VS_FLAG_ABSORB_YES
				if("Prey Choice")
					belly_data.vorespawn_absorbed |= VS_FLAG_ABSORB_PREY
				if("No")
					belly_data.vorespawn_absorbed &= ~(VS_FLAG_ABSORB_YES)
					belly_data.vorespawn_absorbed &= ~(VS_FLAG_ABSORB_PREY)
			. = TRUE

	if(.)
		mark_edited()

/// Resets every message list on target to the belly_data defaults
/datum/vore_look/proc/reset_belly_messages(datum/belly_data/target)
	var/datum/belly_data/defaults = new()
	target.digest_messages_prey = defaults.digest_messages_prey.Copy()
	target.digest_messages_owner = defaults.digest_messages_owner.Copy()
	target.absorb_messages_prey = defaults.absorb_messages_prey.Copy()
	target.absorb_messages_owner = defaults.absorb_messages_owner.Copy()
	target.unabsorb_messages_prey = defaults.unabsorb_messages_prey.Copy()
	target.unabsorb_messages_owner = defaults.unabsorb_messages_owner.Copy()
	target.struggle_messages_outside = defaults.struggle_messages_outside.Copy()
	target.struggle_messages_inside = defaults.struggle_messages_inside.Copy()
	target.absorbed_struggle_messages_outside = defaults.absorbed_struggle_messages_outside.Copy()
	target.absorbed_struggle_messages_inside = defaults.absorbed_struggle_messages_inside.Copy()
	target.escape_attempt_messages_owner = defaults.escape_attempt_messages_owner.Copy()
	target.escape_attempt_messages_prey = defaults.escape_attempt_messages_prey.Copy()
	target.escape_messages_owner = defaults.escape_messages_owner.Copy()
	target.escape_messages_prey = defaults.escape_messages_prey.Copy()
	target.escape_messages_outside = defaults.escape_messages_outside.Copy()
	target.escape_item_messages_owner = defaults.escape_item_messages_owner.Copy()
	target.escape_item_messages_prey = defaults.escape_item_messages_prey.Copy()
	target.escape_item_messages_outside = defaults.escape_item_messages_outside.Copy()
	target.escape_fail_messages_owner = defaults.escape_fail_messages_owner.Copy()
	target.escape_fail_messages_prey = defaults.escape_fail_messages_prey.Copy()
	target.escape_attempt_absorbed_messages_owner = defaults.escape_attempt_absorbed_messages_owner.Copy()
	target.escape_attempt_absorbed_messages_prey = defaults.escape_attempt_absorbed_messages_prey.Copy()
	target.escape_absorbed_messages_owner = defaults.escape_absorbed_messages_owner.Copy()
	target.escape_absorbed_messages_prey = defaults.escape_absorbed_messages_prey.Copy()
	target.escape_absorbed_messages_outside = defaults.escape_absorbed_messages_outside.Copy()
	target.escape_fail_absorbed_messages_owner = defaults.escape_fail_absorbed_messages_owner.Copy()
	target.escape_fail_absorbed_messages_prey = defaults.escape_fail_absorbed_messages_prey.Copy()
	target.primary_transfer_messages_owner = defaults.primary_transfer_messages_owner.Copy()
	target.primary_transfer_messages_prey = defaults.primary_transfer_messages_prey.Copy()
	target.secondary_transfer_messages_owner = defaults.secondary_transfer_messages_owner.Copy()
	target.secondary_transfer_messages_prey = defaults.secondary_transfer_messages_prey.Copy()
	target.primary_autotransfer_messages_owner = defaults.primary_autotransfer_messages_owner.Copy()
	target.primary_autotransfer_messages_prey = defaults.primary_autotransfer_messages_prey.Copy()
	target.secondary_autotransfer_messages_owner = defaults.secondary_autotransfer_messages_owner.Copy()
	target.secondary_autotransfer_messages_prey = defaults.secondary_autotransfer_messages_prey.Copy()
	target.digest_chance_messages_owner = defaults.digest_chance_messages_owner.Copy()
	target.digest_chance_messages_prey = defaults.digest_chance_messages_prey.Copy()
	target.absorb_chance_messages_owner = defaults.absorb_chance_messages_owner.Copy()
	target.absorb_chance_messages_prey = defaults.absorb_chance_messages_prey.Copy()
	target.examine_messages = defaults.examine_messages.Copy()
	target.examine_messages_absorbed = defaults.examine_messages_absorbed.Copy()
	target.trash_eater_in = defaults.trash_eater_in.Copy()
	target.trash_eater_out = defaults.trash_eater_out.Copy()
	target.fullness1_messages = defaults.fullness1_messages.Copy()
	target.fullness2_messages = defaults.fullness2_messages.Copy()
	target.fullness3_messages = defaults.fullness3_messages.Copy()
	target.fullness4_messages = defaults.fullness4_messages.Copy()
	target.fullness5_messages = defaults.fullness5_messages.Copy()
	qdel(defaults)
