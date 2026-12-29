package ui
{
   import buttons.RollOutBtn;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class UIExit extends UIWidget
   {
      
      protected var _container:MovieClip = null;
      
      public function UIExit(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("ExitFadeInOver");
         this.AddButtonsEventListeners();
      }
      
      private function AddButtonsEventListeners() : void
      {
         var _loc1_:MovieClip = View.getChildByName("popup_mc") as MovieClip;
         RollOutBtn(_loc1_.getChildByName("no_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnNoBtnClick);
         RollOutBtn(_loc1_.getChildByName("yes_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnYesBtnClick);
      }
      
      private function RemoveButtonsEventListeners() : void
      {
         var _loc1_:MovieClip = View.getChildByName("popup_mc") as MovieClip;
         RollOutBtn(_loc1_.getChildByName("no_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnNoBtnClick);
         RollOutBtn(_loc1_.getChildByName("yes_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnYesBtnClick);
      }
      
      private function OnNoBtnClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("ExitNoBtnClick");
         this.RemoveButtonsEventListeners();
      }
      
      private function OnYesBtnClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("ExitYesBtnClick");
         this.RemoveButtonsEventListeners();
      }
      
      override public function OnFadeOutOver(param1:Event) : void
      {
         super.OnFadeOutOver(param1);
         MainApp.instance.OnGameEvent("ExitFadeOutOver");
      }
      
      override public function FadeIn() : void
      {
         super.FadeIn();
      }
      
      override public function FadeOut() : void
      {
         super.FadeOut();
         HUDManager.Instance.Show();
      }
   }
}

