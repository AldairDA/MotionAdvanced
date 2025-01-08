
ACTION ActionCrossCuter: 
	
	CamAutomatParam.Common.Master.MasterAxis := ADR(gAxMaster);
	
	CamAutomatParam.State[0].CamID 											:= 16#FFFF;
	CamAutomatParam.State[0].Event[0].Type									:= mcEVENT_STATE_END;
	CamAutomatParam.State[0].Event[0].Transition 							:= mcEVENT_IMMEDIATELY;
	CamAutomatParam.State[0].Event[0].NextState 							:= 1;
		
	CamAutomatParam.State[1].CamID 											:= 16#FFFF;
	CamAutomatParam.State[1].MasterFactor 									:= 360;
	CamAutomatParam.State[1].SlaveFactor 									:= 360;
	CamAutomatParam.State[1].CompensationParameters.MasterCompDistance 		:= 162;
	CamAutomatParam.State[1].CompensationParameters.MaxSlaveCompDistance 	:= 162;
	CamAutomatParam.State[1].CompensationMode 								:= mcCOMP_BETWEEN_CAMS;
	CamAutomatParam.State[1].Event[0].Type									:= mcEVENT_STATE_END;
	CamAutomatParam.State[1].Event[0].Transition 							:= mcEVENT_END_OF_STATE;
	CamAutomatParam.State[1].Event[0].NextState 							:= 2;
		
	CamAutomatParam.State[2].CamID 											:= 16#FFFE;
	CamAutomatParam.State[2].MasterFactor 									:= 1;
	CamAutomatParam.State[2].SlaveFactor 									:= 1;
	CamAutomatParam.State[2].CompensationParameters.MasterCompDistance 		:= 324;
	CamAutomatParam.State[2].CompensationParameters.MaxSlaveCompDistance 	:= (-36+(-36*(HoleJump)));
	CamAutomatParam.State[2].CompensationMode 								:= mcCOMP_BETWEEN_CAMS;
	CamAutomatParam.State[2].Event[0].Type									:= mcEVENT_STATE_END;
	CamAutomatParam.State[2].Event[0].Transition 							:= mcEVENT_END_OF_STATE;
	CamAutomatParam.State[2].Event[0].NextState 							:= 3;
		
	CamAutomatParam.State[3].CamID 											:= 16#FFFF;
	CamAutomatParam.State[3].MasterFactor 									:= 360;
	CamAutomatParam.State[3].SlaveFactor 									:= 360;
	//CamAutomatParam.State[0].CompensationParameters.MasterCompDistance 		:= 360;
	//CamAutomatParam.State[0].CompensationParameters.MaxSlaveCompDistance 	:= -108;
	CamAutomatParam.State[3].CompensationMode 								:= mcCOMP_OFF;
	CamAutomatParam.State[3].Event[0].Type									:= mcEVENT_STATE_END;
	CamAutomatParam.State[3].Event[0].Transition 							:=mcEVENT_END_OF_STATE;
	CamAutomatParam.State[3].Event[0].NextState 							:= 2;
	
END_ACTION
