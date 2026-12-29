package ui
{
   import buttons.RollOutBtn;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import utils.StringUtils;
   import utils.TextFieldUtils;
   
   public class UIPreloaderTransition extends UISimpleTransition
   {
      
      private var _canFadeOut:Boolean = false;
      
      private var _loadComplete:Boolean;
      
      private var _fadeInOver:Boolean;
      
      private var _continueClicked:Boolean;
      
      public function UIPreloaderTransition(param1:MovieClip, param2:int = -1)
      {
         super(param1,param2);
      }
      
      public function PrepareToLoadLevel() : void
      {
         this.HideContinueBtn();
         GameContext.GlobalStage.addEventListener(Event.ENTER_FRAME,this.UpdateProgress);
         (View.getChildByName("back_btn") as RollOutBtn).HitArea.addEventListener(MouseEvent.CLICK,this.OnBackBtnClicked);
         (View.getChildByName("back_btn") as RollOutBtn).clickSoundId = "ClickSnd";
      }
      
      private function UpdateProgress(param1:Event) : void
      {
         var _loc2_:TextField = (View.getChildByName("preloader_mc") as MovieClip).getChildByName("progress_txt") as TextField;
         var _loc3_:* = ExternalLoader.Instance.GetLoadedPercent();
         Debugger.Log("progress: " + _loc3_);
         (View.getChildByName("preloader_mc") as MovieClip).gotoAndStop(Math.ceil(_loc3_));
         TextFieldUtils.SetTextPreservingFormat(_loc2_,StringUtils.IntToStr(Math.ceil(_loc3_),2));
      }
      
      private function HideContinueBtn() : void
      {
         this._loadComplete = false;
         (View.getChildByName("continue_btn") as RollOutBtn).Disable();
         View.getChildByName("preloader_mc").visible = true;
      }
      
      private function showContinueBtn() : void
      {
         this._loadComplete = true;
         (View.getChildByName("continue_btn") as RollOutBtn).Enable();
         View.getChildByName("preloader_mc").visible = false;
         GameContext.GlobalStage.removeEventListener(Event.ENTER_FRAME,this.UpdateProgress);
      }
      
      override public function OnFadeInOver(param1:Event) : void
      {
         this._fadeInOver = true;
         super.OnFadeInOver(param1);
         MainApp.instance.OnGameEvent("SimpleTransitionFadeInOver");
         if(this._loadComplete && this._continueClicked)
         {
            FadeOut();
         }
      }
      
      override public function FadeIn() : void
      {
         this._fadeInOver = false;
         this._continueClicked = false;
         this.LoadIncomplete();
         super.FadeIn();
      }
      
      public function LoadIncomplete() : void
      {
         this._canFadeOut = false;
      }
      
      public function LoadComplete() : void
      {
         this.showContinueBtn();
         (View.getChildByName("continue_btn") as RollOutBtn).HitArea.addEventListener(MouseEvent.CLICK,this.OnContinueBtnClicked);
         this._canFadeOut = true;
      }
      
      private function OnContinueBtnClicked(param1:MouseEvent = null) : void
      {
         this._continueClicked = true;
         (View.getChildByName("continue_btn") as RollOutBtn).HitArea.removeEventListener(MouseEvent.CLICK,this.OnContinueBtnClicked);
         (View.getChildByName("back_btn") as RollOutBtn).HitArea.removeEventListener(MouseEvent.CLICK,this.OnBackBtnClicked);
         if(this._loadComplete && this._fadeInOver)
         {
            FadeOut();
         }
      }
      
      protected function OnBackBtnClicked(param1:MouseEvent) : void
      {
         (View.getChildByName("continue_btn") as RollOutBtn).HitArea.removeEventListener(MouseEvent.CLICK,this.OnContinueBtnClicked);
         (View.getChildByName("back_btn") as RollOutBtn).HitArea.removeEventListener(MouseEvent.CLICK,this.OnBackBtnClicked);
         GameContext.GlobalStage.removeEventListener(Event.ENTER_FRAME,this.UpdateProgress);
         ExternalLoader.Instance.CancelCurrentLoads();
      }
   }
}

