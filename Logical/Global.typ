
TYPE
	gCtrl_type : 	STRUCT 
		cmd : gCtrl_cmd_type;
		status : gCtrl_status_type;
	END_STRUCT;
	gCtrl_cmd_type : 	STRUCT 
		New_Member : USINT;
	END_STRUCT;
	gCtrl_status_type : 	STRUCT 
		stateAxes : USINT;
		moveActiveAxes : BOOL;
	END_STRUCT;
	gIOctrl_type : 	STRUCT 
		Inputs : gIOctrl_inputs_type;
		Outputs : gIOctrl_outputs_type;
	END_STRUCT;
	gIOctrl_inputs_type : 	STRUCT 
		Init : BOOL;
		reset : BOOL;
		Stop : BOOL;
	END_STRUCT;
	gIOctrl_outputs_type : 	STRUCT 
		lightRed : ARRAY[1..MAX_BUTTONS]OF BOOL;
		lightWhite : ARRAY[1..MAX_BUTTONS]OF BOOL;
		lightGreen : ARRAY[1..MAX_BUTTONS]OF BOOL;
		lightYellow : ARRAY[1..MAX_BUTTONS]OF BOOL;
	END_STRUCT;
END_TYPE
