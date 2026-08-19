
PROGRAM _INIT
	(* Implementando bloques de mapp *)
	//Motor Master
	MpAxisMaster.MpLink     := ADR(gAxMaster);
	MpAxisMaster.Enable     := TRUE;
	MpAxisMaster.Parameters := ADR(AxisMasterParam);
	MpAxisMaster(); //Habilitando y cargando la configuración al llamar el bloque aqui en el INIT
	//Motor Slave
	MpAxisSlave.MpLink     := ADR(gAxSlave);
	MpAxisSlave.Parameters := ADR(AxisSlaveParam);
	MpAxisSlave.Enable     := TRUE;
	MpAxisSlave(); //Habilitando y cargando la configuración al llamar el bloque aqui en el INIT
	
	(* Implementando bloque de sincronizacion Gear *)
	//	CouplingParam.Gear.RatioNumerator 	:= -3600; //Unidades del esclavo
	//	CouplingParam.Gear.RatioDenominator := 3600;  //unidades del maestro
	//	MpAxisCoupling_0.MpLink       := ADR(gAxSlave);
	//	MpAxisCoupling_0.MpLinkMaster := ADR(gAxMaster);
	//	MpAxisCoupling_0.Parameters   := ADR(CouplingParam);
	//	MpAxisCoupling_0.Enable       := TRUE;
	//	MpAxisCoupling_0();
	//	
	//	MC_GearInPos_0.Master               := ADR(gAxSlave);
	//	MC_GearInPos_0.Slave  		      := ADR(gAxSlave);
	//	MC_GearInPos_0.RatioDenominator     := 360;
	//	MC_GearInPos_0.RatioNumerator       := 360;
	//	MC_GearInPos_0.SyncMode		      := mcCATCH_UP;
	//	MC_GearInPos_0.Velocity			 := 150;
	//	MC_GearInPos_0.Acceleration		 := 1000;
	//	MC_GearInPos_0.MasterParID		 := ACP10PAR_ENCOD1_S_ACT_FILTER; //Este es un ejemplo donde usamos la lectura de un encoder externo como maestro
	
	//CAM Automat
	MpAxisCamSequencer_0.MpLinkMaster := ADR(gAxMaster);
	MpAxisCamSequencer_0.MpLink       := ADR(gAxSlave);
	//Estructura de parametros para bloque CamSequencer
	MpAxisCamSequencer_0.Parameters   := ADR(CamSequencerParam);
	//Estructura de cam automat
	CamSequencerParam.CamSequence.Data.DataAddress := ADR(CamAutomatParam);
	CamSequencerParam.CamSequence.Data.DataSize := SIZEOF(CamAutomatParam);
	//Configuracion para actualizar el feature utilizando la estructura CamAutomatParam
	CamSequencerParam.CamSequence.Get.Command 		:= mcGET_PAR_DEFAULT;
	CamSequencerParam.CamSequence.Get.GetOnEnable   := TRUE;
	CamSequencerParam.CamSequence.Set.Mode		   	:= mcAXIS_CAM_SEQ_SET_ON_START;
	CamSequencerParam.CamSequence.Set.Command	   	:= mcSET_UPDATE_FROM_ADR;
	
	CamAutomatDefinition.DataAddress := ADR(CamAutomatParam);
	//constante para el numero de saltos en el Slave
	HoleJump := 1;
	axesCtrl.param.velocity := 500;
END_PROGRAM

PROGRAM _CYCLIC
	
	(*variables Globales a Locales*)
	axesCtrl.cmd.init 	:= gIO.Inputs.Init OR ButtonVelocity;
	axesCtrl.cmd.reset 	:= gIO.Inputs.reset OR ButtonReset;
	axesCtrl.cmd.stop 	:= gIO.Inputs.Stop OR ButtonStop;
	
	IF MpAxisMaster.Error OR MpAxisSlave.Error THEN
		axesCtrl.state := AX_ERROR_ACTIVE;
	END_IF;
	
	CASE axesCtrl.state OF
		
		AX_INIT:
			axesCtrl.status.stateAxes := 1;
			
			MpAxisMaster.Enable     			:= TRUE;
			MpAxisSlave.Enable     				:= TRUE;
			MpAxisCamSequencer_0.EndSequence   	:= FALSE;
			MpAxisMaster.MoveAbsolute 			:= FALSE;
			MpAxisSlave.MoveAbsolute 			:= FALSE;
			
			IF MpAxisMaster.Info.CommunicationState = mcCOMM_STATE_ACTIVE AND MpAxisMaster.Active THEN
	  			axesCtrl.status.masterInitialized := TRUE;
			END_IF;
			IF MpAxisSlave.Info.CommunicationState = mcCOMM_STATE_ACTIVE AND MpAxisSlave.Active THEN
				axesCtrl.status.slaveInitialized := TRUE;
			END_IF;
			
			IF axesCtrl.status.masterInitialized AND axesCtrl.status.slaveInitialized  THEN
	  			axesCtrl.state := AX_CONFIG;
			END_IF;
		
		AX_CONFIG:
			
			axesCtrl.status.stateAxes := 2;
