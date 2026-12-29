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
   import tutorial.TutorialManager;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIFirstAlienConfirmation extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      private var _alienSelected:String;
      
      public function UIFirstAlienConfirmation(param1:MovieClip, param2:int = -1)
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
         TutorialManager.Instance.ShowCurrentStep();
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
         super.ShowFadedIn();
      }
      
      override public function FadeIn() : void
      {
         this.SetUpScreen();
         Sfx.PlaySound("FirstAlienConfirmationFadeInSnd");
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
         UIFactory.Instance.Map.PopUpClose();
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function SetUpScreen() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:AlienInfo = null;
         _loc2_ = MovieClip(_view.getChildByName("alien"));
         _loc3_ = AlienInfoFactory.GetPlayer1AlienInfo(this._alienSelected,String(TextLoader.Instance.Texts[this._alienSelected + "Name"]),0,0,0,0);
         TextField(MovieClip(_loc2_.getChildByName("alienName")).getChildByName("alienName")).text = _loc3_.name.toUpperCase();
         RollOutBtn(_loc2_.getChildByName("select_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAlienChosen);
         AlienViewScreen(_loc2_.getChildByName("alienPicture")).setOmnitrixIndex(GameManager.Instance.player.watchID);
         AlienViewScreen(_loc2_.getChildByName("alienPicture")).gotoAndStop("clear");
         AlienViewScreen(_loc2_.getChildByName("alienPicture")).gotoAndStop(_loc3_.alienID);
         _loc1_ = MovieClip(_loc2_.getChildByName("alienStats"));
         this.UpdateStatBar(_loc3_.maxStr,_loc3_.totalStr,MovieClip(_loc1_.getChildByName("str_value")),MovieClip(_loc1_.getChildByName("strBar")));
         this.UpdateStatBar(_loc3_.maxDef,_loc3_.totalDef,MovieClip(_loc1_.getChildByName("def_value")),MovieClip(_loc1_.getChildByName("defBar")));
         this.UpdateStatBar(_loc3_.maxAgl,_loc3_.totalAgl,MovieClip(_loc1_.getChildByName("agl_value")),MovieClip(_loc1_.getChildByName("aglBar")));
      }
      
      private function OnAlienChosen(param1:MouseEvent) : void
      {
         GameManager.Instance.player.AddNewAlien(this._alienSelected);
         TutorialManager.Instance.StepComplete(TutorialManager.STEP_ALIEN_SELECTION);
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
      
      public function set alienSelected(param1:String) : void
      {
         this._alienSelected = param1;
      }
   }
}

