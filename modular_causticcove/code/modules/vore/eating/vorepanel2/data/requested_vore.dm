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