//			MpAxisMaster.Power := FALSE;
//			MpAxisSlave.Power  := FALSE;
			AxisMasterParam.Homing.Mode := mcHOMING_DEFAULT;
			MpAxisMaster.Update       := TRUE;
			MpAxisMaster();
			
			AxisSlaveParam.Homing.Mode  := mcHOMING_DEFAULT;
			MpAxisSlave.Update        := TRUE;
			MpAxisSlave();
			
			IF MpAxisMaster.UpdateDone AND MpAxisSlave.UpdateDone THEN
				MpAxisMaster.Update  := FALSE;
				MpAxisSlave.Update   := FALSE;
				axesCtrl.state       := AX_POWER;
			END_IF;
			
	
			
		AX_POWER:
			
			axesCtrl.status.stateAxes := 3;
			
			MpAxisMaster.Power := TRUE;
			MpAxisSlave.Power  := TRUE;
			
			IF MpAxisMaster.PowerOn AND MpAxisSlave.PowerOn THEN
				
				axesCtrl.state := AX_HOMING_PROCESS;
			END_IF;
		
	
			
			
		AX_HOMING_PROCESS:
			
			axesCtrl.status.stateAxes := 4;
			
			IF NOT MpAxisMaster.IsHomed THEN
				IF NOT MpAxisMaster.Home THEN
					MpAxisMaster.Home := TRUE;
				END_IF;
			ELSE
				axesCtrl.status.masterIsHomed := TRUE;
				MpAxisMaster.Home := FALSE;
			END_IF;
			IF NOT MpAxisSlave.IsHomed THEN
				IF NOT MpAxisSlave.Home THEN
					MpAxisSlave.Home := TRUE;
				END_IF;
			ELSE
				axesCtrl.status.slaveIsHomed := TRUE;
				MpAxisSlave.Home := FALSE;
			END_IF;
			
			IF axesCtrl.status.masterIsHomed AND
				axesCtrl.status.slaveIsHomed THEN
				
				axesCtrl.state := AX_HOME_ABSOLUT;
			END_IF;
		
		AX_HOME_ABSOLUT:
			
			axesCtrl.status.stateAxes := 5;
			
			AxisMasterParam.Direction 		:= mcDIR_SHORTEST_WAY;
			AxisMasterParam.Position 		:= 0;
			AxisMasterParam.Velocity 		:= 100;
			AxisMasterParam.Acceleration 	:= 100;
			AxisMasterParam.Deceleration 	:= 100;
			MpAxisMaster.MoveAbsolute		:= TRUE;
			
			AxisSlaveParam.Direction	:= mcDIR_SHORTEST_WAY;
			AxisSlaveParam.Position 	:= 0;
			AxisSlaveParam.Velocity 	:= 100;
			AxisSlaveParam.Acceleration := 100;
			AxisSlaveParam.Deceleration := 100;
			MpAxisSlave.MoveAbsolute 	:= TRUE;
			
			IF MpAxisMaster.MoveDone AND MpAxisSlave.MoveDone THEN
				MpAxisMaster.MoveAbsolute	:= FALSE;
				MpAxisSlave.MoveAbsolute 	:= FALSE;
				
				AxisMasterParam.Direction 		:= mcDIR_POSITIVE;
				AxisMasterParam.Position 		:= 0;
				AxisMasterParam.Velocity 		:= axesCtrl.param.velocity; //100;
				AxisMasterParam.Acceleration 	:= axesCtrl.param.velocity; // 100;
				AxisMasterParam.Deceleration 	:= axesCtrl.param.velocity; //100;
				
			
				AxisSlaveParam.Direction	:= mcDIR_POSITIVE;
				AxisSlaveParam.Position 	:= 0;
				AxisSlaveParam.Velocity 	:= 100;
				AxisSlaveParam.Acceleration := 100;
				AxisSlaveParam.Deceleration := 100;
				
				axesCtrl.state 				:= AX_SYNC_PROCESS;
			END_IF;
			
