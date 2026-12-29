package ui
{
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import view.ScreenModifier;
   
   public class UINoGoldScreen extends UIWidget
   {
      
      private var _blurBitmap:Bitmap;
      
      public function UINoGoldScreen(param1:MovieClip, param2:int = -1)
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
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(View.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnAcceptButtonClick);
         RollOutBtn(View.getChildByName("close_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCloseButtonClick);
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
         this.BlurBack(0);
         super.FadeIn();
      }
      
      override public function ShowFadedIn() : void
      {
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
   }
}

