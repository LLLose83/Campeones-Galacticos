package ui
{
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
   
   public class UIAlienTraining extends UIWidget
   {
      
      private const TOTAL_ALIENS:int = 26;
      
      private var _blurBitmap:Bitmap;
      
      private var _aliens:Array;
      
      private var _alienSelected:String;
      
      private var _statTraining:String;
      
      private var _holdTime:int;
      
      public function UIAlienTraining(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         this.LoadAliensList();
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         RollOutBtn(View.getChildByName("play_btn")).Enable();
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
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.ShowCurrentStep();
         }
         super.OnFadeOutOver(param1);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddListenersToButtons();
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.ShowCurrentStep();
         }
      }
      
      private function AddListenersToButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = false;
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(_view.getChildByName("play_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(_view.getChildByName("train_str_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnTrainClick);
         RollOutBtn(_view.getChildByName("train_def_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnTrainClick);
         RollOutBtn(_view.getChildByName("train_agl_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnTrainClick);
      }
      
      private function OnTrainClick(param1:MouseEvent) : void
      {
         var _loc2_:int = 0;
         var _loc3_:AlienInfo = null;
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.StepComplete(TutorialManager.STEP_TRAINING);
            TutorialManager.Instance.ShowCurrentStep();
         }
         this._statTraining = MovieClip(param1.target.parent).name.substr(6,3);
         _loc3_ = GameManager.Instance.player.getAlienInfoById(this._alienSelected);
         if(this._statTraining == "str")
         {
            _loc2_ = _loc3_.maxTrainedStr - _loc3_.trainedStr;
         }
         else if(this._statTraining == "def")
         {
            _loc2_ = _loc3_.maxTrainedDef - _loc3_.trainedDef;
         }
         else
         {
            _loc2_ = _loc3_.maxTraindedAgl - _loc3_.trainedAgl;
         }
         if(TutorialManager.Instance.IsActive())
         {
            _view.getChildByName("clickBlocker").visible = true;
            RollOutBtn(_view.getChildByName("train_str_btn")).Disable();
            RollOutBtn(_view.getChildByName("train_def_btn")).Disable();
            RollOutBtn(_view.getChildByName("train_agl_btn")).Disable();
         }
         UIFactory.Instance.BuyConfirmation.onConfirmation = this.TrainingConfirmed;
         UIFactory.Instance.BuyConfirmation.SetUpBuyStat(this._statTraining,_loc2_);
         UIFactory.Instance.BuyConfirmation.FadeIn();
      }
      
      private function TrainingConfirmed(param1:int) : void
      {
         var _loc2_:AlienInfo = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         _loc4_ = param1;
         _loc5_ = int(JasonConfigLoader.Instance.data.general.stat_training_cost) * param1;
         GameManager.Instance.player.gold -= _loc5_;
         this.UpdateGold();
         _loc2_ = GameManager.Instance.player.getAlienInfoById(this._alienSelected);
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienStats"));
         switch(this._statTraining)
         {
            case "str":
               _loc2_.trainedStr += _loc4_;
               if(_loc2_.trainedStr > _loc2_.maxTrainedStr)
               {
                  _loc2_.trainedStr = _loc2_.maxTrainedStr;
               }
               MovieClip(_loc3_.getChildByName("strFxMc")).gotoAndPlay("good");
               this.UpdateStatBar(_loc2_.maxStr,_loc2_.totalStr,MovieClip(_loc3_.getChildByName("str_value")),MovieClip(_loc3_.getChildByName("strBar")),true,this.onBarUpdateComplete);
               TextField(MovieClip(MovieClip(_loc3_.getChildByName("delta_str")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc4_);
               _loc3_.getChildByName("delta_str").visible = true;
               MovieClip(_loc3_.getChildByName("delta_str")).gotoAndPlay(2);
               break;
            case "def":
               _loc2_.trainedDef += _loc4_;
               if(_loc2_.trainedDef > _loc2_.maxTrainedDef)
               {
                  _loc2_.trainedDef = _loc2_.maxTrainedDef;
               }
               MovieClip(_loc3_.getChildByName("defFxMc")).gotoAndPlay("good");
               this.UpdateStatBar(_loc2_.maxDef,_loc2_.totalDef,MovieClip(_loc3_.getChildByName("def_value")),MovieClip(_loc3_.getChildByName("defBar")),true,this.onBarUpdateComplete);
               TextField(MovieClip(MovieClip(_loc3_.getChildByName("delta_def")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc4_);
               _loc3_.getChildByName("delta_def").visible = true;
               MovieClip(_loc3_.getChildByName("delta_def")).gotoAndPlay(2);
               break;
            case "agl":
               _loc2_.trainedAgl += _loc4_;
               if(_loc2_.trainedAgl > _loc2_.maxTraindedAgl)
               {
                  _loc2_.trainedAgl = _loc2_.maxTraindedAgl;
               }
               MovieClip(_loc3_.getChildByName("aglFxMc")).gotoAndPlay("good");
               this.UpdateStatBar(_loc2_.maxAgl,_loc2_.totalAgl,MovieClip(_loc3_.getChildByName("agl_value")),MovieClip(_loc3_.getChildByName("aglBar")),true,this.onBarUpdateComplete);
               TextField(MovieClip(MovieClip(_loc3_.getChildByName("delta_agl")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc4_);
               _loc3_.getChildByName("delta_agl").visible = true;
               MovieClip(_loc3_.getChildByName("delta_agl")).gotoAndPlay(2);
         }
         Persistence.setValues([["playerGold",GameManager.Instance.player.gold],["alien" + _loc2_.alienID + "info",{
            "name":_loc2_.name,
            "xp":_loc2_.xp,
            "tstr":_loc2_.trainedStr,
            "tdef":_loc2_.trainedDef,
            "tagl":_loc2_.trainedAgl
         }]]);
         if(_loc2_.trainedAgl + _loc2_.trainedStr + _loc2_.trainedDef >= 10)
         {
            MainApp.instance.EarnBadge("train_10_stat_points_of_an_alien");
         }
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.StepComplete(TutorialManager.STEP_TRAINING);
         }
         else
         {
            this.EnableButtons(this._alienSelected);
         }
         Sfx.PlaySound("TrainingStatSnd");
      }
      
      private function CheckAchievement() : void
      {
      }
      
      private function onBarUpdateComplete() : void
      {
         if(TutorialManager.Instance.IsActive())
         {
            TutorialManager.Instance.StepComplete(TutorialManager.STEP_TRAINING_EMPTY);
            _view.stage.addEventListener(Event.ENTER_FRAME,this.UpdateHold);
            this._holdTime = 45;
         }
      }
      
      private function UpdateHold(param1:Event) : void
      {
         --this._holdTime;
         if(this._holdTime < 0)
         {
            _view.stage.removeEventListener(Event.ENTER_FRAME,this.UpdateHold);
            this.FadeOut();
         }
      }
      
      private function UpdateGold() : void
      {
         TextField(MovieClip(MovieClip(_view.getChildByName("gold")).getChildByName("value_mc")).getChildByName("value")).text = String(GameManager.Instance.player.gold);
      }
      
      private function EnableButtons(param1:String) : void
      {
         var _loc2_:AlienInfo = null;
         _loc2_ = GameManager.Instance.player.getAlienInfoById(param1);
         if(_loc2_.trainedStr < _loc2_.maxTrainedStr)
         {
            RollOutBtn(_view.getChildByName("train_str_btn")).Enable();
         }
         else
         {
            RollOutBtn(_view.getChildByName("train_str_btn")).Disable();
         }
         if(_loc2_.trainedDef < _loc2_.maxTrainedDef)
         {
            RollOutBtn(_view.getChildByName("train_def_btn")).Enable();
         }
         else
         {
            RollOutBtn(_view.getChildByName("train_def_btn")).Disable();
         }
         if(_loc2_.trainedAgl < _loc2_.maxTraindedAgl)
         {
            RollOutBtn(_view.getChildByName("train_agl_btn")).Enable();
         }
         else
         {
            RollOutBtn(_view.getChildByName("train_agl_btn")).Disable();
         }
      }
      
      private function RemoveListenersFromButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = true;
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(_view.getChildByName("play_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(_view.getChildByName("train_str_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnTrainClick);
         RollOutBtn(_view.getChildByName("train_def_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnTrainClick);
         RollOutBtn(_view.getChildByName("train_agl_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnTrainClick);
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.FadeOut();
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUpScreen();
         UIFactory.Instance.Map.PopUpOpen();
         super.ShowFadedIn();
      }
      
      override public function FadeIn() : void
      {
         this.SetUpScreen();
         UIFactory.Instance.Map.PopUpOpen();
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
         UIFactory.Instance.Map.PopUpClose();
         UIFactory.Instance.Map.UpdatePlayerGold();
         this.UnBlurBack(0);
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function SetUpScreen() : void
      {
         var _loc1_:MovieClip = null;
         _loc1_ = MovieClip(MovieClip(_view.getChildByName("alienSelectedInfo")).getChildByName("alienStats"));
         _loc1_.getChildByName("delta_str").visible = false;
         _loc1_.getChildByName("delta_def").visible = false;
         _loc1_.getChildByName("delta_agl").visible = false;
         this.UpdateGold();
         this.SetUpOptions();
         this.MarkFirstAvailableAlien();
         _view.getChildByName("close_btn").visible = !TutorialManager.Instance.IsActive();
         _view.getChildByName("play_btn").visible = !TutorialManager.Instance.IsActive();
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
      
      private function MarkRandomAvailableAlien() : void
      {
         var _loc1_:Array = null;
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         _loc1_ = new Array();
         _loc2_ = MovieClip(_view.getChildByName("alienOptionsMc"));
         _loc4_ = GameManager.Instance.player.aliens;
         _loc5_ = 1;
         while(_loc5_ <= this.TOTAL_ALIENS)
         {
            if(_loc4_.indexOf(String(this._aliens[_loc5_ - 1])) != -1)
            {
               _loc1_.push(String(this._aliens[_loc5_ - 1]));
            }
            _loc5_++;
         }
         if(_loc1_.length > 0)
         {
            _loc6_ = _loc1_[Math.ceil(Math.random() * _loc1_.length) - 1];
            this._alienSelected = _loc6_;
            this.MarkSelector(this._alienSelected);
            this.ShowAlienInfo(this._alienSelected);
            this.SelectAlien(this._alienSelected);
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
               this._alienSelected = String(this._aliens[_loc5_ - 1]);
               this.ShowAlienInfo(this._alienSelected);
            }
            else
            {
               _loc5_++;
            }
         }
      }
      
      private function OnAlienChosen(param1:Event) : void
      {
         var _loc3_:MovieClip = null;
         var _loc2_:int = int(MovieClip(param1.target.parent).name.substr(5)) - 1;
         _loc3_ = MovieClip(param1.target.parent);
         Sfx.PlaySound("AlienSelected");
         this.DeselectAlien(this._alienSelected);
         this._alienSelected = String(this._aliens[_loc2_]);
         _loc3_.getChildByName("selector").visible = true;
      }
      
      private function SelectAlien(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         if(param1 != "")
         {
            _loc5_ = 0;
            _loc4_ = true;
            while(_loc4_ && _loc5_ < this._aliens.length)
            {
               if(String(this._aliens[_loc5_]) == param1)
               {
                  _loc4_ = false;
               }
               else
               {
                  _loc5_++;
               }
            }
            _loc2_ = MovieClip(_view.getChildByName("alienOptionsMc"));
            _loc3_ = MovieClip(_loc2_.getChildByName("alien" + (_loc5_ + 1)));
            _loc3_.getChildByName("selector").visible = true;
         }
      }
      
      private function DeselectAlien(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:Boolean = false;
         var _loc5_:int = 0;
         if(param1 != "")
         {
            _loc5_ = 0;
            _loc4_ = true;
            while(_loc4_ && _loc5_ < this._aliens.length)
            {
               if(String(this._aliens[_loc5_]) == param1)
               {
                  _loc4_ = false;
               }
               else
               {
                  _loc5_++;
               }
            }
            _loc2_ = MovieClip(_view.getChildByName("alienOptionsMc"));
            _loc3_ = MovieClip(_loc2_.getChildByName("alien" + (_loc5_ + 1)));
            _loc3_.getChildByName("selector").visible = false;
         }
      }
      
      private function MarkSelector(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         if(param1 != "")
         {
            _loc2_ = MovieClip(_view.getChildByName("alienOptionsMc"));
            _loc4_ = 1;
            while(_loc4_ <= this.TOTAL_ALIENS)
            {
               _loc3_ = MovieClip(_loc2_.getChildByName("alien" + _loc4_));
               if(String(this._aliens[_loc4_ - 1]) == param1)
               {
                  _loc3_.getChildByName("selector").visible = true;
               }
               else
               {
                  _loc3_.getChildByName("selector").visible = false;
               }
               _loc4_++;
            }
         }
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
         if(this._alienSelected != "")
         {
            this.ShowAlienInfo(this._alienSelected);
         }
      }
      
      private function ShowAlienInfo(param1:String) : void
      {
         var _loc2_:AlienInfo = null;
         var _loc3_:MovieClip = null;
         _loc2_ = GameManager.Instance.player.getAlienInfoById(param1);
         TextField(MovieClip(_view.getChildByName("alienName")).getChildByName("alienName")).text = _loc2_.name.toUpperCase();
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
         this.EnableButtons(param1);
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
   }
}