//			IF MpAxisMaster.Error OR MpAxisSlave.Error THEN
//				MpAxisMaster.ErrorReset := TRUE;
//				MpAxisSlave.ErrorReset 	:= TRUE;
//				ErrorCommand 			:= TRUE;
//			END_IF;
			
//			IF ErrorCommand THEN
//				MpAxisMaster.Power 		:= FALSE;
//				MpAxisSlave.Power  		:= FALSE;
//				axesCtrl.state 		:= AX_INIT;
//			END_IF;
			
		AX_READY:
			
			axesCtrl.status.stateAxes := 6;
			
			IF MpAxisCoupling_0.Info.MasterReady AND 
				MpAxisCoupling_0.Info.SlaveReady AND
				NOT MpAxisCoupling_0.InSync OR NOT MpAxisCamSequencer_0.InCam OR MpAxisCamSequencer_0.InCompensation THEN
				axesCtrl.state := AX_SYNC_PROCESS;	
			ELSE
				IF MpAxisCoupling_0.InSync THEN
	  				axesCtrl.state 	  := AX_IN_SYNC;
				END_IF;
			END_IF;
		
		AX_SYNC_PROCESS:
			
			axesCtrl.status.stateAxes := 7;
			
//			MC_GearInPos_0.MasterSyncPosition   := 170;
//			MC_GearInPos_0.SlaveSyncPosition    := 210;
//			MC_GearInPos_0.MasterStartDistance  := 170;
//			MC_GearInPos_0.Execute := TRUE;
//			
//			IF MC_GearInPos_0.InSync THEN
//				axesCtrl.state := AX_IN_SYNC;	
//			ELSIF MC_GearInPos_0.Error THEN
//				axesCtrl.state 	  := AX_ERROR_ACTIVE;		  
//			END_IF;
			
//			MpAxisCoupling_0.Gear := TRUE;
//			
//			IF MpAxisCoupling_0.InSync THEN
//				axesCtrl.state := AX_IN_SYNC;	
//			ELSIF MpAxisCoupling_0.Error THEN
//				axesCtrl.state 	  := AX_ERROR_ACTIVE;		  
//			END_IF;
			
//			CamAutomatConfiguration; //Action que configura al CAM Automat
//			CamAutomatEasy;
//			CrossCutter; //Action que configura al crosscutter
			ActionCrossCuter;
			MpAxisCamSequencer_0.Enable	    := TRUE;
			
			IF MpAxisCamSequencer_0.Active THEN
	  			axesCtrl.state 	         := AX_AUTOMAT_CONFIG;
			END_IF;			
			
		AX_AUTOMAT_CONFIG:
			axesCtrl.status.stateAxes := 8;
			
			MpAxisCamSequencer_0.StartSequence	    := TRUE;
			
			IF MpAxisCamSequencer_0.InCam OR MpAxisCamSequencer_0.InCompensation THEN
				axesCtrl.state := AX_IN_SYNC;	
			ELSIF MpAxisCamSequencer_0.Error THEN
				axesCtrl.state 	  := AX_ERROR_ACTIVE;		  
			END_IF;
		
		AX_IN_SYNC:
			//estado de sincronia
			axesCtrl.status.stateAxes := 9;
			
			IF EDGEPOS (axesCtrl.cmd.init) THEN
				MpAxisMaster.MoveVelocity := TRUE;
