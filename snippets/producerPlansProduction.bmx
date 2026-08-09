SuperStrict
Framework Brl.StandardIO
Import Brl.StringBuilder

Import "../../TVTower/source/game.database.bmx"
Import "../../TVTower/source/game.gamescriptexpression.bmx"
Import "../../TVTower/source/game.stationmap.bmx"
Import "../../TVTower/source/game.registry.loaders.bmx"
Import "../../TVTower/source/game.player.difficulty.bmx"
Import "../../TVTower/source/game.programmeproducer.bmx"
Import "../../TVTower/source/game.production.productionmanager.bmx"


rem
Snippet for playing around with the Programme producer...
trying out different configurations until a maximum budge is satisfied
endrem


'*** start set up

'in case you run this as UI app
'Import "../../TVTower/source/Dig/base.util.graphicsmanager.bmx"
'Import "../common/scriptExpHelper.bmx"
'startUi()


Global basePath:String = "../../TVTower/" 'path to TVTower main repository
TPlayerDifficultyCollection._basePath = basePath
Global registryLoader:TRegistryLoader = New TRegistryLoader
registryLoader.baseURI = basePath


registryLoader.LoadFromXML("config/programmedatamods.xml", True)
GetMovieGenreDefinitionCollection().Initialize()


TLocalization.LoadLanguages(registryLoader.baseURI + "res/lang")
'set default languages
TLocalization.SetDefaultLanguage("en")
TLocalization.SetCurrentLanguage("de")


'required BEFORE loading programmes (for relative birthday dates)
GetWorldTime().SetStartYear(1985)

If False
	'load entire db
	LoadDB(Null, basePath)
Else
	'load single entries
	LoadDB(["database_roles.xml"], basePath)
	LoadDB(["user/scr0llbaer_screenplays_adaptations.xml"], basePath)
	LoadDB(["database_people_fictional.xml"], basePath)
	'LoadDB(["database_scripts.xml"], basePath)
	'LoadDB(["database_people.xml"], basePath)
	'LoadDB(["user/therob.xml"], basePath)
	'LoadDB(["database_programmes.xml"], basePath)
	'load from local xml?
	'New TDatabaseLoader().Load("test.scriptexpression_ng.db.xml")
EndIf


'load stationmap (AFTER time is set - so antenna share ratio is known)
GetStationMapCollection().LoadMapFromXML("res/maps/germany/germany.xml", registryLoader.baseURI)

GetProductionCompanyBaseCollection().Initialize()
GetProductionManager().CreateProductionCompanies()

SeedRand(1000) 'same seed (replicate output!)

'*** end set up


testProducer(320000)

Function testProducer(maxBudget:Int)
	Local oneBlockBudgetFactor:Float = 0.7
	Local producer:TProgrammeProducer = new TProgrammeProducer
	Local pcc:TProductionConceptCollection = TProductionConceptCollection.GetInstance()
	'GetScriptCollection().GenerateFromTemplate("scripttemplate-random-ron-subtilehumor01")
	GetScriptCollection().GenerateFromTemplate("209f0469-2be5-41ba-b39a-9c9c986f084b")
	For Local script:TScript = EachIn GetScriptCollection().GetAvailableScriptList()
		Local success:Int=False
		print "script: " + script.GetTitle()
		Local pc:TProductionConcept = New TProductionConcept.Initialize(-1, script)
		Local budgetToUse:Int = maxBudget
		If pc.script.GetBlocks() = 1 Then budgetToUse = budgetToUse * oneBlockBudgetFactor
		If pc.script.GetProductionBroadcastLimit() > 0 And pc.script.GetProductionBroadcastLimit() < 3 Then budgetToUse = budgetToUse * oneBlockBudgetFactor
		producer.budget = budgetToUse
		producer.experience = 60
		If budgetToUse < 400000 then producer.preferCelebrityCastRateSupportingRole = 60
		Local maxCost:Int = 0
		Local pcCost:Int=-1

		For Local i:Int = 1 To 15
			producer.ChooseProductionCompany(pc, pc.script)
			producer.ChooseCast(pc, pc.script)
			producer.ChooseFocusPoints(pc, pc.script)
			pcCost = pc.GetTotalCost()
			print "budget: "+budgetToUse +"; total: "+pc.GetTotalCost()+"; cast: "+pc.GetCastCost() +"; production: "+pc.GetProductionCost()
			If pcCost <= budgetToUse and pcCost > maxCost Then maxCost = pcCost
			'in order to inspect the concept, do not pay the deposit and do not return OK
			'then you can send the AI to the supermarket multiple times

			'If the costs are (much) below budget, maybe more money can't be spent
			'do another round trying to reach the maximum budget used so far
			If pcCost >= budgetToUse * 0.75 and pcCost <= budgetToUse' and pc.PayDeposit() = True
				success = True
				Exit
			EndIf
		Next
rem
		If maxCost > 0 and Not success
			'producer.experience = 90
			For Local i:Int = 1 To 15
				producer.ChooseProductionCompany(pc, pc.script)
				producer.ChooseCast(pc, pc.script)
				producer.ChooseFocusPoints(pc, pc.script)
				pcCost = pc.GetTotalCost()
				If pcCost>= maxCost * 0.8 and pcCost <= maxCost * 1.25' and pc.PayDeposit() = True
					success = True
					Exit
				EndIf
			Next
		EndIf
endrem
		If Not success Then print "No production configuration found for budget"
	next
End Function