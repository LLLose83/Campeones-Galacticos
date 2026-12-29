package ui
{
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIMapReward extends UIWidget
   {
      
      public static const REWARD_ITEM:String = "item";
      
      public static const REWARD_ALIEN:String = "alien";
      
      public static const REWARD_MEDAL:String = "medal";
      
      public static const REWARD_GOLD:String = "gold";
      
      public static const REWARD_XP:String = "xp";
      
      private var _screenType:String;
      
      private var _fxContainer:MovieClip;
      
      private var _showFX:Boolean;
      
      private var _onConfirmation:Function = null;
      
      private var _blurBitmap:Bitmap;
      
      public function UIMapReward(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         this._fxContainer = MovieClip(_view.getChildByName("fxContainer"));
         this._fxContainer.alpha = 1;
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         RollOutBtn(_view.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function onUpdateXP(param1:Event) : void
      {
         Sfx.PlaySound("MapRewardLandedSnd");
         UIFactory.Instance.Map.UpdatePlayerXP(true);
      }
      
      private function onUpdateMedals(param1:Event) : void
      {
         Sfx.PlaySound("MapRewardLandedSnd");
         UIFactory.Instance.Map.UpdatePlayerMedals();
      }
      
      private function onUpdateGold(param1:Event) : void
      {
         Sfx.PlaySound("MapRewardLandedSnd");
         UIFactory.Instance.Map.UpdatePlayerGold();
      }
      
      private function onUpdateAlien(param1:Event) : void
      {
         Sfx.PlaySound("MapRewardLandedSnd");
      }
      
      private function onUpdateItem(param1:Event) : void
      {
         Sfx.PlaySound("MapRewardLandedSnd");
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(_view.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function OnAcceptButtonClick(param1:MouseEvent) : void
      {
         this.FadeOut();
         if(this._showFX)
         {
            this.ShowFX();
         }
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.FadeOut();
         if(this._showFX)
         {
            this.ShowFX();
         }
      }
      
      private function ShowFX() : void
      {
         var _loc1_:int = 0;
         var _loc2_:MovieClip = null;
         _loc1_ = 0;
         while(_loc1_ < this._fxContainer.numChildren)
         {
            this._fxContainer.getChildAt(_loc1_).visible = false;
            _loc1_++;
         }
         _loc2_ = MovieClip(this._fxContainer.getChildByName(this._screenType));
         if(_loc2_ != null)
         {
            this._fxContainer.visible = true;
            this._fxContainer.addEventListener("updateGold",this.onUpdateGold);
            this._fxContainer.addEventListener("updateMedals",this.onUpdateMedals);
            this._fxContainer.addEventListener("updateXP",this.onUpdateXP);
            this._fxContainer.addEventListener("updateAlien",this.onUpdateAlien);
            this._fxContainer.addEventListener("updateItem",this.onUpdateItem);
            _loc2_.visible = true;
            _loc2_.gotoAndPlay(2);
         }
         Sfx.PlaySound("MapRewardFlySnd");
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         var _loc2_:Function = null;
         super.OnFadeOutOver(param1);
         if(this._onConfirmation != null)
         {
            _loc2_ = this._onConfirmation;
            this._onConfirmation = null;
            _loc2_();
         }
      }
      
      public function SetUpItemWon(param1:String, param2:Boolean = true) : void
      {
         var _loc3_:MovieClip = null;
         this._showFX = param2;
         this._screenType = REWARD_ITEM;
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("rewardsContainer")).getChildByName(this._screenType));
         _loc3_.visible = true;
         MovieClip(_loc3_.getChildByName("icon")).gotoAndStop(param1);
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(TextLoader.Instance.Texts["Item_" + param1 + "_Name"]).toUpperCase();
      }
      
      public function SetUpAlienWon(param1:String, param2:Boolean = true) : void
      {
         var _loc3_:MovieClip = null;
         this._showFX = param2;
         this._screenType = REWARD_ALIEN;
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("rewardsContainer")).getChildByName(this._screenType));
         _loc3_.visible = true;
         MovieClip(_loc3_.getChildByName("face")).gotoAndStop(param1);
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(TextLoader.Instance.Texts[param1 + "Name"]).toUpperCase();
      }
      
      public function SetUpGoldWon(param1:int, param2:Boolean = true) : void
      {
         var _loc3_:MovieClip = null;
         this._showFX = param2;
         this._screenType = REWARD_GOLD;
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("rewardsContainer")).getChildByName(this._screenType));
         _loc3_.visible = true;
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(param1);
      }
      
      public function SetUpMedalWon(param1:String, param2:Boolean = true) : void
      {
         var _loc3_:MovieClip = null;
         this._showFX = param2;
         this._screenType = REWARD_MEDAL;
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("rewardsContainer")).getChildByName(this._screenType));
         _loc3_.visible = true;
         MovieClip(_loc3_.getChildByName("icon")).gotoAndStop(param1);
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(TextLoader.Instance.Texts[param1 + "Name"]).toUpperCase();
      }
      
      public function SetUpXPWon(param1:int, param2:Boolean = true) : void
      {
         var _loc3_:MovieClip = null;
         this._showFX = param2;
         this._screenType = REWARD_XP;
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(_view.getChildByName("rewardsContainer")).getChildByName(this._screenType));
         _loc3_.visible = true;
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(param1);
      }
      
      private function HideAllOptions() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("rewardsContainer"));
         _loc2_ = 0;
         while(_loc2_ < _loc1_.numChildren)
         {
            _loc1_.getChildAt(_loc2_).visible = false;
            _loc2_++;
         }
      }
      
      override public function FadeIn() : void
      {
         Sfx.PlaySound("Rewardfadein");
         this._fxContainer.visible = false;
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this._fxContainer.visible = false;
         super.ShowFadedIn();
      }
      
      override public function Hide() : void
      {
         this.RemoveListenersFromButtons();
         super.Hide();
      }
      
      override public function FadeOut() : void
      {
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
      
      public function set onConfirmation(param1:Function) : void
      {
         this._onConfirmation = param1;
      }
   }
}

