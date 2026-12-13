// Serialization/Deserialization for belly_data and bellies
/datum/belly_data/serialize()
	// we do not include a type header because of our unique serialization method
	var/list/data = list()

	for(var/V in non_ref_vars() + list_vars())
		if(vars[V] != initial(vars[V]))
			data[V] = vars[V]

	if(save_digest_mode)
		data[nameof(digest_mode)] = digest_mode

	return data

/datum/belly_data/deserialize(list/data)
	for(var/V in non_ref_vars() + list_vars())
		if(V in data)
			vars[V] = data[V]

	// save_digest_mode was loaded above, so we know whether to trust this
	if(save_digest_mode && (nameof(digest_mode) in data))
		digest_mode = data[nameof(digest_mode)]

	return data

/// Everything worth saving lives in belly_data now, see /datum/belly_data/serialize()
/obj/belly/vars_to_save()
	return list()

/obj/belly/serialize()
	var/list/data = ..()
	// for legacy savefile compat we have to flatten this out
	data += belly_data.serialize()
	return data

/obj/belly/deserialize(list/data)
	. = ..()
	belly_data.deserialize(data)
	sync_from_belly_data()
	ReagentSwitch()
	STOP_PROCESSING(SSbellies, src)
	STOP_PROCESSING(SSobj, src)
	if(belly_data.speedy_mob_processing)
		START_PROCESSING(SSobj, src)
	else
		START_PROCESSING(SSbellies, src)

/// Vars saved/loaded/cloned by value. digest_mode is handled separately since it's conditional on save_digest_mode
/datum/belly_data/proc/non_ref_vars()
	return list(
		nameof(name),
		nameof(desc),
		nameof(drainmode),
		nameof(display_name),
		nameof(message_mode),
		nameof(vore_sound),
		nameof(vore_verb),
		nameof(release_verb),
		nameof(nutrition_percent),
		nameof(digest_max),
		nameof(digest_brute),
		nameof(digest_burn),
		nameof(digest_oxy),
		nameof(digest_tox),
		nameof(digest_clone),
		nameof(immutable),
		nameof(escapable),
		nameof(escapetime),
		nameof(selectchance),
		nameof(digestchance),
		nameof(absorbchance),
		nameof(escapechance),
		nameof(escapechance_absorbed),
		nameof(escape_stun),
		nameof(transferchance),
		nameof(transferchance_secondary),
		nameof(save_digest_mode),
		nameof(can_taste),
		nameof(bulge_size),
		nameof(display_absorbed_examine),
		nameof(absorbed_desc),
		nameof(shrink_grow_size),
		nameof(transferlocation),
		nameof(transferlocation_secondary),
		nameof(transferlocation_absorb),
		nameof(release_sound),
		nameof(mode_flags),
		nameof(fancy_vore),
		nameof(is_wet),
		nameof(wet_loop),
		nameof(egg_type),
		nameof(egg_name),
		nameof(egg_size),
		nameof(emote_time),
		nameof(emote_active),
		nameof(next_emote),
		nameof(selective_preference),
		nameof(eating_privacy_local),
		nameof(is_feedable),
		nameof(belly_mob_mult),
		nameof(belly_item_mult),
		nameof(belly_overall_mult),
		nameof(private_struggle),
		nameof(absorbedrename_enabled),
		nameof(absorbedrename_name),
		nameof(hidden_by_armor),
		nameof(autotransferchance),
		nameof(autotransferwait),
		nameof(autotransferlocation),
		nameof(autotransfer_whitelist),
		nameof(autotransfer_blacklist),
		nameof(autotransfer_whitelist_items),
		nameof(autotransfer_blacklist_items),
		nameof(autotransferchance_secondary),
		nameof(autotransferlocation_secondary),
		nameof(autotransfer_secondary_whitelist),
		nameof(autotransfer_secondary_blacklist),
		nameof(autotransfer_secondary_whitelist_items),
		nameof(autotransfer_secondary_blacklist_items),
		nameof(autotransfer_enabled),
		nameof(autotransfer_min_amount),
		nameof(autotransfer_max_amount),
		nameof(item_digest_mode),
		nameof(contaminates),
		nameof(contamination_flavor),
		nameof(contamination_color),
		nameof(belly_fullscreen),
		nameof(disable_hud),
		nameof(colorization_enabled),
		nameof(belly_fullscreen_color),
		nameof(belly_fullscreen_color2),
		nameof(belly_fullscreen_color3),
		nameof(belly_fullscreen_color4),
		nameof(belly_fullscreen_alpha),
		nameof(reagent_gen_cost_limit),
		nameof(reagentbellymode),
		nameof(reagent_mode_flags),
		nameof(show_liquids),
		nameof(show_fullness_messages),
		nameof(liquid_overlay),
		nameof(max_liquid_level),
		nameof(mush_overlay),
		nameof(reagent_touches),
		nameof(mush_color),
		nameof(mush_alpha),
		nameof(max_mush),
		nameof(min_mush),
		nameof(item_mush_val),
		nameof(metabolism_overlay),
		nameof(metabolism_mush_ratio),
		nameof(max_ingested),
		nameof(ingested_color),
		nameof(custom_ingested_color),
		nameof(custom_ingested_alpha),
		nameof(nutri_reagent_gen),
		nameof(is_beneficial),
		nameof(reagent_name),
		nameof(reagentid),
		nameof(reagentcolor),
		nameof(custom_reagentcolor),
		nameof(custom_reagentalpha),
		nameof(gen_cost),
		nameof(gen_amount),
		nameof(gen_interval),
		nameof(gen_time),
		nameof(gen_time_display),
		nameof(custom_max_volume),
		nameof(digest_nutri_gain),
		nameof(reagent_transfer_verb),
		nameof(vorefootsteps_sounds),
		nameof(liquid_fullness1_messages),
		nameof(liquid_fullness2_messages),
		nameof(liquid_fullness3_messages),
		nameof(liquid_fullness4_messages),
		nameof(liquid_fullness5_messages),
		nameof(displayed_message_flags),
		nameof(vorespawn_blacklist),
		nameof(vorespawn_absorbed),
		nameof(special_entrance_sound),
		nameof(slow_digestion),
		nameof(slow_brutal),
		nameof(sound_volume),
		nameof(speedy_mob_processing),
		nameof(cycle_sloshed),
		nameof(egg_cycles),
		nameof(recycling),
		nameof(entrance_logs),
		nameof(noise_freq),
		nameof(item_digest_logs),
		nameof(storing_nutrition),
		nameof(belchchance),
		nameof(bellytemperature),
		nameof(temperature_damage),
		nameof(last_transfer_log),
		nameof(next_transfer_log),
		nameof(entrance_log_count),
		nameof(graph_pos_x),
		nameof(graph_pos_y),
	)

