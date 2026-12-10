/// General info about our host, like their name.
/datum/vore_panel/proc/handle_data_request_general(mob/user, list/request_parts)
	//# PREFIX general
	var/request = popleft(request_parts)

	switch(request)
		if("real_name")
			//# SCHEMA real_name z.string()
			return list("real_name" = "[host.real_name]")
		if("host_mobtype")
			//# SCHEMA host_mobtype z.string()
			return list("host_mobtype" = "[host.type]")

	return list()
