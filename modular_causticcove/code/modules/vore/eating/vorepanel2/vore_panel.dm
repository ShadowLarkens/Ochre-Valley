/**
 * The vore panel is a datum that helps collect and organize all vore-related data
 * for the client to view and interact with. It delegates to vore bellies when appropriate.
 */

/mob
	var/datum/vore_panel/vore_panel2

// New players, ghosts, doggies, literally anything is allowed
// to access this so long as the server is past init.
/mob/verb/insidePanel2()
	set name = "Vore Panel 2"
	set category = "Vore.Actions"

	if(SSticker.current_state == GAME_STATE_STARTUP)
		to_chat(src, span_danger("The vore panel is not available until the server has finished initialization."))
		return

	if(!vore_panel2)
		vore_panel2 = new(src)

	vore_panel2.ui_interact(src)

/mob/updateVRPanel()
	. = ..()
	if(vore_panel2)
		SStgui.update_uis(vore_panel2)


/datum/vore_panel
	/// Reference to our host mob.
	var/mob/host
	/// Currently selected belly for additional data
	var/obj/belly/selected_belly

/datum/vore_panel/New(mob/new_host)
	if(istype(new_host))
		host = new_host
	. = ..()

/datum/vore_panel/Destroy()
	host = null
	. = ..()

/datum/vore_panel/ui_assets(mob/user)
	. = ..()
	. += get_asset_datum(/datum/asset/spritesheet/vore)
	. += get_asset_datum(/datum/asset/spritesheet/vore_fixed)

/datum/vore_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "VorePanel2", "Vore Panel")
		ui.open()

/datum/vore_panel/ui_host(mob/user)
	return host

/datum/vore_panel/ui_state(mob/user)
	return GLOB.tgui_vorepanel_state

// Data
/datum/vore_panel/ui_data(mob/user)
	var/list/data = ..()

	data += ui_data_all_pages(user)
	data["requested"] = ui_data_requested(user)

	return data

/datum/vore_panel/ui_static_data(mob/user)
	var/list/data = ..()

	data += ui_static_data_all_pages(user)

	return data


// Actions
/datum/vore_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	// Let our handlers do their thing
	. = ui_act_requested_data(action, params, ui, state)
	if(.)
		return

	switch(action)
		if("set_selected_belly")
			var/ref = params["ref"]
			var/obj/belly/B = locate(ref)
			if(!istype(B) || B.owner != host)
				return TRUE
			selected_belly = B
			return TRUE