/datum/belly_data/proc/list_vars()
	return list(
		nameof(emote_lists),
		nameof(autotransferextralocation),
		nameof(autotransferextralocation_secondary),
		nameof(generated_reagents),
		nameof(vorespawn_whitelist),
		nameof(fullness1_messages),
		nameof(fullness2_messages),
		nameof(fullness3_messages),
		nameof(fullness4_messages),
		nameof(fullness5_messages),
		nameof(struggle_messages_outside),
		nameof(struggle_messages_inside),
		nameof(absorbed_struggle_messages_outside),
		nameof(absorbed_struggle_messages_inside),
		nameof(escape_attempt_messages_owner),
		nameof(escape_attempt_messages_prey),
		nameof(escape_messages_owner),
		nameof(escape_messages_prey),
		nameof(escape_messages_outside),
		nameof(escape_item_messages_owner),
		nameof(escape_item_messages_prey),
		nameof(escape_item_messages_outside),
		nameof(escape_fail_messages_owner),
		nameof(escape_fail_messages_prey),
		nameof(escape_attempt_absorbed_messages_owner),
		nameof(escape_attempt_absorbed_messages_prey),
		nameof(escape_absorbed_messages_owner),
		nameof(escape_absorbed_messages_prey),
		nameof(escape_absorbed_messages_outside),
		nameof(escape_fail_absorbed_messages_owner),
		nameof(escape_fail_absorbed_messages_prey),
		nameof(primary_transfer_messages_owner),
		nameof(primary_transfer_messages_prey),
		nameof(secondary_transfer_messages_owner),
		nameof(secondary_transfer_messages_prey),
		nameof(primary_autotransfer_messages_owner),
		nameof(primary_autotransfer_messages_prey),
		nameof(secondary_autotransfer_messages_owner),
		nameof(secondary_autotransfer_messages_prey),
		nameof(digest_chance_messages_owner),
		nameof(digest_chance_messages_prey),
		nameof(absorb_chance_messages_owner),
		nameof(absorb_chance_messages_prey),
		nameof(select_chance_messages_owner),
		nameof(select_chance_messages_prey),
		nameof(digest_messages_owner),
		nameof(digest_messages_prey),
		nameof(absorb_messages_owner),
		nameof(absorb_messages_prey),
		nameof(unabsorb_messages_owner),
		nameof(unabsorb_messages_prey),
		nameof(examine_messages),
		nameof(examine_messages_absorbed),
		nameof(trash_eater_in),
		nameof(trash_eater_out),
	)

