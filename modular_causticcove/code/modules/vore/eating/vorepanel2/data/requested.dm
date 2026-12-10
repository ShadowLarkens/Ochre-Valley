/*
	So a basic rundown of this system:
	The UI sends us a list of things it wants data for, so that each page can retrieve the minimum amount of data it needs.
	It does this with an "update_requested_data" act.

	The action payload is a list of strings like "general.health" or "selectedbelly.name", see the defines in ./__defines.dm
	for all payload parts.
*/


/datum/vore_panel
	/// This stores a flat list of strings like "general.health" which is used to resolve things in handle_data_request.
	var/list/requested_data = list()

	/// Used so that out of order updates get rejected + we can detect clients refreshing the window
	/// Honestly not sure how out of order updates are possible?
	// Theoretically TCP is in-order, but in practice BYOND is impressively bad
	var/req_client_revisions_by_session = list()

/// Action to set the requested data
/datum/vore_panel/proc/ui_act_requested_data(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "update_requested_data")
		// This basically just lets us know if the client's global state got reset by ctrl-r or whatever
		var/session_id = sanitize_text(params["session_id"], "unknown")
		var/latest_client_revision = req_client_revisions_by_session[session_id] || 0

		// Reject out-of-order update requests
		var/client_revision = text2num(params["client_revision"])
		if(client_revision < latest_client_revision)
			return

		// Merk old sessions (hilariously not multiuser safe)
		// This is fine because we only really care about the latest session
		req_client_revisions_by_session = list()
		req_client_revisions_by_session[session_id] = client_revision

		// Update our requested_data list
		requested_data = SANITIZE_LIST(params["requested_data"])

		// And trigger a data update
		return TRUE
	return FALSE

/// Entry point into the requested data system
/datum/vore_panel/proc/ui_data_requested(mob/user)
	var/list/data = list()

	for(var/request in requested_data)
		data += handle_data_request(user, request)

	return data

/// Handle each requested bit of information
/datum/vore_panel/proc/handle_data_request(mob/user, request)
	//# PREFIX
	var/list/request_parts = splittext(request, ".")

	// we'll always get at least 2, any further are the responsibilities of subhandlers
	if(LAZYLEN(request_parts) < 2)
		return list()

	var/first = popleft(request_parts)

	switch(first)
		if(REQUEST_GENERAL)
			return handle_data_request_general(user, request_parts)
		if(REQUEST_INSIDE_BELLY)
			return handle_data_request_inside(user, request_parts)
		if(REQUEST_SELECTED_BELLY)
			return handle_data_request_selected(user, request_parts)

	return list()