//			ELSE
//				MpAxisMaster.MoveVelocity := FALSE;
			END_IF;
			
			IF EDGEPOS (axesCtrl.cmd.stop) THEN
				MpAxisMaster.MoveVelocity := FALSE;
			END_IF;
			
			IF EDGEPOS( ButtonHome) AND (NOT MpAxisMaster.MoveVelocity) THEN
				(*MpAxisMaster.MoveVelocity 			:= FALSE;*)
				MpAxisCamSequencer_0.StartSequence 	:= FALSE;
				MpAxisCamSequencer_0.EndSequence   	:= TRUE;
				axesCtrl.state 						:= AX_INIT;	
			END_IF;
			
			IF Update THEN
				ActionCrossCuter;
	  			MpAxisCamSequencer_0.Update := TRUE;
			END_IF;
			
			IF MpAxisCamSequencer_0.UpdateDone THEN
				Update := FALSE;
				MpAxisCamSequencer_0.Update := FALSE;
			END_IF;
		
		AX_ERROR_ACTIVE:
			
			axesCtrl.status.stateAxes := 10;
			
			MpAxisCoupling_0.Gear 				:= FALSE;
			MpAxisMaster.Power 					:= FALSE;
			MpAxisSlave.Power 					:= FALSE;
			MpAxisMaster.MoveVelocity 			:= FALSE;
			
			
			IF  axesCtrl.cmd.reset THEN	
				MpAxisMaster.ErrorReset 			:= TRUE;
				MpAxisSlave.ErrorReset 				:= TRUE;
				MpAxisCamSequencer_0.ErrorReset 	:= TRUE;
				MpAxisCamSequencer_0.StartSequence 	:= FALSE;
				MpAxisCamSequencer_0.EndSequence   	:= TRUE;
				axesCtrl.state 	  					:= AX_ERROR_CLEAR;
			END_IF;
			
			
			
		
		AX_ERROR_CLEAR:
			
			axesCtrl.status.stateAxes := 11;
			
			IF NOT MpAxisSlave.Error AND NOT MpAxisMaster.Error THEN
				
				MpAxisCamSequencer_0.EndSequence   	:= FALSE;
				MpAxisCamSequencer_0.ErrorReset 	:= FALSE;
				MpAxisMaster.ErrorReset 			:= FALSE;
				MpAxisSlave.ErrorReset 				:= FALSE;
				MpAxisMaster.Enable 				:= FALSE;
				MpAxisSlave.Enable 					:= FALSE;
				axesCtrl.state 	  					:= AX_INIT;
				(*ErrorClear 			:= TRUE;*)
				
				(*	axesCtrl.state 	  		:= AX_ERROR_CLEAR;*)
			END_IF;
			
//			IF ErrorClear THEN
//				MpAxisMaster.Enable 		:= FALSE;
//				MpAxisSlave.Enable 			:= FALSE;
//				ErrorClear 					:= FALSE;
//				axesCtrl.state 	  				:= AX_ERROR_END;
//			END_IF;
			
				
			//			ELSE
			//				MpAxisMaster.Power 			:= TRUE;
			//				MpAxisSlave.Power 			:= TRUE;
			
//		
//		AX_ERROR_END:
//			
//			IF (NOT MpAxisMaster.Active) AND (NOT MpAxisSlave.Active) THEN
//				MpAxisMaster.Enable 		:= TRUE;
//				MpAxisSlave.Enable 			:= TRUE;
//			END_IF;	
//			
//			IF MpAxisMaster.Active AND MpAxisSlave.Active
//				AND ButtonPower THEN
//				MpAxisMaster.Power 			:= TRUE;
//				MpAxisSlave.Power 			:= TRUE;
//			END_IF;
//			
//			IF MpAxisSlave.PowerOn AND MpAxisMaster.PowerOn THEN
//				axesCtrl.state 	  := AX_INIT;
		//	ELSE
				
//			END_IF;
		
	END_CASE;
	
	(* Ejecucion ciclica de los bloques MpAxisBasic *)
	MC_BR_CamAutomatSetPar_AcpAx_0(Slave := ADR(gAxSlave), Command := mcSET_UPDATE_FROM_ADR, CamAutomat := CamAutomatDefinition);
	MpAxisMaster(); 
	MpAxisSlave(); 
//	MpAxisCoupling_0();
//	MC_GearInPos_0();
	MpAxisCamSequencer_0();
	
	axesCtrl.status.masterPosition := MpAxisMaster.Position;
	axesCtrl.status.slavePosition := MpAxisSlave.Position;
	 
	(*Variables locales a globales*)
	gCtrl.status.stateAxes 		:= axesCtrl.status.stateAxes;
	gCtrl.status.moveActiveAxes := MpAxisMaster.MoveActive;
	
END_PROGRAM

PROGRAM _EXIT
	(* Deshabilitando bloques mapp para evitar problemas de transferencia*)
	MpAxisMaster.Enable    := FALSE;
	MpAxisMaster();
	MpAxisSlave.Enable     := FALSE;
	MpAxisSlave();
	MpAxisCoupling_0.Enable:= FALSE;
	MpAxisCoupling_0();
	MpAxisCamSequencer_0.Enable := TRUE;
	MpAxisCamSequencer_0();
	 
END_PROGRAM

