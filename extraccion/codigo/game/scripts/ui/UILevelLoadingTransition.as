package ui
{
   import battle.BattleGame;
   import battle.Tournament;
   import buttons.SoundButton;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import players.aliens.AlienInfo;
   import tutorial.TutorialManager;
   import txt.TextLoader;
   import utils.TextFieldUtils;
   
   public class UILevelLoadingTransition extends UIPreloaderTransition
   {
      
      public function UILevelLoadingTransition(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      override public function set Text(param1:String) : void
      {
         var _loc2_:MovieClip = View.getChildByName("textContainer_mc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:TextField = _loc2_.getChildByName("text_txt") as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         _loc3_.text = param1;
      }
      
      override public function set HtmlText(param1:String) : void
      {
         var _loc2_:MovieClip = View.getChildByName("textContainer_mc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:TextField = _loc2_.getChildByName("text_txt") as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         TextFieldUtils.SetHtmlTextPreservingFormat(_loc3_,param1);
      }
      
      override public function set HtmlText2(param1:String) : void
      {
         var _loc2_:MovieClip = View.getChildByName("textContainer_mc") as MovieClip;
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:TextField = _loc2_.getChildByName("textdos_txt") as TextField;
         if(_loc3_ == null)
         {
            return;
         }
         TextFieldUtils.SetHtmlTextPreservingFormat(_loc3_,param1);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("LevelLoadingTransitionFadeInOver");
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         super.OnFadeOutOver(param1);
         MainApp.instance.OnGameEvent("LevelLoadingTransitionFadeOutOver");
      }
      
      override public function FadeOut() : void
      {
         super.FadeOut();
         if(GameManager.Instance.battleGame.getGameType() == BattleGame.GAME_TOURNAMENT)
         {
            UIFactory.Instance.TournamentSelection.ChargeFee();
         }
      }
      
      override public function OnFadeOut(param1:Event) : void
      {
         super.OnFadeOut(param1);
         MainApp.instance.OnGameEvent("LevelLoadingTransitionFadeOutBegin");
      }
      
      override protected function OnBackBtnClicked(param1:MouseEvent) : void
      {
         super.OnBackBtnClicked(param1);
         MainApp.instance.OnGameEvent("BackToMapFromPreloader");
      }
      
      override public function OnFadeIn(param1:Event) : void
      {
         this.SetUp();
         super.OnFadeIn(param1);
         Sfx.FadeSound(Sfx.currentMusicPlaying,0,0.5);
         Sfx.PlayMusic("VersusScreenLoop");
         Sfx.PlaySound("VersusScreen");
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUp();
         super.ShowFadedIn();
      }
      
      private function SetUp() : void
      {
         var _loc1_:GameManager = null;
         var _loc2_:MovieClip = null;
         _view.getChildByName("back_btn").visible = !TutorialManager.Instance.IsActive();
         _loc1_ = GameManager.Instance;
         _loc2_ = MovieClip(_view.getChildByName("infoContainer_mc"));
         if(_loc1_.battleGame.getGameType() == BattleGame.GAME_TOURNAMENT)
         {
            _loc2_.getChildByName("tournamentInfo").visible = true;
            this.SetUpPlayer(1,_loc1_.player.getAliensChosenInfos());
            this.SetUpPlayerTournamentData(2,_loc1_.battleGame.getAIAlienInfosForBattle());
            TextField(MovieClip(_loc2_.getChildByName("tournamentInfo")).getChildByName("tournamentName")).text = Tournament(_loc1_.battleGame).getTournamentName();
            TextField(MovieClip(_loc2_.getChildByName("tournamentInfo")).getChildByName("fightNumber")).visible = true;
            TextField(MovieClip(_loc2_.getChildByName("tournamentInfo")).getChildByName("fightNumber")).text = String(TextLoader.Instance.Texts["versusFight"]) + " " + Tournament(_loc1_.battleGame).getFightNumber();
         }
         else
         {
            _loc2_.getChildByName("tournamentInfo").visible = true;
            this.SetUpPlayer(1,_loc1_.player.getAliensChosenInfos());
            this.SetUpPlayer(2,_loc1_.battleGame.getAIAlienInfosForBattle());
            TextField(MovieClip(_loc2_.getChildByName("tournamentInfo")).getChildByName("tournamentName")).text = String(TextLoader.Instance.Texts["versusQuickFight"]);
            TextField(MovieClip(_loc2_.getChildByName("tournamentInfo")).getChildByName("fightNumber")).visible = false;
         }
      }
      
      private function SetUpPlayer(param1:int, param2:Vector.<AlienInfo>) : void
      {
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         _loc3_ = MovieClip(_view.getChildByName("infoContainer_mc"));
         MovieClip(_loc3_.getChildByName("p" + param1 + "Alien")).gotoAndStop(param2[0].alienID);
         TextField(MovieClip(MovieClip(_loc3_.getChildByName("p" + param1 + "AlienInfo")).getChildByName("alienName")).getChildByName("alienName_txt")).text = param2[0].name.toUpperCase();
         TextField(MovieClip(MovieClip(_loc3_.getChildByName("p" + param1 + "AlienInfo")).getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(param2[0].lvl);
         if(param2.length > 1)
         {
            _loc3_.getChildByName("p" + param1 + "Aliens").visible = true;
            _loc4_ = 1;
            while(_loc4_ < 4)
            {
               if(_loc4_ < param2.length)
               {
                  MovieClip(_loc3_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + _loc4_).visible = true;
                  MovieClip(MovieClip(_loc3_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + _loc4_)).gotoAndStop(param2[_loc4_].alienID);
               }
               else
               {
                  MovieClip(_loc3_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + _loc4_).visible = false;
               }
               _loc4_++;
            }
         }
         else
         {
            _loc3_.getChildByName("p" + param1 + "Aliens").visible = false;
         }
      }
      
      private function SetUpPlayerTournamentData(param1:int, param2:Vector.<AlienInfo>) : void
      {
         var _loc3_:AlienInfo = null;
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         _loc4_ = MovieClip(_view.getChildByName("infoContainer_mc"));
         _loc3_ = param2[param2.length - 1];
         MovieClip(_loc4_.getChildByName("p" + param1 + "Alien")).gotoAndStop(_loc3_.alienID);
         TextField(MovieClip(MovieClip(_loc4_.getChildByName("p" + param1 + "AlienInfo")).getChildByName("alienName")).getChildByName("alienName_txt")).text = _loc3_.name.toUpperCase();
         TextField(MovieClip(MovieClip(_loc4_.getChildByName("p" + param1 + "AlienInfo")).getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(_loc3_.lvl);
         if(param2.length > 1)
         {
            _loc4_.getChildByName("p" + param1 + "Aliens").visible = true;
            _loc5_ = 0;
            while(_loc5_ < 3)
            {
               if(_loc5_ < param2.length - 1)
               {
                  MovieClip(_loc4_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + (_loc5_ + 1)).visible = true;
                  MovieClip(MovieClip(_loc4_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + (_loc5_ + 1))).gotoAndStop(param2[_loc5_].alienID);
               }
               else
               {
                  MovieClip(_loc4_.getChildByName("p" + param1 + "Aliens")).getChildByName("alien" + (_loc5_ + 1)).visible = false;
               }
               _loc5_++;
            }
         }
         else
         {
            _loc4_.getChildByName("p" + param1 + "Aliens").visible = false;
         }
      }
   }
}

