package ui
{
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import tutorial.TutorialManager;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UIBuyConfirmation extends UIWidget
   {
      
      private const OPTION_NONE:int = -1;
      
      private const OPTION_ACCEPT:int = 0;
      
      private const OPTION_CANCEL:int = 1;
      
      private const SCREEN_ITEM:String = "item";
      
      private const SCREEN_ALIEN:String = "alien";
      
      private const SCREEN_TOURNAMENT:String = "tournament";
      
      private const SCREEN_STAT:String = "stat";
      
      private var _optionSelected:int;
      
      private var _screenType:String;
      
      private var _cost:int;
      
      private var _amount:int;
      
      private var _maxBuyable:int;
      
      private var _goldText:TextField;
      
      private var _amountText:TextField;
      
      private var _btnMinus:RollOutBtn;
      
      private var _btnPlus:RollOutBtn;
      
      private var _onConfirmation:Function = null;
      
      private var _blurBitmap:Bitmap;
      
      public function UIBuyConfirmation(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         RollOutBtn(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("ok_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_ITEM)).getChildByName("plus_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_ITEM)).getChildByName("minus_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnMinusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_STAT)).getChildByName("plus_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_STAT)).getChildByName("minus_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnMinusButtonClick);
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("ok_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_ITEM)).getChildByName("plus_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_ITEM)).getChildByName("minus_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnMinusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_STAT)).getChildByName("plus_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlusButtonClick);
         RollOutBtn(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this.SCREEN_STAT)).getChildByName("minus_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnMinusButtonClick);
         RollOutBtn(_view.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function OnAcceptButtonClick(param1:MouseEvent) : void
      {
         if(GameManager.Instance.player.gold >= this._cost * this._amount)
         {
            this._optionSelected = this.OPTION_ACCEPT;
            this.RemoveListenersFromButtons();
            this.FadeOut();
         }
         else
         {
            this.Hide();
            UIFactory.Instance.NoGoldWarning.FadeIn();
         }
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this._optionSelected = this.OPTION_CANCEL;
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         var _loc2_:Function = null;
         super.OnFadeOutOver(param1);
         if(this._optionSelected == this.OPTION_ACCEPT)
         {
            if(this._onConfirmation != null)
            {
               _loc2_ = this._onConfirmation;
               this._onConfirmation = null;
               _loc2_(this._amount);
            }
         }
      }
      
      private function OnMinusButtonClick(param1:MouseEvent) : void
      {
         --this._amount;
         if(this._amount < 1)
         {
            this._amount = 1;
         }
         this.UpdatePurchaseInfo();
      }
      
      private function OnPlusButtonClick(param1:MouseEvent) : void
      {
         ++this._amount;
         if(this._amount > this._maxBuyable)
         {
            this._amount = this._maxBuyable;
         }
         this.UpdatePurchaseInfo();
      }
      
      private function UpdatePurchaseInfo() : void
      {
         if(this._amountText != null)
         {
            if(this._screenType == this.SCREEN_STAT)
            {
               this._amountText.text = "+" + this._amount;
            }
            else if(this._screenType == this.SCREEN_ITEM)
            {
               this._amountText.text = "x" + this._amount;
            }
         }
         this._goldText.text = String(this._cost * this._amount);
         if(this._cost * this._amount > GameManager.Instance.player.gold)
         {
            RollOutBtn(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("ok_btn")).Disable();
            MovieClip(this._goldText.parent.parent).gotoAndStop("not_ok");
         }
         else
         {
            RollOutBtn(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("ok_btn")).Enable();
            MovieClip(this._goldText.parent.parent).gotoAndStop("ok");
         }
         this.CheckModBtns();
      }
      
      private function CheckModBtns() : void
      {
         if(this._btnPlus != null && this._btnMinus != null)
         {
            if(this._maxBuyable == 1)
            {
               this._btnPlus.visible = false;
               this._btnMinus.visible = false;
            }
            else
            {
               this._btnPlus.visible = true;
               this._btnMinus.visible = true;
               if(this._amount < this._maxBuyable)
               {
                  this._btnPlus.alpha = 1;
                  this._btnPlus.HitArea.visible = true;
               }
               else
               {
                  this._btnPlus.alpha = 0.6;
                  this._btnPlus.HitArea.visible = false;
               }
               if(this._amount > 1)
               {
                  this._btnMinus.alpha = 1;
                  this._btnMinus.HitArea.visible = true;
               }
               else
               {
                  this._btnMinus.alpha = 0.6;
                  this._btnMinus.HitArea.visible = false;
               }
            }
         }
      }
      
      public function SetUpBuyTournamentEntry(param1:String) : void
      {
         var _loc2_:MovieClip = null;
         var _loc3_:Array = null;
         var _loc4_:Object = null;
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         this._screenType = this.SCREEN_TOURNAMENT;
         MovieClip(_view.getChildByName("optionsContainer")).gotoAndStop("distribution2");
         this.HideAllOptions();
         _loc2_ = MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this._screenType));
         _loc2_.visible = true;
         _loc3_ = JasonConfigLoader.Instance.data.tournaments as Array;
         _loc6_ = 0;
         _loc5_ = true;
         while(_loc5_ && _loc6_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc6_];
            if(_loc4_.id == param1)
            {
               _loc5_ = false;
            }
            else
            {
               _loc6_++;
            }
         }
         this._cost = int(_loc4_.gold_req);
         this._amount = 1;
         this._maxBuyable = 1;
         this._goldText = TextField(MovieClip(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("goldCost")).getChildByName("cost")).getChildByName("cost")).getChildByName("value"));
         this._amountText = null;
         this._btnPlus = null;
         this._btnMinus = null;
         this.UpdatePurchaseInfo();
      }
      
      public function SetUpBuyItem(param1:String, param2:int, param3:int) : void
      {
         var _loc4_:MovieClip = null;
         this._screenType = this.SCREEN_ITEM;
         TextField(MovieClip(_view.getChildByName("title")).getChildByName("teamScreenTitle")).text = String(TextLoader.Instance.Texts["buyConfirmationTitleShop"]);
         MovieClip(_view.getChildByName("optionsContainer")).gotoAndStop("distribution1");
         this.HideAllOptions();
         _loc4_ = MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this._screenType));
         _loc4_.visible = true;
         MovieClip(_loc4_.getChildByName("icon_container")).gotoAndStop(param1);
         TextField(MovieClip(_loc4_.getChildByName("descriptionMc")).getChildByName("description")).text = String(TextLoader.Instance.Texts["Item_" + param1 + "_Name"]).toUpperCase();
         this._cost = param2;
         this._amount = 1;
         this._maxBuyable = param3;
         this._goldText = TextField(MovieClip(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("goldCost")).getChildByName("cost")).getChildByName("cost")).getChildByName("value"));
         this._amountText = TextField(MovieClip(_loc4_.getChildByName("itemChangeMc")).getChildByName("itemChange"));
         this._btnPlus = RollOutBtn(_loc4_.getChildByName("plus_btn"));
         this._btnMinus = RollOutBtn(_loc4_.getChildByName("minus_btn"));
         this._btnPlus.clickSoundId = "UpDownBtnSnd";
         this._btnMinus.clickSoundId = "UpDownBtnSnd";
         this.UpdatePurchaseInfo();
      }
      
      public function SetUpBuyAlien(param1:String, param2:int) : void
      {
         var _loc3_:MovieClip = null;
         this._screenType = this.SCREEN_ALIEN;
         TextField(MovieClip(_view.getChildByName("title")).getChildByName("teamScreenTitle")).text = "COMPRAR";
         MovieClip(_view.getChildByName("optionsContainer")).gotoAndStop("distribution1");
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this._screenType));
         _loc3_.visible = true;
         MovieClip(_loc3_.getChildByName("face_container")).gotoAndStop(param1);
         TextField(MovieClip(_loc3_.getChildByName("descriptionMc")).getChildByName("description")).text = String(TextLoader.Instance.Texts[param1 + "Name"]).toUpperCase();
         this._cost = param2;
         this._amount = 1;
         this._maxBuyable = 1;
         this._goldText = TextField(MovieClip(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("goldCost")).getChildByName("cost")).getChildByName("cost")).getChildByName("value"));
         this._amountText = null;
         this._btnPlus = null;
         this._btnMinus = null;
         this.UpdatePurchaseInfo();
      }
      
      public function SetUpBuyStat(param1:String, param2:int) : void
      {
         var _loc3_:MovieClip = null;
         this._screenType = this.SCREEN_STAT;
         MovieClip(_view.getChildByName("optionsContainer")).gotoAndStop("distribution1");
         TextField(MovieClip(_view.getChildByName("title")).getChildByName("teamScreenTitle")).text = String(TextLoader.Instance.Texts["buyConfirmationTitleTrainining"]);
         this.HideAllOptions();
         _loc3_ = MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc")).getChildByName(this._screenType));
         _loc3_.visible = true;
         MovieClip(_loc3_.getChildByName("statIcon")).gotoAndStop(param1);
         this._cost = int(JasonConfigLoader.Instance.data.general.stat_training_cost);
         this._amount = 1;
         this._maxBuyable = param2;
         this._goldText = TextField(MovieClip(MovieClip(MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("goldCost")).getChildByName("cost")).getChildByName("cost")).getChildByName("value"));
         this._amountText = TextField(MovieClip(_loc3_.getChildByName("statChangeMc")).getChildByName("statChange"));
         this._btnPlus = RollOutBtn(_loc3_.getChildByName("plus_btn"));
         this._btnMinus = RollOutBtn(_loc3_.getChildByName("minus_btn"));
         this._btnPlus.clickSoundId = "UpDownBtnSnd";
         this._btnMinus.clickSoundId = "UpDownBtnSnd";
         this.UpdatePurchaseInfo();
      }
      
      private function HideAllOptions() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:int = 0;
         _loc1_ = MovieClip(MovieClip(_view.getChildByName("optionsContainer")).getChildByName("optionsMc"));
         _loc2_ = 0;
         while(_loc2_ < _loc1_.numChildren)
         {
            _loc1_.getChildAt(_loc2_).visible = false;
            _loc2_++;
         }
      }
      
      override public function FadeIn() : void
      {
         _view.getChildByName("close_btn").visible = !TutorialManager.Instance.IsActive();
         this._optionSelected = this.OPTION_NONE;
         this.BlurBack(0.2);
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         _view.getChildByName("close_btn").visible = !TutorialManager.Instance.IsActive();
         this._optionSelected = this.OPTION_NONE;
         this.BlurBack(0);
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
      
      public function set onConfirmation(param1:Function) : void
      {
         this._onConfirmation = param1;
      }
   }
}

