package
{
   import battle.Battle;
   import com.turner.cnla.games.CNLAGames;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.media.Sound;
   import flash.text.TextField;
   import flash.ui.ContextMenu;
   import flash.ui.ContextMenuItem;
   import txt.TextLoader;
   import ui.UIFactory;
   import ui.UILevelLoadingTransition;
   import ui.UITransition;
   import ui.UIWidget;
   import utils.MovieClipUtils;
   import utils.StringUtils;
   import view.LayerFactory;
   
   [SWF(width="850", height="550", backgroundColor="#cccccc", frameRate="30")]
   public class MainApp extends MovieClip
   {
      
      public static var instance:* = MainApp;
      
      private var _preloader:MovieClip = null;
      
      private var _onTransitionFadeInOver:Function = null;
      
      private var _onTransitionFadeOutBegin:Function = null;
      
      private var _onTransitionFadeOutOver:Function = null;
      
      private var _onSpacebarPressed:Function = null;
      
      private var _testingWidgets:Boolean = false;
      
      private var cnlaGames:CNLAGames = null;
      
      private var _preloaderTransition:UILevelLoadingTransition;
      
      public function MainApp()
      {
         super();
         var _loc1_:String = loaderInfo.parameters.debugging as String == null ? "" : loaderInfo.parameters.debugging as String;
         var _loc2_:String = loaderInfo.parameters.lang as String == null ? "" : loaderInfo.parameters.lang as String;
         Config.language = _loc2_;
         _loc1_ = "true";
         Debugger.Initialize(_loc1_ == "true");
         Debugger.Log("BEGIN");
         GameContext.BasePath = loaderInfo.parameters.basePath as String == null ? "" : loaderInfo.parameters.basePath as String;
         instance = this;
         this.StartPreloader();
      }
      
      private function StartPreloader() : void
      {
         Debugger.Log("StartPreloader");
         this._preloader = new PreloaderAsset();
         this._preloader.gotoAndStop(1);
         (this._preloader.getChildByName("progress_mc") as MovieClip).gotoAndStop(1);
         addChild(this._preloader);
         ConfigLoader.Instance.addEventListener(ConfigLoader.LOAD_COMPLETE,this.OnConfigLoadComplete);
         ConfigLoader.Instance.LoadConfig(GameContext.BasePath + "config/config.xml");
      }
      
      private function OnConfigLoadComplete(param1:Event) : void
      {
         ConfigLoader.Instance.removeEventListener(ConfigLoader.LOAD_COMPLETE,this.OnConfigLoadComplete);
         Config.Initialize();
         if(Config.use_badges || Config.use_tracking)
         {
            this.cnlaGames = new CNLAGames();
         }
         JasonConfigLoader.Instance.addEventListener(JasonConfigLoader.LOAD_COMPLETE,this.OnJasonConfigLoadComplete);
         if(ConfigLoader.Instance.Config["loadconfigdebug"] == "true")
         {
            JasonConfigLoader.Instance.LoadConfig(GameContext.BasePath + "config/config_debug.json");
         }
         else
         {
            JasonConfigLoader.Instance.LoadConfig(GameContext.BasePath + "config/config.json");
         }
      }
      
      private function OnJasonConfigLoadComplete(param1:Event) : void
      {
         JasonConfigLoader.Instance.removeEventListener(ConfigLoader.LOAD_COMPLETE,this.OnJasonConfigLoadComplete);
         TextLoader.Instance.addEventListener(TextLoader.LOAD_COMPLETE,this.OnTxtLoadComplete);
         TextLoader.Instance.LoadTexts(GameContext.BasePath + "texts/texts-" + Config.language + ".xml");
      }
      
      private function OnTxtLoadComplete(param1:Event) : void
      {
         TextLoader.Instance.removeEventListener(TextLoader.LOAD_COMPLETE,this.OnTxtLoadComplete);
         this.CustomizeContextMenu();
         if(Config.use_codes)
         {
            CheatsManager.LoadCodesCategories();
         }
         addEventListener(Event.ENTER_FRAME,this.Preloader);
      }
      
      private function CustomizeContextMenu() : void
      {
         Debugger.Log("CustomizeContextMenu");
         var _loc1_:ContextMenu = new ContextMenu();
         _loc1_.hideBuiltInItems();
         var _loc2_:Array = String(TextLoader.Instance.Texts["ContextMenuItems"]).split(",");
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:ContextMenuItem = null;
         var _loc4_:int = int(_loc2_.length);
         while(--_loc4_ >= 0)
         {
            _loc3_ = new ContextMenuItem(_loc2_[_loc4_],true);
            _loc1_.customItems.unshift(_loc3_);
         }
      }
      
      private function Preloader(param1:Event) : void
      {
         var _loc2_:* = this.root.loaderInfo.bytesTotal;
         var _loc3_:* = this.root.loaderInfo.bytesLoaded;
         var _loc4_:int = Math.floor(_loc3_ / _loc2_ * (100 - Config.external_swf_wght_pct));
         if(_loc4_ == 0)
         {
            _loc4_ = 1;
         }
         var _loc5_:TextField = (this._preloader.getChildByName("progress_mc") as MovieClip).getChildByName("progress_txt") as TextField;
         _loc5_.text = StringUtils.IntToStr(_loc4_,2);
         Debugger.Log("Preloader: " + _loc2_ + "/" + _loc3_);
         (this._preloader.getChildByName("progress_mc") as MovieClip).gotoAndStop(_loc4_);
         if(_loc3_ >= _loc2_)
         {
            removeEventListener(Event.ENTER_FRAME,this.Preloader);
            ExternalLoader.Instance.Load(["sounds.swf","splash.swf","codescreen.swf","teamselectionscreen.swf","map.swf","hud.swf","transitions.swf","battlelostscreen.swf","battlewonscreen.swf","exit.swf","nogoldscreen.swf","trainaliensscreen.swf","buyscreen.swf","newgamewarningscreen.swf","mapreward.swf","tournamentselection.swf","tournamentfixture.swf","watchselectionscreen.swf","firstalienscreen.swf","firstalienconfirmation.swf","tournamentcardsscreen.swf","tutorial.swf","shopscreen.swf"]);
            addEventListener(Event.ENTER_FRAME,this.OnExternalLoadProgress);
         }
      }
      
      private function OnExternalLoadProgress(param1:Event) : void
      {
         var _loc2_:int = 100 - Config.external_swf_wght_pct + Math.floor(ExternalLoader.Instance.GetLoadedPercent() * Config.external_swf_wght_pct / 100);
         if(_loc2_ > 99)
         {
            _loc2_ = 99;
         }
         var _loc3_:TextField = (this._preloader.getChildByName("progress_mc") as MovieClip).getChildByName("progress_txt") as TextField;
         _loc3_.text = StringUtils.IntToStr(_loc2_,2);
         Debugger.Log("ExternalLoader.Instance.GetLoadedPercent(): " + ExternalLoader.Instance.GetLoadedPercent());
         (this._preloader.getChildByName("progress_mc") as MovieClip).gotoAndStop(_loc2_);
         if(ExternalLoader.Instance.loadComplete)
         {
            removeEventListener(Event.ENTER_FRAME,this.OnExternalLoadProgress);
            this.OnCacheComplete(new Event("DummyEvent"));
         }
      }
      
      private function OnCacheComplete(param1:Event) : void
      {
         var _loc2_:TextField = (this._preloader.getChildByName("progress_mc") as MovieClip).getChildByName("progress_txt") as TextField;
         _loc2_.text = "100";
         this.Initialize();
      }
      
      private function Initialize() : void
      {
         Debugger.Log("INITIALIZE!!!");
         Config.Initialize();
         Sfx.Init();
         this.AddGlobalSoundsAndMusic();
         GameContext.Initialize(this,Config.game_width,Config.game_height,Debugger.debugging,Config.language);
         LayerFactory.Instance.Initialize(DisplayObjectContainer(this),[LayerFactory.BACKGROUND,LayerFactory.SPECIALS,[LayerFactory.GAME_COMPLEX,LayerFactory.FX_GAME_BACK,LayerFactory.GAME_SHADOWS,LayerFactory.GAME,LayerFactory.FX_GAME_FRONT],LayerFactory.FOREGROUND,LayerFactory.HUD,LayerFactory.UI,LayerFactory.TUTORIAL]);
         UIFactory.Instance.Initialize(LayerFactory.Instance.GetLayer(LayerFactory.UI));
         GameManager.Instance.Initialize();
         addChild(this._preloader);
         this._preloader.addEventListener("AnimationEnd",this.OnPreloaderAnimationEnd);
         this._preloader.gotoAndPlay("FadeOut");
         GameContext.GlobalStage.addEventListener(KeyboardEvent.KEY_DOWN,this.OnKeyDown);
      }
      
      private function OnPreloaderAnimationEnd(param1:Event) : void
      {
         this._preloader.addEventListener("AnimationEnd",this.OnPreloaderAnimationEnd);
         if(Config.getValue("skip_menu_intro") == "true")
         {
            UIFactory.Instance.MainMenu.ShowFadedIn();
         }
         else
         {
            UIFactory.Instance.MainMenu.FadeIn();
         }
         MovieClipUtils.Remove(this._preloader);
         this._preloader = null;
      }
      
      private function AddGlobalSoundsAndMusic() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         for each(_loc1_ in Config.global_sfx_ids)
         {
            Sfx.AddSound(_loc1_,ExternalLoader.Instance.GetNewInstance(_loc1_,"sounds.swf") as Sound);
         }
         for each(_loc2_ in Config.global_music_ids)
         {
            Sfx.AddSound(_loc2_,ExternalLoader.Instance.GetNewInstance(_loc2_,"sounds.swf") as Sound,true);
         }
      }
      
      private function OnKeyDown(param1:KeyboardEvent) : void
      {
         var _loc2_:UIWidget = null;
         var _loc3_:String = null;
         if(this._onSpacebarPressed != null && param1.keyCode == 32)
         {
            this._onSpacebarPressed();
         }
         if(Config.test_badges)
         {
            switch(param1.keyCode)
            {
               case 49:
                  this.EarnBadge("win_first_tournament");
                  break;
               case 50:
                  this.EarnBadge("train_10_stat_points_of_an_alien");
                  break;
               case 51:
                  this.EarnBadge("buy_all_shop_items");
                  break;
               case 52:
                  this.EarnBadge("defeat_1_vs_3");
                  break;
               case 53:
                  this.EarnBadge("collect_all_aliens");
                  break;
               case 54:
                  this.EarnBadge("win_all_tournaments");
            }
         }
         if(GameContext.DebugMode)
         {
            _loc2_ = null;
            switch(param1.keyCode)
            {
               case 48:
                  this._testingWidgets = !this._testingWidgets;
                  _loc3_ = this._testingWidgets ? "ON" : "OFF";
                  Debugger.Log("TESTING WIDGETS IS [" + _loc3_ + "]");
                  break;
               case 49:
               case 50:
               case 51:
               case 52:
               case 53:
               case 54:
               case 55:
               case 56:
               case 71:
               case 85:
                  break;
               case 81:
                  this.OnGameEvent("GoToMainMenu");
            }
            if(_loc2_ != null && !this._testingWidgets)
            {
               Debugger.Log("PRESS 0 TO SWITCH WIDGET TESTING ON");
            }
            if(this._testingWidgets && _loc2_ != null)
            {
               if(_loc2_.CompletelyFadedIn)
               {
                  _loc2_.FadeOut();
               }
               else
               {
                  _loc2_.FadeIn();
               }
            }
         }
      }
      
      public function PlayTransition(param1:UITransition, param2:Function = null, param3:Function = null, param4:Function = null, param5:Boolean = false, param6:String = "", param7:String = "", param8:Boolean = false) : void
      {
         this._onTransitionFadeInOver = param2;
         this._onTransitionFadeOutBegin = param3;
         this._onTransitionFadeOutOver = param4;
         param1.HtmlText = param6;
         param1.HtmlText2 = param7;
         Debugger.Log("***** TRANSITION - htmlText: " + param6 + " - " + "htmlText2: " + param7 + "**********");
         if(param8)
         {
            Sfx.PlayMusic(Config.music_id_silence,1);
         }
         if(param5)
         {
            param1.ShowFadedIn();
         }
         else
         {
            param1.FadeIn();
         }
      }
      
      private function LoadPrepareAndStartBattle() : void
      {
         var _loc3_:Battle = null;
         var _loc4_:Array = null;
         var _loc5_:String = null;
         var _loc1_:Array = new Array();
         var _loc2_:Array = new Array();
         _loc3_ = GameManager.Instance.battle;
         this._preloaderTransition = UIFactory.Instance.LevelLoadingTransition;
         this.AddToLoadQueueIfNotLoaded("battlehud.swf",_loc1_,_loc2_);
         this.AddToLoadQueueIfNotLoaded(_loc3_.GetBattleBackgroundToLoadID() + ".swf",_loc1_,_loc2_);
         _loc4_ = _loc3_.GetBattleAliensToLoadIds().split(",");
         for each(_loc5_ in _loc4_)
         {
            this.AddToLoadQueueIfNotLoaded("aliens/" + _loc5_ + ".swf",_loc1_,_loc2_);
         }
         this._preloaderTransition.PrepareToLoadLevel();
         this.PlayTransition(this._preloaderTransition,this.HideAllForBattle,null,GameManager.Instance.StartCurrentBattle,false,"","",false);
         Debugger.Log("swfsToLoad: " + _loc1_);
         Debugger.Log("swfsSizes: " + _loc2_);
         if(_loc1_.length == 0)
         {
            this.OnLevelLoaded(new Event("Dummy"));
         }
         else
         {
            ExternalLoader.Instance.addEventListener(ExternalLoader.LOAD_COMPLETE,this.OnLevelLoaded);
            ExternalLoader.Instance.addEventListener(ExternalLoader.LOAD_CANCELED,this.OnLevelLoadCanceled);
            ExternalLoader.Instance.Load(_loc1_,_loc2_);
         }
      }
      
      private function HideAllForBattle() : void
      {
         UIFactory.Instance.Map.Hide();
         UIFactory.Instance.TeamSelection.Hide();
         UIFactory.Instance.Fixture.Hide();
      }
      
      private function AddToLoadQueueIfNotLoaded(param1:String, param2:Array, param3:Array) : void
      {
         if(!ExternalLoader.Instance.IsLoaded(param1))
         {
            param2.push(param1);
            param3.push(Config.getValue("size_" + param1));
         }
      }
      
      private function OnLevelLoaded(param1:Event) : void
      {
         ExternalLoader.Instance.removeEventListener(ExternalLoader.LOAD_COMPLETE,this.OnLevelLoaded);
         ExternalLoader.Instance.removeEventListener(ExternalLoader.LOAD_CANCELED,this.OnLevelLoadCanceled);
         GameManager.Instance.PrepareBattle();
         this._preloaderTransition.LoadComplete();
      }
      
      private function OnLevelLoadCanceled(param1:Event) : void
      {
         ExternalLoader.Instance.removeEventListener(ExternalLoader.LOAD_COMPLETE,this.OnLevelLoaded);
         ExternalLoader.Instance.removeEventListener(ExternalLoader.LOAD_CANCELED,this.OnLevelLoadCanceled);
      }
      
      private function BattleLoadCanceled() : void
      {
         GameManager.Instance.DestroyCurrentBattleGame();
         this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.LevelLoadingTransition.Hide,UIFactory.Instance.Map.FadeIn);
      }
      
      private function GoBackToMap() : void
      {
         GameManager.Instance.DestroyCurrentBattleGame();
         UIFactory.Instance.Map.FadeIn();
         UIFactory.Instance.GameLost.Hide();
         UIFactory.Instance.GameWon.Hide();
         UIFactory.Instance.Fixture.Hide();
      }
      
      private function RestartBattle() : void
      {
         UIFactory.Instance.GameLost.Hide();
         GameManager.Instance.Reset();
      }
      
      private function HideAllForFixture() : void
      {
         UIFactory.Instance.Map.Hide();
         UIFactory.Instance.TeamSelection.Hide();
      }
      
      public function OnGameEvent(param1:String) : void
      {
         Debugger.Log("Game Event:  [" + param1 + "]");
         if(this._testingWidgets)
         {
            Debugger.Log("(testing widgets is on)");
            return;
         }
         switch(param1)
         {
            case "NewGameClicked":
               GameManager.Instance.CreateNewPlayer();
               this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.MainMenu.Hide,UIFactory.Instance.Map.FadeIn);
               break;
            case "ContinueClicked":
               GameManager.Instance.CreateContinuePlayer();
               this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.MainMenu.Hide,UIFactory.Instance.Map.FadeIn);
               break;
            case "BackToMapFromPreloader":
               this.BattleLoadCanceled();
               break;
            case "TeamForQuickBattleSelected":
               GameManager.Instance.CreateQuickBattle();
               this.LoadPrepareAndStartBattle();
               break;
            case "TeamForTournamentSelected":
               GameManager.Instance.CreateTournament();
               this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.Fixture.ShowFadedIn,this.HideAllForFixture);
               break;
            case "FixturePlayClicked":
               this.LoadPrepareAndStartBattle();
               break;
            case "StartNextTournamentBattle":
               UIFactory.Instance.GameWon.Hide();
               this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.Fixture.ShowFadedIn);
               break;
            case "BattleWon":
               GameManager.Instance.TogglePause(true);
               UIFactory.Instance.GameWon.FadeIn();
               break;
            case "TournamentFinished":
               this.PlayTransition(UIFactory.Instance.SimpleTransition,UIFactory.Instance.GameWon.Hide,UIFactory.Instance.Fixture.ShowFadedIn);
               break;
            case "GoBackToMapFromBattle":
               this.PlayTransition(UIFactory.Instance.SimpleTransition,this.GoBackToMap);
               break;
            case "BattleLost":
               GameManager.Instance.TogglePause(true);
               UIFactory.Instance.GameLost.FadeIn();
               break;
            case "BattleLostPlayClicked":
               this.PlayTransition(UIFactory.Instance.SimpleTransition,this.RestartBattle);
               break;
            case "OnExitBtnClick":
               GameManager.Instance.TogglePause(true,true);
               UIFactory.Instance.Exit.FadeIn();
               break;
            case "ExitNoBtnClick":
               UIFactory.Instance.Exit.FadeOut();
               GameManager.Instance.TogglePause(false);
               break;
            case "ExitYesBtnClick":
               UIFactory.Instance.Exit.FadeOut();
               this.PlayTransition(UIFactory.Instance.SimpleTransition,this.GoBackToMap);
               break;
            case "SimpleTransitionFadeInOver":
               if(this._onTransitionFadeInOver != null)
               {
                  this._onTransitionFadeInOver();
               }
               this._onTransitionFadeInOver = null;
               break;
            case "SimpleTransitionFadeOutBegin":
               if(this._onTransitionFadeOutBegin != null)
               {
                  this._onTransitionFadeOutBegin();
               }
               this._onTransitionFadeOutBegin = null;
               break;
            case "SimpleTransitionFadeOutOver":
               if(this._onTransitionFadeOutOver != null)
               {
                  this._onTransitionFadeOutOver();
               }
               this._onTransitionFadeOutOver = null;
               break;
            case "LevelLoadingTransitionFadeInOver":
               if(this._onTransitionFadeInOver != null)
               {
                  this._onTransitionFadeInOver();
               }
               this._onTransitionFadeInOver = null;
               break;
            case "LevelLoadingTransitionFadeOutBegin":
               if(this._onTransitionFadeOutBegin != null)
               {
                  this._onTransitionFadeOutBegin();
               }
               this._onTransitionFadeOutBegin = null;
               break;
            case "PretLevelTransitionFadeOutOver":
               if(this._onTransitionFadeOutOver != null)
               {
                  this._onTransitionFadeOutOver();
               }
               this._onTransitionFadeOutOver = null;
               break;
            case "PostLevelTransitionFadeInOver":
               if(this._onTransitionFadeInOver != null)
               {
                  this._onTransitionFadeInOver();
               }
               this._onTransitionFadeInOver = null;
               break;
            case "PostLevelTransitionFadeOutBegin":
               if(this._onTransitionFadeOutBegin != null)
               {
                  this._onTransitionFadeOutBegin();
               }
               this._onTransitionFadeOutBegin = null;
               break;
            case "PostLevelTransitionFadeOutOver":
               if(this._onTransitionFadeOutOver != null)
               {
                  this._onTransitionFadeOutOver();
               }
               this._onTransitionFadeOutOver = null;
         }
      }
      
      public function EarnBadge(param1:String) : void
      {
         var gameName:String;
         var badgeName:String;
         var action:String;
         var result:Boolean = false;
         var badgeObjective:String = param1;
         if(!Config.use_badges)
         {
            return;
         }
         gameName = ConfigLoader.Instance.Config["badges_game_name"];
         badgeName = ConfigLoader.Instance.Config["badge_name_" + badgeObjective];
         action = gameName + "_" + badgeName;
         Debugger.Log("EARN BADGE " + badgeObjective + " - Action: " + action);
         trace("EARN BADGE " + badgeObjective + " - Action: " + action);
         try
         {
            result = this.cnlaGames.notifyAction(action);
         }
         catch(e:*)
         {
            Debugger.Log("Error: " + e);
            trace("Error: " + e);
         }
         Debugger.Log("result: " + result);
         trace("result: " + result);
      }
   }
}

