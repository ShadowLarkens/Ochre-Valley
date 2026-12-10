/// General info about our host, like their name.
/datum/vore_panel/proc/handle_data_request_general(mob/user, list/request_parts)
	//# PREFIX mob
	var/request = popleft(request_parts)

	switch(request)
		if(REQUEST_MOB_REAL_NAME)
			//# SCHEMA real_name z.string()
			return list(REQUEST_MOB_REAL_NAME = "[host.real_name]")
		if(REQUEST_MOB_TYPE)
			//# SCHEMA type z.string()
			return list(REQUEST_MOB_TYPE = "[host.type]")

	return list()
