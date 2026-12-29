package ui
{
   import buttons.RollOutBtn;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class UIMainMenu extends UIWidget
   {
      
      public function UIMainMenu(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
      }
      
      override public function OnFadeIn(param1:Event) : void
      {
         super.OnFadeIn(param1);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("MainMenuFadeInOver");
         this.AddListenersToButtons();
         HUDManager.Instance.Hide(true);
      }
      
      private function AddListenersToButtons() : void
      {
         RollOutBtn(View.getChildByName("play_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("continue_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnContinueButtonClick);
         RollOutBtn(View.getChildByName("code_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.OnCodeButtonClick);
      }
      
      private function RemoveListenersFromButtons() : void
      {
         RollOutBtn(View.getChildByName("play_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnPlayButtonClick);
         RollOutBtn(View.getChildByName("continue_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnContinueButtonClick);
         RollOutBtn(View.getChildByName("code_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.OnCodeButtonClick);
      }
      
      private function OnPlayButtonClick(param1:MouseEvent) : void
      {
         if(Persistence.getValue("tutorialSection") != null)
         {
            UIFactory.Instance.NewGameWarning.FadeIn();
         }
         else
         {
            MainApp.instance.OnGameEvent("NewGameClicked");
         }
      }
      
      private function OnContinueButtonClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("ContinueClicked");
      }
      
      private function OnCodeButtonClick(param1:MouseEvent) : void
      {
         UIFactory.Instance.Code.FadeIn();
      }
      
      private function OnExtrasButtonClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("ExtrasClicked");
      }
      
      private function OnFreeModeButtonClick(param1:MouseEvent) : void
      {
         MainApp.instance.OnGameEvent("FreeModeButtonClick");
      }
      
      override public function ShowFadedIn() : void
      {
         super.ShowFadedIn();
         this.CheckEnabledButtons();
      }
      
      private function CheckEnabledButtons() : void
      {
         if(Persistence.getValue("tutorialSection") != null)
         {
            RollOutBtn(View.getChildByName("continue_btn")).Enable();
         }
         else
         {
            RollOutBtn(View.getChildByName("continue_btn")).Disable();
         }
         if(Config.use_codes)
         {
            RollOutBtn(View.getChildByName("code_btn")).Enable();
         }
         else
         {
            RollOutBtn(View.getChildByName("code_btn")).Disable();
         }
      }
      
      override public function FadeIn() : void
      {
         super.FadeIn();
         _view.addEventListener("PlayMusic",this.onPlayMusic);
         _view.addEventListener("PlayFx",this.onPlayFx);
         this.CheckEnabledButtons();
      }
      
      private function onPlayFx(param1:Event) : void
      {
         _view.removeEventListener("PlayFx",this.onPlayFx);
         Sfx.PlaySound("IntroSplash");
      }
      
      private function onPlayMusic(param1:Event) : void
      {
         _view.removeEventListener("PlayMusic",this.onPlayMusic);
         Sfx.PlayMusic("MusicSplash");
      }
   }
}

