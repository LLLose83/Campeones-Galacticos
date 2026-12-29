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
   import players.aliens.*;
   import view.ScreenModifier;
   
   public class UIGameWon extends UIWidget
   {
      
      private var _activeAnimations:int;
      
      private var _previousAliensInfo:Vector.<AlienInfo>;
      
      private var _newAliensInfo:Vector.<AlienInfo>;
      
      private var _blurBitmap:Bitmap;
      
      public function UIGameWon(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AnimateChanges();
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         RollOutBtn(View.getChildByName("continueBtn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("continueBtn")).Enable();
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(View.getChildByName("continueBtn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
      }
      
      private function OnPlayButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         GameManager.Instance.CheckNextBattle();
      }
      
      public function SetUpScreen() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:AlienInfo = null;
         var _loc4_:int = 0;
         this.UpdateRewards();
         GameManager.Instance.CheckTutorial();
         _loc1_ = MovieClip(_view.getChildByName("aliensInfos"));
         _loc4_ = 0;
         while(_loc4_ < 4)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + (_loc4_ + 1) + "info"));
            if(_loc4_ < this._previousAliensInfo.length)
            {
               _loc3_ = this._previousAliensInfo[_loc4_];
               _loc2_.gotoAndStop("on");
               _loc2_.getChildByName("delta_xp").visible = false;
               _loc2_.getChildByName("delta_str").visible = false;
               _loc2_.getChildByName("delta_def").visible = false;
               _loc2_.getChildByName("delta_agl").visible = false;
               MovieClip(_loc2_.getChildByName("alienPicture")).gotoAndStop(_loc3_.alienID);
               TextField(MovieClip(_loc2_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(_loc3_.lvl);
               TextField(MovieClip(_loc2_.getChildByName("alienName")).getChildByName("alienName")).text = String(_loc3_.name).toUpperCase();
               this.UpdateStatBar(_loc3_.maxStr,_loc3_.totalStr,MovieClip(_loc2_.getChildByName("str_value")),MovieClip(_loc2_.getChildByName("strBar")));
               this.UpdateStatBar(_loc3_.maxDef,_loc3_.totalDef,MovieClip(_loc2_.getChildByName("def_value")),MovieClip(_loc2_.getChildByName("defBar")));
               this.UpdateStatBar(_loc3_.maxAgl,_loc3_.totalAgl,MovieClip(_loc2_.getChildByName("agl_value")),MovieClip(_loc2_.getChildByName("aglBar")));
               this.UpdateXPBar(LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl - 1),LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl),_loc3_.xp,MovieClip(_loc2_.getChildByName("lvl_value")),MovieClip(_loc2_.getChildByName("lvl_bar")));
            }
            else
            {
               _loc2_.gotoAndStop("off");
            }
            _loc4_++;
         }
         Sfx.PlaySound("MapOpenTournamentSnd");
      }
      
      private function AnimateChanges() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:AlienInfo = null;
         var _loc4_:AlienInfo = null;
         var _loc5_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("aliensInfos"));
         this._activeAnimations = 16;
         _loc5_ = 0;
         while(_loc5_ < 4)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + (_loc5_ + 1) + "info"));
            if(_loc5_ < this._newAliensInfo.length)
            {
               _loc3_ = this._newAliensInfo[_loc5_];
               _loc4_ = this._previousAliensInfo[_loc5_];
               if(_loc3_.lvl != _loc4_.lvl)
               {
                  MovieClip(_loc2_.getChildByName("levelUpFx")).gotoAndPlay("animation");
                  _loc2_.getChildByName("delta_str").visible = true;
                  _loc2_.getChildByName("delta_def").visible = true;
                  _loc2_.getChildByName("delta_agl").visible = true;
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("delta_str")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc3_.totalStr - _loc4_.totalStr);
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("delta_def")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc3_.totalDef - _loc4_.totalDef);
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("delta_agl")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc3_.totalAgl - _loc4_.totalAgl);
                  MovieClip(_loc2_.getChildByName("delta_str")).gotoAndPlay(2);
                  MovieClip(_loc2_.getChildByName("delta_def")).gotoAndPlay(2);
                  MovieClip(_loc2_.getChildByName("delta_agl")).gotoAndPlay(2);
                  TextField(MovieClip(_loc2_.getChildByName("levelInfo")).getChildByName("levelNumber")).text = String(_loc3_.lvl);
                  TweenLite.to(_loc2_.getChildByName("strBar"),1,{
                     "frame":100,
                     "ease":Linear.easeNone,
                     "onComplete":this.onBarTo100
                  });
                  TweenLite.to(_loc2_.getChildByName("defBar"),1,{
                     "frame":100,
                     "ease":Linear.easeNone,
                     "onComplete":this.onBarTo100
                  });
                  TweenLite.to(_loc2_.getChildByName("aglBar"),1,{
                     "frame":100,
                     "ease":Linear.easeNone,
                     "onComplete":this.onBarTo100
                  });
                  TweenLite.to(_loc2_.getChildByName("lvl_bar"),1,{
                     "frame":100,
                     "ease":Linear.easeNone,
                     "onComplete":this.onBarTo100
                  });
                  this.UpdateStatBar(_loc3_.maxStr,_loc3_.totalStr,MovieClip(_loc2_.getChildByName("str_value")));
                  this.UpdateStatBar(_loc3_.maxDef,_loc3_.totalDef,MovieClip(_loc2_.getChildByName("def_value")));
                  this.UpdateStatBar(_loc3_.maxAgl,_loc3_.totalAgl,MovieClip(_loc2_.getChildByName("agl_value")));
                  _loc2_.getChildByName("delta_xp").visible = true;
                  TextField(MovieClip(MovieClip(_loc2_.getChildByName("delta_xp")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc3_.xp - _loc4_.xp);
                  MovieClip(_loc2_.getChildByName("delta_xp")).gotoAndPlay(2);
                  this.UpdateXPBar(LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl - 1),LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl),_loc3_.xp,MovieClip(_loc2_.getChildByName("lvl_value")));
               }
               else
               {
                  this._activeAnimations -= 4;
                  if(_loc3_.xp != _loc4_.xp)
                  {
                     _loc2_.getChildByName("delta_xp").visible = true;
                     TextField(MovieClip(MovieClip(_loc2_.getChildByName("delta_xp")).getChildByName("container")).getChildByName("value")).text = "+" + String(_loc3_.xp - _loc4_.xp);
                     MovieClip(_loc2_.getChildByName("delta_xp")).gotoAndPlay(2);
                     this.UpdateXPBar(LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl - 1),LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl),_loc3_.xp,MovieClip(_loc2_.getChildByName("lvl_value")),MovieClip(_loc2_.getChildByName("lvl_bar")),true);
                  }
               }
            }
            else
            {
               this._activeAnimations -= 4;
            }
            _loc5_++;
         }
      }
      
      private function onBarTo100() : void
      {
         --this._activeAnimations;
         if(this._activeAnimations == 0)
         {
            this.ReAnimateChanges();
         }
      }
      
      private function ReAnimateChanges() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:AlienInfo = null;
         var _loc4_:AlienInfo = null;
         var _loc5_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("aliensInfos"));
         _loc5_ = 0;
         while(_loc5_ < 4)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("alien" + (_loc5_ + 1) + "info"));
            if(_loc5_ < this._newAliensInfo.length)
            {
               _loc3_ = this._newAliensInfo[_loc5_];
               _loc4_ = this._previousAliensInfo[_loc5_];
               if(_loc3_.lvl != _loc4_.lvl)
               {
                  MovieClip(_loc2_.getChildByName("xpFxMc")).gotoAndPlay("good");
                  MovieClip(_loc2_.getChildByName("strFxMc")).gotoAndPlay("good");
                  MovieClip(_loc2_.getChildByName("defFxMc")).gotoAndPlay("good");
                  MovieClip(_loc2_.getChildByName("aglFxMc")).gotoAndPlay("good");
                  MovieClip(_loc2_.getChildByName("strBar")).gotoAndStop(1);
                  MovieClip(_loc2_.getChildByName("defBar")).gotoAndStop(1);
                  MovieClip(_loc2_.getChildByName("aglBar")).gotoAndStop(1);
                  MovieClip(_loc2_.getChildByName("lvl_bar")).gotoAndStop(1);
                  this.UpdateStatBar(_loc3_.maxStr,_loc3_.totalStr,MovieClip(_loc2_.getChildByName("str_value")),MovieClip(_loc2_.getChildByName("strBar")),true);
                  this.UpdateStatBar(_loc3_.maxDef,_loc3_.totalDef,MovieClip(_loc2_.getChildByName("def_value")),MovieClip(_loc2_.getChildByName("defBar")),true);
                  this.UpdateStatBar(_loc3_.maxAgl,_loc3_.totalAgl,MovieClip(_loc2_.getChildByName("agl_value")),MovieClip(_loc2_.getChildByName("aglBar")),true);
                  this.UpdateXPBar(LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl - 1),LevelCalculator.GetAlienLevelMaxXP(_loc3_.lvl),_loc3_.xp,MovieClip(_loc2_.getChildByName("lvl_value")),MovieClip(_loc2_.getChildByName("lvl_bar")),true);
               }
            }
            _loc5_++;
         }
      }
      
      private function UpdateRewards() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         _loc2_ = GameManager.Instance.battle.GetRewards();
         _loc1_ = Persistence.getValue("newRewards");
         if(_loc1_ != null)
         {
            _loc2_.PXP = int(_loc1_.PXP) + int(_loc2_.PXP);
            _loc2_.PGold = int(_loc1_.PGold) + int(_loc2_.PGold);
            _loc2_.AXP = int(_loc1_.AXP) + int(_loc2_.AXP);
            if(String(_loc1_.Medals) != "none")
            {
               if(String(_loc2_.Medals) != "none")
               {
                  _loc2_.Medals = String(_loc1_.Medals) + "," + String(_loc2_.Medals);
               }
               else
               {
                  _loc2_.Medals = String(_loc1_.Medals);
               }
            }
            if(String(_loc1_.Alien) != "none")
            {
               if(String(_loc2_.Alien) != "none")
               {
                  _loc2_.Alien = String(_loc1_.Alien) + "," + String(_loc2_.Alien);
               }
               else
               {
                  _loc2_.Alien = String(_loc1_.Alien);
               }
            }
            if(String(_loc1_.Item) != "none")
            {
               if(String(_loc2_.Item) != "none")
               {
                  _loc2_.Item = String(_loc1_.Item) + "," + String(_loc2_.Item);
               }
               else
               {
                  _loc2_.Item = String(_loc1_.Item);
               }
            }
         }
         _loc3_ = int(_loc2_.AXP);
         _loc2_.AXP = 0;
         Persistence.setValue("newRewards",_loc2_);
         this.UpdateAliensXP(_loc3_);
      }
      
      private function UpdateAliensXP(param1:int) : void
      {
         var _loc2_:AlienInfo = null;
         var _loc3_:Array = null;
         var _loc4_:Vector.<Alien> = null;
         var _loc5_:Alien = null;
         var _loc6_:int = 0;
         this._previousAliensInfo = new Vector.<AlienInfo>();
         this._newAliensInfo = new Vector.<AlienInfo>();
         _loc3_ = new Array();
         _loc4_ = GameManager.Instance.battle.GetPlayerAliens(1);
         _loc6_ = param1 / _loc4_.length;
         for each(_loc5_ in _loc4_)
         {
            _loc2_ = AlienInfoFactory.GetPlayer1AlienInfo(_loc5_.id,_loc5_.name,_loc5_.alienInfo.xp + _loc6_,_loc5_.alienInfo.trainedStr,_loc5_.alienInfo.trainedDef,_loc5_.alienInfo.trainedAgl);
            _loc3_.push(["alien" + _loc2_.alienID + "info",{
               "name":_loc2_.name,
               "xp":_loc2_.xp,
               "tstr":_loc2_.trainedStr,
               "tdef":_loc2_.trainedDef,
               "tagl":_loc2_.trainedAgl
            }]);
            this._previousAliensInfo.push(_loc5_.alienInfo);
            this._newAliensInfo.push(_loc2_);
            GameManager.Instance.player.setNewAlienInfo(_loc2_);
         }
         Persistence.setValues(_loc3_);
      }
      
      override public function FadeIn() : void
      {
         this.BlurBack(0.2);
         this.SetUpScreen();
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this.BlurBack(0);
         this.SetUpScreen();
         super.ShowFadedIn();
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
      
      private function UpdateXPBar(param1:int, param2:int, param3:int, param4:MovieClip, param5:MovieClip = null, param6:Boolean = false, param7:Function = null) : void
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
            if(param5 != null)
            {
               param5.gotoAndStop(_loc8_);
            }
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
            if(param5 != null)
            {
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
                  TweenLite.to(param5,1,{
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
      }
      
      private function UpdateStatBar(param1:int, param2:int, param3:MovieClip, param4:MovieClip = null, param5:Boolean = false, param6:Function = null) : void
      {
         var _loc7_:int = 0;
         if(!param5)
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            if(param4 != null)
            {
               param4.gotoAndStop(Math.ceil(param2 / param1 * 100) + 1);
            }
         }
         else
         {
            TextField(param3.getChildByName("current")).text = String(param2);
            TextField(param3.getChildByName("max")).text = String(param1);
            if(param4 != null)
            {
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
                  TweenLite.to(param4,1,{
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
      }
   }
}

