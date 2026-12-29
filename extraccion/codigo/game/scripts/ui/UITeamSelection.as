package ui
{
   import battle.BattleGame;
   import buttons.RollOutBtn;
   import buttons.SoundButton;
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import players.LevelCalculator;
   import players.aliens.AlienInfo;
   import players.aliens.AlienViewScreen;
   import tutorial.TutorialManager;
   import view.ScreenModifier;
   
   public class UITeamSelection extends UIWidget
   {
      
      private const TOTAL_ALIENS:int = 26;
      
      private const OPTION_PLAY:int = 1;
      
      private const OPTION_CLOSE:int = 2;
      
      private var _blurBitmap:Bitmap;
      
      private var _optionSelected:int;
      
      private var _aliensChosen:Array;
      
      private var _gameType:String;
      
      private var _aliens:Array;
      
      private var _selectionTarget:int;
      
      private var _aliensChosenCount:int;
      
      private var _minAliens:int;
      
      private var _maxAliens:int;
      
      private var _alienPreChosen:String;
      
      public function UITeamSelection(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         this.LoadAliensList();
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      private function LoadAliensList() : void
      {
         var _loc1_:int = 0;
         this._aliens = new Array();
         _loc1_ = 1;
         while(_loc1_ <= this.TOTAL_ALIENS)
         {
            if(ConfigLoader.Instance.Config["AlienMenuOption" + _loc1_] != null)
            {
               this._aliens.push(String(ConfigLoader.Instance.Config["AlienMenuOption" + _loc1_]));
            }
            _loc1_++;
         }
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("TeamSelectionFadeInOver");
         this.AddListenersToButtons();
      }
      
      private function AddListenersToButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = false;
         RollOutBtn(View.getChildByName("play_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = true;
         RollOutBtn(View.getChildByName("play_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this._optionSelected = this.OPTION_CLOSE;
         UIFactory.Instance.Map.PopUpClose();
         this.FadeOut();
      }
      
      private function OnPlayButtonClick(param1:MouseEvent) : void
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         this._optionSelected = this.OPTION_PLAY;
         _loc2_ = new Array();
         for each(_loc3_ in this._aliensChosen)
         {
            if(_loc3_ != "")
            {
               _loc2_.push(_loc3_);
            }
         }
         GameManager.Instance.player.AliensChosen(_loc2_);
         if(this._gameType == BattleGame.GAME_QUICK_BATTLE)
         {
            MainApp.instance.OnGameEvent("TeamForQuickBattleSelected");
         }
         else
         {
            MainApp.instance.OnGameEvent("TeamForTournamentSelected");
         }
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUpScreen();
         UIFactory.Instance.Map.PopUpOpen();
         super.ShowFadedIn();
      }
      
      override public function FadeIn() : void
      {
         Sfx.PlaySound("MapOpenFightSnd");
         if(this._gameType == BattleGame.GAME_QUICK_BATTLE)
         {
            UIFactory.Instance.Map.PopUpOpen();
         }
         this.SetUpScreen();
         super.FadeIn();
      }
      
      override public function Hide() : void
      {
         this.RemoveBlur();
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
         this.UnBlurBack(0);
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function SetUpScreen() : void
      {
         _view.getChildByName("close_btn").visible = !TutorialManager.Instance.IsActive();
         this.SetUpTeamLimits();
         this._optionSelected = -1;
         this._selectionTarget = 1;
         this._aliensChosenCount = 0;
         this._aliensChosen = ["","","",""];
         _view.getChildByName("alienSelectedInfo").visible = false;
         this.SetUpOptions();
         this.ResetTeam();
         if(ConfigLoader.Instance.Config["testing_fight"] == "true")
         {
            this.SelectAliensFromTest();
            this.ShowAlienInfo(String(this._aliensChosen[0]));
            this.UpdateTeam();
            RollOutBtn(View.getChildByName("play_btn")).Enable();
         }
         else if(GameManager.Instance.player.aliens.length == 1)
         {
            this._aliensChosen[0] = String(GameManager.Instance.player.aliens[0]);
            this._aliensChosenCount = 1;
            this.ShowAlienInfo(String(this._aliensChosen[0]));
            this.UpdateTeam();
         }
         else if(this._alienPreChosen != "none")
         {
            this._aliensChosen[0] = this._alienPreChosen;
            this._aliensChosenCount = 1;
            this._selectionTarget = this._aliensChosenCount + 1;
            if(this._selectionTarget > this._maxAliens)
            {
               this._selectionTarget = this._maxAliens;
            }
            this.ShowAlienInfo(String(this._aliensChosen[0]));
            this.UpdateTeam();
         }
         else
         {
            this.UpdateTeam();
            this.MarkFirstAvailableAlien();
         }
      }
      
      private function SetUpTeamLimits() : void
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = 0;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         if(this._gameType == BattleGame.GAME_QUICK_BATTLE)
         {
            if(TutorialManager.Instance.IsActive())
            {
               this._minAliens = 1;
               this._maxAliens = 1;
            }
            else
            {
               this._minAliens = 1;
               this._maxAliens = 4;
            }
         }
         else
         {
            _loc3_ = JasonConfigLoader.Instance.data.tournaments as Array;
            _loc1_ = true;
            _loc2_ = 0;
            while(_loc1_ && _loc2_ < _loc3_.length)
            {
               _loc4_ = _loc3_[_loc2_];
               if(String(_loc4_.id) == GameManager.Instance.tournamentSelectedID)
               {
                  _loc1_ = false;
               }
               else
               {
                  _loc2_++;
               }
            }
            this._minAliens = int(_loc4_.min_team_aliens);
            this._maxAliens = int(_loc4_.max_team_aliens);
         }
      }
      
      private function SelectAliensFromTest() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         _loc1_ = JasonConfigLoader.Instance.data.test.player1alienschosen as Array;
         _loc2_ = 0;
         while(_loc2_ < _loc1_.length && _loc2_ < 4)
         {
            this._aliensChosen[_loc2_] = String(_loc1_[_loc2_]);
            _loc2_++;
         }
      }
      
      private function ResetTeam() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("aliensSelectedMc"));
         _loc3_ = 1;
         while(_loc3_ <= 4)
         {
            if(_loc3_ <= this._maxAliens)
            {
               _loc2_ = MovieClip(_loc1_.getChildByName("alien" + _loc3_));
               _loc2_.gotoAndStop("AlienNotSelected");
               _loc2_.visible = true;
               _loc2_.alpha = 1;
               TextField(MovieClip(_loc2_.getChildByName("optionNumber1")).getChildByName("optionNumber")).text = String(_loc3_);
               TextField(MovieClip(_loc2_.getChildByName("optionNumber2")).getChildByName("optionNumber")).text = String(_loc3_);
               _loc2_.getChildByName("selector_mc").visible = false;
               _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.CLICK,this.onTeamAlienSelected);
               _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OVER,this.OnTeamAlienRollOver);
               MovieClip(_loc2_.getChildByName("cross_mc")).getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OVER,this.OnTeamAlienCrossRollOver);
               MovieClip(_loc2_.getChildByName("cross_mc")).getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OUT,this.OnTeamAlienCrossRollOut);
               MovieClip(_loc2_.getChildByName("cross_mc")).getChildByName("hitArea_mc").addEventListener(MouseEvent.CLICK,this.OnTeamAlienCrossClick);
            }
            else
            {
               _loc2_ = MovieClip(_loc1_.getChildByName("alien" + _loc3_));
               _loc2_.gotoAndStop("AlienNotSelected");
               _loc2_.visible = true;
               _loc2_.alpha = 0.6;
               TextField(MovieClip(_loc2_.getChildByName("optionNumber1")).getChildByName("optionNumber")).text = String(_loc3_);
               TextField(MovieClip(_loc2_.getChildByName("optionNumber2")).getChildByName("optionNumber")).text = String(_loc3_);
               _loc2_.getChildByName("selector_mc").visible = false;
            }
            _loc3_++;
         }
      }
      
      private function OnTeamAlienCrossRollOver(param1:MouseEvent) : void
      {
         MovieClip(param1.target.parent).gotoAndPlay("over");
      }
      
      private function OnTeamAlienCrossRollOut(param1:MouseEvent) : void
      {
         MovieClip(param1.target.parent).gotoAndPlay("out");
      }
      
      private function OnTeamAlienCrossClick(param1:MouseEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:String = null;
         var _loc2_:int = int(MovieClip(param1.target.parent.parent).name.substring(5)) - 1;
         this._aliensChosen[_loc2_] = "";
         _loc3_ = _loc2_;
         while(_loc3_ < this._aliensChosen.length - 1)
         {
            _loc4_ = String(this._aliensChosen[_loc3_ + 1]);
            this._aliensChosen[_loc3_ + 1] = this._aliensChosen[_loc3_];
            this._aliensChosen[_loc3_] = _loc4_;
            _loc3_++;
         }
         --this._aliensChosenCount;
         this._selectionTarget = this._aliensChosenCount + 1;
         if(this._selectionTarget > this._maxAliens)
         {
            this._selectionTarget = this._maxAliens;
         }
         this.UpdateTeam();
         Sfx.PlaySound("TeamSelectionDeleteSnd");
      }
      
      private function SetUpOptions() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc3_ = GameManager.Instance.player.aliens;
         _loc4_ = 1;
         while(_loc4_ <= this.TOTAL_ALIENS)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + _loc4_));
            if(_loc3_.indexOf(String(this._aliens[_loc4_ - 1])) != -1)
            {
               _loc2_.gotoAndStop("unlocked");
               _loc2_.getChildByName("hitArea_mc").visible = true;
               _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.CLICK,this.OnAlienChosen);
               _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OVER,this.OnAlienRollOver);
               _loc2_.getChildByName("hitArea_mc").addEventListener(MouseEvent.MOUSE_OUT,this.OnAlienRollOut);
               MovieClip(_loc2_.getChildByName("hitArea_mc")).buttonMode = true;
               MovieClip(_loc2_.getChildByName("picture")).gotoAndStop(String(this._aliens[_loc4_ - 1]));
               _loc2_.getChildByName("selector").visible = false;
            }
            else
            {
               _loc2_.gotoAndStop("locked");
               _loc2_.getChildByName("hitArea_mc").visible = false;
               _loc2_.getChildByName("selector").visible = false;
            }
            _loc4_++;
         }
      }
      
      private function onTeamAlienSelected(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         _loc2_ = int(param1.target.parent.name.substr(5));
         if(this._gameType == BattleGame.GAME_TOURNAMENT && this._alienPreChosen != "none" && _loc2_ == 1)
         {
            return;
         }
         if(String(this._aliensChosen[_loc2_ - 1]) != "")
         {
            this._selectionTarget = _loc2_;
            this.ShowAlienInfo(String(this._aliensChosen[_loc2_ - 1]));
            this.ShowSelectorOnTeam();
         }
         else if(_loc2_ == this._aliensChosenCount + 1)
         {
            this._selectionTarget = _loc2_;
            this.ShowSelectorOnTeam();
         }
      }
      
      private function ShowSelectorOnTeam() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         _loc2_ = MovieClip(_view.getChildByName("aliensSelectedMc"));
         _loc1_ = 1;
         while(_loc1_ <= 4)
         {
            _loc3_ = MovieClip(_loc2_.getChildByName("alien" + _loc1_));
            if(_loc1_ == this._selectionTarget)
            {
               _loc3_.getChildByName("selector_mc").visible = true;
            }
            else
            {
               _loc3_.getChildByName("selector_mc").visible = false;
            }
            _loc1_++;
         }
      }
      
      private function UpdateTeam() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:AlienInfo = null;
         _loc2_ = MovieClip(_view.getChildByName("aliensSelectedMc"));
         _loc1_ = 1;
         while(_loc1_ <= 4)
         {
            if(this._aliensChosen[_loc1_ - 1] != "")
            {
               _loc4_ = GameManager.Instance.player.getAlienInfoById(String(this._aliensChosen[_loc1_ - 1]));
               _loc3_ = MovieClip(_loc2_.getChildByName("alien" + _loc1_));
               _loc3_.gotoAndStop("AlienSelected");
               TextField(MovieClip(_loc3_.getChildByName("alienNameMc")).getChildByName("alienNameTxt")).text = _loc4_.name.toUpperCase();
               MovieClip(_loc3_.getChildByName("alienPicture")).gotoAndStop(String(this._aliensChosen[_loc1_ - 1]));
               if(_loc1_ == 1)
               {
                  if(this._alienPreChosen != "none")
                  {
                     _loc3_.getChildByName("cross_mc").visible = false;
                     MovieClip(_loc3_.getChildByName("hitArea_mc")).buttonMode = false;
                     MovieClip(MovieClip(_loc3_.getChildByName("cross_mc")).getChildByName("hitArea_mc")).buttonMode = false;
                  }
                  else
                  {
                     _loc3_.getChildByName("cross_mc").visible = this._aliensChosen[1] != "";
                     MovieClip(_loc3_.getChildByName("hitArea_mc")).buttonMode = true;
                     MovieClip(MovieClip(_loc3_.getChildByName("cross_mc")).getChildByName("hitArea_mc")).buttonMode = _loc3_.getChildByName("cross_mc").visible;
                  }
               }
               else
               {
                  _loc3_.getChildByName("cross_mc").visible = true;
                  MovieClip(_loc3_.getChildByName("hitArea_mc")).buttonMode = true;
                  MovieClip(MovieClip(_loc3_.getChildByName("cross_mc")).getChildByName("hitArea_mc")).buttonMode = true;
               }
            }
            else
            {
               _loc3_ = MovieClip(_loc2_.getChildByName("alien" + _loc1_));
               _loc3_.gotoAndStop("AlienNotSelected");
               _loc3_.getChildByName("cross_mc").visible = false;
               MovieClip(_loc3_.getChildByName("hitArea_mc")).buttonMode = this._selectionTarget == _loc1_;
            }
            _loc1_++;
         }
         this.ShowAliensSelectors();
         this.ShowSelectorOnTeam();
         if(this._aliensChosenCount >= this._minAliens)
         {
            RollOutBtn(View.getChildByName("play_btn")).Enable();
         }
         else
         {
            RollOutBtn(View.getChildByName("play_btn")).Disable();
         }
      }
      
      private function MarkFirstAvailableAlien() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc3_ = GameManager.Instance.player.aliens;
         _loc4_ = true;
         _loc5_ = 1;
         while(_loc4_ && _loc5_ <= this.TOTAL_ALIENS)
         {
            if(_loc3_.indexOf(String(this._aliens[_loc5_ - 1])) != -1)
            {
               _loc4_ = false;
               this.ShowAlienInfo(String(this._aliens[_loc5_ - 1]));
            }
            else
            {
               _loc5_++;
            }
         }
      }
      
      private function OnAlienChosen(param1:Event) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc3_ = int(MovieClip(param1.target.parent).name.substr(5)) - 1;
         if(!this.WasChosen(String(this._aliens[_loc3_])))
         {
            Sfx.PlaySound("AlienSelected");
            _loc2_ = MovieClip(param1.target.parent);
            if(this._aliensChosen[this._selectionTarget - 1] == "")
            {
               this._aliensChosen[this._selectionTarget - 1] = this._aliens[_loc3_];
               ++this._aliensChosenCount;
               this._selectionTarget = this._aliensChosenCount + 1;
               if(this._selectionTarget > 4)
               {
                  this._selectionTarget = 4;
               }
               if(this._selectionTarget > this._maxAliens)
               {
                  this._selectionTarget = this._maxAliens;
               }
            }
            else
            {
               this._aliensChosen[this._selectionTarget - 1] = this._aliens[_loc3_];
            }
            this.UpdateTeam();
         }
      }
      
      private function WasChosen(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         _loc3_ = false;
         _loc2_ = 0;
         while(_loc2_ < this._aliensChosen.length)
         {
            if(String(this._aliensChosen[_loc2_]) == param1)
            {
               _loc3_ = true;
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      private function OnAlienRollOver(param1:MouseEvent) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = int(MovieClip(param1.target.parent).name.substr(5)) - 1;
         _loc3_ = MovieClip(param1.target.parent);
         Sfx.StopSound("AlienRollOver");
         Sfx.PlaySound("AlienRollOver");
         _loc3_.gotoAndPlay("over");
         this.ShowAlienInfo(this._aliens[_loc2_]);
      }
      
      private function MarkNotChosenAlien(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         _loc2_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc4_ = 1;
         while(_loc4_ <= this.TOTAL_ALIENS)
         {
            if(String(this._aliens[_loc4_ - 1]) == param1)
            {
               _loc3_ = MovieClip(_loc2_.getChildByName("alien" + _loc4_));
               _loc3_.getChildByName("selector").visible = true;
               MovieClip(_loc3_.getChildByName("selector")).getChildByName("selectorNumber").visible = false;
            }
            _loc4_++;
         }
      }
      
      private function ShowAliensSelectors() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Boolean = false;
         _loc1_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc3_ = 1;
         while(_loc3_ <= this.TOTAL_ALIENS)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + _loc3_));
            _loc5_ = true;
            _loc4_ = 0;
            while(_loc5_ && _loc4_ < this._aliensChosen.length)
            {
               if(String(this._aliens[_loc3_ - 1]) == String(this._aliensChosen[_loc4_]))
               {
                  _loc5_ = false;
                  MovieClip(_loc2_.getChildByName("selector")).getChildByName("selectorNumber").visible = true;
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("selector")).getChildByName("selectorNumber")).getChildByName("selectorNumber_txt")).text = String(_loc4_ + 1);
               }
               else
               {
                  _loc4_++;
               }
            }
            _loc2_.getChildByName("selector").visible = !_loc5_;
            _loc3_++;
         }
      }
      
      private function HideAliensSelectors() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc3_ = 1;
         while(_loc3_ <= this.TOTAL_ALIENS)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + _loc3_));
            _loc2_.getChildByName("selector").visible = false;
            _loc3_++;
         }
      }
      
      private function OnAlienRollOut(param1:MouseEvent) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = int(MovieClip(param1.target.parent).name.substr(5)) - 1;
         _loc3_ = MovieClip(param1.target.parent);
         _loc3_.gotoAndPlay("out");
         if(this._aliensChosen[this._selectionTarget - 1] != "")
         {
            this.ShowAlienInfo(String(this._aliensChosen[this._selectionTarget - 1]));
         }
      }
      
      private function OnTeamAlienRollOver(param1:MouseEvent) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = int(MovieClip(param1.target.parent).name.substr(5)) - 1;
         _loc3_ = MovieClip(param1.target.parent);
         if(_loc3_.currentLabel == "AlienSelected")
         {
            this.ShowAlienInfo(this._aliensChosen[_loc2_]);
         }
      }
      
      private function ShowAlienInfo(param1:String) : void
      {
         var _loc2_:AlienInfo = null;
         var _loc3_:MovieClip = null;
         _loc2_ = GameManager.Instance.player.getAlienInfoById(param1);
         TextField(MovieClip(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienName")).getChildByName("alienName")).text = _loc2_.name.toUpperCase();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienLevel"));
         TextField(MovieClip(_loc3_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(_loc2_.lvl);
         this.UpdateXPBar(LevelCalculator.GetAlienLevelMaxXP(_loc2_.lvl - 1),LevelCalculator.GetAlienLevelMaxXP(_loc2_.lvl),_loc2_.xp,MovieClip(_loc3_.getChildByName("lvl_value")),MovieClip(_loc3_.getChildByName("lvl_bar")));
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienStats"));
         this.UpdateStatBar(_loc2_.maxStr,_loc2_.totalStr,MovieClip(_loc3_.getChildByName("str_value")),MovieClip(_loc3_.getChildByName("strBar")));
         this.UpdateStatBar(_loc2_.maxDef,_loc2_.totalDef,MovieClip(_loc3_.getChildByName("def_value")),MovieClip(_loc3_.getChildByName("defBar")));
         this.UpdateStatBar(_loc2_.maxAgl,_loc2_.totalAgl,MovieClip(_loc3_.getChildByName("agl_value")),MovieClip(_loc3_.getChildByName("aglBar")));
         AlienViewScreen(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienPicture")).setOmnitrixIndex(GameManager.Instance.player.watchID);
         AlienViewScreen(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienPicture")).gotoAndStop("clear");
         AlienViewScreen(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienPicture")).gotoAndStop(_loc2_.alienID);
         _view.getChildByName("alienSelectedInfo").visible = true;
      }
      
      private function HideAlienInfo() : void
      {
         _view.getChildByName("alienSelectedInfo").visible = false;
      }
      
      private function UpdateXPBar(param1:int, param2:int, param3:int, param4:MovieClip, param5:MovieClip, param6:Boolean = false, param7:Function = null) : void
      {
         var _loc8_:int = 0;
         if(!param6)
         {
            if(param1 >= param2)
            {
               _loc8_ = 101;
            }
            else
            {
               _loc8_ = Math.ceil((param3 - param1) / (param2 - param1) * 100) + 1;
               if(_loc8_ > 101)
               {
                  _loc8_ = 101;
               }
            }
            TextField(param4.getChildByName("current")).text = String(param3 - param1);
            TextField(param4.getChildByName("max")).text = String(param2 - param1);
            param5.gotoAndStop(_loc8_);
         }
         else
         {
            TextField(param4.getChildByName("current")).text = String(param3 - param1);
            TextField(param4.getChildByName("max")).text = String(param2 - param1);
            if(param1 >= param2)
            {
               _loc8_ = 101;
            }
            else
            {
               _loc8_ = Math.ceil((param3 - param1) / (param2 - param1) * 100) + 1;
               if(_loc8_ > 101)
               {
                  _loc8_ = 101;
               }
            }
            if(_loc8_ != param5.currentFrame)
            {
               if(_loc8_ > param5.currentFrame)
               {
                  Sfx.PlaySound("BarUpSnd",false);
               }
               else
               {
                  Sfx.PlaySound("BarDownSnd",false);
               }
               TweenLite.to(param5,0.5,{
                  "frame":_loc8_,
                  "ease":Linear.easeNone,
                  "onComplete":param7
               });
            }
            else if(param7 != null)
            {
               param7();
            }
         }
      }
      
      private function UpdateStatBar(param1:int, param2:int, param3:MovieClip, param4:MovieClip, param5:Boolean = false, param6:Function = null) : void
      {
         var _loc7_:int = 0;
         if(!param5)
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            param4.gotoAndStop(Math.ceil(param2 / param1 * 100) + 1);
         }
         else
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            _loc7_ = Math.ceil(param2 / param1 * 100) + 1;
            if(_loc7_ != param4.currentFrame)
            {
               if(_loc7_ > param4.currentFrame)
               {
                  Sfx.PlaySound("BarUpSnd",false);
               }
               else
               {
                  Sfx.PlaySound("BarDownSnd",false);
               }
               TweenLite.to(param4,0.5,{
                  "frame":_loc7_,
                  "ease":Linear.easeNone,
                  "onComplete":param6
               });
            }
            else if(param6 != null)
            {
               param6();
            }
         }
      }
      
      private function BlurBack(param1:Number) : void
      {
         this.RemoveBlur();
         this._blurBitmap = ScreenModifier.CaptureBackground();
         MovieClip(_view.getChildByName("blurContainer")).addChild(this._blurBitmap);
         ScreenModifier.BlurBitmap(this._blurBitmap,param1);
      }
      
      private function UnBlurBack(param1:Number) : void
      {
         if(this._blurBitmap != null)
         {
            ScreenModifier.UnBlurBitmap(this._blurBitmap,param1,this.RemoveBlur);
         }
      }
      
      private function RemoveBlur() : void
      {
         if(this._blurBitmap != null)
         {
            if(this._blurBitmap.parent != null)
            {
               this._blurBitmap.parent.removeChild(this._blurBitmap);
            }
            this._blurBitmap = null;
         }
      }
      
      public function set gameType(param1:String) : void
      {
         this._gameType = param1;
      }
      
      public function get gameType() : String
      {
         return this._gameType;
      }
      
      public function set alienPreChosen(param1:String) : void
      {
         this._alienPreChosen = param1;
      }
   }
}

