/// General info about our host, like their name.
/datum/vore_panel/proc/handle_data_request_general(mob/user, list/request_parts)
	var/request = popleft(request_parts)

	switch(request)
		if("real_name")
			return host.real_name

	return list()
