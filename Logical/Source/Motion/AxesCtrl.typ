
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
	END_STRUCT;
	axesCtrl_param_type : 	STRUCT 
		ratioNumerator : REAL;
		ratioDenominator : REAL;
		syncPos : REAL;
		startDistance : REAL;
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
	END_STRUCT;
	axesCtrl_state_enum : 
		(
		AX_INIT,
		AX_CONFIG,
		AX_POWER,
		AX_HOMING_PROCESS,
		AX_READY,
		AX_SYNC_PROCESS,
		AX_AUTOMAT_CONFIG,
		AX_IN_SYNC,
		AX_ERROR_ACTIVE,
		AX_ERROR_CLEAR,
		AX_HOME_ABSOLUT
		);
END_TYPE
