package ui
{
   import buttons.RollOutBtn;
   import buttons.SoundButton;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import txt.TextLoader;
   import view.ScreenModifier;
   
   public class UICardsScreen extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      public function UICardsScreen(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
         RollOutBtn(View.getChildByName("close_btn")).clickSoundId = "ClickSnd";
         Sfx.AddSoundButton(SoundButton(View.getChildByName("sound_btn")));
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         _loc1_ = MovieClip(_view.getChildByName("cardsContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            if(MovieClip(_loc1_.getChildByName("Card" + (_loc3_ + 1))).currentLabel == "idle")
            {
               _loc2_ = MovieClip(MovieClip(_loc1_.getChildByName("Card" + (_loc3_ + 1))).getChildByName("hitArea_mc"));
               _loc2_.addEventListener(MouseEvent.MOUSE_OVER,this.onOverCard);
               _loc2_.addEventListener(MouseEvent.MOUSE_OUT,this.onOutCard);
            }
            _loc3_++;
         }
      }
      
      private function onOutCard(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(param1.target.parent);
         _loc2_.gotoAndPlay("out");
      }
      
      private function onOverCard(param1:MouseEvent) : void
      {
         var _loc2_:MovieClip = null;
         _loc2_ = MovieClip(param1.target.parent);
         _loc2_.gotoAndPlay("over");
         Sfx.PlaySound("RollOverCardSnd");
      }
      
      private function RemoveListenersFromButtons() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         _loc1_ = MovieClip(_view.getChildByName("cardsContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            _loc2_ = MovieClip(MovieClip(_loc1_.getChildByName("Card" + (_loc3_ + 1))).getChildByName("hitArea_mc"));
            _loc2_.removeEventListener(MouseEvent.MOUSE_OVER,this.onOverCard);
            _loc2_.removeEventListener(MouseEvent.MOUSE_OUT,this.onOutCard);
            _loc3_++;
         }
      }
      
      private function OnAcceptButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      private function OnCloseButtonClick(param1:MouseEvent) : void
      {
         this.RemoveListenersFromButtons();
         this.FadeOut();
      }
      
      override public function FadeIn() : void
      {
         this.SetUp();
         UIFactory.Instance.Map.PopUpOpen();
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
         this.SetUp();
         UIFactory.Instance.Map.PopUpOpen();
         super.ShowFadedIn();
      }
      
      private function SetUp() : void
      {
         var _loc1_:MovieClip = null;
         var _loc2_:MovieClip = null;
         var _loc3_:int = 0;
         _loc1_ = MovieClip(_view.getChildByName("cardsContainer"));
         _loc3_ = 0;
         while(_loc3_ < _loc1_.numChildren)
         {
            _loc2_ = MovieClip(_loc1_.getChildByName("Card" + (_loc3_ + 1)));
            if(GameManager.Instance.player.hasMedal("Card" + (_loc3_ + 1)))
            {
               _loc2_.gotoAndStop("idle");
            }
            else
            {
               _loc2_.gotoAndStop("locked");
            }
            MovieClip(_loc2_.getChildByName("base")).gotoAndStop("Card" + (_loc3_ + 1));
            TextField(MovieClip(_loc2_.getChildByName("blockNumber")).getChildByName("blockNumber")).text = String(_loc3_ + 1);
            TextField(MovieClip(_loc2_.getChildByName("base")).getChildByName("cardName")).text = String(TextLoader.Instance.Texts["Card" + (_loc3_ + 1) + "Name"]).toUpperCase();
            _loc3_++;
         }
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
         this.RemoveListenersFromButtons();
         super.FadeOut();
      }
      
      private function BlurBack(param1:Number) : void
      {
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

