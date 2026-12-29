package
{
   import battle.Battle;
   import battle.BattleGame;
   import battle.QuickBattle;
   import battle.Tournament;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.utils.getTimer;
   import players.Player;
   import tutorial.TutorialManager;
   import ui.HUDManager;
   import ui.UIFactory;
   import view.LayerFactory;
   
   public class GameManager
   {
      
      private static var _instance:GameManager = new GameManager();
      
      private var _lastTime:int = 0;
      
      private var _currentTime:int = 0;
      
      private var _dtMs:int = 0;
      
      private var _levelTimeMs:int = 0;
      
      private var _paused:Boolean = true;
      
      private var _battle:Battle;
      
      private var _player:Player;
      
      private var _battleGame:BattleGame;
      
      private var _tournamentSelectedID:String;
      
      public function GameManager()
      {
         super();
      }
      
      public static function get Instance() : GameManager
      {
         return _instance;
      }
      
      public function get levelTimeMs() : int
      {
         return this._levelTimeMs;
      }
      
      public function Initialize() : void
      {
         Input.initialize(GameContext.GlobalStage);
         GameInput.initialize();
         HUDManager.Instance.Initialize(ExternalLoader.Instance.GetNewInstance("HUDAsset","hud.swf") as MovieClip);
         HUDManager.Instance.Hide(true);
         LayerFactory.Instance.GetLayer(LayerFactory.HUD).addChild(HUDManager.Instance.View);
         ActionInputMapper.SetNumberOfPlayers(1);
      }
      
      public function PrepareBattle() : void
      {
         this._battle.PrepareBattle();
      }
      
      public function StartCurrentBattle() : void
      {
         this._lastTime = 0;
         this._levelTimeMs = 0;
         this.TogglePause(false);
         HUDManager.Instance.Show();
         this._battle.BeginBattle();
      }
      
      public function TogglePause(param1:Boolean, param2:Boolean = false) : void
      {
         Debugger.Log("TogglePause: " + param1);
         if(param1 && this._paused || !param1 && !this._paused)
         {
            return;
         }
         if(param1 && !this._paused)
         {
            Debugger.Log("=== PAUSE ===");
            this._paused = true;
            GameContext.GlobalStage.removeEventListener(Event.ENTER_FRAME,this.MainLoop);
            if(param2)
            {
               HUDManager.Instance.Hide(true);
               HUDManager.Instance.Show(true);
               HUDManager.Instance.OnPause();
            }
         }
         else if(!param1 && this._paused)
         {
            this.DoResume();
         }
      }
      
      private function DoResume() : void
      {
         Debugger.Log("=== DO RESUME ===");
         this._lastTime = 0;
         GameContext.GlobalStage.addEventListener(Event.ENTER_FRAME,this.MainLoop);
         HUDManager.Instance.OnResume();
         this._paused = false;
      }
      
      private function MainLoop(param1:Event) : void
      {
         if(this._paused)
         {
            Debugger.Log("Blocking paused update!");
            return;
         }
         if(this._lastTime == 0)
         {
            this._lastTime = getTimer();
            return;
         }
         this._currentTime = getTimer();
         this._dtMs = this._currentTime - this._lastTime;
         Input.update();
         GameInput.update();
         if(this._battle != null)
         {
            this._battle.Update(this._dtMs);
         }
         if(Config.debug)
         {
            this.DebugUpdate(this._dtMs);
         }
         if(this._paused)
         {
            return;
         }
         HUDManager.Instance.Update(this._dtMs);
         this._lastTime = this._currentTime;
      }
      
      private function DebugUpdate(param1:int) : void
      {
      }
      
      public function get paused() : Boolean
      {
         return this._paused;
      }
      
      public function get player() : Player
      {
         return this._player;
      }
      
      public function get battleGame() : BattleGame
      {
         return this._battleGame;
      }
      
      public function get battle() : Battle
      {
         return this._battle;
      }
      
      public function get tournamentSelectedID() : String
      {
         return this._tournamentSelectedID;
      }
      
      public function set tournamentSelectedID(param1:String) : void
      {
         this._tournamentSelectedID = param1;
      }
      
      public function Reset() : void
      {
         this.DestroyBattle();
         this._battle = new Battle(this._player,this._battleGame);
         this.PrepareBattle();
         this.StartCurrentBattle();
      }
      
      public function CreateNewPlayer() : void
      {
         var _loc1_:Array = null;
         var _loc2_:Array = null;
         var _loc4_:int = 0;
         _loc1_ = Persistence.getValue("pendingcodes") as Array;
         _loc2_ = Persistence.getValue("pendingrewards") as Array;
         Persistence.clearAll();
         Persistence.setValues([["playerWatch","Watch1"],["playerXP",int(JasonConfigLoader.Instance.data.general.starting_xp)],["playerGold",int(JasonConfigLoader.Instance.data.general.starting_gold)],["playerMedals",[]],["aliens",[]],["tutorialFinished",false],["tutorialSection",0]]);
         TutorialManager.Instance.Initialize();
         if(!TutorialManager.Instance.IsActive())
         {
            Persistence.setValues([["aliens",["Insectoid"]],["alienInsectoidinfo",{
               "name":"Insectoid",
               "xp":0,
               "tstr":0,
               "tdef":0,
               "tagl":0
            }]]);
         }
         this._player = new Player();
         var _loc3_:Array = JasonConfigLoader.Instance.data.general.starting_items as Array;
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            this._player.inventory.AddItem(String(_loc3_[_loc4_]));
            _loc4_++;
         }
         this._player.inventory.UpdatePersistance();
         this.ProcessCheats(_loc1_,_loc2_);
      }
      
      public function CreateContinuePlayer() : void
      {
         this._player = new Player();
         TutorialManager.Instance.Initialize();
         this.ProcessCheats(Persistence.getValue("pendingcodes") as Array,Persistence.getValue("pendingrewards") as Array);
      }
      
      private function ProcessCheats(param1:Array, param2:Array) : void
      {
         var _loc3_:Array = null;
         var _loc4_:String = null;
         if(param2 != null)
         {
            for each(_loc4_ in param2)
            {
               _loc3_ = _loc4_.split("-");
               switch(String(_loc3_[0]))
               {
                  case "alien":
                     if(this._player.getAlienInfoById(String(_loc3_[1])) == null)
                     {
                        this._player.AddNewAlien(String(_loc3_[1]));
                     }
                     break;
                  case "item":
                     this._player.inventory.AddItem(String(_loc3_[1]),int(_loc3_[2]),false);
                     break;
                  case "gold":
                     this._player.gold += int(_loc3_[1]);
                     break;
                  case "xp":
                     this._player.xp += int(_loc3_[1]);
               }
            }
            Persistence.setValues([["playerXP",this._player.xp],["playerGold",this._player.gold]]);
            this._player.inventory.UpdatePersistance();
         }
         this.PersistCheatCodesChanges(param1);
      }
      
      private function PersistCheatCodesChanges(param1:Array) : void
      {
         var _loc2_:Array = null;
         _loc2_ = Persistence.getValue("usedcodes") as Array;
         if(param1 != null)
         {
            if(_loc2_ != null)
            {
               _loc2_ = _loc2_.concat(param1);
            }
            else
            {
               _loc2_ = param1;
            }
         }
         Persistence.setValues([["usedcodes",_loc2_],["pendingcodes",null],["pendingrewards",null]]);
      }
      
      public function CreateQuickBattle() : void
      {
         this._battleGame = new QuickBattle();
         this._battleGame.setUp(this._player);
         this._battle = new Battle(this._player,this._battleGame);
      }
      
      public function CreateTournament() : void
      {
         this._battleGame = new Tournament(this._tournamentSelectedID);
         this._battleGame.setUp(this._player);
         this._battle = new Battle(this._player,this._battleGame);
         UIFactory.Instance.Fixture.TournamentCreated(Tournament(this._battleGame));
      }
      
      public function AdvanceTournament() : void
      {
         if(this._battleGame != null && this._battleGame.getGameType() == BattleGame.GAME_TOURNAMENT)
         {
            if(this.battle != null)
            {
               this.DestroyBattle();
            }
            Tournament(this._battleGame).advanceBattle();
            this._battle = new Battle(this._player,this._battleGame);
            MainApp.instance.OnGameEvent("StartNextTournamentBattle");
         }
      }
      
      public function DestroyCurrentBattleGame() : void
      {
         if(this._battleGame != null)
         {
            this.DestroyBattle();
            this._battleGame.destroy();
            this._battleGame = null;
         }
      }
      
      private function DestroyBattle() : void
      {
         if(this._battle != null)
         {
            this.TogglePause(true);
            this._battle.Destroy();
            this._battle = null;
         }
      }
      
      public function CheckTutorial() : void
      {
         if(TutorialManager.Instance.IsActive())
         {
            if(this._battleGame.getGameType() == BattleGame.GAME_QUICK_BATTLE)
            {
               TutorialManager.Instance.StepComplete(TutorialManager.STEP_FIGHT);
            }
            else if(Tournament(this._battleGame).checkLastFightOver())
            {
               TutorialManager.Instance.StepComplete(TutorialManager.STEP_TOURNAMENT);
            }
         }
      }
      
      public function CheckNextBattle() : void
      {
         if(this._battleGame.getGameType() == BattleGame.GAME_QUICK_BATTLE)
         {
            MainApp.instance.OnGameEvent("GoBackToMapFromBattle");
         }
         else if(Tournament(this._battleGame).checkLastFightOver())
         {
            Tournament(this._battleGame).tournamentFinished = true;
            MainApp.instance.OnGameEvent("TournamentFinished");
         }
         else
         {
            GameManager.Instance.AdvanceTournament();
         }
      }
   }
}

