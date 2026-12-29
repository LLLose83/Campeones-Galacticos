package tutorial
{
   import buttons.RollOutBtn;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import view.ScreenModifier;
   
   public class TutorialStep
   {
      
      private var _view:MovieClip;
      
      private var _blurBitmap:Bitmap;
      
      public function TutorialStep()
      {
         super();
      }
      
      public function Show(param1:MovieClip) : void
      {
         this.UnSetUp();
         this._view = param1;
         if(param1.name != "empty")
         {
            this.SetUp();
            this._view.gotoAndPlay("fadeIn");
            this._view.visible = true;
         }
      }
      
      public function SetUp() : void
      {
         this._view.addEventListener("fadeInOver",this.onFadeInOver);
         this._view.addEventListener("fadeOutOver",this.onFadeOutOver);
         this.AddSoundListeners();
      }
      
      private function UnSetUp() : void
      {
         if(this._view != null)
         {
            this._view.removeEventListener("fadeInOver",this.onFadeInOver);
            this._view.removeEventListener("fadeOutOver",this.onFadeOutOver);
            this.RemoveSoundListeners();
         }
      }
      
      private function onFadeInOver(param1:Event) : void
      {
         this._view.removeEventListener("fadeInOver",this.onFadeInOver);
         this.AddButtonListener();
      }
      
      private function AddButtonListener() : void
      {
         if(this._view.getChildByName("accept_btn") != null)
         {
            RollOutBtn(this._view.getChildByName("accept_btn")).HitArea.addEventListener(MouseEvent.CLICK,this.onContinueClick);
         }
      }
      
      private function onContinueClick(param1:MouseEvent) : void
      {
         RollOutBtn(this._view.getChildByName("accept_btn")).HitArea.removeEventListener(MouseEvent.CLICK,this.onContinueClick);
         this._view.gotoAndPlay("fadeOut");
      }
      
      private function AddSoundListeners() : void
      {
         this._view.addEventListener("BenIn",this.OnBenInSnd);
         this._view.addEventListener("BenOut",this.OnBenOutSnd);
         this._view.addEventListener("ChangeText",this.OnChangeTextSnd);
         this._view.addEventListener("ArrowIn",this.OnArrowInSnd);
         this._view.addEventListener("TutorialIntroBenVoice",this.onVoiceEvent);
         this._view.addEventListener("TutorialAlienSelectionIntroBenVoice",this.onVoiceEvent);
         this._view.addEventListener("TutorialQuickFightIntroBenVoice",this.onVoiceEvent);
         this._view.addEventListener("TutorialTrainingIntroBenVoice",this.onVoiceEvent);
         this._view.addEventListener("TutorialTournamentIntroBenVoice",this.onVoiceEvent);
         this._view.addEventListener("TutorialCongratulationsBenVoice",this.onVoiceEvent);
      }
      
      private function OnBenInSnd(param1:Event) : void
      {
         Sfx.PlaySound("TutorialBenIn");
      }
      
      private function OnBenOutSnd(param1:Event) : void
      {
         Sfx.PlaySound("TutorialBenOut");
      }
      
      private function OnChangeTextSnd(param1:Event) : void
      {
         Sfx.PlaySound("TutorialTextIn");
      }
      
      private function OnArrowInSnd(param1:Event) : void
      {
         Sfx.PlaySound("TutorialArrowSnd");
      }
      
      private function RemoveSoundListeners() : void
      {
         this._view.removeEventListener("BenIn",this.OnBenInSnd);
         this._view.removeEventListener("BenOut",this.OnBenOutSnd);
         this._view.removeEventListener("ChangeText",this.OnChangeTextSnd);
         this._view.removeEventListener("ArrowIn",this.OnArrowInSnd);
         this._view.removeEventListener("TutorialIntroBenVoice",this.onVoiceEvent);
         this._view.removeEventListener("TutorialAlienSelectionIntroBenVoice",this.onVoiceEvent);
         this._view.removeEventListener("TutorialQuickFightIntroBenVoice",this.onVoiceEvent);
         this._view.removeEventListener("TutorialTrainingIntroBenVoice",this.onVoiceEvent);
         this._view.removeEventListener("TutorialTournamentIntroBenVoice",this.onVoiceEvent);
         this._view.removeEventListener("TutorialCongratulationsBenVoice",this.onVoiceEvent);
      }
      
      private function onVoiceEvent(param1:Event) : void
      {
         Sfx.PlaySound(String(ConfigLoader.Instance.Config[param1.type]));
      }
      
      private function onFadeOutOver(param1:Event) : void
      {
         this._view.removeEventListener("fadeOutOver",this.onFadeOutOver);
         TutorialManager.Instance.StepComplete(TutorialManager.Instance.GetStep());
         TutorialManager.Instance.ShowCurrentStep();
      }
      
      private function BlurBack(param1:Number) : void
      {
         this.RemoveBlur();
         this._blurBitmap = ScreenModifier.CaptureBackground();
         MovieClip(this._view.getChildByName("blurContainer")).addChild(this._blurBitmap);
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

