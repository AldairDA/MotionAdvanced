
TYPE
	visuCtrl_type : 	STRUCT 
		cmd : visuCtrl_cmd_type;
		status : visuCtrl_status_type;
	END_STRUCT;
	visuCtrl_cmd_type : 	STRUCT 
		New_Member : USINT;
	END_STRUCT;
	visuCtrl_status_type : 	STRUCT 
		lightRed : ARRAY[1..MAX_BUTTONS]OF BOOL;
		lightWhite : ARRAY[1..MAX_BUTTONS]OF BOOL;
		lightgreen : ARRAY[1..MAX_BUTTONS]OF BOOL;
		stateAxes : USINT;
	END_STRUCT;
END_TYPE
