
PROGRAM _INIT
	(* Funcion de bloques al inicio de programa *)
	MTBasicsPWM_lightRed.Period 	:= 2;
	MTBasicsPWM_lightRed.DutyCycle 	:= 50;
	MTBasicsPWM_lightRed();
	
	MTBasicsPWM_lightWhite.Period 		:= 2;
	MTBasicsPWM_lightWhite.DutyCycle 	:= 50;
	MTBasicsPWM_lightWhite();
	
	MTBasicsPWM_lightYellow.Period 		:= 2;
	MTBasicsPWM_lightYellow.DutyCycle 	:= 50;
	MTBasicsPWM_lightYellow();
	
//	FOR i := 1 TO MAX_BUTTONS DO
	MTBasicsPWM_lightGreen.Period 		:= 2;
	MTBasicsPWM_lightGreen.DutyCycle 	:= 50;
	MTBasicsPWM_lightGreen();
//	END_FOR;
	
	
END_PROGRAM

PROGRAM _CYCLIC
	(* Variables GLOBALES a LOCALES *)
	visuCtrl.status.stateAxes := gCtrl.status.stateAxes;
	
	
	(* Control de lamparas *)
//	FOR i := 1 TO MAX_BUTTONS DO
		
	//parpadeo en movimiento
	visuCtrl.status.lightRed[1] :=	MTBasicsPWM_lightRed.Out;
	IF visuCtrl.status.stateAxes = 9 AND gCtrl.status.moveActiveAxes THEN
		MTBasicsPWM_lightRed.Enable 		:= TRUE;
		MTBasicsPWM_lightWhite.Enable 		:= TRUE;
		MTBasicsPWM_lightYellow.Enable 		:= FALSE;	
		MTBasicsPWM_lightGreen.Enable 		:= TRUE;
	(*	MTBasicsPWM_lightGreen[2].Enable 	:= FALSE;*)	
	ELSIF visuCtrl.status.stateAxes = 9 AND (NOT gCtrl.status.moveActiveAxes)  THEN  	//luz vde
		MTBasicsPWM_lightRed.Enable 		:= FALSE;
		MTBasicsPWM_lightWhite.Enable 		:= FALSE;
		MTBasicsPWM_lightGreen.Enable 		:= FALSE;
		MTBasicsPWM_lightYellow.Enable 		:= TRUE;	
		(*MTBasicsPWM_lightGreen[2].Enable 	:= TRUE;*)
	ELSIF visuCtrl.status.stateAxes = 10  THEN  	//luz en error
		MTBasicsPWM_lightRed.Enable 		:= TRUE;
		MTBasicsPWM_lightWhite.Enable 		:= FALSE;
		MTBasicsPWM_lightYellow.Enable 		:= FALSE;
		MTBasicsPWM_lightGreen.Enable 		:= FALSE;
	ELSE
		MTBasicsPWM_lightRed.Enable 		:= FALSE;
		MTBasicsPWM_lightWhite.Enable 		:= FALSE;
		MTBasicsPWM_lightYellow.Enable 		:= FALSE;
		MTBasicsPWM_lightGreen.Enable 		:= FALSE;
	END_IF;
	
//		IF visuCtrl.status.stateAxes = 9 AND (NOT gCtrl.status.moveActiveAxes) THEN
//			MTBasicsPWM_lightRed.Enable 		:= FALSE;
//			MTBasicsPWM_lightWhite.Enable 		:= FALSE;
//			MTBasicsPWM_lightYellow.Enable 		:= FALSE;
//			MTBasicsPWM_lightGreen[1].Enable 	:= FALSE;
//			MTBasicsPWM_lightGreen[2].Enable 	:= TRUE;
//			
//		END_IF;

		(* Variables LOCALES a GLOBALES *)
		gIO.Outputs.lightRed[3] 	:= MTBasicsPWM_lightRed.Out AND gCtrl.status.moveActiveAxes;
		gIO.Outputs.lightRed[2] 	:= MTBasicsPWM_lightRed.Out AND visuCtrl.status.stateAxes = 10;
		gIO.Outputs.lightWhite[2] 	:= MTBasicsPWM_lightWhite.Out AND gCtrl.status.moveActiveAxes;
		gIO.Outputs.lightGreen[1] 	:= MTBasicsPWM_lightGreen.Out;
		gIO.Outputs.lightYellow[1] 	:= MTBasicsPWM_lightYellow.Out; 
		(* FB's *)
		MTBasicsPWM_lightRed();
		MTBasicsPWM_lightWhite();
		MTBasicsPWM_lightYellow();
		MTBasicsPWM_lightGreen();
//	END_FOR;
	

	
END_PROGRAM

PROGRAM _EXIT
	(* Insert code here *)
	 
END_PROGRAM

