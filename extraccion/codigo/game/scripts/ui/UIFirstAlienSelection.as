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
   import players.aliens.AlienInfo;
   import players.aliens.AlienInfoFactory;
   import players.aliens.AlienViewScreen;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIFirstAlienSelection extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      private var _alienSelected:String;
      
      public function UIFirstAlienSelection(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddListenersToButtons();
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         super.OnFadeOutOver(param1);
         UIFactory.Instance.FirstAlienConfirmation.FadeIn();
      }
      
      private function AddListenersToButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = false;
      }
      
      private function RemoveListenersFromButtons() : void
      {
         _view.getChildByName("clickBlocker").visible = true;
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
         Sfx.PlaySound("FirstAlienFadeInSnd");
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
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:AlienInfo = null;
         var _loc5_:int = 0;
         _loc5_ = 1;
         _loc2_ = MovieClip(_view.getChildByName("alien" + _loc5_));
         _loc3_ = JasonConfigLoader.Instance.data.firstAliensForSelection.ids as Array;
         while(_loc2_ != null && _loc5_ <= _loc3_.length)
         {
            _loc4_ = AlienInfoFactory.GetPlayer1AlienInfo(String(_loc3_[_loc5_ - 1]),String(TextLoader.Instance.Texts[String(_loc3_[_loc5_ - 1]) + "Name"]),0,0,0,0);
            TextField(MovieClip(_loc2_.getChildByName("alienName")).getChildByName("alienName")).text = _loc4_.name.toUpperCase();
            RollOutBtn(_loc2_.getChildByName("select_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAlienChosen);
            AlienViewScreen(_loc2_.getChildByName("alienPicture")).setOmnitrixIndex(GameManager.Instance.player.watchID);
            AlienViewScreen(_loc2_.getChildByName("alienPicture")).gotoAndStop("clear");
            AlienViewScreen(_loc2_.getChildByName("alienPicture")).gotoAndStop(_loc4_.alienID);
            _loc1_ = MovieClip(_loc2_.getChildByName("alienStats"));
            this.UpdateStatBar(_loc4_.maxStr,_loc4_.totalStr,MovieClip(_loc1_.getChildByName("str_value")),MovieClip(_loc1_.getChildByName("strBar")));
            this.UpdateStatBar(_loc4_.maxDef,_loc4_.totalDef,MovieClip(_loc1_.getChildByName("def_value")),MovieClip(_loc1_.getChildByName("defBar")));
            this.UpdateStatBar(_loc4_.maxAgl,_loc4_.totalAgl,MovieClip(_loc1_.getChildByName("agl_value")),MovieClip(_loc1_.getChildByName("aglBar")));
            _loc5_++;
            _loc2_ = MovieClip(_view.getChildByName("alien" + _loc5_));
         }
      }
      
      private function OnAlienChosen(param1:Event) : void
      {
         var _loc2_:int = int(MovieClip(param1.target.parent.parent).name.substr(5)) - 1;
         UIFactory.Instance.FirstAlienConfirmation.alienSelected = String((JasonConfigLoader.Instance.data.firstAliensForSelection.ids as Array)[_loc2_]);
         this.FadeOut();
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

