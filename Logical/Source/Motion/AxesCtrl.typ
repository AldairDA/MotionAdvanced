
TYPE
	axesCtrl_type : 	STRUCT 
		cmd : axesCtrl_cmd_type;
		param : axesCtrl_param_type;
		status : axesCtrl_status_type;
		state : axesCtrl_state_enum;
	END_STRUCT;
	axesCtrl_cmd_type : 	STRUCT 
		power : BOOL;
		home : BOOL;
		init : BOOL;
		stop : BOOL;
		reset : BOOL;
	END_STRUCT;
	axesCtrl_param_type : 	STRUCT 
		ratioNumerator : REAL;
		ratioDenominator : REAL;
		syncPos : REAL;
		startDistance : REAL;
		velocity : UINT;
	END_STRUCT;
	axesCtrl_status_type : 	STRUCT 
		axesReadyToSync : BOOL;
		axesInSync : BOOL;
		masterInitialized : BOOL;
		slaveInitialized : {REDUND_UNREPLICABLE} BOOL;
		masterIsHomed : BOOL;
		slaveIsHomed : BOOL;
		slavePosition : LREAL;
		masterPosition : LREAL;
		stateAxes : USINT;
	END_STRUCT;
	axesCtrl_state_enum : 
		(
		AX_INIT := 0,
		AX_CONFIG := 10,
		AX_POWER := 20,
		AX_HOMING_PROCESS := 30,
		AX_HOME_ABSOLUT := 40,
		AX_READY := 50,
		AX_SYNC_PROCESS := 60,
		AX_AUTOMAT_CONFIG := 70,
		AX_IN_SYNC := 100,
		AX_ERROR_ACTIVE := 400,
		AX_ERROR_CLEAR := 410,
		AX_ERROR_END := 420
		);
END_TYPE
